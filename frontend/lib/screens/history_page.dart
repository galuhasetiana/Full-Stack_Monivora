import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/transaction.dart';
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
    
    // Urutkan dari tanggal terbaru
    result.sort((a, b) => b.date.compareTo(a.date));
    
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

  String formatDate(String dateString) {
    try {
      final date = DateTime.parse(dateString);
      return DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } catch (e) {
      return dateString;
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
      body: Column(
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
            child: Row(
              children: [
                const Text(
                  "Filter:",
                  style: TextStyle(color: Colors.white70, fontSize: 14),
                ),
                const SizedBox(width: 12),
                ...filterOptions.map((filter) => Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: Text(filter),
                    selected: selectedFilter == filter,
                    selectedColor: warnaEmas,
                    backgroundColor: warnaKartu,
                    labelStyle: TextStyle(
                      color: selectedFilter == filter ? Colors.white : Colors.white70,
                    ),
                    onSelected: (_) => _changeFilter(filter),
                  ),
                )),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // Statistik ringkasan
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: warnaKartu,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildStatItem(
                  "Total Transaksi",
                  filteredTransactions.length.toString(),
                  Icons.receipt_long,
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: Colors.white24,
                ),
                _buildStatItem(
                  "Total Pemasukan",
                  formatRupiah(
                    filteredTransactions
                        .where((t) => t.type == 'income')
                        .fold(0.0, (sum, t) => sum + t.amount),
                  ),
                  Icons.arrow_downward,
                  isIncome: true,
                ),
                Container(
                  height: 40,
                  width: 1,
                  color: Colors.white24,
                ),
                _buildStatItem(
                  "Total Pengeluaran",
                  formatRupiah(
                    filteredTransactions
                        .where((t) => t.type == 'expense')
                        .fold(0.0, (sum, t) => sum + t.amount),
                  ),
                  Icons.arrow_upward,
                  isExpense: true,
                ),
              ],
            ),
          ),
          
          const SizedBox(height: 16),
          
          // List Transaksi
          Expanded(
            child: isLoading
                ? const Center(
                    child: CircularProgressIndicator(),
                  )
                : filteredTransactions.isEmpty
                    ? Center(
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
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: filteredTransactions.length,
                        itemBuilder: (context, index) {
                          final trx = filteredTransactions[index];
                          return _buildTransactionCard(trx);
                        },
                      ),
          ),
        ],
      ),
      
      // Bottom Navigation Bar
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: Container(
        margin: const EdgeInsets.symmetric(horizontal: 20),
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
    );
  }

  Widget _buildStatItem(String label, String value, IconData icon, {
    bool isIncome = false,
    bool isExpense = false,
  }) {
    Color valueColor = Colors.white;
    if (isIncome) valueColor = const Color(0xFF4ADE80);
    if (isExpense) valueColor = const Color(0xFFF97316);
    
    return Column(
      children: [
        Icon(icon, color: valueColor, size: 20),
        const SizedBox(height: 4),
        Text(
          value,
          style: TextStyle(
            color: valueColor,
            fontSize: 14,
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(height: 2),
        Text(
          label,
          style: const TextStyle(color: Colors.white54, fontSize: 10),
        ),
      ],
    );
  }

  Widget _buildTransactionCard(Transaction trx) {
    final isExpense = trx.type == 'expense';
    final amountColor = isExpense ? const Color(0xFFF97316) : const Color(0xFF4ADE80);
    final iconData = isExpense ? Icons.arrow_upward : Icons.arrow_downward;
    final prefix = isExpense ? "- " : "+ ";
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: warnaKartu,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          // Icon kategori
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: isExpense ? Colors.redAccent.withOpacity(0.1) : Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              _getCategoryIcon(trx.category),
              color: isExpense ? Colors.redAccent : Colors.green,
              size: 28,
            ),
          ),
          const SizedBox(width: 16),
          
          // Informasi transaksi
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trx.title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                      decoration: BoxDecoration(
                        color: warnaEmas.withOpacity(0.2),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        trx.category,
                        style: TextStyle(
                          color: warnaEmas,
                          fontSize: 10,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      formatDate(trx.date),
                      style: const TextStyle(color: Colors.white38, fontSize: 10),
                    ),
                  ],
                ),
              ],
            ),
          ),
          
          // Nominal
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$prefix${formatRupiah(trx.amount)}",
                style: TextStyle(
                  color: amountColor,
                  fontSize: 15,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              // Tombol Edit & Hapus
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () => _editTransaction(trx),
                    icon: const Icon(Icons.edit, size: 18, color: Colors.white54),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _deleteTransaction(trx),
                    icon: const Icon(Icons.delete_outline, size: 18, color: Colors.redAccent),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }

  IconData _getCategoryIcon(String category) {
    switch (category.toLowerCase()) {
      case 'makanan':
        return Icons.fastfood;
      case 'transportasi':
        return Icons.directions_car;
      case 'belanja':
        return Icons.shopping_bag;
      case 'hiburan':
        return Icons.movie;
      case 'kesehatan':
        return Icons.health_and_safety;
      case 'pendidikan':
        return Icons.school;
      case 'tagihan':
        return Icons.receipt;
      case 'gaji':
        return Icons.account_balance_wallet;
      case 'bonus':
        return Icons.card_giftcard;
      case 'transfer':
        return Icons.swap_horiz;
      case 'perawatan':
        return Icons.face;
      default:
        return Icons.receipt_long;
    }
  }
}