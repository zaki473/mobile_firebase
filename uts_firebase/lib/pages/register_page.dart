// Import library Flutter untuk membangun UI
import 'package:flutter/material.dart';
// Import AuthService buatan sendiri untuk menangani registrasi user
import '../services/auth_service.dart';
// Import FirebaseAuth untuk menangani autentikasi dari Firebase
import 'package:firebase_auth/firebase_auth.dart';

// Membuat halaman pendaftaran (RegisterPage)
class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key}); // Constructor bawaan

  @override
  State<RegisterPage> createState() => _RegisterPageState(); // Menghubungkan dengan state
}

// State dari RegisterPage (menampung logika & data dinamis)
class _RegisterPageState extends State<RegisterPage> {
  final _formKey = GlobalKey<FormState>(); // Kunci global untuk validasi form
  final _emailCtrl = TextEditingController(); // Controller untuk input email
  final _passwordCtrl = TextEditingController(); // Controller untuk input password
  final _confirmCtrl = TextEditingController(); // Controller untuk konfirmasi password
  bool _loading = false; // Penanda apakah sedang memproses registrasi

  final auth = AuthService(); // Inisialisasi AuthService

  // Fungsi untuk melakukan registrasi user
  void _register() async {
    // Validasi form (cek apakah semua field benar)
    if (!_formKey.currentState!.validate()) return;

    // Cek apakah password dan konfirmasi sama
    if (_passwordCtrl.text != _confirmCtrl.text) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Password tidak sama')));
      return;
    }

    // Aktifkan loading spinner
    setState(() => _loading = true);

    try {
      // Mencoba registrasi ke Firebase lewat AuthService
      await auth.register(_emailCtrl.text.trim(), _passwordCtrl.text.trim());

      // Pastikan widget masih aktif (mounted) sebelum lanjut
      if (!mounted) return;

      // Menampilkan pesan sukses
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Registrasi berhasil! Mengalihkan ke halaman login...')),
      );

      // Arahkan user ke halaman login setelah registrasi berhasil
      Navigator.pushReplacementNamed(context, '/login');
    } on FirebaseAuthException catch (e) {
      // Jika ada error dari Firebase (misal email sudah dipakai)
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Error: ${e.message}')),
        );
      }
    } catch (e) {
      // Menangani error umum lainnya
      if (mounted) {
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Terjadi kesalahan: $e')));
      }
    } finally {
      // Matikan loading jika proses selesai atau error
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    // Membersihkan controller dari memori agar tidak bocor (memory leak)
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context); // Ambil tema default aplikasi

    return Scaffold(
      body: Container(
        width: double.infinity, // Lebar penuh layar
        decoration: const BoxDecoration(
          // Mengatur latar belakang dengan gradasi warna
          gradient: LinearGradient(
            colors: [Color(0xFF6DD5FA), Color(0xFF2980B9)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: Center(
          // Pusatkan seluruh konten di tengah layar
          child: SingleChildScrollView(
            // Bisa di-scroll jika layar kecil
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
            child: Card(
              // Kartu putih di tengah
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20), // Sudut melengkung
              ),
              elevation: 10, // Bayangan agar terlihat mengapung
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: 24, vertical: 32),
                child: Form(
                  key: _formKey, // Gunakan form key untuk validasi
                  child: Column(
                    mainAxisSize: MainAxisSize.min, // Menyesuaikan isi
                    children: [
                      // Ikon di bagian atas form
                      const Icon(Icons.person_add_alt_1,
                          size: 80, color: Colors.blueAccent),
                      const SizedBox(height: 16),

                      // Judul halaman
                      Text(
                        "Create Account",
                        style: theme.textTheme.headlineSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: Colors.blueGrey[800],
                        ),
                      ),
                      const SizedBox(height: 8),

                      // Deskripsi singkat di bawah judul
                      Text(
                        "Daftar untuk mulai menggunakan aplikasi",
                        style: theme.textTheme.bodyMedium
                            ?.copyWith(color: Colors.grey[600]),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 32),

                      // 🔹 Input Email
                      TextFormField(
                        controller: _emailCtrl, // Hubungkan dengan controller
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.email_outlined),
                          labelText: 'Email',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100], // Warna latar input
                        ),
                        validator: (v) =>
                            v!.contains('@') ? null : 'Email tidak valid', // Validasi format email
                        keyboardType: TextInputType.emailAddress, // Keyboard khusus email
                      ),
                      const SizedBox(height: 16),

                      // 🔹 Input Password
                      TextFormField(
                        controller: _passwordCtrl,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_outline),
                          labelText: 'Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        obscureText: true, // Sembunyikan teks
                        validator: (v) => v!.length < 6
                            ? 'Password minimal 6 karakter'
                            : null, // Validasi panjang password
                      ),
                      const SizedBox(height: 16),

                      // 🔹 Input Konfirmasi Password
                      TextFormField(
                        controller: _confirmCtrl,
                        decoration: InputDecoration(
                          prefixIcon: const Icon(Icons.lock_person_outlined),
                          labelText: 'Konfirmasi Password',
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                          filled: true,
                          fillColor: Colors.grey[100],
                        ),
                        obscureText: true,
                        validator: (v) =>
                            v != _passwordCtrl.text ? 'Password tidak sama' : null, // Bandingkan dengan password
                      ),

                      const SizedBox(height: 24),

                      // 🔹 Tombol Daftar
                      _loading
                          ? const CircularProgressIndicator() // Tampilkan loading saat proses
                          : SizedBox(
                              width: double.infinity,
                              height: 50,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: const Color(0xFF2980B9), // Warna tombol
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                onPressed: _register, // Jalankan fungsi registrasi
                                child: const Text(
                                  'Daftar',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),
                      const SizedBox(height: 16),

                      // 🔹 Tombol menuju halaman login
                      TextButton(
                        onPressed: () => Navigator.pushReplacementNamed(
                            context, '/login'), // Navigasi ke login
                        child: const Text(
                          'Sudah punya akun? Login',
                          style: TextStyle(
                            color: Color(0xFF2980B9),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
