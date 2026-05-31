<?php

namespace App\Services;

use Illuminate\Support\Facades\Http;
use Illuminate\Support\Facades\Log;

class AICategoryService
{
    protected string $apiUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-2.0-flash:generateContent';
    
    public function detectCategory(string $title, string $type): string
    {
        $apiKey = env('GEMINI_API_KEY');
        
        // Jika tidak ada API key, fallback ke rule-based
        if (empty($apiKey)) {
            Log::warning('Gemini API Key tidak ditemukan, menggunakan rule-based');
            return $this->ruleBasedFallback($title, $type);
        }
        
        $prompt = $this->buildPrompt($title, $type);
        
        try {
            $response = Http::timeout(10)
                ->withHeaders(['Content-Type' => 'application/json'])
                ->post($this->apiUrl . '?key=' . $apiKey, [
                    'contents' => [
                        [
                            'parts' => [
                                ['text' => $prompt]
                            ]
                        ]
                    ],
                    'generationConfig' => [
                        'temperature' => 0.1,      // Rendah agar konsisten
                        'maxOutputTokens' => 20,   // Cukup untuk 1 kata kategori
                    ]
                ]);
            
            if ($response->successful()) {
                $result = $response->json();
                $category = trim($result['candidates'][0]['content']['parts'][0]['text'] ?? '');
                
                // Validasi hasil dari Gemini
                $validatedCategory = $this->validateCategory($category, $type);
                if ($validatedCategory) {
                    Log::info('Gemini detected: ' . $validatedCategory . ' for: ' . $title);
                    return $validatedCategory;
                }
            } else {
                Log::warning('Gemini API error: ' . $response->status());
            }
            
        } catch (\Exception $e) {
            Log::error('Gemini API exception: ' . $e->getMessage());
        }
        
        // Fallback ke rule-based jika API bermasalah
        Log::info('Falling back to rule-based for: ' . $title);
        return $this->ruleBasedFallback($title, $type);
    }
    
    private function buildPrompt(string $title, string $type): string
    {
        $categories = $type === 'expense' 
            ? 'Makanan, Transportasi, Belanja, Hiburan, Kesehatan, Pendidikan, Tagihan, Lainnya'
            : 'Gaji, Bonus, Investasi, Transfer, Lainnya';
        
        return "Klasifikasikan transaksi keuangan berikut ke dalam kategori yang sesuai.\n\n" .
               "Judul: \"{$title}\"\n" .
               "Tipe: " . ($type === 'expense' ? 'Pengeluaran' : 'Pemasukan') . "\n\n" .
               "Kategori yang tersedia: {$categories}\n\n" .
               "Berikan HANYA nama kategorinya saja, 1 kata. Contoh: Makanan";
    }
    
    private function validateCategory(string $category, string $type): ?string
    {
        $validExpense = ['Makanan', 'Transportasi', 'Belanja', 'Hiburan', 'Kesehatan', 'Pendidikan', 'Tagihan', 'Lainnya'];
        $validIncome = ['Gaji', 'Bonus', 'Investasi', 'Transfer', 'Lainnya', 'Pemasukan'];
        
        $category = ucfirst(strtolower(trim($category)));
        
        if ($type === 'expense' && in_array($category, $validExpense)) {
            return $category;
        }
        
        if ($type === 'income' && in_array($category, $validIncome)) {
            return $category;
        }
        
        return null;
    }
    
    private function ruleBasedFallback(string $title, string $type): string
    {
        $title = strtolower($title);
        
        if ($type === 'expense') {
            $categories = [
                'Makanan' => ['makan', 'kopi', 'nasi', 'ayam', 'bakso', 'sushi', 'pizza', 'burger', 'resto', 'cafe', 'mcd', 'kfc'],
                'Transportasi' => ['grab', 'gojek', 'taxi', 'bus', 'ojek', 'bensin', 'pertalite', 'bbm'],
                'Belanja' => ['belanja', 'shop', 'mall', 'indomaret', 'alfamart', 'baju', 'sepatu'],
                'Hiburan' => ['nonton', 'film', 'bioskop', 'game', 'netflix', 'spotify'],
                'Kesehatan' => ['obat', 'dokter', 'apotek', 'vitamin'],
                'Pendidikan' => ['buku', 'kursus', 'les', 'sekolah', 'kuliah'],
                'Tagihan' => ['listrik', 'air', 'internet', 'pulsa', 'wifi', 'tagihan'],
            ];
            
            foreach ($categories as $category => $keywords) {
                foreach ($keywords as $keyword) {
                    if (strpos($title, $keyword) !== false) {
                        return $category;
                    }
                }
            }
            return 'Lainnya';
        }
        
        // Untuk income
        if (strpos($title, 'gaji') !== false) return 'Gaji';
        if (strpos($title, 'bonus') !== false) return 'Bonus';
        if (strpos($title, 'transfer') !== false) return 'Transfer';
        if (strpos($title, 'kiriman') !== false) return 'Transfer';
        return 'Pemasukan';
    }
}