import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'dashboard_page.dart';
import 'add_transaction_page.dart';
import 'history_page.dart';

class NotificationPage extends StatefulWidget {
  const NotificationPage({super.key});

  @override
  State<NotificationPage> createState() => _NotificationPageState();
}

class _NotificationPageState extends State<NotificationPage> {
  final Color warnaBg = const Color(0xFF0D1229);
  final Color warnaKartu = const Color(0xFF232634);
  final Color warnaEmas = const Color(0xFFB87A3A);

  // Data notifikasi (nanti dari API)
  List<Map<String, dynamic>> notifications = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchNotifications();
  }

  // 🔥 AMBIL NOTIFIKASI DARI API (nanti diimplementasikan)
  Future<void> fetchNotifications() async {
    setState(() {
      isLoading = true;
    });
    
    // Simulasi loading
    await Future.delayed(const Duration(milliseconds: 800));
    
    // Data dummy untuk preview (nanti ganti dengan API)
    setState(() {
      notifications = [
        {
          'id': 1,
          'title': 'Target Harian Tercapai!',
          'message': 'Selamat! Anda berhasil mencapai target pengeluaran hari ini.',
          'type': 'success',
          'isRead': false,
          'createdAt': DateTime.now().subtract(const Duration(hours: 1)),
        },
        {
          'id': 2,
          'title': 'AI Mendeteksi Kategori Baru',
          'message': 'Transaksi "Beli Kopi" dikategorikan sebagai "Makanan" oleh AI.',
          'type': 'info',
          'isRead': false,
          'createdAt': DateTime.now().subtract(const Duration(hours: 3)),
        },
        {
          'id': 3,
          'title': 'Pengingat Anggaran',
          'message': 'Pengeluaran Anda sudah mencapai 80% dari anggaran bulanan.',
          'type': 'warning',
          'isRead': true,
          'createdAt': DateTime.now().subtract(const Duration(days: 1)),
        },
        {
          'id': 4,
          'title': 'Laporan Bulanan Siap',
          'message': 'Laporan keuangan bulan April 2026 sudah tersedia.',
          'type': 'info',
          'isRead': true,
          'createdAt': DateTime.now().subtract(const Duration(days: 2)),
        },
        {
          'id': 5,
          'title': 'Selamat Datang di MONIVORA!',
          'message': 'Terima kasih telah menggunakan MONIVORA. Kelola keuanganmu lebih mudah!',
          'type': 'success',
          'isRead': true,
          'createdAt': DateTime.now().subtract(const Duration(days: 3)),
        },
      ];
      isLoading = false;
    });
  }

  // 🔥 TANDAI SEMUA SUDAH DIBACA
  Future<void> markAllAsRead() async {
    setState(() {
      for (var i = 0; i < notifications.length; i++) {
        notifications[i]['isRead'] = true;
      }
    });
    
    // TODO: Panggil API mark all as read
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Semua notifikasi ditandai sudah dibaca'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // 🔥 HAPUS NOTIFIKASI
  Future<void> deleteNotification(int id) async {
    setState(() {
      notifications.removeWhere((n) => n['id'] == id);
    });
    
    // TODO: Panggil API delete notification
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Notifikasi dihapus'),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String formatDate(DateTime date) {
    final now = DateTime.now();
    final difference = now.difference(date);
    
    if (difference.inDays > 0) {
      return DateFormat('dd MMM yyyy', 'id_ID').format(date);
    } else if (difference.inHours > 0) {
      return '${difference.inHours} jam yang lalu';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes} menit yang lalu';
    } else {
      return 'Baru saja';
    }
  }

  Color getTypeColor(String type) {
    switch (type) {
      case 'success':
        return Colors.green;
      case 'warning':
        return Colors.orange;
      case 'error':
        return Colors.red;
      default:
        return warnaEmas;
    }
  }

  IconData getTypeIcon(String type) {
    switch (type) {
      case 'success':
        return Icons.check_circle_outline;
      case 'warning':
        return Icons.warning_amber_outlined;
      case 'error':
        return Icons.error_outline;
      default:
        return Icons.notifications_none;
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
          "Notifikasi",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
        actions: [
          if (notifications.isNotEmpty && !isLoading)
            TextButton(
              onPressed: markAllAsRead,
              child: Text(
                "Tandai semua",
                style: TextStyle(color: warnaEmas, fontSize: 12),
              ),
            ),
        ],
      ),
      body: isLoading
          ? const Center(
              child: CircularProgressIndicator(),
            )
          : notifications.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.notifications_none,
                        size: 64,
                        color: Colors.white38,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        "Belum ada notifikasi",
                        style: TextStyle(color: Colors.white54, fontSize: 14),
                      ),
                    ],
                  ),
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: notifications.length,
                  separatorBuilder: (context, index) => const SizedBox(height: 12),
                  itemBuilder: (context, index) {
                    final notif = notifications[index];
                    return _buildNotificationCard(notif);
                  },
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
                  // Refresh data if needed
                }
              },
              child: Icon(Icons.add_circle_outline, color: Colors.white54, size: 30),
            ),
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const HistoryPage()),
                );
              },
              child: Icon(Icons.swap_horiz, color: Colors.white54, size: 30),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNotificationCard(Map<String, dynamic> notif) {
    final isRead = notif['isRead'] == true;
    final typeColor = getTypeColor(notif['type']);
    final typeIcon = getTypeIcon(notif['type']);
    
    return Dismissible(
      key: Key(notif['id'].toString()),
      direction: DismissDirection.endToStart,
      background: Container(
        margin: const EdgeInsets.only(bottom: 12),
        decoration: BoxDecoration(
          color: Colors.redAccent,
          borderRadius: BorderRadius.circular(16),
        ),
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 20),
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      onDismissed: (_) => deleteNotification(notif['id']),
      child: GestureDetector(
        onTap: () {
          if (!isRead) {
            setState(() {
              notif['isRead'] = true;
            });
            // TODO: Panggil API mark as read
          }
        },
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: warnaKartu,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: isRead ? Colors.transparent : warnaEmas.withOpacity(0.5),
              width: 1,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon notifikasi
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: typeColor.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  typeIcon,
                  color: typeColor,
                  size: 28,
                ),
              ),
              const SizedBox(width: 16),
              
              // Konten
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            notif['title'],
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                              fontWeight: isRead ? FontWeight.normal : FontWeight.bold,
                            ),
                          ),
                        ),
                        if (!isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: const BoxDecoration(
                              color: Colors.blue,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      notif['message'],
                      style: TextStyle(
                        color: Colors.white70,
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      formatDate(notif['createdAt']),
                      style: TextStyle(
                        color: Colors.white38,
                        fontSize: 10,
                      ),
                    ),
                  ],
                ),
              ),
              
              // Tombol hapus
              IconButton(
                onPressed: () => deleteNotification(notif['id']),
                icon: Icon(
                  Icons.close,
                  color: Colors.white38,
                  size: 18,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}