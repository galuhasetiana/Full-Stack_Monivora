import 'package:flutter/material.dart';
import '../services/api_service.dart';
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

  // 🔥 Helper function untuk konversi ke double dengan aman
  double? _parseDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) {
      final cleaned = value.replaceAll(',', '').trim();
      return double.tryParse(cleaned);
    }
    return null;
  }

  // 🔥 Helper function untuk konversi ke int dengan aman
  int? _parseInt(dynamic value) {
    if (value == null) return null;
    if (value is int) return value;
    if (value is double) return value.toInt();
    if (value is String) {
      final cleaned = value.replaceAll(',', '').trim();
      return int.tryParse(cleaned);
    }
    return null;
  }

  // 🔥 AMBIL DATA TARGET DARI BACKEND
  Future<void> fetchTargetData() async {
    setState(() {
      isLoading = true;
    });
    
    try {
      final token = await ApiService.getToken();
      print('Token tersedia: ${token != null}');
      
      if (token == null) {
        _showError('Silakan login kembali');
        setState(() {
          isLoading = false;
        });
        return;
      }
      
      final response = await ApiService.getBudgetStatus();
      
      print('Response status: $response');
      
      if (response['success'] == true) {
        if (response['has_budget'] == true && response['data'] != null) {
          final data = response['data'];
          
          currentTarget = _parseDouble(data['daily_budget']) ?? 0;
          todayExpense = _parseDouble(data['today_expense']) ?? 0;
          todayRemaining = _parseDouble(data['remaining']) ?? 0;
          todayPercentage = _parseInt(data['percentage']) ?? 0;
          
          if (currentTarget > 0) {
            targetCtrl.text = currentTarget.toInt().toString();
          } else {
            targetCtrl.text = "";
          }
          
          print('Target saat ini: $currentTarget');
          print('Pengeluaran hari ini: $todayExpense');
          print('Sisa: $todayRemaining');
          print('Persentase: $todayPercentage');
        } else {
          currentTarget = 0;
          todayExpense = 0;
          todayRemaining = 0;
          todayPercentage = 0;
          targetCtrl.text = "";
          print('Belum ada target');
        }
      } else {
        currentTarget = 0;
        targetCtrl.text = "";
        _showError(response['message'] ?? 'Gagal memuat data target');
      }
      
    } catch (e) {
      print('Error fetching target: $e');
      _showError('Gagal memuat data target: ${e.toString()}');
      targetCtrl.text = "";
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
    final inputText = targetCtrl.text.trim();
    if (inputText.isEmpty) {
      _showError('Masukkan nominal target harian');
      return;
    }
    
    final cleanNumber = inputText.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleanNumber.isEmpty) {
      _showError('Masukkan nominal yang valid');
      return;
    }
    
    final amount = double.tryParse(cleanNumber);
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
        setState(() {
          isSaving = false;
        });
        return;
      }
      
      final response = await ApiService.setDailyBudget(amount.toInt());
      
      print('Save response: $response');
      
      if (response['success'] == true) {
        await fetchTargetData();
        _showSuccess('Target harian berhasil diupdate!');
        Navigator.pop(context, true);
      } else {
        _showError(response['message'] ?? 'Gagal menyimpan target');
      }
      
    } catch (e) {
      print('Error saving target: $e');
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

  // 🔥 FORMAT ANGKA SAAT DIKETIK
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
                  
                  Container(
                    decoration: BoxDecoration(
                      color: warnaKartu,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Column(
                      children: [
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
                        
                        Padding(
                          padding: const EdgeInsets.only(bottom: 16.0, left: 16, right: 16),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
                            decoration: BoxDecoration(
                              color: warnaBg.withOpacity(0.3),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: warnaEmas.withOpacity(0.3),
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  Icons.flag,
                                  color: warnaEmas,
                                  size: 18,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: RichText(
                                    text: TextSpan(
                                      children: [
                                        const TextSpan(
                                          text: "Target Saat Ini: ",
                                          style: TextStyle(
                                            color: Colors.white70,
                                            fontSize: 13,
                                          ),
                                        ),
                                        TextSpan(
                                          text: currentTarget > 0 
                                              ? formatRupiah(currentTarget) 
                                              : "Belum diatur",
                                          style: TextStyle(
                                            color: currentTarget > 0 ? warnaEmas : Colors.white38,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                if (currentTarget > 0)
                                  Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                    decoration: BoxDecoration(
                                      color: todayPercentage <= 70 
                                          ? Colors.green.withOpacity(0.2) 
                                          : Colors.red.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: todayPercentage <= 70 
                                            ? Colors.green.withOpacity(0.5) 
                                            : Colors.red.withOpacity(0.5),
                                      ),
                                    ),
                                    child: Text(
                                      todayPercentage <= 70 ? "Aman" : "Perhatian",
                                      style: TextStyle(
                                        color: todayPercentage <= 70 
                                            ? Colors.green 
                                            : Colors.red,
                                        fontSize: 11,
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 40),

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