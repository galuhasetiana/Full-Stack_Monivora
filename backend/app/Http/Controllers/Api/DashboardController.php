<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;

class DashboardController extends Controller
{
    public function index(Request $request)
    {
        $user = $request->user();
        
        // Total pemasukan
        $totalIncome = $user->transactions()
            ->where('type', 'income')
            ->sum('amount');
        
        // Total pengeluaran
        $totalExpense = $user->transactions()
            ->where('type', 'expense')
            ->sum('amount');
        
        // Saldo saat ini
        $balance = $totalIncome - $totalExpense;
        
        // Target harian dari user
        $dailyBudget = $user->daily_budget ?? 0;

        // Pengeluaran hari ini
        $today = now()->toDateString();
        $todayExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereDate('date', $today)
            ->sum('amount');

        // Persentase pemakaian target harian
        $percentage = $dailyBudget > 0
            ? min(100, round(($todayExpense / $dailyBudget) * 100, 2))
            : 0;

        // 5 transaksi terakhir
        $recentTransactions = $user->transactions()
            ->orderBy('date', 'desc')
            ->limit(5)
            ->get();
        
        // Pengeluaran per kategori (untuk pie chart)
        $expenseByCategory = $user->transactions()
            ->where('type', 'expense')
            ->selectRaw('category, SUM(amount) as total')
            ->groupBy('category')
            ->get();
        
        return response()->json([
            'success' => true,
            'data' => [
                'total_income' => (float) $totalIncome,
                'total_expense' => (float) $totalExpense,
                'balance' => (float) $balance,
                'target_harian' => (float) $dailyBudget,
                'pengeluaran_hari_ini' => (float) $todayExpense,
                'persentase' => (float) $percentage,
                'recent_transactions' => $recentTransactions,
                'expense_by_category' => $expenseByCategory
            ]
        ]);
    }
}