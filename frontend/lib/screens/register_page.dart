import 'package:flutter/material.dart';
import '../services/api_service.dart';
import 'login_page.dart';
import 'dashboard_page.dart';

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});

  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

class _RegisterPageState extends State<RegisterPage> {
  final Color warnaBg = const Color(0xFF0D1229);
  final Color warnaEmas = const Color(0xFFB87A3A);

  // Controllers untuk input form
  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController confirmPasswordController = TextEditingController();

  // State untuk visibility password
  bool obscurePassword = true;
  bool obscureConfirmPassword = true;
  
  // State loading
  bool isLoading = false;

  // Error messages
  String? nameError;
  String? emailError;
  String? passwordError;
  String? confirmPasswordError;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  // 🔥 VALIDASI FORM
  bool validateForm() {
    bool isValid = true;
    
    // Validasi nama
    if (nameController.text.trim().isEmpty) {
      setState(() {
        nameError = 'Nama tidak boleh kosong';
      });
      isValid = false;
    } else {
      setState(() {
        nameError = null;
      });
    }
    
    // Validasi email
    final email = emailController.text.trim();
    if (email.isEmpty) {
      setState(() {
        emailError = 'Email tidak boleh kosong';
      });
      isValid = false;
    } else if (!email.contains('@') || !email.contains('.')) {
      setState(() {
        emailError = 'Email tidak valid';
      });
      isValid = false;
    } else {
      setState(() {
        emailError = null;
      });
    }
    
    // Validasi password
    final password = passwordController.text;
    if (password.isEmpty) {
      setState(() {
        passwordError = 'Password tidak boleh kosong';
      });
      isValid = false;
    } else if (password.length < 6) {
      setState(() {
        passwordError = 'Password minimal 6 karakter';
      });
      isValid = false;
    } else {
      setState(() {
        passwordError = null;
      });
    }
    
    // Validasi confirm password
    final confirmPassword = confirmPasswordController.text;
    if (confirmPassword.isEmpty) {
      setState(() {
        confirmPasswordError = 'Konfirmasi password tidak boleh kosong';
      });
      isValid = false;
    } else if (confirmPassword != password) {
      setState(() {
        confirmPasswordError = 'Password tidak sama';
      });
      isValid = false;
    } else {
      setState(() {
        confirmPasswordError = null;
      });
    }
    
    return isValid;
  }

  // 🔥 FUNGSI REGISTER KE BACKEND
  Future<void> register() async {
    if (!validateForm()) return;
    
    setState(() {
      isLoading = true;
    });
    
    try {
      final response = await ApiService.register(
        name: nameController.text.trim(),
        email: emailController.text.trim(),
        password: passwordController.text,
        passwordConfirmation: confirmPasswordController.text,
      );
      
      if (response['success'] == true) {
        // Registrasi berhasil, langsung login otomatis
        final loginResponse = await ApiService.login(
          emailController.text.trim(),
          passwordController.text,
        );
        
        if (loginResponse['success'] == true) {
          // Login berhasil, arahkan ke dashboard
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Registrasi berhasil! Selamat datang di MONIVORA'),
                backgroundColor: Colors.green,
                behavior: SnackBarBehavior.floating,
              ),
            );
            
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const DashboardPage()),
            );
          }
        } else {
          // Registrasi berhasil tapi login gagal (harusnya jarang terjadi)
          if (mounted) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => const LoginPage()),
            );
          }
        }
      } else {
        // Tampilkan error dari server
        String errorMessage = response['message'] ?? 'Registrasi gagal';
        if (response['errors'] != null) {
          final errors = response['errors'];
          if (errors['email'] != null) {
            errorMessage = errors['email'][0];
          } else if (errors['name'] != null) {
            errorMessage = errors['name'][0];
          }
        }
        
        _showError(errorMessage);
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
      backgroundColor: warnaBg,
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 40),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 20),
              
              // Logo / Title
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  color: warnaEmas.withOpacity(0.1),
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.person_add_alt_rounded,
                  size: 40,
                  color: Colors.white,
                ),
              ),
              const SizedBox(height: 20),
              
              Text(
                "BUAT AKUN",
                style: TextStyle(
                  color: warnaEmas,
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 2,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                "Mulai kelola keuanganmu",
                style: TextStyle(
                  color: Colors.white54,
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 50),

              // Input Nama
              _buildInputField(
                label: "NAMA LENGKAP",
                hint: "Masukkan nama lengkap",
                controller: nameController,
                errorText: nameError,
              ),
              const SizedBox(height: 24),
              
              // Input Email
              _buildInputField(
                label: "EMAIL",
                hint: "contoh@email.com",
                controller: emailController,
                errorText: emailError,
                keyboardType: TextInputType.emailAddress,
              ),
              const SizedBox(height: 24),
              
              // Input Password
              _buildInputField(
                label: "PASSWORD",
                hint: "Minimal 6 karakter",
                controller: passwordController,
                obscureText: obscurePassword,
                errorText: passwordError,
                suffixIcon: IconButton(
                  icon: Icon(
                    obscurePassword ? Icons.visibility_off : Icons.visibility,
                    color: warnaEmas,
                  ),
                  onPressed: () {
                    setState(() {
                      obscurePassword = !obscurePassword;
                    });
                  },
                ),
              ),
              const SizedBox(height: 24),
              
              // Input Confirm Password
              _buildInputField(
                label: "KONFIRMASI PASSWORD",
                hint: "Ketik ulang password",
                controller: confirmPasswordController,
                obscureText: obscureConfirmPassword,
                errorText: confirmPasswordError,
                suffixIcon: IconButton(
                  icon: Icon(
                    obscureConfirmPassword ? Icons.visibility_off : Icons.visibility,
                    color: warnaEmas,
                  ),
                  onPressed: () {
                    setState(() {
                      obscureConfirmPassword = !obscureConfirmPassword;
                    });
                  },
                ),
              ),
              
              const SizedBox(height: 50),

              // Tombol Registrasi
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: isLoading ? null : register,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: warnaEmas,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(30),
                    ),
                  ),
                  child: isLoading
                      ? const SizedBox(
                          width: 24,
                          height: 24,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : const Text(
                          "DAFTAR SEKARANG",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.5,
                          ),
                        ),
                ),
              ),
              
              const SizedBox(height: 20),

              // Link ke Login
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    "Sudah punya akun? ",
                    style: TextStyle(color: Colors.white54, fontSize: 12),
                  ),
                  GestureDetector(
                    onTap: () {
                      Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(builder: (context) => const LoginPage()),
                      );
                    },
                    child: Text(
                      "MASUK",
                      style: TextStyle(
                        color: warnaEmas,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
              
              const SizedBox(height: 30),
              
              // Terms & Conditions
              Text(
                "Dengan mendaftar, Anda menyetujui Syarat & Ketentuan",
                style: TextStyle(color: Colors.white24, fontSize: 10),
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildInputField({
    required String label,
    required String hint,
    required TextEditingController controller,
    bool obscureText = false,
    Widget? suffixIcon,
    TextInputType keyboardType = TextInputType.text,
    String? errorText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: warnaEmas,
            fontSize: 13,
            fontWeight: FontWeight.w500,
            letterSpacing: 1,
          ),
        ),
        const SizedBox(height: 8),
        TextField(
          controller: controller,
          obscureText: obscureText,
          keyboardType: keyboardType,
          style: const TextStyle(color: Colors.white, fontSize: 14),
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: const TextStyle(color: Colors.white38, fontSize: 14),
            errorText: errorText,
            errorStyle: const TextStyle(color: Colors.redAccent, fontSize: 11),
            filled: true,
            fillColor: const Color(0xFF1E1E2E),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 14,
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide.none,
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(12),
              borderSide: BorderSide(color: warnaEmas, width: 1),
            ),
            suffixIcon: suffixIcon,
          ),
        ),
      ],
    );
  }
}