import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';
import 'export_data_page.dart';
import 'dashboard_page.dart';
import 'add_transaction_page.dart';
import 'history_page.dart';
import 'target_harian_page.dart';
import 'login_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  // Warna tema Monivora
  final Color warnaBackground = const Color(0xFF0D1229);
  final Color warnaBox = const Color(0xFF232634);
  final Color warnaEmas = const Color(0xFFB87A3A);

  // State
  bool isLoading = true;
  String userName = "";
  String userEmail = "";
  String memberSince = "";
  
  // State untuk logout
  bool isLoggingOut = false;

  @override
  void initState() {
    super.initState();
    fetchUserData();
  }

  // 🔥 AMBIL DATA USER DARI API
  Future<void> fetchUserData() async {
    setState(() {
      isLoading = true;
    });
    
    try {
      final user = await ApiService.getUser();
      final token = await ApiService.getToken();
      
      if (user != null && token != null) {
        setState(() {
          userName = user.name;
          userEmail = user.email;
          // Simulasi member since (bisa dari created_at user nanti)
          memberSince = _formatMemberSince(user.id);
          isLoading = false;
        });
      } else {
        _showError('Gagal memuat data user');
        setState(() {
          isLoading = false;
        });
      }
      
    } catch (e) {
      print('Error fetching user: $e');
      _showError('Gagal memuat data profil');
      setState(() {
        isLoading = false;
      });
    }
  }

  String _formatMemberSince(int userId) {
    // Sementara pakai dummy, nanti bisa dari field created_at user
    final currentYear = DateTime.now().year;
    return 'Bergabung sejak $currentYear';
  }

  // 🔥 LOGOUT
  Future<void> logout() async {
    setState(() {
      isLoggingOut = true;
    });
    
    try {
      await ApiService.logout();
      
      if (mounted) {
        // Hapus semua data lokal dan redirect ke login
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (context) => const LoginPage()),
          (route) => false,
        );
      }
      
    } catch (e) {
      _showError('Gagal logout: ${e.toString()}');
      setState(() {
        isLoggingOut = false;
      });
    }
  }

  // 🔥 HAPUS SEMUA DATA TRANSAKSI
  Future<void> deleteAllTransactions() async {
    setState(() {
      isLoading = true;
    });

    try {
      final result = await ApiService.deleteAllTransactions();

      if (result['success'] == true) {
        if (mounted) {
          Navigator.pop(context);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text("Semua data transaksi berhasil dihapus!"),
              backgroundColor: Colors.green,
              behavior: SnackBarBehavior.floating,
            ),
          );

          // Reset state UI ke nol agar perubahan terlihat langsung
          setState(() {
            isLoading = false;
          });

          await Future.delayed(const Duration(milliseconds: 300));
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DashboardPage()),
            );
          }
        }
      } else {
        _showError(result['message'] ?? 'Gagal menghapus data');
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

  // 🔥 KONFIRMASI HAPUS SEMUA DATA
  void alertHapusData() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          backgroundColor: warnaBox,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            "Hapus Semua Data?",
            style: TextStyle(
              color: Colors.redAccent,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            "Apakah kamu yakin ingin menghapus seluruh riwayat transaksi? "
            "Data yang dihapus tidak bisa dikembalikan lho.",
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Batal", style: TextStyle(color: Colors.white54)),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.redAccent,
              ),
              onPressed: deleteAllTransactions,
              child: const Text(
                "Ya, Hapus",
                style: TextStyle(color: Colors.white),
              ),
            ),
          ],
        );
      },
    );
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: warnaBackground,
      appBar: AppBar(
        backgroundColor: warnaBackground,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Akun",
          style: TextStyle(
            color: Colors.white,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          // Tombol logout di AppBar
          IconButton(
            onPressed: isLoggingOut ? null : logout,
            icon: isLoggingOut
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                : const Icon(Icons.logout, color: Colors.white70),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: isLoading
          ? Center(
              child: CircularProgressIndicator(
                color: warnaEmas,
              ),
            )
          : SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 30),

                  // Profile Picture
                  Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(color: warnaEmas, width: 2),
                      gradient: LinearGradient(
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                        colors: [
                          warnaEmas.withOpacity(0.3),
                          warnaEmas.withOpacity(0.1),
                        ],
                      ),
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      size: 50,
                      color: Colors.white,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Nama User
                  Text(
                    userName,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Email User
                  Text(
                    userEmail,
                    style: const TextStyle(
                      color: Colors.white54,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 8),

                  // Member Since
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: warnaEmas.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      memberSince,
                      style: TextStyle(
                        color: warnaEmas,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),

                  // Garis pemisah
                  const Divider(color: Colors.white24, thickness: 1),
                  const SizedBox(height: 30),

                  // Menu Container
                  Container(
                    margin: const EdgeInsets.symmetric(horizontal: 24),
                    padding: const EdgeInsets.symmetric(
                      vertical: 24,
                      horizontal: 20,
                    ),
                    decoration: BoxDecoration(
                      color: warnaBox,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      children: [
                        // Menu Target Harian
                        menuItem(
                          iconBunderan: Icons.track_changes,
                          textJudul: "Target Harian",
                          pasDiklik: () async {
                            final result = await Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const TargetHarianPage(),
                              ),
                            );
                            if (result == true) {
                              fetchUserData(); // Refresh data jika perlu
                            }
                          },
                        ),
                        const SizedBox(height: 24),

                        // Menu Ekspor Data
                        menuItem(
                          iconBunderan: Icons.download_outlined,
                          textJudul: "Ekspor Data",
                          pasDiklik: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const ExportDataPage(),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 24),

                        // Menu Hapus Semua Data (berbahaya)
                        menuItem(
                          iconBunderan: Icons.delete_outline,
                          textJudul: "Hapus Semua Data",
                          pasDiklik: alertHapusData,
                          isDanger: true,
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 30),
                  
                  // Versi App
                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "MONIVORA v1.0.0",
                          style: TextStyle(
                            color: Colors.white38,
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  
                  const SizedBox(height: 100), // Padding bottom
                ],
              ),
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
              color: Colors.black.withOpacity(0.5),
              blurRadius: 10,
              offset: const Offset(0, 5),
            ),
          ],
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            // Home
            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (c) => const DashboardPage()),
                );
              },
              child: Icon(Icons.home, color: Colors.white54, size: 30),
            ),
            
            // Tambah Transaksi
            GestureDetector(
              onTap: () async {
                final result = await Navigator.push(
                  context,
                  MaterialPageRoute(builder: (c) => const AddTransactionPage()),
                );
                if (result == true) {
                  // Refresh data jika perlu
                }
              },
              child: Icon(Icons.add_circle_outline, color: Colors.white54, size: 30),
            ),
            
            // Riwayat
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

  // Widget custom untuk menu item
  Widget menuItem({
    required IconData iconBunderan,
    required String textJudul,
    required VoidCallback pasDiklik,
    bool isDanger = false,
  }) {
    return GestureDetector(
      onTap: pasDiklik,
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: isDanger ? Colors.redAccent.withOpacity(0.2) : warnaEmas,
              shape: BoxShape.circle,
            ),
            child: Icon(
              iconBunderan,
              color: isDanger ? Colors.redAccent : Colors.white,
              size: 24,
            ),
          ),
          const SizedBox(width: 20),
          Expanded(
            child: Text(
              textJudul,
              style: TextStyle(
                color: isDanger ? Colors.redAccent : Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Icon(
            Icons.arrow_forward_ios,
            color: isDanger ? Colors.redAccent : Colors.white54,
            size: 14,
          ),
        ],
      ),
    );
  }
}