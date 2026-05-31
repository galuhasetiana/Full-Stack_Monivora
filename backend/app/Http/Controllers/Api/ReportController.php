<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Exports\DateRangeReportExport;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\DB;
use Barryvdh\DomPDF\Facade\Pdf;
use Maatwebsite\Excel\Facades\Excel;

class ReportController extends Controller
{
    /**
     * GET /api/reports/monthly
     * Laporan bulanan dengan saldo berjalan (running balance)
     */
    public function monthly(Request $request)
    {
        $user = $request->user();
        
        // Ambil bulan dan tahun dari request (default: bulan ini)
        $month = $request->get('month', now()->month);
        $year = $request->get('year', now()->year);
        
        // Ambil bulan sebelumnya untuk menghitung saldo awal
        $previousMonth = $month == 1 ? 12 : $month - 1;
        $previousYear = $month == 1 ? $year - 1 : $year;
        
        // ============================================
        // 1. HITUNG SALDO AWAL BULAN INI
        // ============================================
        $initialBalance = $user->transactions()
            ->where(function($query) use ($previousYear, $previousMonth) {
                $query->whereYear('date', '<', $previousYear)
                    ->orWhere(function($q) use ($previousYear, $previousMonth) {
                        $q->whereYear('date', $previousYear)
                          ->whereMonth('date', '<=', $previousMonth);
                    });
            })
            ->selectRaw('SUM(CASE WHEN type = "income" THEN amount ELSE 0 END) - SUM(CASE WHEN type = "expense" THEN amount ELSE 0 END) as balance')
            ->value('balance') ?? 0;
        
        // ============================================
        // 2. DATA BULAN INI
        // ============================================
        
        // Total pemasukan bulan ini
        $totalIncome = $user->transactions()
            ->where('type', 'income')
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->sum('amount');
        
        // Total pengeluaran bulan ini
        $totalExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->sum('amount');
        
        // Saldo bulan ini (sebelum ditambahkan ke bulan depan)
        $currentMonthBalance = $initialBalance + $totalIncome - $totalExpense;
        
        // ============================================
        // 3. PENGELUARAN PER KATEGORI (untuk pie chart)
        // ============================================
        $expenseByCategory = $user->transactions()
            ->where('type', 'expense')
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->selectRaw('category, SUM(amount) as total')
            ->groupBy('category')
            ->get()
            ->map(function($item) {
                return [
                    'category' => $item->category,
                    'total' => (float) $item->total
                ];
            });
        
        // ============================================
        // 4. PEMASUKAN PER KATEGORI
        // ============================================
        $incomeByCategory = $user->transactions()
            ->where('type', 'income')
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->selectRaw('category, SUM(amount) as total')
            ->groupBy('category')
            ->get()
            ->map(function($item) {
                return [
                    'category' => $item->category,
                    'total' => (float) $item->total
                ];
            });
        
        // ============================================
        // 5. PENGELUARAN PER HARI (untuk line chart)
        // ============================================
        $dailyExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->selectRaw('DATE(date) as day, SUM(amount) as total')
            ->groupBy('day')
            ->orderBy('day')
            ->get()
            ->map(function($item) {
                return [
                    'day' => $item->day,
                    'total' => (float) $item->total
                ];
            });
        
        // ============================================
        // 6. 5 TRANSAKSI TERBESAR BULAN INI
        // ============================================
        $topExpenses = $user->transactions()
            ->where('type', 'expense')
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->orderBy('amount', 'desc')
            ->limit(5)
            ->get()
            ->map(function($item) {
                return [
                    'id' => $item->id,
                    'title' => $item->title,
                    'amount' => (float) $item->amount,
                    'category' => $item->category,
                    'date' => $item->date,
                    'note' => $item->note
                ];
            });
        
        // ============================================
        // 7. SEMUA TRANSAKSI BULAN INI (untuk running balance)
        // ============================================
        $transactions = $user->transactions()
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->orderBy('date', 'asc')
            ->get();
        
        $runningBalance = $initialBalance;
        $transactionsWithBalance = [];
        
        foreach ($transactions as $transaction) {
            if ($transaction->type === 'income') {
                $runningBalance += $transaction->amount;
            } else {
                $runningBalance -= $transaction->amount;
            }
            $transactionsWithBalance[] = [
                'id' => $transaction->id,
                'date' => $transaction->date,
                'title' => $transaction->title,
                'amount' => (float) $transaction->amount,
                'type' => $transaction->type,
                'category' => $transaction->category,
                'note' => $transaction->note,
                'running_balance' => (float) $runningBalance
            ];
        }
        
        // ============================================
        // 8. PREDIKSI SALDO UNTUK BULAN DEPAN
        // ============================================
        $carryOverToNextMonth = max(0, $currentMonthBalance);
        
        // ============================================
        // 9. BANDINGKAN DENGAN BULAN LALU
        // ============================================
        
        // Total pengeluaran bulan lalu
        $lastMonthExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereYear('date', $previousYear)
            ->whereMonth('date', $previousMonth)
            ->sum('amount');
        
        // Perubahan persentase pengeluaran
        $expenseChange = 0;
        if ($lastMonthExpense > 0) {
            $expenseChange = round((($totalExpense - $lastMonthExpense) / $lastMonthExpense) * 100, 1);
        }
        
        // Total transaksi bulan ini
        $totalTransactions = $user->transactions()
            ->whereYear('date', $year)
            ->whereMonth('date', $month)
            ->count();
        
        // Rata-rata per transaksi
        $avgPerTransaction = $totalTransactions > 0 
            ? round($totalExpense / $totalTransactions, 2) 
            : 0;
        
        return response()->json([
            'success' => true,
            'data' => [
                'period' => [
                    'month' => (int) $month,
                    'year' => (int) $year,
                    'month_name' => $this->getMonthName($month),
                    'month_name_en' => $this->getMonthNameEn($month)
                ],
                'balance_summary' => [
                    'initial_balance' => (float) $initialBalance,
                    'total_income' => (float) $totalIncome,
                    'total_expense' => (float) $totalExpense,
                    'current_balance' => (float) $currentMonthBalance,
                    'carry_over_to_next_month' => (float) $carryOverToNextMonth,
                    'is_surplus' => $currentMonthBalance > 0,
                    'is_deficit' => $currentMonthBalance < 0
                ],
                'transaction_summary' => [
                    'total_transactions' => $totalTransactions,
                    'avg_per_transaction' => $avgPerTransaction,
                    'highest_expense' => $topExpenses->isNotEmpty() ? $topExpenses->first() : null
                ],
                'expense_by_category' => $expenseByCategory,
                'income_by_category' => $incomeByCategory,
                'daily_expense' => $dailyExpense,
                'transactions' => $transactionsWithBalance,
                'top_expenses' => $topExpenses,
                'comparison' => [
                    'last_month_expense' => (float) $lastMonthExpense,
                    'expense_change_percentage' => $expenseChange,
                    'expense_trend' => $expenseChange > 0 ? 'meningkat' : ($expenseChange < 0 ? 'menurun' : 'stabil')
                ]
            ]
        ]);
    }
    
    /**
     * GET /api/reports/yearly
     * Laporan tahunan dengan saldo berjalan per bulan
     */
    public function yearly(Request $request)
    {
        $user = $request->user();
        $year = $request->get('year', now()->year);
        
        $monthlyData = [];
        $runningBalance = 0;
        
        for ($month = 1; $month <= 12; $month++) {
            $totalIncome = $user->transactions()
                ->where('type', 'income')
                ->whereYear('date', $year)
                ->whereMonth('date', $month)
                ->sum('amount');
            
            $totalExpense = $user->transactions()
                ->where('type', 'expense')
                ->whereYear('date', $year)
                ->whereMonth('date', $month)
                ->sum('amount');
            
            $monthlyBalance = $totalIncome - $totalExpense;
            $runningBalance += $monthlyBalance;
            
            $monthlyData[] = [
                'month' => $month,
                'month_name' => $this->getMonthName($month),
                'income' => (float) $totalIncome,
                'expense' => (float) $totalExpense,
                'balance' => (float) $monthlyBalance,
                'running_balance' => (float) $runningBalance
            ];
        }
        
        $totalYearIncome = array_sum(array_column($monthlyData, 'income'));
        $totalYearExpense = array_sum(array_column($monthlyData, 'expense'));
        
        // Cari bulan dengan pengeluaran tertinggi
        $highestExpenseMonth = collect($monthlyData)->sortByDesc('expense')->first();
        
        // Cari bulan dengan pemasukan tertinggi
        $highestIncomeMonth = collect($monthlyData)->sortByDesc('income')->first();
        
        return response()->json([
            'success' => true,
            'data' => [
                'year' => (int) $year,
                'summary' => [
                    'total_income' => (float) $totalYearIncome,
                    'total_expense' => (float) $totalYearExpense,
                    'total_balance' => (float) ($totalYearIncome - $totalYearExpense),
                    'end_balance' => (float) $runningBalance,
                    'average_monthly_expense' => (float) ($totalYearExpense / 12),
                    'average_monthly_income' => (float) ($totalYearIncome / 12)
                ],
                'highest_expense_month' => $highestExpenseMonth ? [
                    'month' => $highestExpenseMonth['month'],
                    'month_name' => $highestExpenseMonth['month_name'],
                    'total' => $highestExpenseMonth['expense']
                ] : null,
                'highest_income_month' => $highestIncomeMonth ? [
                    'month' => $highestIncomeMonth['month'],
                    'month_name' => $highestIncomeMonth['month_name'],
                    'total' => $highestIncomeMonth['income']
                ] : null,
                'monthly_breakdown' => $monthlyData
            ]
        ]);
    }
    
    /**
     * GET /api/reports/summary
     * Ringkasan cepat untuk dashboard
     */
    public function summary(Request $request)
    {
        $user = $request->user();
        
        // Data bulan ini
        $currentMonth = now()->month;
        $currentYear = now()->year;
        
        $currentMonthIncome = $user->transactions()
            ->where('type', 'income')
            ->whereYear('date', $currentYear)
            ->whereMonth('date', $currentMonth)
            ->sum('amount');
        
        $currentMonthExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereYear('date', $currentYear)
            ->whereMonth('date', $currentMonth)
            ->sum('amount');
        
        // Data bulan lalu
        $lastMonth = $currentMonth == 1 ? 12 : $currentMonth - 1;
        $lastYear = $currentMonth == 1 ? $currentYear - 1 : $currentYear;
        
        $lastMonthExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereYear('date', $lastYear)
            ->whereMonth('date', $lastMonth)
            ->sum('amount');
        
        // Perubahan persentase
        $expenseChange = 0;
        if ($lastMonthExpense > 0) {
            $expenseChange = round((($currentMonthExpense - $lastMonthExpense) / $lastMonthExpense) * 100, 1);
        }
        
        // 5 transaksi terbaru
        $recentTransactions = $user->transactions()
            ->orderBy('date', 'desc')
            ->limit(5)
            ->get()
            ->map(function($item) {
                return [
                    'id' => $item->id,
                    'title' => $item->title,
                    'amount' => (float) $item->amount,
                    'type' => $item->type,
                    'category' => $item->category,
                    'date' => $item->date
                ];
            });
        
        return response()->json([
            'success' => true,
            'data' => [
                'current_month' => [
                    'income' => (float) $currentMonthIncome,
                    'expense' => (float) $currentMonthExpense,
                    'balance' => (float) ($currentMonthIncome - $currentMonthExpense)
                ],
                'comparison' => [
                    'expense_change_percentage' => $expenseChange,
                    'expense_trend' => $expenseChange > 0 ? 'up' : ($expenseChange < 0 ? 'down' : 'stable')
                ],
                'recent_transactions' => $recentTransactions
            ]
        ]);
    }
    
    /**
     * GET /api/reports/export/excel?start_date=2026-01-01&end_date=2026-01-31
     * Export laporan ke file Excel dengan range tanggal custom
     */
    public function exportExcel(Request $request)
    {
        $user = $request->user();
        
        // Ambil parameter tanggal
        $startDate = $request->get('start_date');
        $endDate = $request->get('end_date');
        
        // Validasi: harus ada kedua tanggal
        if (!$startDate || !$endDate) {
            return response()->json([
                'success' => false,
                'message' => 'Parameter start_date dan end_date wajib diisi. Format: YYYY-MM-DD'
            ], 422);
        }
        
        // Validasi format tanggal
        if (!strtotime($startDate) || !strtotime($endDate)) {
            return response()->json([
                'success' => false,
                'message' => 'Format tanggal tidak valid. Gunakan format YYYY-MM-DD'
            ], 422);
        }
        
        // Ambil data transaksi dalam range tanggal
        $transactions = $user->transactions()
            ->whereBetween('date', [$startDate, $endDate])
            ->orderBy('date', 'desc')
            ->get();
        
        // Hitung ringkasan
        $totalIncome = $user->transactions()
            ->where('type', 'income')
            ->whereBetween('date', [$startDate, $endDate])
            ->sum('amount');
        
        $totalExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereBetween('date', [$startDate, $endDate])
            ->sum('amount');
        
        // Format tanggal untuk judul file
        $startFormatted = date('d-m-Y', strtotime($startDate));
        $endFormatted = date('d-m-Y', strtotime($endDate));
        
        $summary = [
            'total_income' => number_format($totalIncome, 0, ',', '.'),
            'total_expense' => number_format($totalExpense, 0, ',', '.'),
            'balance' => number_format($totalIncome - $totalExpense, 0, ',', '.'),
            'total_transactions' => $transactions->count(),
            'period' => "$startFormatted s/d $endFormatted"
        ];
        
        $export = new DateRangeReportExport($transactions, $summary, $startFormatted, $endFormatted);
        
        $fileName = "laporan_keuangan_{$startFormatted}_sd_{$endFormatted}.xlsx";
        
        return Excel::download($export, $fileName);
    }
    
    /**
     * GET /api/reports/export/pdf?start_date=2026-01-01&end_date=2026-01-31
     * Export laporan ke file PDF dengan range tanggal custom
     */
    public function exportPdf(Request $request)
    {
        $user = $request->user();
        
        // Ambil parameter tanggal
        $startDate = $request->get('start_date');
        $endDate = $request->get('end_date');
        
        // Validasi: harus ada kedua tanggal
        if (!$startDate || !$endDate) {
            return response()->json([
                'success' => false,
                'message' => 'Parameter start_date dan end_date wajib diisi. Format: YYYY-MM-DD'
            ], 422);
        }
        
        // Validasi format tanggal
        if (!strtotime($startDate) || !strtotime($endDate)) {
            return response()->json([
                'success' => false,
                'message' => 'Format tanggal tidak valid. Gunakan format YYYY-MM-DD'
            ], 422);
        }
        
        // Ambil data transaksi dalam range tanggal
        $transactions = $user->transactions()
            ->whereBetween('date', [$startDate, $endDate])
            ->orderBy('date', 'asc')
            ->get();
        
        // Hitung ringkasan
        $totalIncome = $user->transactions()
            ->where('type', 'income')
            ->whereBetween('date', [$startDate, $endDate])
            ->sum('amount');
        
        $totalExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereBetween('date', [$startDate, $endDate])
            ->sum('amount');
        
        // Hitung saldo berjalan (running balance)
        $runningBalance = 0;
        $transactionsWithBalance = [];
        
        foreach ($transactions as $transaction) {
            if ($transaction->type === 'income') {
                $runningBalance += $transaction->amount;
            } else {
                $runningBalance -= $transaction->amount;
            }
            $transaction->running_balance = $runningBalance;
            $transactionsWithBalance[] = $transaction;
        }
        
        $totalTransactions = $transactions->count();
        
        $summary = [
            'total_income' => $totalIncome,
            'total_expense' => $totalExpense,
            'balance' => $totalIncome - $totalExpense,
            'total_transactions' => $totalTransactions,
            'avg_per_transaction' => $totalTransactions > 0 
                ? round($totalExpense / $totalTransactions, 2) 
                : 0
        ];
        
        // Pengeluaran per kategori
        $expenseByCategory = $user->transactions()
            ->where('type', 'expense')
            ->whereBetween('date', [$startDate, $endDate])
            ->selectRaw('category, SUM(amount) as total')
            ->groupBy('category')
            ->get();
        
        // Pemasukan per kategori
        $incomeByCategory = $user->transactions()
            ->where('type', 'income')
            ->whereBetween('date', [$startDate, $endDate])
            ->selectRaw('category, SUM(amount) as total')
            ->groupBy('category')
            ->get();
        
        // Format tanggal untuk tampilan
        $startFormatted = date('d F Y', strtotime($startDate));
        $endFormatted = date('d F Y', strtotime($endDate));
        
        $data = [
            'user' => $user,
            'start_date' => $startDate,
            'end_date' => $endDate,
            'start_date_formatted' => $startFormatted,
            'end_date_formatted' => $endFormatted,
            'transactions' => $transactionsWithBalance,
            'summary' => $summary,
            'expense_by_category' => $expenseByCategory,
            'income_by_category' => $incomeByCategory,
            'generated_date' => now()->format('d/m/Y H:i:s')
        ];
        
        $pdf = Pdf::loadView('reports.date_range_pdf', $data);
        $pdf->setPaper('A4', 'portrait');
        
        $fileName = "laporan_keuangan_" . date('Y-m-d', strtotime($startDate)) . "_sd_" . date('Y-m-d', strtotime($endDate)) . ".pdf";
        
        return $pdf->download($fileName);
    }
    
    /**
     * Helper: Nama bulan dalam Bahasa Indonesia
     */
    private function getMonthName($month)
    {
        $months = [
            1 => 'Januari', 2 => 'Februari', 3 => 'Maret',
            4 => 'April', 5 => 'Mei', 6 => 'Juni',
            7 => 'Juli', 8 => 'Agustus', 9 => 'September',
            10 => 'Oktober', 11 => 'November', 12 => 'Desember'
        ];
        return $months[$month];
    }
    
    /**
     * Helper: Nama bulan dalam Bahasa Inggris
     */
    private function getMonthNameEn($month)
    {
        $months = [
            1 => 'January', 2 => 'February', 3 => 'March',
            4 => 'April', 5 => 'May', 6 => 'June',
            7 => 'July', 8 => 'August', 9 => 'September',
            10 => 'October', 11 => 'November', 12 => 'December'
        ];
        return $months[$month];
    }
}