import 'package:flutter/material.dart';

class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  // kode warna standar Monivora
  var warnaBg = const Color(0xFF0A0E1A);
  var warnaKartu = const Color(0xFF1E2130);
  var warnaEmas = const Color(0xFFB88645);

  // controller buat nangkap inputan email
  TextEditingController emailCtrl = TextEditingController();
  bool isLoading = false;

  // fungsi pas tombol kirim diklik
  void kirimEmailReset() async {
    // validasi kecil-kecilan kalo email kosong
    if (emailCtrl.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Emailnya diisi dulu dong cuy!")),
      );
      return;
    }

    setState(() => isLoading = true);

    // TODO: ntar ini diganti hit API ke backend (misal pake Firebase Auth)
    // pura-puranya nunggu proses ngirim email 2 detik
    await Future.delayed(const Duration(seconds: 2));

    setState(() => isLoading = false);

    if (mounted) {
      // kasih notif sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Link reset password udah dikirim ke email kamu!"),
          backgroundColor: Colors.green,
        ),
      );
      // abis sukses, balikin user ke halaman Login
      Navigator.pop(context);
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
          "Lupa Password",
          style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Icon gembok gede biar keliatan dapet vibes keamanannya
              Icon(Icons.lock_reset_rounded, size: 100, color: warnaEmas),
              const SizedBox(height: 30),
              
              // Judul & Instruksi
              const Text(
                "Tenang, Jangan Panik!",
                style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 15),
              const Text(
                "Masukkan email yang terdaftar di akun kamu. Kami akan mengirimkan instruksi untuk mereset password.",
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white54, fontSize: 14, height: 1.5),
              ),
              const SizedBox(height: 40),

              // Form Input Email
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text("EMAIL", style: TextStyle(color: warnaEmas, fontSize: 14, letterSpacing: 1.2)),
                  const SizedBox(height: 10),
                  TextField(
                    controller: emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    style: const TextStyle(color: Colors.white, fontSize: 14),
                    decoration: InputDecoration(
                      hintText: "contoh: galuh@gmail.com",
                      hintStyle: const TextStyle(color: Colors.white24, fontSize: 14),
                      filled: true,
                      fillColor: warnaKartu,
                      prefixIcon: Icon(Icons.email_outlined, color: warnaEmas),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(15),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 50),

              // Tombol Kirim
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : kirimEmailReset,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: warnaEmas,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          height: 20, 
                          width: 20, 
                          child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2)
                        )
                      : const Text(
                          "KIRIM LINK RESET",
                          style: TextStyle(
                            color: Colors.white, 
                            fontSize: 16, 
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}