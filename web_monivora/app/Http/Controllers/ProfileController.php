<?php

namespace App\Http\Controllers;

use Illuminate\Support\Facades\Http;

class ProfileController extends Controller
{
    public function index()
    {
        return view('profil.index');
    }

    public function hapusData()
    {
        $token = session('token');

        $response = Http::withToken($token)
            ->delete(env('API_URL') . '/transactions');

        if (!$response->successful()) {
            return back()->with('error', 'Gagal menghapus data');
        }

        return back()->with('success', 'Semua transaksi berhasil dihapus');
    }
}