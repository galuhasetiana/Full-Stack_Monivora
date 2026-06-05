import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';  // ← IMPOR API SERVICE

class ExportDataPage extends StatefulWidget {
  const ExportDataPage({super.key});

  @override
  State<ExportDataPage> createState() => _ExportDataPageState();
}

class _ExportDataPageState extends State<ExportDataPage> {
  // Warna tema Monivora
  final Color bgDark = const Color(0xFF0D1229);
  final Color cardBg = const Color(0xFF232634);
  final Color primaryGold = const Color(0xFFB87A3A);

  // State untuk tanggal
  DateTime tglMulai = DateTime.now();
  DateTime tglSelesai = DateTime.now();
  
  // State loading
  bool isLoadingPdf = false;
  bool isLoadingExcel = false;

  @override
  void initState() {
    super.initState();
    // Set default tanggal: 1 bulan terakhir
    tglSelesai = DateTime.now();
    tglMulai = DateTime(tglSelesai.year, tglSelesai.month - 1, tglSelesai.day);
  }

  // 🔥 FUNGSI PILIH TANGGAL
  Future<void> pilihTanggal(BuildContext context, bool isMulai) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isMulai ? tglMulai : tglSelesai,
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
        if (isMulai) {
          tglMulai = picked;
        } else {
          tglSelesai = picked;
        }
      });
    }
  }

  // 🔥 VALIDASI TANGGAL
  bool isValidDateRange() {
    if (tglMulai.isAfter(tglSelesai)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal mulai tidak boleh lebih dari tanggal selesai!'),
          backgroundColor: Colors.redAccent,
          behavior: SnackBarBehavior.floating,
        ),
      );
      return false;
    }
    return true;
  }

  // 🔥 FORMAT TANGGAL UNTUK API
  String formatDateForApi(DateTime date) {
    return DateFormat('yyyy-MM-dd').format(date);
  }

  // 🔥 FORMAT TANGGAL UNTUK NAMA FILE
  String formatDateForFilename(DateTime date) {
    return DateFormat('yyyyMMdd').format(date);
  }

  // 🔥 EKSPOR PDF (PANGGIL API BACKEND)
  Future<void> exportToPdf() async {
    if (!isValidDateRange()) return;
    
    setState(() {
      isLoadingPdf = true;
    });

    try {
      final token = await ApiService.getToken();
      if (token == null) {
        _showError('Silakan login kembali');
        return;
      }

      // Panggil API export PDF
      final response = await ApiService.exportPdf(
        startDate: formatDateForApi(tglMulai),
        endDate: formatDateForApi(tglSelesai),
      );

      if (response != null) {
        _showSuccess('PDF berhasil diunduh! File tersimpan di folder Download');
      } else {
        _showError('Gagal mengekspor PDF');
      }
      
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingPdf = false;
        });
      }
    }
  }

  // 🔥 EKSPOR EXCEL (PANGGIL API BACKEND)
  Future<void> exportToExcel() async {
    if (!isValidDateRange()) return;
    
    setState(() {
      isLoadingExcel = true;
    });

    try {
      final token = await ApiService.getToken();
      if (token == null) {
        _showError('Silakan login kembali');
        return;
      }

      // Panggil API export Excel
      final response = await ApiService.exportExcel(
        startDate: formatDateForApi(tglMulai),
        endDate: formatDateForApi(tglSelesai),
      );

      if (response != null) {
        _showSuccess('Excel berhasil diunduh! File tersimpan di folder Download');
      } else {
        _showError('Gagal mengekspor Excel');
      }
      
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingExcel = false;
        });
      }
    }
  }

  // 🔥 EKSPOR CSV (ALTERNATIF)
  Future<void> exportToCsv() async {
    if (!isValidDateRange()) return;
    
    setState(() {
      isLoadingPdf = true; // reuse loading state
    });

    try {
      final token = await ApiService.getToken();
      if (token == null) {
        _showError('Silakan login kembali');
        return;
      }

      // Panggil API export CSV
      final response = await ApiService.exportCsv(
        startDate: formatDateForApi(tglMulai),
        endDate: formatDateForApi(tglSelesai),
      );

      if (response != null) {
        _showSuccess('CSV berhasil diunduh!');
      } else {
        _showError('Gagal mengekspor CSV');
      }
      
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      if (mounted) {
        setState(() {
          isLoadingPdf = false;
        });
      }
    }
  }

  void _showSuccess(String message) {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor: Colors.green,
          behavior: SnackBarBehavior.floating,
          duration: const Duration(seconds: 3),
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: bgDark,
      appBar: AppBar(
        backgroundColor: bgDark,
        elevation: 0,
        centerTitle: true,
        iconTheme: const IconThemeData(color: Colors.white),
        title: const Text(
          "Ekspor Data",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 10),
            
            // Informasi rentang waktu
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: primaryGold.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: primaryGold.withOpacity(0.3)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info_outline, color: primaryGold, size: 20),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "Pilih rentang waktu transaksi yang ingin diekspor",
                      style: TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),
            
            // Tombol Pilih Tanggal Mulai
            _buildDatePicker(
              label: "Tanggal Mulai",
              date: tglMulai,
              onTap: () => pilihTanggal(context, true),
              icon: Icons.calendar_today,
            ),
            
            const SizedBox(height: 16),

            // Tombol Pilih Tanggal Selesai
            _buildDatePicker(
              label: "Tanggal Selesai",
              date: tglSelesai,
              onTap: () => pilihTanggal(context, false),
              icon: Icons.calendar_today,
            ),
            
            const SizedBox(height: 40),

            // Statistik rentang waktu
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: cardBg,
                borderRadius: BorderRadius.circular(15),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    "Rentang Waktu",
                    style: TextStyle(color: Colors.white70, fontSize: 14),
                  ),
                  Text(
                    "${DateFormat('d MMM yyyy').format(tglMulai)} - ${DateFormat('d MMM yyyy').format(tglSelesai)}",
                    style: const TextStyle(color: Colors.white, fontSize: 14, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
            
            const SizedBox(height: 30),

            // Tombol Ekspor
            const Text(
              "Pilih Format Ekspor",
              style: TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 16),
            
            // 2 tombol utama (PDF & Excel)
            Row(
              children: [
                Expanded(
                  child: _buildExportButton(
                    title: "PDF",
                    icon: Icons.picture_as_pdf,
                    color: Colors.redAccent,
                    isLoading: isLoadingPdf,
                    onTap: exportToPdf,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _buildExportButton(
                    title: "Excel",
                    icon: Icons.table_chart,
                    color: Colors.green,
                    isLoading: isLoadingExcel,
                    onTap: exportToExcel,
                  ),
                ),
              ],
            ),
            
            const SizedBox(height: 16),
            
            // Tombol CSV (opsional)
            _buildExportButton(
              title: "CSV",
              icon: Icons.file_copy,
              color: Colors.blue,
              isLoading: isLoadingPdf, // reuse
              onTap: exportToCsv,
              isFullWidth: true,
            ),
            
            const SizedBox(height: 30),
            
            // Catatan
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
                      "File akan tersimpan di folder Download HP Anda",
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

  // Widget Date Picker
  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
    required IconData icon,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 18),
        decoration: BoxDecoration(
          color: cardBg,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.white10),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Icon(icon, color: primaryGold, size: 20),
                const SizedBox(width: 12),
                Text(
                  label,
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
                ),
              ],
            ),
            Row(
              children: [
                Text(
                  DateFormat('dd MMM yyyy', 'id_ID').format(date),
                  style: const TextStyle(color: Colors.white54, fontSize: 14),
                ),
                const SizedBox(width: 8),
                Icon(Icons.arrow_forward_ios, color: primaryGold, size: 14),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Widget Export Button
  Widget _buildExportButton({
    required String title,
    required IconData icon,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
    bool isFullWidth = false,
  }) {
    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      child: ElevatedButton.icon(
        onPressed: isLoading ? null : onTap,
        icon: isLoading
            ? SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Icon(icon, color: Colors.white, size: 20),
        label: Text(
          isLoading ? "Memproses..." : "Ekspor $title",
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
          ),
        ),
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          minimumSize: isFullWidth ? const Size(double.infinity, 50) : null,
        ),
      ),
    );
  }
}