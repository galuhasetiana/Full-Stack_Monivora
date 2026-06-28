import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/api_service.dart';

class ExportDataPage extends StatefulWidget {
  const ExportDataPage({super.key});

  @override
  State<ExportDataPage> createState() => _ExportDataPageState();
}

class _ExportDataPageState extends State<ExportDataPage> {
  final Color bgDark = const Color(0xFF0D1229);
  final Color cardBg = const Color(0xFF232634);
  final Color primaryGold = const Color(0xFFB87A3A);

  // ← PASTIKAN TIPE DATANYA DateTime
  DateTime tglMulai = DateTime.now();
  DateTime tglSelesai = DateTime.now();
  
  bool isLoadingPdf = false;
  bool isLoadingExcel = false;

  @override
  void initState() {
    super.initState();
    // Set default: 1 bulan terakhir
    tglSelesai = DateTime.now();
    tglMulai = DateTime(tglSelesai.year, tglSelesai.month - 1, tglSelesai.day);
  }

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

  bool isValidDateRange() {
    if (tglMulai.isAfter(tglSelesai)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Tanggal mulai tidak boleh lebih dari tanggal selesai!'),
          backgroundColor: Colors.redAccent,
        ),
      );
      return false;
    }
    return true;
  }

  // 🔥 EKSPOR PDF
  Future<void> exportToPdf() async {
    if (!isValidDateRange()) return;
    
    setState(() => isLoadingPdf = true);

    try {
      // ✅ LANGSUNG KIRIM DateTime
      final result = await ApiService.exportPdf(
        startDate: tglMulai,
        endDate: tglSelesai,
      );

      if (result != null) {
        _showSuccess('PDF berhasil diekspor!');
      } else {
        _showError('Gagal mengekspor PDF');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      setState(() => isLoadingPdf = false);
    }
  }

  // 🔥 EKSPOR EXCEL
  Future<void> exportToExcel() async {
    if (!isValidDateRange()) return;
    
    setState(() => isLoadingExcel = true);

    try {
      // ✅ LANGSUNG KIRIM DateTime
      final result = await ApiService.exportExcel(
        startDate: tglMulai,
        endDate: tglSelesai,
      );

      if (result != null) {
        _showSuccess('Excel berhasil diekspor!');
      } else {
        _showError('Gagal mengekspor Excel');
      }
    } catch (e) {
      _showError('Error: ${e.toString()}');
    } finally {
      setState(() => isLoadingExcel = false);
    }
  }

  void _showSuccess(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.redAccent,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String formatDateForDisplay(DateTime date) {
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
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
            
            // Informasi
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
            ),
            
            const SizedBox(height: 16),
            
            // Tombol Pilih Tanggal Selesai
            _buildDatePicker(
              label: "Tanggal Selesai",
              date: tglSelesai,
              onTap: () => pilihTanggal(context, false),
            ),
            
            const SizedBox(height: 40),

            // Tombol Ekspor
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
          ],
        ),
      ),
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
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
            Text(
              label,
              style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w500),
            ),
            Row(
              children: [
                Text(
                  formatDateForDisplay(date),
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

  Widget _buildExportButton({
    required String title,
    required IconData icon,
    required Color color,
    required bool isLoading,
    required VoidCallback onTap,
  }) {
    return ElevatedButton.icon(
      onPressed: isLoading ? null : onTap,
      icon: isLoading
          ? const SizedBox(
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
          fontSize: 14,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        padding: const EdgeInsets.symmetric(vertical: 14),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }
}