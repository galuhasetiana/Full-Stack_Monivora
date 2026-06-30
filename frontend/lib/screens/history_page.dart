import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/transaction.dart';
import '../widgets/transaction_card.dart';
import 'edit_transaction_page.dart';
import 'dashboard_page.dart';
import 'add_transaction_page.dart';

class HistoryPage extends StatefulWidget {
  const HistoryPage({super.key});

  @override
  State<HistoryPage> createState() => _HistoryPageState();
}

class _HistoryPageState extends State<HistoryPage> {
  final Color warnaBg = const Color(0xFF0D1229);
  final Color warnaKartu = const Color(0xFF232634);
  final Color warnaEmas = const Color(0xFFB87A3A);

  // State
  bool isLoading = true;
  List<Transaction> allTransactions = [];
  List<Transaction> filteredTransactions = [];
  
  // Filter
  String selectedFilter = "Semua";
  final List<String> filterOptions = ["Semua", "Pemasukan", "Pengeluaran"];
  
  // Search
  final TextEditingController searchController = TextEditingController();
  String searchQuery = "";

  @override
  void initState() {
    super.initState();
    fetchTransactions();
    searchController.addListener(_onSearchChanged);
  }

  @override
  void dispose() {
    searchController.removeListener(_onSearchChanged);
    searchController.dispose();
    super.dispose();
  }

  void _onSearchChanged() {
    setState(() {
      searchQuery = searchController.text.toLowerCase();
      _applyFilters();
    });
  }

  // 🔥 AMBIL SEMUA TRANSAKSI DARI API
  Future<void> fetchTransactions() async {
    setState(() {
      isLoading = true;
    });
    
    try {
      final transactions = await ApiService.getTransactions();
      setState(() {
        allTransactions = transactions;
        _applyFilters();
        isLoading = false;
      });
    } catch (e) {
      print('Error fetching transactions: $e');
      _showError('Gagal memuat riwayat transaksi');
      setState(() {
        isLoading = false;
      });
    }
  }

  // 🔥 APPLY FILTER & SEARCH
  void _applyFilters() {
    List<Transaction> result = [...allTransactions];
    
    // Filter berdasarkan tipe (Pemasukan/Pengeluaran)
    if (selectedFilter == "Pemasukan") {
      result = result.where((t) => t.type == 'income').toList();
    } else if (selectedFilter == "Pengeluaran") {
      result = result.where((t) => t.type == 'expense').toList();
    }
    
    // Filter berdasarkan search query
    if (searchQuery.isNotEmpty) {
      result = result.where((t) {
        return t.title.toLowerCase().contains(searchQuery) ||
               t.category.toLowerCase().contains(searchQuery);
      }).toList();
    }
    
    // 🔥 URUTKAN DARI TANGGAL TERBARU (PASTIKAN)
    result.sort((a, b) {
      // Bandingkan tanggal (descending - terbaru dulu)
      final dateCompare = b.date.compareTo(a.date);
      if (dateCompare != 0) return dateCompare;
      
      // Jika tanggal sama, urutkan berdasarkan ID (descending)
      return b.id.compareTo(a.id);
    });
    
    setState(() {
      filteredTransactions = result;
    });
  }

  void _changeFilter(String filter) {
    setState(() {
      selectedFilter = filter;
      _applyFilters();
    });
  }

  // 🔥 HAPUS TRANSAKSI
  Future<void> _deleteTransaction(Transaction trx) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: warnaKartu,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Hapus Transaksi",
            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
          ),
          content: Text(
            "Apakah Anda yakin ingin menghapus transaksi '${trx.title}'?",
            style: const TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Batal", style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Hapus", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
    
    if (confirmed == true) {
      setState(() {
        isLoading = true;
      });
      
      try {
        final result = await ApiService.deleteTransaction(trx.id);
        if (result['success'] == true) {
          await fetchTransactions(); // Refresh data
          _showSuccess('Transaksi berhasil dihapus');
        } else {
          _showError(result['message'] ?? 'Gagal menghapus transaksi');
        }
      } catch (e) {
        _showError('Error: ${e.toString()}');
      } finally {
        if (mounted) {
          setState(() {
            isLoading = false;
          });
        }
      }
    }
  }

  // 🔥 EDIT TRANSAKSI
  Future<void> _editTransaction(Transaction trx) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => EditTransactionPage(
          transactionId: trx.id,
          isExpenseInitial: trx.type == 'expense',
          titleInitial: trx.title,
          amountInitial: trx.amount,
          categoryInitial: trx.category,
          dateInitial: trx.date,
          noteInitial: trx.note,
        ),
      ),
    );
    
    if (result == true) {
      await fetchTransactions(); // Refresh data
      _showSuccess('Transaksi berhasil diperbarui');
    }
  }

  String formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String formatDate(DateTime dateTime) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(dateTime);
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

  @override
  Widget build(BuildContext context) {
    final groupedTransactions = _groupedTransactions();

    return Scaffold(
      backgroundColor: warnaBg,
      appBar: AppBar(
        backgroundColor: warnaBg,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Riwayat Transaksi",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Stack(
        children: [
          // 🔥 SINGLE SCROLLVIEW UNTUK SEMUA KONTEN
          SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.only(bottom: 100), // Space untuk bottom nav
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Search Bar
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: Container(
                    decoration: BoxDecoration(
                      color: warnaKartu,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextField(
                      controller: searchController,
                      style: const TextStyle(color: Colors.white),
                      decoration: InputDecoration(
                        hintText: "Cari transaksi...",
                        hintStyle: const TextStyle(color: Colors.white38),
                        prefixIcon: const Icon(Icons.search, color: Colors.white54),
                        suffixIcon: searchQuery.isNotEmpty
                            ? IconButton(
                                icon: const Icon(Icons.clear, color: Colors.white54),
                                onPressed: () {
                                  searchController.clear();
                                },
                              )
                            : null,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(12),
                          borderSide: BorderSide.none,
                        ),
                        contentPadding: const EdgeInsets.symmetric(vertical: 14),
                      ),
                    ),
                  ),
                ),
                
                // Filter Chips
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      const Text(
                        "Filter:",
                        style: TextStyle(color: Colors.white70, fontSize: 14),
                      ),
                      ...filterOptions.map((filter) => FilterChip(
                        label: Text(filter),
                        selected: selectedFilter == filter,
                        selectedColor: warnaEmas,
                        backgroundColor: warnaKartu,
                        labelStyle: TextStyle(
                          color: selectedFilter == filter ? Colors.white : Colors.white70,
                        ),
                        onSelected: (_) => _changeFilter(filter),
                      )),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // Aktivitas Bulan Ini - CHART
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Aktivitas Bulan Ini',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      Container(
                        width: double.infinity,
                        decoration: BoxDecoration(
                          color: const Color(0xFF141C35),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(
                              height: 210,
                              child: CustomPaint(
                                painter: AktivitasChartPainter(),
                                child: Container(),
                              ),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                _buildChartLegend(
                                  color: const Color(0xFFB87A3A),
                                  label: 'Pemasukan',
                                ),
                                const SizedBox(width: 12),
                                _buildChartLegend(
                                  color: const Color(0xFFF97316),
                                  label: 'Pengeluaran',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                
                const SizedBox(height: 16),
                
                // List Transaksi
                if (isLoading)
                  const Padding(
                    padding: EdgeInsets.all(40),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (filteredTransactions.isEmpty)
                  Padding(
                    padding: const EdgeInsets.all(40),
                    child: Center(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            Icons.receipt_long_outlined,
                            size: 64,
                            color: Colors.white38,
                          ),
                          const SizedBox(height: 16),
                          Text(
                            searchQuery.isNotEmpty
                                ? "Tidak ada transaksi yang cocok"
                                : "Belum ada transaksi",
                            style: const TextStyle(color: Colors.white54),
                          ),
                          const SizedBox(height: 8),
                          if (searchQuery.isNotEmpty)
                            TextButton(
                              onPressed: () {
                                searchController.clear();
                              },
                              child: const Text("Hapus filter"),
                            ),
                        ],
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: groupedTransactions.map((group) {
                        final groupDate = group.key;
                        final transactions = group.value;

                        return Padding(
                          padding: const EdgeInsets.only(bottom: 24),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                _formatGroupHeader(groupDate),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 12),
                              ...transactions.map((trx) => TransactionCard(
                                    transaction: trx,
                                    onEdit: () => _editTransaction(trx),
                                    onDelete: () => _deleteTransaction(trx),
                                  )),
                            ],
                          ),
                        );
                      }).toList(),
                    ),
                  ),
                
                const SizedBox(height: 20),
              ],
            ),
          ),
          
          // 🔥 BOTTOM NAVIGATION - Tetap di bawah
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
              padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 30),
              decoration: BoxDecoration(
                color: const Color(0xFF141727),
                borderRadius: BorderRadius.circular(40),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.4),
                    blurRadius: 10,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (c) => const DashboardPage()),
                      );
                    },
                    child: Icon(Icons.home, color: Colors.white54, size: 30),
                  ),
                  GestureDetector(
                    onTap: () async {
                      final result = await Navigator.push(
                        context,
                        MaterialPageRoute(builder: (c) => const AddTransactionPage()),
                      );
                      if (result == true) {
                        await fetchTransactions();
                      }
                    },
                    child: Icon(Icons.add_circle_outline, color: Colors.white54, size: 30),
                  ),
                  GestureDetector(
                    onTap: () {},
                    child: Icon(Icons.swap_horiz, color: warnaEmas, size: 30),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildChartLegend({
    required Color color,
    required String label,
  }) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 8),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  List<MapEntry<DateTime, List<Transaction>>> _groupedTransactions() {
    final grouped = <DateTime, List<Transaction>>{};

    for (final trx in filteredTransactions) {
      final dateKey = DateTime(trx.date.year, trx.date.month, trx.date.day);
      grouped.putIfAbsent(dateKey, () => []).add(trx);
    }

    // 🔥 URUTKAN GROUP DARI TANGGAL TERBARU
    final entries = grouped.entries.toList()
      ..sort((a, b) => b.key.compareTo(a.key));
    
    // 🔥 URUTKAN TRANSAKSI DI DALAM SETIAP GROUP DARI TERBARU
    for (var entry in entries) {
      entry.value.sort((a, b) => b.date.compareTo(a.date));
    }
    
    return entries;
  }

  String _formatGroupHeader(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final groupDate = DateTime(date.year, date.month, date.day);
    final difference = today.difference(groupDate).inDays;

    if (difference == 0) return 'Hari Ini';
    if (difference == 1) return 'Kemarin';
    return DateFormat('dd MMMM, yyyy', 'id_ID').format(date);
  }
}

class AktivitasChartPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final backgroundPaint = Paint()..color = const Color(0xFF141C35);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(20)),
      backgroundPaint,
    );

    final gridPaint = Paint()
      ..color = Colors.white12
      ..strokeWidth = 1;

    final horizontalStep = size.height / 4;
    for (int i = 0; i <= 4; i++) {
      final y = i * horizontalStep;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    final pointsIncome = [60.0, 110.0, 90.0, 135.0, 120.0, 165.0, 150.0];
    final pointsExpense = [45.0, 85.0, 95.0, 115.0, 95.0, 130.0, 110.0];
    final maxValue = 180.0;

    final lineIncomePaint = Paint()
      ..color = const Color(0xFFB87A3A)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final lineExpensePaint = Paint()
      ..color = const Color(0xFFF97316)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;

    final dotIncomePaint = Paint()..color = const Color(0xFFB87A3A);
    final dotExpensePaint = Paint()..color = const Color(0xFFF97316);

    final chartPadding = 12.0;
    final usableWidth = size.width - chartPadding * 2;
    final usableHeight = size.height - chartPadding * 2;
    final stepX = usableWidth / (pointsIncome.length - 1);

    final incomePath = Path();
    final expensePath = Path();

    for (var i = 0; i < pointsIncome.length; i++) {
      final x = chartPadding + stepX * i;
      final yIncome = chartPadding + usableHeight * (1 - pointsIncome[i] / maxValue);
      final yExpense = chartPadding + usableHeight * (1 - pointsExpense[i] / maxValue);

      if (i == 0) {
        incomePath.moveTo(x, yIncome);
        expensePath.moveTo(x, yExpense);
      } else {
        incomePath.lineTo(x, yIncome);
        expensePath.lineTo(x, yExpense);
      }

      canvas.drawCircle(Offset(x, yIncome), 4, dotIncomePaint);
      canvas.drawCircle(Offset(x, yExpense), 4, dotExpensePaint);
    }

    canvas.drawPath(incomePath, lineIncomePaint);
    canvas.drawPath(expensePath, lineExpensePaint);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}