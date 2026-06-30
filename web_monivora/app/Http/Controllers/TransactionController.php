<?php

namespace App\Http\Controllers;

use Illuminate\Http\Request;
use Illuminate\Support\Facades\Http;


class TransactionController extends Controller
{
    public function create()
    {
        return view('transaksi.tambah');
    }

    public function store(Request $request)
{
    $token = session('token');

    $response = Http::withToken($token)
        ->post(env('API_URL').'/transactions', [
            'title'    => $request->keterangan,
            'amount'   => $request->jumlah,
            'type'     => $request->jenis === 'Pemasukan'
                            ? 'income'
                            : 'expense',
            'date'     => $request->tanggal,
            'note'     => $request->keterangan,
            'category' => $request->kategori,
        ]);

    if (!$response->successful()) {
        dd($response->json());
    }

    return redirect()
        ->route('dashboard')
        ->with('success', 'Transaksi berhasil ditambahkan');
}
    public function destroy($id)
    {
        $token = session('token');

        $response = Http::withToken($token)
            ->delete(env('API_URL').'/transactions/'.$id);

        if (!$response->successful()) {
            return back()->with('error', 'Gagal menghapus transaksi');
        }

        return redirect()
            ->route('dashboard')
            ->with('success', 'Transaksi berhasil dihapus');
    }

    public function edit($id)
{
    $token = session('token');

    $response = Http::withToken($token)
        ->get(env('API_URL').'/transactions/'.$id);

    if (!$response->successful()) {
        return redirect()
            ->route('dashboard')
            ->with('error', 'Transaksi tidak ditemukan');
    }

    $transaksi = $response->json()['data'];

    return view('transaksi.edit', compact('transaksi'));
}

public function update(Request $request, $id)
{
    $token = session('token');

    $response = Http::withToken($token)
        ->put(env('API_URL').'/transactions/'.$id, [
            'title'    => $request->keterangan,
            'amount'   => $request->jumlah,
            'type'     => $request->jenis === 'Pemasukan'
                            ? 'income'
                            : 'expense',
            'date'     => $request->tanggal,
            'note'     => $request->keterangan,
            'category' => $request->kategori,
        ]);

    if (!$response->successful()) {
        return back()->with('error', 'Gagal mengupdate transaksi');
    }

    return redirect()
        ->route('dashboard')
        ->with('success', 'Transaksi berhasil diperbarui');
}
public function history()
{
    $token = session('token');

    $response = Http::withToken($token)
        ->get(env('API_URL').'/transactions');

    if (!$response->successful()) {
        return redirect()
            ->route('dashboard')
            ->with('error', 'Gagal mengambil data transaksi');
    }

    $transactions = collect($response->json()['data']);

    $grouped = $transactions->groupBy(function ($item) {
        return date('d M Y', strtotime($item['date']));
    });

    return view('transaksi.riwayat', [
        'transaksi' => $grouped,
        'labels' => [],
        'pemasukan' => [],
        'pengeluaran' => [],
    ]);
    }

    public function detectCategoryAjax(Request $request)
    {
        $token = session('token');

        $response = Http::withToken($token)
            ->post(
                env('API_URL').'/transactions/detect-category',
                [
                    'title' => $request->title,
                    'type'  => $request->type,
                ]
            );

        return response()->json(
            $response->json()
        );
    }
}

