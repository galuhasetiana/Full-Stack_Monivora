<?php

namespace App\Http\Controllers;

use Illuminate\Support\Facades\Http;

class DashboardController extends Controller
{
    public function index()
    {
        $token = session('token');

        if (!$token) {
            return redirect()->route('login');
        }

        // Dashboard
        $dashboardResponse = Http::withToken($token)
            ->get(env('API_URL').'/dashboard');

        if (!$dashboardResponse->successful()) {
            return redirect()->route('login');
        }

        $data = $dashboardResponse->json()['data'];

        // Budget Status
        $budgetResponse = Http::withToken($token)
            ->get(env('API_URL').'/budget/status');

        $persenTarget = 0;

        if (
            $budgetResponse->successful() &&
            ($budgetResponse->json()['has_budget'] ?? false)
        ) {
            $persenTarget = $budgetResponse->json()['data']['percentage'];
        }

        return view('dashboard.index', [
            'saldo' => $data['balance'],
            'pemasukan' => $data['total_income'],
            'pengeluaran' => $data['total_expense'],
            'persenTarget' => $persenTarget,
            'transaksiTerbaru' => collect($data['recent_transactions']),
        ]);
    }
}