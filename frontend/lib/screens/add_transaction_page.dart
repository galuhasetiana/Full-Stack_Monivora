import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';  
import 'dart:async';


class AddTransactionPage extends StatefulWidget {
  const AddTransactionPage({super.key});

  @override
  State<AddTransactionPage> createState() => _AddTransactionPageState();
}

class _AddTransactionPageState extends State<AddTransactionPage> {
  // warna
  final Color bg = const Color(0xFF0D1229);
  final Color cardBg = const Color(0xFF232634);
  final Color primaryGold = const Color(0xFFB87A3A);

  bool isExpense = true;  // default pengeluaran
  bool isLoading = false;
  bool isAiDetecting = false;  // loading state untuk AI
  
  // controllers
  final TextEditingController dateCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final TextEditingController amountCtrl = TextEditingController();

  // state untuk AI dari backend
  String aiCategory = "Lainnya";
  IconData aiIcon = Icons.receipt_long;
  bool isAiDetected = false;  // true jika kategori dari AI, false jika manual
  
  // State untuk kategori manual (jika user pilih manual)
  String selectedCategory = "";
  bool isManualMode = false;

  @override
  void initState() {
    super.initState();
    // Set tanggal default = hari ini
    _setDefaultDate();
    
    // 🔥 AI DETECTION SAAT KETIK (call API setiap 500ms)
    descCtrl.addListener(_onDescriptionChanged);
  }
  
  void _setDefaultDate() {
    final now = DateTime.now();
    final formatter = DateFormat('dd MMMM yyyy', 'id_ID');
    dateCtrl.text = formatter.format(now);
  }
  
  // 🔥 DEBOUNCE untuk AI detection (jangan panggil API setiap huruf)
  Timer? _debounceTimer;
  
  void _onDescriptionChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _detectCategoryWithAI();
    });
  }
  
  // 🔥 PANGGIL API UNTUK DETEKSI KATEGORI
  Future<void> _detectCategoryWithAI() async {
    final title = descCtrl.text.trim();
    if (title.isEmpty) {
      setState(() {
        aiCategory = "Lainnya";
        aiIcon = Icons.receipt_long;
        isAiDetected = false;
        isManualMode = false;
      });
      return;
    }
    
    // Jangan detect jika user sudah pilih manual
    if (isManualMode) return;
    
    setState(() {
      isAiDetecting = true;
    });
    
    try {
      // Panggil API untuk deteksi kategori
      // Kita akan panggil endpoint yang sama dengan store, tapi kita simulasi dulu
      // Untuk deteksi saja tanpa menyimpan, kita bisa panggil endpoint khusus
      // atau kita buat logic sementara dengan memanggil service
      
      // Method 1: Panggil endpoint khusus deteksi (nanti bisa ditambahkan di backend)
      // final result = await ApiService.detectCategory(title, isExpense ? 'expense' : 'income');
      
      // Method 2: Sementara kita pakai AI dari backend via addTransaction? 
      // Tapi kita belum mau simpan, jadi kita buat logic sementara
      
      // 🟡 SEMENTARA: Kita gunakan rule-based sederhana dulu
      // Nanti bisa diganti dengan panggilan API ke endpoint /ai/detect
      final detected = _simpleRuleBasedDetection(title);
      
      setState(() {
        aiCategory = detected['category'];
        aiIcon = detected['icon'];
        isAiDetected = true;
        isManualMode = false;
        isAiDetecting = false;
      });
      
    } catch (e) {
      setState(() {
        isAiDetecting = false;
        aiCategory = "Lainnya";
        aiIcon = Icons.receipt_long;
      });
    }
  }
  
  // 🟡 SEMENTARA: Rule-based sederhana (nanti diganti panggil API backend)
  Map<String, dynamic> _simpleRuleBasedDetection(String title) {
    final text = title.toLowerCase();
    
    if (text.contains('makan') || text.contains('minum') || text.contains('kopi') || text.contains('nasi')) {
      return {'category': 'Makanan', 'icon': Icons.fastfood};
    }
    if (text.contains('gaji') || text.contains('bonus') || text.contains('fee')) {
      return {'category': 'Gaji', 'icon': Icons.account_balance_wallet};
    }
    if (text.contains('transport') || text.contains('bensin') || text.contains('gojek') || text.contains('grab')) {
      return {'category': 'Transportasi', 'icon': Icons.directions_car};
    }
    if (text.contains('skincare') || text.contains('perawatan') || text.contains('cushion') || text.contains('makeup')) {
      return {'category': 'Perawatan', 'icon': Icons.face};
    }
    if (text.contains('belanja') || text.contains('shop') || text.contains('mall')) {
      return {'category': 'Belanja', 'icon': Icons.shopping_bag};
    }
    if (text.contains('nonton') || text.contains('film') || text.contains('game')) {
      return {'category': 'Hiburan', 'icon': Icons.movie};
    }
    if (text.contains('listrik') || text.contains('air') || text.contains('internet')) {
      return {'category': 'Tagihan', 'icon': Icons.receipt};
    }
    
    return {'category': 'Lainnya', 'icon': Icons.receipt_long};
  }

  // 🔥 BUKA KALENDER
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2020),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.dark().copyWith(
            colorScheme: ColorScheme.dark(
              primary: primaryGold,
              onPrimary: Colors.white,
              surface: cardBg,
            ),
          ),
          child: child!,
        );
      },
    );

    if (picked != null) {
      setState(() {
        final formatter = DateFormat('dd MMMM yyyy', 'id_ID');
        dateCtrl.text = formatter.format(picked);
      });
    }
  }

  // 🔥 POPUP MILIH KATEGORI MANUAL
  void milihKategoriManual() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: cardBg,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 20),
            constraints: BoxConstraints(
              maxHeight: MediaQuery.of(context).size.height * 0.75,
            ),
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text("Pilih Kategori Manual", style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 15),
                  opsiKategori("Makanan", Icons.fastfood),
                  opsiKategori("Transportasi", Icons.directions_car),
                  opsiKategori("Belanja", Icons.shopping_bag),
                  opsiKategori("Hiburan", Icons.movie),
                  opsiKategori("Kesehatan", Icons.health_and_safety),
                  opsiKategori("Pendidikan", Icons.school),
                  opsiKategori("Tagihan", Icons.receipt),
                  opsiKategori("Gaji", Icons.account_balance_wallet),
                  opsiKategori("Bonus", Icons.card_giftcard),
                  opsiKategori("Transfer", Icons.swap_horiz),
                  opsiKategori("Lainnya", Icons.receipt_long),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget opsiKategori(String nama, IconData ikon) {
    return ListTile(
      leading: Icon(ikon, color: primaryGold),
      title: Text(nama, style: const TextStyle(color: Colors.white)),
      onTap: () {
        setState(() {
          aiCategory = nama;
          aiIcon = ikon;
          isManualMode = true;
          isAiDetected = false;
        });
        Navigator.pop(context);
      },
    );
  }

  // 🔥 FORMAT ANGKA KE RUPIAH
  String _formatRupiah(String text) {
    if (text.isEmpty) return "";
    final number = int.tryParse(text.replaceAll(RegExp(r'[^0-9]'), '')) ?? 0;
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    return formatter.format(number);
  }
  
  void _onAmountChanged(String value) {
    final cleaned = value.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.isEmpty) {
      amountCtrl.value = amountCtrl.value.copyWith(text: '');
      return;
    }
    final number = int.parse(cleaned);
    final formatted = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0).format(number);
    amountCtrl.value = amountCtrl.value.copyWith(
      text: formatted,
      selection: TextSelection.collapsed(offset: formatted.length),
    );
  }

  // 🔥 SIMPAN TRANSAKSI KE BACKEND
  Future<void> saveTransaction() async {
    // Validasi
    if (descCtrl.text.trim().isEmpty) {
      _showSnackbar('Keterangan wajib diisi!');
      return;
    }
    
    if (amountCtrl.text.trim().isEmpty || amountCtrl.text == "Rp 0") {
      _showSnackbar('Jumlah wajib diisi!');
      return;
    }
    
    // Parse amount (hilangkan "Rp " dan titik)
    final amountString = amountCtrl.text.replaceAll('Rp ', '').replaceAll('.', '');
    final amount = double.tryParse(amountString) ?? 0;
    
    if (amount <= 0) {
      _showSnackbar('Jumlah harus lebih dari 0!');
      return;
    }
    
    // Parse date (dari "30 April 2026" ke "2026-04-30")
    final date = _parseDate(dateCtrl.text);
    
    setState(() {
      isLoading = true;
    });
    
    try {
      // 🔥 PANGGIL API ADD TRANSACTION
      final result = await ApiService.addTransaction(
        title: descCtrl.text.trim(),
        amount: amount,
        type: isExpense ? 'expense' : 'income',
        date: date,
        category: isManualMode ? aiCategory : null, // Kirim null biar AI detect
        note: null,
      );
      
      if (result['success'] == true) {
        // Tampilkan pesan sukses dengan info AI
        final detectedByAI = result['ai_detected'] == true;
        final detectedCategory = result['detected_category'];
        
        String message = 'Transaksi berhasil ditambahkan!';
        if (detectedByAI) {
          message = '✅ AI mendeteksi: $detectedCategory\nTransaksi tersimpan!';
        }
        
        _showSnackbar(message, isError: false);
        
        // Kembali ke dashboard dengan flag refresh
        Navigator.pop(context, true);
      } else {
        _showSnackbar(result['message'] ?? 'Gagal menambah transaksi');
      }
      
    } catch (e) {
      _showSnackbar('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          isLoading = false;
        });
      }
    }
  }
  
  DateTime _parseDate(String dateString) {
    try {
      // Format: "30 April 2026"
      final months = {
        'Januari': 1, 'Februari': 2, 'Maret': 3, 'April': 4,
        'Mei': 5, 'Juni': 6, 'Juli': 7, 'Agustus': 8,
        'September': 9, 'Oktober': 10, 'November': 11, 'Desember': 12
      };
      
      final parts = dateString.split(' ');
      if (parts.length == 3) {
        final day = int.parse(parts[0]);
        final month = months[parts[1]] ?? 1;
        final year = int.parse(parts[2]);
        return DateTime(year, month, day);
      }
    } catch (e) {
      return DateTime.now();
    }
    return DateTime.now();
  }
  
  void _showSnackbar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.redAccent : Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  void dispose() {
    _debounceTimer?.cancel();
    descCtrl.dispose();
    amountCtrl.dispose();
    dateCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: bg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text("Tambah Transaksi", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Toggle Pemasukan/Pengeluaran
                Row(
                  children: [
                    toggleBtn("Pemasukan", !isExpense),
                    const SizedBox(width: 16),
                    toggleBtn("Pengeluaran", isExpense),
                  ],
                ),
                const SizedBox(height: 32),

                // Field Tanggal
                inputField(
                  label: "Tanggal",
                  controller: dateCtrl,
                  isReadOnly: true,
                  onTap: pickDate,
                  suffixIcon: Icons.calendar_today_outlined,
                ),
                const SizedBox(height: 20),
                
                // Field Keterangan
                inputField(
                  label: "Keterangan",
                  controller: descCtrl,
                  hint: "Cth: Beli kopi, bensin, gaji...",
                ),
                const SizedBox(height: 20),
                
                // Field Jumlah
                inputField(
                  label: "Jumlah",
                  controller: amountCtrl,
                  hint: "0",
                  isNumber: true,
                  onChanged: _onAmountChanged,
                ),
                const SizedBox(height: 40),

                // Card Preview Kategori AI
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text("Deteksi Kategori", style: TextStyle(color: Colors.white, fontSize: 14)),
                          if (isAiDetecting)
                            const SizedBox(width: 8, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          if (isAiDetected && !isManualMode)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: primaryGold.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text("AI", style: TextStyle(color: Colors.white70, fontSize: 10)),
                            ),
                          if (isManualMode)
                            Container(
                              margin: const EdgeInsets.only(left: 8),
                              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                              decoration: BoxDecoration(
                                color: Colors.blue.withOpacity(0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              child: const Text("Manual", style: TextStyle(color: Colors.white70, fontSize: 10)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Center(
                        child: Column(
                          children: [
                            Icon(aiIcon, color: primaryGold, size: 40),
                            const SizedBox(height: 8),
                            Text(aiCategory, style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Text("Apakah sudah sesuai?  ", style: TextStyle(color: Colors.white70, fontSize: 12)),
                          GestureDetector(
                            onTap: milihKategoriManual,
                            child: const Text(
                              "Ganti",
                              style: TextStyle(color: Colors.white, fontSize: 12, decoration: TextDecoration.underline),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 40),

                // Tombol Simpan
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : saveTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGold,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Simpan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  ),
                ),
                const SizedBox(height: 40),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget toggleBtn(String text, bool isActive) {
    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            isExpense = text == "Pengeluaran";
            // Reset AI detection saat ganti tipe
            isManualMode = false;
            if (descCtrl.text.isNotEmpty) {
              _detectCategoryWithAI();
            }
          });
        },
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14),
          decoration: BoxDecoration(
            color: isActive ? primaryGold : cardBg,
            borderRadius: BorderRadius.circular(30),
          ),
          child: Center(
            child: Text(
              text,
              style: TextStyle(
                color: isActive ? Colors.white : Colors.white54,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget inputField({
    required String label,
    required TextEditingController controller,
    String? hint,
    bool isReadOnly = false,
    bool isNumber = false,
    IconData? suffixIcon,
    VoidCallback? onTap,
    Function(String)? onChanged,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500)),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          readOnly: isReadOnly,
          onTap: onTap,
          onChanged: onChanged,
          keyboardType: isNumber ? TextInputType.number : TextInputType.text,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white38),
            filled: true,
            fillColor: cardBg,
            contentPadding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
            suffixIcon: suffixIcon != null ? Icon(suffixIcon, color: primaryGold) : null,
          ),
        ),
      ],
    );
  }
}