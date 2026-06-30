<?php

use Illuminate\Support\Facades\Route;
use App\Http\Controllers\AuthController;
use App\Http\Controllers\DashboardController;
use App\Http\Controllers\TransactionController;
use App\Http\Controllers\BudgetController;
use App\Http\Controllers\ExportController;
use App\Http\Controllers\ProfileController;

Route::get('/', function () {
    return redirect('/login');
});

Route::get('/login', function () {
    return view('auth.login');
})->name('login');

Route::post('/login', [AuthController::class, 'login'])
    ->name('login.post');

Route::get('/dashboard', [DashboardController::class, 'index'])
    ->name('dashboard');

Route::post('/logout', [AuthController::class, 'logout'])
    ->name('logout');

Route::get('/register', function () {
    return view('auth.register');
})->name('register');


Route::post('/register', [AuthController::class, 'register'])
    ->name('register.post');

Route::get('/transaksi/tambah', [TransactionController::class, 'create'])
    ->name('transaksi.create');

Route::post('/transaksi', [TransactionController::class, 'store'])
    ->name('transaksi.store');

Route::get('/transaksi/riwayat', [TransactionController::class, 'history'])
    ->name('transaksi.history');

Route::delete('/transaksi/{id}', [TransactionController::class, 'destroy'])
    ->name('transaksi.destroy');

Route::get('/transaksi/{id}/edit', [TransactionController::class, 'edit'])
    ->name('transaksi.edit');

Route::put('/transaksi/{id}', [TransactionController::class, 'update'])
    ->name('transaksi.update');

Route::get('/target-harian', [BudgetController::class, 'index'])
    ->name('budget.index');

Route::post('/target-harian', [BudgetController::class, 'store'])
    ->name('budget.store');

Route::delete('/target-harian', [BudgetController::class, 'destroy'])
    ->name('budget.destroy');

Route::get('/ekspor', [ExportController::class, 'index'])
    ->name('ekspor.index');

Route::post('/ekspor/pdf', [ExportController::class, 'exportPdf'])
    ->name('ekspor.pdf');

Route::post('/ekspor/excel', [ExportController::class, 'exportExcel'])
    ->name('ekspor.excel');

Route::get('/profil', [ProfileController::class, 'index'])
    ->name('profil.index');

Route::delete('/profil/hapus-data', [ProfileController::class, 'hapusData'])
    ->name('profil.hapusData');

