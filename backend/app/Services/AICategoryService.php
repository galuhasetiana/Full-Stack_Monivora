<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class AICategoryService
{
    protected string $apiUrl = 'https://api.groq.com/openai/v1/chat/completions';
    
    public function detectCategory(string $title, string $type): string
    {
        // 1. Cek kamus lokal dulu (Tetap dipertahankan untuk efisiensi)
        $localCategory = $this->checkLocalDictionary($title, $type);
        if ($localCategory !== 'Lainnya' && $localCategory !== 'Pemasukan') {
            return $localCategory;
        }

        $apiKey = env('GROQ_API_KEY');
        if (empty($apiKey)) {
            return $localCategory; 
        }
        
        $systemPrompt = $this->buildSystemPrompt();
        $userPrompt = "Judul Transaksi: \"{$title}\"\nTipe Transaksi: \"{$type}\"";
        
        try {
            $response = Http::timeout(10)
                ->withToken($apiKey)
                ->withHeaders(['Content-Type' => 'application/json'])
                ->post($this->apiUrl, [
                    // Menggunakan model yang sama dengan analisis beritamu
                    'model' => 'llama-3.1-8b-instant', 
                    'messages' => [
                        ['role' => 'system', 'content' => $systemPrompt],
                        ['role' => 'user', 'content' => $userPrompt]
                    ],
                    'temperature' => 0.1,
                    // MEMAKSA output berupa JSON valid
                    'response_format' => ['type' => 'json_object'] 
                ]);
            
            if ($response->successful()) {
                $result = $response->json();
                $aiResponse = $result['choices'][0]['message']['content'] ?? '{}';
                
                Log::info("Raw JSON dari Groq: {$aiResponse}");
                
                // Parsing JSON murni
                $decoded = json_decode($aiResponse, true);
                $detectedCategory = $decoded['kategori'] ?? null;
                
                // Validasi akhir agar AI tidak mengarang nama kategori
                if ($this->isValidCategory($detectedCategory, $type)) {
                    return ucfirst(strtolower(trim($detectedCategory)));
                } else {
                    Log::warning("Groq mengembalikan JSON kategori tidak valid: {$aiResponse}");
                }
            } else {
                Log::error('Groq API error: ' . $response->body());
            }
            
        } catch (\Exception $e) {
            Log::error('Groq API exception: ' . $e->getMessage());
        }
        
        return $localCategory;
    }
    
    private function buildSystemPrompt(): string
    {
        // Prompt terstruktur meniru gaya NER (Named Entity Recognition)
        return <<<PROMPT
Anda adalah asisten analisis data keuangan. Berikut adalah data transaksi yang perlu diklasifikasikan.

Tugas Anda:
1. KATEGORI: Tentukan 1 kategori utama untuk transaksi tersebut berdasarkan Tipe Transaksi.
   - Jika Tipe = "expense" (Pengeluaran), PILIH HANYA DARI: [Makanan, Transportasi, Belanja, Hiburan, Kesehatan, Pendidikan, Tagihan, Lainnya].
   - Jika Tipe = "income" (Pemasukan), PILIH HANYA DARI: [Gaji, Bonus, Investasi, Transfer, Lainnya, Pemasukan].
2. ATURAN KHUSUS (WAJIB DIIKUTI): 
   - Segala jenis minuman (seperti jus, kopi, americano, boba, teh, susu, air) WAJIB dikategorikan sebagai "Makanan".
   - Merek bahan pokok atau makanan cepat saji (seperti indomie, mcd, kfc) WAJIB dikategorikan sebagai "Makanan".
   - Produk perawatan kulit (skincare) dan makeup WAJIB dikategorikan sebagai "Belanja".

OUTPUT WAJIB JSON MURNI DENGAN FORMAT:
{
    "kategori": "Nama Kategori"
}
PROMPT;
    }

    private function isValidCategory(?string $category, string $type): bool
    {
        if (!$category) return false;
        
        $category = ucfirst(strtolower(trim($category)));
        $validExpense = ['Makanan', 'Transportasi', 'Belanja', 'Hiburan', 'Kesehatan', 'Pendidikan', 'Tagihan', 'Lainnya'];
        $validIncome = ['Gaji', 'Bonus', 'Investasi', 'Transfer', 'Lainnya', 'Pemasukan'];
        
        if ($type === 'expense') return in_array($category, $validExpense);
        if ($type === 'income') return in_array($category, $validIncome);
        
        return false;
    }
    
    private function checkLocalDictionary(string $title, string $type): string
    {
        // Fungsi ini tetap ada sebagai filter instan untuk kata-kata umum
        $title = strtolower($title);
        
        if ($type === 'expense') {
            $categories = [
                'Makanan' => ['makan', 'kopi', 'nasi', 'ayam', 'bakso', 'sushi', 'pizza', 'burger', 'resto', 'cafe', 'mcd', 'kfc', 'minum', 'indomie', 'americano', 'mie', 'es', 'teh', 'air', 'jajan', 'jus', 'juice', 'susu', 'boba', 'camilan', 'snack', 'gorengan'],
                'Transportasi' => ['grab', 'gojek', 'taxi', 'bus', 'ojek', 'bensin', 'pertalite', 'bbm', 'parkir', 'tol', 'kereta', 'pesawat', 'tiket', 'travel'],
                'Belanja' => ['belanja', 'shop', 'mall', 'indomaret', 'alfamart', 'baju', 'sepatu', 'cushion', 'skincare', 'makeup', 'sabun', 'shampoo', 'pasta gigi', 'pakaian', 'celana'],
                'Hiburan' => ['nonton', 'film', 'bioskop', 'game', 'netflix', 'spotify', 'langganan', 'konser', 'main', 'healing'],
                'Kesehatan' => ['obat', 'dokter', 'apotek', 'vitamin', 'klinik', 'rs', 'rumah sakit', 'periksa', 'sehat', 'medis'],
                'Pendidikan' => ['buku', 'kursus', 'les', 'sekolah', 'kuliah', 'spp', 'ukk', 'ukm', 'tugas', 'print', 'fotokopi', 'skripsi', 'alat tulis'],
                'Tagihan' => ['listrik', 'air', 'internet', 'pulsa', 'wifi', 'tagihan', 'token', 'kos', 'pdam', 'bpjs', 'kuota', 'paket data'],
            ];
            
            foreach ($categories as $category => $keywords) {
                foreach ($keywords as $keyword) {
                    if (preg_match('/\b' . preg_quote($keyword, '/') . '\b/i', $title)) {
                        return $category;
                    }
                }
            }
            return 'Lainnya';
        }
        
        if (preg_match('/\bgaji\b/i', $title)) return 'Gaji';
        if (preg_match('/\bbonus\b/i', $title)) return 'Bonus';
        if (preg_match('/\btransfer\b/i', $title)) return 'Transfer';
        if (preg_match('/\bkiriman\b/i', $title)) return 'Transfer';
        if (preg_match('/\binvestasi\b/i', $title)) return 'Investasi';
        if (preg_match('/\bdividen\b/i', $title)) return 'Investasi';
        if (preg_match('/\bbunga\b/i', $title)) return 'Investasi';
        
        return 'Pemasukan';
    }
}