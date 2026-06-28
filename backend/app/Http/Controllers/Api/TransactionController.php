<?php

namespace App\Http\Controllers\Api;

use App\Http\Controllers\Controller;
use App\Models\Transaction;
use App\Services\AICategoryService;
use Illuminate\Http\Request;
use Illuminate\Support\Facades\Validator;

class TransactionController extends Controller
{
    protected $aiService;
    
    public function __construct(AICategoryService $aiService)
    {
        $this->aiService = $aiService;
    }
    
    // GET /api/transactions - Ambil semua transaksi user
    public function index(Request $request)
    {
        $transactions = $request->user()
            ->transactions()
            ->orderBy('date', 'desc')
            ->get();

        return response()->json([
            'success' => true,
            'data' => $transactions
        ]);
    }

    // POST /api/transactions - Tambah transaksi baru (dengan AI detection)
public function store(Request $request)
    {
        $validator = Validator::make($request->all(), [
            'title' => 'required|string|max:255',
            'amount' => 'required|numeric|min:0',
            'type' => 'required|in:income,expense',
            'date' => 'required|date',
            'note' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        // 🔥 AI DETECTION - Sistem Cerdas!
        $category = $request->category;
        $aiDetected = false;
        
        // PERBAIKAN: Cek juga apakah nilainya 'Lainnya'
        if (empty($category) || $category === 'Lainnya') {
            $category = $this->aiService->detectCategory($request->title, $request->type);
            $aiDetected = true;
        }

        $transaction = $request->user()->transactions()->create([
            'title' => $request->title,
            'amount' => $request->amount,
            'type' => $request->type,
            'category' => $category,
            'date' => $request->date,
            'note' => $request->note,
        ]);

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil ditambahkan',
            'data' => $transaction,
            'ai_detected' => $aiDetected,
            'detected_category' => $aiDetected ? $category : null
        ], 201);
    }

    // GET /api/transactions/{id} - Detail transaksi
    public function show(Request $request, $id)
    {
        $transaction = $request->user()->transactions()->find($id);

        if (!$transaction) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan'
            ], 404);
        }

        return response()->json([
            'success' => true,
            'data' => $transaction
        ]);
    }

    // PUT /api/transactions/{id} - Update transaksi
    public function update(Request $request, $id)
    {
        $transaction = $request->user()->transactions()->find($id);

        if (!$transaction) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan'
            ], 404);
        }

        $validator = Validator::make($request->all(), [
            'title' => 'string|max:255',
            'amount' => 'numeric|min:0',
            'type' => 'in:income,expense',
            'category' => 'string',
            'date' => 'date',
            'note' => 'nullable|string',
        ]);

        if ($validator->fails()) {
            return response()->json([
                'success' => false,
                'errors' => $validator->errors()
            ], 422);
        }

        $transaction->update($request->only([
            'title', 'amount', 'type', 'category', 'date', 'note'
        ]));

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil diupdate',
            'data' => $transaction
        ]);
    }

    // DELETE /api/transactions/{id} - Hapus transaksi
    public function destroy(Request $request, $id)
    {
        $transaction = $request->user()->transactions()->find($id);

        if (!$transaction) {
            return response()->json([
                'success' => false,
                'message' => 'Transaksi tidak ditemukan'
            ], 404);
        }

        $transaction->delete();

        return response()->json([
            'success' => true,
            'message' => 'Transaksi berhasil dihapus'
        ]);
    }

    // DELETE /api/transactions/all - Hapus semua transaksi user
    public function destroyAll(Request $request)
    {
        $request->user()->transactions()->delete();

        return response()->json([
            'success' => true,
            'message' => 'Semua transaksi berhasil dihapus'
        ]);
    }
}