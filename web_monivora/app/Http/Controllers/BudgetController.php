<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class BudgetController extends Controller
{
    public function index()
    {
        $token = session('token');

        $response = Http::withToken($token)
            ->get(env('API_URL').'/budget');

        $budget = null;

        if ($response->successful()) {
            $budget = $response->json()['data']['daily_budget'];
        }

        return view('budget.index', compact('budget'));
    }

    public function store(Request $request)
    {
        $token = session('token');

        Http::withToken($token)
            ->post(env('API_URL').'/budget', [
                'daily_budget' => $request->daily_budget
            ]);

        return back()->with('success', 'Target harian berhasil disimpan');
    }

    public function destroy()
    {
        $token = session('token');

        Http::withToken($token)
            ->delete(env('API_URL').'/budget');

        return back()->with('success', 'Target harian berhasil dihapus');
    }
}