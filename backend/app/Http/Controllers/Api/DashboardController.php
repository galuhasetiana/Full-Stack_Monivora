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
                'recent_transactions' => $recentTransactions,
                'expense_by_category' => $expenseByCategory
            ]
        ]);
    }
}