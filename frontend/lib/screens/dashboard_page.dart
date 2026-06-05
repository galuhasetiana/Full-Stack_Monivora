import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import '../models/transaction.dart';
import 'add_transaction_page.dart';
import 'edit_transaction_page.dart';
import 'history_page.dart';
import 'profile_page.dart';
import 'notification_page.dart';

class DashboardPage extends StatefulWidget {
  const DashboardPage({super.key});

  @override
  State<DashboardPage> createState() => _DashboardPageState();
}

class _DashboardPageState extends State<DashboardPage> {
  // Warna tema Monivora
  final Color bg = const Color(0xFF0D1229);
  final Color cardBg = const Color(0xFF232634);
  final Color primaryGold = const Color(0xFFB87A3A);

  // State
  bool isLoading = true;
  String userName = "";
  
  // Data keuangan
  double totalBalance = 0;
  double totalIncome = 0;
  double totalExpense = 0;
  double dailyTarget = 0.45;
  double todayExpense = 0;
  
  // List transaksi
  List<Transaction> transactions = [];

  @override
  void initState() {
    super.initState();
    fetchDashboardData();
  }

  // 🔥 AMBIL DATA DARI API
  Future<void> fetchDashboardData() async {
    setState(() {
      isLoading = true;
    });
    
    try {
      // Ambil data user dari local storage
      final user = await ApiService.getUser();
      
      // Ambil data dashboard dari API
      final dashboard = await ApiService.getDashboard();
      
      // Ambil semua transaksi dari API
      final allTransactions = await ApiService.getTransactions();
      
      // Ambil target harian
      final budgetResponse = await ApiService.getDailyBudget();
      
      setState(() {
        if (user != null) {
          userName = user.name;
        }
        
        if (dashboard['success'] == true) {
          totalIncome = dashboard['data']['total_income']?.toDouble() ?? 0;
          totalExpense = dashboard['data']['total_expense']?.toDouble() ?? 0;
          totalBalance = totalIncome - totalExpense;
        }
        
        // Update target harian
        if (budgetResponse['success'] == true) {
          final budgetData = budgetResponse['data'];
          final target = budgetData['amount']?.toDouble() ?? 0;
          todayExpense = budgetData['today_expense']?.toDouble() ?? 0;
          if (target > 0) {
            dailyTarget = (todayExpense / target).clamp(0.0, 1.0);
          } else {
            dailyTarget = 0.0;
          }
        }
        
        // Ambil 5 transaksi terbaru
        transactions = allTransactions.take(5).toList();
        
        isLoading = false;
      });
      
    } catch (e) {
      print('Error fetching dashboard: $e');
      setState(() {
        isLoading = false;
      });
      
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Gagal memuat data. Periksa koneksi ke server.'),
            backgroundColor: Colors.redAccent,
          ),
        );
      }
    }
  }

  // 🔥 REFRESH DATA
  Future<void> _refreshData() async {
    await fetchDashboardData();
  }

  // 🔥 FORMAT RUPIAH
  String formatRupiah(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  // 🔥 FORMAT TANGGAL (dari String API ke "16 Apr 2026")
  String formatDate(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  // 🔥 KONFIRMASI HAUS TRANSAKSI
  void _showDeleteConfirmation(Transaction trx) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: cardBg,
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
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
              ),
              onPressed: () async {
                Navigator.pop(context);
                
                final result = await ApiService.deleteTransaction(trx.id);
                
                if (result['success'] == true) {
                  await _refreshData();
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text("${trx.title} berhasil dihapus"),
                        backgroundColor: Colors.green,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                } else {
                  if (mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(result['message'] ?? 'Gagal menghapus transaksi'),
                        backgroundColor: Colors.redAccent,
                        behavior: SnackBarBehavior.floating,
                      ),
                    );
                  }
                }
              },
              child: const Text("Hapus", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bg,
      extendBody: true,
      body: SafeArea(
        bottom: false,
        child: RefreshIndicator(
          onRefresh: _refreshData,
          color: primaryGold,
          child: isLoading
              ? Center(
                  child: CircularProgressIndicator(
                    color: primaryGold,
                  ),
                )
              : SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 20, 20, 120),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // ========== HEADER ==========
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                "Selamat Datang,",
                                style: TextStyle(
                                  color: Colors.white70,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                "Hi, $userName",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Row(
                            children: [
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const NotificationPage(),
                                    ),
                                  );
                                },
                                child: _buildCircleIcon(Icons.notifications_none),
                              ),
                              const SizedBox(width: 12),
                              GestureDetector(
                                onTap: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const ProfilePage(),
                                    ),
                                  );
                                },
                                child: _buildCircleIcon(Icons.person_outline),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),

                      // ========== KARTU SALDO ==========
                      Container(
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            const Text(
                              "Total Saldo",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 14,
                              ),
                            ),
                            const SizedBox(height: 8),
                            Text(
                              formatRupiah(totalBalance),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 28,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 20),
                            Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Pemasukan",
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        formatRupiah(totalIncome),
                                        style: const TextStyle(
                                          color: Color(0xFF4ADE80),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                Container(
                                  height: 40,
                                  width: 1,
                                  color: Colors.white24,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      const Text(
                                        "Pengeluaran",
                                        style: TextStyle(
                                          color: Colors.white70,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        "- ${formatRupiah(totalExpense)}",
                                        style: const TextStyle(
                                          color: Color(0xFFF97316),
                                          fontSize: 16,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),
                      
                      const Divider(color: Colors.white24),
                      const SizedBox(height: 20),

                      // ========== AKTIVITAS HARI INI ==========
                      const Text(
                        "Aktivitas Hari Ini",
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(24),
                        decoration: BoxDecoration(
                          color: cardBg,
                          borderRadius: BorderRadius.circular(20),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.3),
                              blurRadius: 10,
                              offset: const Offset(0, 5),
                            ),
                          ],
                        ),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 140,
                              width: 140,
                              child: Stack(
                                fit: StackFit.expand,
                                children: [
                                  CircularProgressIndicator(
                                    value: dailyTarget,
                                    strokeWidth: 12,
                                    backgroundColor: Colors.white24,
                                    valueColor: AlwaysStoppedAnimation<Color>(primaryGold),
                                  ),
                                  Center(
                                    child: Text(
                                      "${(dailyTarget * 100).toInt()}%",
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 20,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            Text(
                              "Pengeluaran hari ini: ${formatRupiah(todayExpense)}",
                              style: const TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 30),

                      // ========== TRANSAKSI TERBARU ==========
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Text(
                            "Transaksi Terbaru",
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          TextButton(
                            onPressed: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const HistoryPage(),
                                ),
                              );
                            },
                            child: const Text(
                              "Lihat Semua",
                              style: TextStyle(color: Color(0xFFB87A3A)),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),

                      // List Transaksi
                      if (transactions.isEmpty)
                        const Padding(
                          padding: EdgeInsets.all(40),
                          child: Center(
                            child: Text(
                              "Belum ada transaksi.\nYuk tambah transaksi!",
                              textAlign: TextAlign.center,
                              style: TextStyle(color: Colors.white54),
                            ),
                          ),
                        )
                      else
                        ...transactions.map((trx) => _buildTransactionCard(trx)),
                    ],
                  ),
                ),
        ),
      ),
      
      // ========== BOTTOM NAVIGATION BAR ==========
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
            Icon(
              Icons.home,
              color: primaryGold,
              size: 30,
            ),
            GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const AddTransactionPage(),
                  ),
                );
                if (result == true) {
                  _refreshData();
                }
              },
              child: Icon(
                Icons.add_circle_outline,
                color: primaryGold,
                size: 30,
              ),
            ),
            GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const HistoryPage(),
                  ),
                );
                if (result == true) {
                  _refreshData();
                }
              },
              child: Icon(
                Icons.swap_horiz,
                color: primaryGold,
                size: 30,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ========== WIDGET HELPER ==========
  
  Widget _buildCircleIcon(IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: Colors.white54),
      ),
      child: Icon(icon, color: Colors.white, size: 20),
    );
  }

  Widget _buildTransactionCard(Transaction trx) {
    final isExpense = trx.type == 'expense';
    final amountColor = isExpense ? const Color(0xFFF97316) : const Color(0xFF4ADE80);
    final iconData = isExpense ? Icons.arrow_upward : Icons.arrow_downward;
    final iconColor = isExpense ? primaryGold : const Color(0xFF4ADE80);
    final prefix = isExpense ? "- " : "+ ";
    
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: cardBg,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.2),
            blurRadius: 5,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: iconColor.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(iconData, color: iconColor, size: 24),
          ),
          const SizedBox(width: 16),
          
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  trx.category,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  trx.title,
                  style: const TextStyle(
                    color: Colors.white70,
                    fontSize: 12,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                const SizedBox(height: 4),
                Text(
                  formatDate(trx.date),
                  style: const TextStyle(
                    color: Colors.white38,
                    fontSize: 10,
                  ),
                ),
              ],
            ),
          ),
          
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                "$prefix${formatRupiah(trx.amount)}",
                style: TextStyle(
                  color: amountColor,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 4),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    onPressed: () async {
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
                        _refreshData();
                      }
                    },
                    icon: const Icon(Icons.edit, size: 18, color: Colors.white54),
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(),
                  ),
                  const SizedBox(width: 12),
                  IconButton(
                    onPressed: () => _showDeleteConfirmation(trx),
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
}