<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class ReportController extends Controller
{
    public function monthly(Request $request)
    {
        $token = session('token');

        $month = $request->get('month', date('m'));
        $year  = $request->get('year', date('Y'));

        $response = Http::withToken($token)
            ->get(env('API_URL').'/reports/monthly', [
                'month' => $month,
                'year'  => $year
            ]);

        if (!$response->successful()) {
            return back()->with('error','Gagal mengambil laporan');
        }

        $report = $response->json()['data'];

        return view('transaksi.riwayat', compact('report'));
    }
}