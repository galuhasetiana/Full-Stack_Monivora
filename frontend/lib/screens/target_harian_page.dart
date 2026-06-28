import 'package:flutter/material.dart';
import '../services/api_service.dart';  // ← IMPOR API SERVICE
import 'dart:async'; 
import 'package:intl/intl.dart';

class TargetHarianPage extends StatefulWidget {
  const TargetHarianPage({super.key});

  @override
  State<TargetHarianPage> createState() => _TargetHarianPageState();
}

class _TargetHarianPageState extends State<TargetHarianPage> {
  // Warna tema Monivora
  final Color warnaBg = const Color(0xFF0D1229);
  final Color warnaKartu = const Color(0xFF232634);
  final Color warnaEmas = const Color(0xFFB87A3A);
  final Color warnaForm = const Color(0xFF1E2130);

  // Controller untuk input target
  final TextEditingController targetCtrl = TextEditingController();
  
  // State loading
  bool isLoading = false;
  bool isSaving = false;
  
  // Data target dari backend
  double currentTarget = 0;
  double todayExpense = 0;
  double todayRemaining = 0;
  int todayPercentage = 0;

  @override
  void initState() {
    super.initState();
    fetchTargetData();
  }

  // 🔥 AMBIL DATA TARGET DARI BACKEND
  Future<void> fetchTargetData() async {
    setState(() {
      isLoading = true;
    });
    
    try {
      final token = await ApiService.getToken();
      if (token == null) {
        _showError('Silakan login kembali');
        return;
      }
      
      // Panggil API get budget (target harian)
      final response = await ApiService.getDailyBudget();
      
      if (response['success'] == true) {
        final data = response['data'];
        currentTarget = data['amount']?.toDouble() ?? 0;
        todayExpense = data['today_expense']?.toDouble() ?? 0;
        todayRemaining = currentTarget - todayExpense;
        
        if (currentTarget > 0) {
          todayPercentage = ((todayExpense / currentTarget) * 100).toInt();
          if (todayPercentage > 100) todayPercentage = 100;
        }
        
        // Set text field dengan nilai target saat ini
        targetCtrl.text = currentTarget.toInt().toString();
      } else {
        // Jika belum ada target, set default 0
        targetCtrl.text = "0";
      }
      
    } catch (e) {
      print('Error fetching target: $e');
      _showError('Gagal memuat data target');
      targetCtrl.text = "0";
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }

  // 🔥 SIMPAN TARGET KE BACKEND
  Future<void> simpanTarget() async {
    // Validasi input
    final inputText = targetCtrl.text.trim();
    if (inputText.isEmpty) {
      _showError('Masukkan nominal target harian');
      return;
    }
    
    final amount = double.tryParse(inputText.replaceAll(RegExp(r'[^0-9]'), ''));
    if (amount == null || amount <= 0) {
      _showError('Nominal target harus lebih dari 0');
      return;
    }
    
    setState(() {
      isSaving = true;
    });
    
    try {
      final token = await ApiService.getToken();
      if (token == null) {
        _showError('Silakan login kembali');
        return;
      }
      
      // Panggil API save budget
      final response = await ApiService.setDailyBudget(amount.toInt());
      
      if (response['success'] == true) {
        // Update data lokal
        currentTarget = amount;
        todayRemaining = currentTarget - todayExpense;
        if (currentTarget > 0) {
          todayPercentage = ((todayExpense / currentTarget) * 100).toInt();
          if (todayPercentage > 100) todayPercentage = 100;
        }
        
        _showSuccess('Target harian berhasil diupdate!');
        
        // Kembali ke halaman sebelumnya dengan flag refresh
        Navigator.pop(context, true);
      } else {
        _showError(response['message'] ?? 'Gagal menyimpan target');
      }
      
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  // 🔥 FORMAT RUPIAH
  String formatRupiah(double amount) {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );
    return formatter.format(amount);
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  void _showError(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  // 🔥 FORMAT ANGKA SAAT DIKETIK (otomatis jadi Rupiah)
  void _onAmountChanged(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) {
      targetCtrl.value = targetCtrl.value.copyWith(text: '');
      return;
    }
    final number = int.parse(cleaned);
    final formatted = NumberFormat.currency(
      locale: 'id_ID',
      symbol: '',
      decimalDigits: 0,
    ).format(number);
    targetCtrl.value = targetCtrl.value.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  @override
  void dispose() {
    targetCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaBg,
      appBar: AppBar(
        backgroundColor: warnaBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Target Harian",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: warnaEmas,
              ),
            )
          : Padding(
              padding: const EdgeInsets.all(24.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Info pengeluaran hari ini
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: warnaEmas.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(color: warnaEmas.withOpacity(0.3)),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.today, color: warnaEmas, size: 24),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Pengeluaran Hari Ini",
                                style: TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                formatRupiah(todayExpense),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                        if (currentTarget > 0)
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                            decoration: BoxDecoration(
                              color: warnaEmas,
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              "$todayPercentage%",
                              style: const TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 14,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Progress bar (visual)
                  if (currentTarget > 0)
                    Container(
                      margin: const EdgeInsets.only(bottom: 24),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text(
                                "Progress Hari Ini",
                                style: TextStyle(color: Colors.white70, fontSize: 12),
                              ),
                              Text(
                                "${todayPercentage}%",
                                style: TextStyle(
                                  color: warnaEmas,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(4),
                            child: LinearProgressIndicator(
                              value: todayPercentage / 100,
                              backgroundColor: Colors.white24,
                              color: warnaEmas,
                              minHeight: 8,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            "Sisa: ${formatRupiah(todayRemaining)}",
                            style: const TextStyle(color: Colors.white54, fontSize: 11),
                          ),
                        ],
                      ),
                    ),
                  
                  // Kotak input target
                  Container(
                    decoration: BoxDecoration(
                      color: warnaKartu,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
                        // Header warna emas
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                          decoration: BoxDecoration(
                            color: warnaEmas,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(15)),
                          ),
                          child: const Text(
                            "Nominal Target Per Hari",
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                        
                        // TextField input
                        Padding(
                          padding: const EdgeInsets.all(16.0),
                          child: TextField(
                            controller: targetCtrl,
                            keyboardType: TextInputType.number,
                            onChanged: _onAmountChanged,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                            decoration: InputDecoration(
                              prefixText: "Rp ",
                              prefixStyle: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                              ),
                              filled: true,
                              fillColor: warnaForm,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide.none,
                              ),
                              contentPadding: const EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 14,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),

                  // Tombol Simpan
                  Center(
                    child: SizedBox(
                      width: 160,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: isSaving ? null : simpanTarget,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: warnaEmas,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(25),
                          ),
                        ),
                        child: isSaving
                            ? const SizedBox(
                                width: 20,
                                height: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                "Simpan",
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: 24),
                  
                  // Informasi tambahan
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: Colors.black12,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Row(
                      children: [
                        Icon(Icons.info_outline, color: Colors.white38, size: 16),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            "Target harian membantu Anda mengontrol pengeluaran setiap hari. Anda akan mendapat notifikasi jika pengeluaran mendekati batas.",
                            style: TextStyle(color: Colors.white38, fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}