<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class BudgetController extends Controller
{
    // GET /api/budget - Ambil budget user
    public function index(Request $request)
    {
        $user = $request->user();
        
        return response()->json([
            'success' => true,
            'data' => [
                'daily_budget' => $user->daily_budget
            ],
            'has_budget' => $user->daily_budget !== null
        ]);
    }

    // POST /api/budget - Set atau update budget harian
    public function store(Request $request)
    {
        try {
            $validator = Validator::make($request->all(), [
                'daily_budget' => 'required|numeric|min:0',
            ]);

            if ($validator->fails()) {
                return response()->json([
                    'success' => false,
                    'errors' => $validator->errors()
                ], 422);
            }

            $user = $request->user();
            $user->daily_budget = $request->daily_budget;
            $user->save();

            return response()->json([
                'success' => true,
                'message' => 'Budget harian berhasil disimpan',
                'data' => [
                    'daily_budget' => $user->daily_budget
                ]
            ], 200);
        } catch (\Throwable $th) {
            return response()->json([
                'success' => false,
                'message' => 'Terjadi kesalahan saat menyimpan budget harian',
                'error' => $th->getMessage(),
            ], 500);
        }
    }

    // DELETE /api/budget - Hapus budget
    public function destroy(Request $request)
    {
        $user = $request->user();
        $user->daily_budget = null;
        $user->save();

        return response()->json([
            'success' => true,
            'message' => 'Budget berhasil dihapus'
        ]);
    }

    // GET /api/budget/status - Cek status budget hari ini
    public function status(Request $request)
    {
        $user = $request->user();
        $dailyBudget = $user->daily_budget;

        if ($dailyBudget === null) {
            return response()->json([
                'success' => true,
                'has_budget' => false,
                'message' => 'Belum ada budget harian yang diatur'
            ]);
        }

        // Ambil tanggal hari ini
        $today = now()->toDateString();

        // Hitung total pengeluaran hari ini
        $todayExpense = $user->transactions()
            ->where('type', 'expense')
            ->whereDate('date', $today)
            ->sum('amount');

        // Hitung persentase
        $percentage = $dailyBudget > 0 
            ? min(100, round(($todayExpense / $dailyBudget) * 100, 2))
            : 0;
        
        // Tentukan status
        $status = 'aman';
        if ($todayExpense >= $dailyBudget) {
            $status = 'melebihi';
        } elseif ($percentage >= 80) {
            $status = 'peringatan';
        }

        // Sisa budget
        $remaining = max(0, $dailyBudget - $todayExpense);

        return response()->json([
            'success' => true,
            'has_budget' => true,
            'data' => [
                'daily_budget' => $dailyBudget,
                'today_expense' => (float) $todayExpense,
                'remaining' => (float) $remaining,
                'percentage' => $percentage,
                'status' => $status,
                'is_exceeded' => $todayExpense >= $dailyBudget,
                'date' => $today
            ]
        ]);
    }
}