<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;

class ExportController extends Controller
{
    public function index()
    {
        return view('ekspor.index');
    }

    public function exportPdf(Request $request)
    {
        $token = session('token');

        $response = Http::withToken($token)
            ->get(env('API_URL').'/reports/export/pdf', [
                'start_date' => $request->start,
                'end_date'   => $request->end,
            ]);

        if (!$response->successful()) {
            return back()->with('error', 'Gagal export PDF');
        }

        return response(
            $response->body(),
            200,
            [
                'Content-Type' => 'application/pdf',
                'Content-Disposition' => 'attachment; filename="laporan.pdf"',
            ]
        );
    }

    public function exportExcel(Request $request)
    {
        $token = session('token');

        $response = Http::withToken($token)
            ->get(env('API_URL').'/reports/export/excel', [
                'start_date' => $request->start,
                'end_date'   => $request->end,
            ]);

        if (!$response->successful()) {
            return back()->with('error', 'Gagal export Excel');
        }

        return response(
            $response->body(),
            200,
            [
                'Content-Type' =>
                'application/vnd.openxmlformats-officedocument.spreadsheetml.sheet',
                'Content-Disposition' =>
                'attachment; filename="laporan.xlsx"',
            ]
        );
    }
}