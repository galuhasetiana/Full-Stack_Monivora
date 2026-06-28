import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import 'dart:async';

class EditTransactionPage extends StatefulWidget {
  final int transactionId;
  final bool isExpenseInitial;
  final String titleInitial;
  final double amountInitial;
  final String categoryInitial;
  final DateTime dateInitial;      // ← DateTime (bukan String)
  final String? noteInitial;

  const EditTransactionPage({
    super.key,
    required this.transactionId,
    required this.isExpenseInitial,
    required this.titleInitial,
    required this.amountInitial,
    required this.categoryInitial,
    required this.dateInitial,      // ← DateTime
    this.noteInitial,
  });

  @override
  State<EditTransactionPage> createState() => _EditTransactionPageState();
}

class _EditTransactionPageState extends State<EditTransactionPage> {
  final Color bg = const Color(0xFF0D1229);
  final Color cardBg = const Color(0xFF232634);
  final Color primaryGold = const Color(0xFFB87A3A);

  late bool isExpense;
  bool isLoading = false;
  bool isAiDetecting = false;
  bool isManualMode = false;
  
  final TextEditingController dateCtrl = TextEditingController();
  final TextEditingController descCtrl = TextEditingController();
  final TextEditingController amountCtrl = TextEditingController();

  late String aiCategory;
  late IconData aiIcon;
  late DateTime selectedDate;  // ← Tambahkan ini untuk menyimpan DateTime
  
  Timer? _debounceTimer;

  @override
  void initState() {
    super.initState();
    
    // Inisialisasi nilai awal dari parameter
    isExpense = widget.isExpenseInitial;
    descCtrl.text = widget.titleInitial;
    amountCtrl.text = widget.amountInitial.toInt().toString();
    aiCategory = widget.categoryInitial;
    selectedDate = widget.dateInitial;  // ← Langsung pakai DateTime
    
    _setInitialIcon();
    _setInitialDate();
    _formatAmount(widget.amountInitial);
    
    descCtrl.addListener(_onDescriptionChanged);
    amountCtrl.addListener(_onAmountChanged);
  }
  
  void _setInitialDate() {
    // Langsung format DateTime ke String untuk ditampilkan
    final formatter = DateFormat('dd MMMM yyyy', 'id_ID');
    dateCtrl.text = formatter.format(selectedDate);
  }
  
  void _setInitialIcon() {
    final cat = widget.categoryInitial.toLowerCase();
    switch (cat) {
      case 'makanan':
      case 'f&b':
        aiCategory = "Makanan";
        aiIcon = Icons.fastfood;
        break;
      case 'transportasi':
        aiCategory = "Transportasi";
        aiIcon = Icons.directions_car;
        break;
      case 'belanja':
        aiCategory = "Belanja";
        aiIcon = Icons.shopping_bag;
        break;
      case 'hiburan':
        aiCategory = "Hiburan";
        aiIcon = Icons.movie;
        break;
      case 'kesehatan':
        aiCategory = "Kesehatan";
        aiIcon = Icons.health_and_safety;
        break;
      case 'pendidikan':
        aiCategory = "Pendidikan";
        aiIcon = Icons.school;
        break;
      case 'tagihan':
        aiCategory = "Tagihan";
        aiIcon = Icons.receipt;
        break;
      case 'gaji':
        aiCategory = "Gaji";
        aiIcon = Icons.account_balance_wallet;
        break;
      case 'bonus':
        aiCategory = "Bonus";
        aiIcon = Icons.card_giftcard;
        break;
      case 'transfer':
        aiCategory = "Transfer";
        aiIcon = Icons.swap_horiz;
        break;
      case 'perawatan':
        aiCategory = "Perawatan";
        aiIcon = Icons.face;
        break;
      default:
        aiCategory = "Lainnya";
        aiIcon = Icons.receipt_long;
    }
  }
  
  void _formatAmount(double amount) {
    final formatter = NumberFormat.currency(locale: 'id_ID', symbol: 'Rp ', decimalDigits: 0);
    amountCtrl.text = formatter.format(amount.toInt());
  }
  
  void _onAmountChanged() {
    final text = amountCtrl.text;
    final cleaned = text.replaceAll(RegExp(r'[^0-9]'), '');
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
  
  void _onDescriptionChanged() {
    if (_debounceTimer?.isActive ?? false) _debounceTimer!.cancel();
    _debounceTimer = Timer(const Duration(milliseconds: 500), () {
      _detectCategoryWithAI();
    });
  }
  
  void _detectCategoryWithAI() {
    final title = descCtrl.text.trim();
    if (title.isEmpty) {
      if (!isManualMode) {
        setState(() {
          aiCategory = "Lainnya";
          aiIcon = Icons.receipt_long;
        });
      }
      return;
    }
    
    if (isManualMode) return;
    
    setState(() {
      isAiDetecting = true;
    });
    
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted && !isManualMode) {
        final detected = _simpleRuleBasedDetection(title);
        setState(() {
          aiCategory = detected['category'];
          aiIcon = detected['icon'];
          isAiDetecting = false;
        });
      }
    });
  }
  
  Map<String, dynamic> _simpleRuleBasedDetection(String title) {
    final text = title.toLowerCase();
    
    if (text.contains('makan') || text.contains('minum') || text.contains('kopi') || text.contains('nasi')) {
      return {'category': 'Makanan', 'icon': Icons.fastfood};
    }
    if (text.contains('gaji') || text.contains('bonus') || text.contains('fee') || text.contains('salary')) {
      return {'category': 'Gaji', 'icon': Icons.account_balance_wallet};
    }
    if (text.contains('transport') || text.contains('bensin') || text.contains('gojek') || text.contains('grab')) {
      return {'category': 'Transportasi', 'icon': Icons.directions_car};
    }
    if (text.contains('skincare') || text.contains('perawatan') || text.contains('cushion') || text.contains('makeup')) {
      return {'category': 'Perawatan', 'icon': Icons.face};
    }
    if (text.contains('belanja') || text.contains('shop') || text.contains('mall') || text.contains('baju')) {
      return {'category': 'Belanja', 'icon': Icons.shopping_bag};
    }
    if (text.contains('nonton') || text.contains('film') || text.contains('game') || text.contains('netflix')) {
      return {'category': 'Hiburan', 'icon': Icons.movie};
    }
    if (text.contains('listrik') || text.contains('air') || text.contains('internet') || text.contains('pulsa')) {
      return {'category': 'Tagihan', 'icon': Icons.receipt};
    }
    if (text.contains('obat') || text.contains('dokter') || text.contains('rumah sakit')) {
      return {'category': 'Kesehatan', 'icon': Icons.health_and_safety};
    }
    if (text.contains('buku') || text.contains('kursus') || text.contains('les')) {
      return {'category': 'Pendidikan', 'icon': Icons.school};
    }
    
    return {'category': 'Lainnya', 'icon': Icons.receipt_long};
  }

  // 🔥 BUKA KALENDER
  Future<void> pickDate() async {
    DateTime? picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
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
        selectedDate = picked;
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
                  opsiKategori("Perawatan", Icons.face),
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
        });
        Navigator.pop(context);
      },
    );
  }
  
  double _parseAmount() {
    final raw = amountCtrl.text.replaceAll('Rp ', '').replaceAll('.', '');
    return double.tryParse(raw) ?? 0;
  }

  // 🔥 UPDATE TRANSAKSI KE BACKEND
  Future<void> updateTransaction() async {
    // Validasi
    if (descCtrl.text.trim().isEmpty) {
      _showSnackbar('Keterangan wajib diisi!');
      return;
    }
    
    final amount = _parseAmount();
    if (amount <= 0) {
      _showSnackbar('Jumlah harus lebih dari 0!');
      return;
    }
    
    setState(() {
      isLoading = true;
    });
    
    try {
      final result = await ApiService.updateTransaction(
        id: widget.transactionId,
        title: descCtrl.text.trim(),
        amount: amount,
        type: isExpense ? 'expense' : 'income',
        category: aiCategory,
        date: selectedDate,  // ← Kirim DateTime (API akan konversi ke String)
        note: null,
      );
      
      if (result['success'] == true) {
        _showSnackbar('Transaksi berhasil diperbarui!', isError: false);
        Navigator.pop(context, true);
      } else {
        _showSnackbar(result['message'] ?? 'Gagal memperbarui transaksi');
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
        title: const Text("Edit Transaksi", style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold)),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 500),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    toggleBtn("Pemasukan", !isExpense),
                    const SizedBox(width: 16),
                    toggleBtn("Pengeluaran", isExpense),
                  ],
                ),
                const SizedBox(height: 32),

                inputField(
                  label: "Tanggal",
                  controller: dateCtrl,
                  isReadOnly: true,
                  onTap: pickDate,
                  suffixIcon: Icons.calendar_today_outlined,
                ),
                const SizedBox(height: 20),
                
                inputField(
                  label: "Keterangan",
                  controller: descCtrl,
                  hint: "Cth: Beli kopi, bensin, gaji...",
                ),
                const SizedBox(height: 20),
                
                inputField(
                  label: "Jumlah",
                  controller: amountCtrl,
                  hint: "0",
                  isNumber: true,
                ),
                const SizedBox(height: 40),

                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(color: cardBg, borderRadius: BorderRadius.circular(20)),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Text("Kategori", style: TextStyle(color: Colors.white, fontSize: 14)),
                          if (isAiDetecting)
                            const SizedBox(width: 8, height: 16, child: CircularProgressIndicator(strokeWidth: 2)),
                          if (!isManualMode && !isAiDetecting)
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

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : updateTransaction,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGold,
                      foregroundColor: Colors.white,
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(25)),
                    ),
                    child: isLoading
                        ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                        : const Text("Simpan Perubahan", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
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