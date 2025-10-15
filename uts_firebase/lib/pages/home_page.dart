// Mengimpor package Flutter untuk membuat UI
import 'package:flutter/material.dart';
// Mengimpor layanan autentikasi buatan sendiri dari folder services
import '../services/auth_service.dart';
// Mengimpor package Cloud Firestore untuk akses database
import 'package:cloud_firestore/cloud_firestore.dart';

// Mendefinisikan widget HomePage yang bersifat Stateful (punya state)
class HomePage extends StatefulWidget {
  const HomePage({super.key}); // Constructor default

  @override
  State<HomePage> createState() => _HomePageState(); // Membuat state untuk widget ini
}

// Kelas state untuk mengatur logika dan tampilan halaman
class _HomePageState extends State<HomePage> {
  final auth = AuthService(); // Inisialisasi AuthService untuk login/logout
  final firestore = FirebaseFirestore.instance; // Inisialisasi koneksi ke Firestore

  @override
  Widget build(BuildContext context) {
    final user = auth.currentUser; // Mengambil user yang sedang login

    // Scaffold: struktur dasar halaman (app bar, body, dll)
    return Scaffold(
      body: Container(
        width: double.infinity, // Lebar penuh layar
        decoration: const BoxDecoration(
          // Mengatur background dengan gradasi warna
          gradient: LinearGradient(
            colors: [Color(0xFF6DD5FA), Color(0xFF2980B9)], // Warna gradasi
            begin: Alignment.topCenter, // Gradasi mulai dari atas
            end: Alignment.bottomCenter, // Berakhir di bawah
          ),
        ),
        child: SafeArea(
          // SafeArea agar tidak tertutup notch/status bar
          child: Padding(
            padding: const EdgeInsets.all(24), // Jarak tepi layar 24 pixel
            // FutureBuilder menunggu hasil data dari Firestore
            child: FutureBuilder<DocumentSnapshot>(
              // Mengambil dokumen user berdasarkan UID
              future: firestore.collection('users').doc(user!.uid).get(),
              builder: (context, snapshot) {
                // Jika data belum siap, tampilkan loading
                if (!snapshot.hasData) {
                  return const Center(
                    child: CircularProgressIndicator(color: Colors.white),
                  );
                }

                // Jika data sudah ada, ambil isi dokumennya
                final data = snapshot.data!.data() as Map<String, dynamic>?;
                final email = data?['email'] ?? 'User'; // Ambil email dari data

                // Tampilan utama setelah data berhasil diambil
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.center, // Pusatkan isi
                  children: [
                    // 🔹 Bagian Header (judul dan tombol logout)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween, // Jarak antara kiri-kanan
                      children: [
                        const Text(
                          "Home Page", // Judul halaman
                          style: TextStyle(
                            fontSize: 22, // Ukuran teks
                            fontWeight: FontWeight.bold, // Teks tebal
                            color: Colors.white, // Warna putih
                          ),
                        ),
                        // Tombol logout di kanan atas
                        IconButton(
                          icon: const Icon(Icons.logout, color: Colors.white),
                          onPressed: () async {
                            await auth.logout(); // Proses logout user
                            if (mounted) {
                              // Setelah logout, pindah ke halaman login
                              Navigator.pushNamedAndRemoveUntil(
                                  context, '/login', (route) => false);
                            }
                          },
                        )
                      ],
                    ),

                    const SizedBox(height: 50), // Spasi antar elemen

                    // 🔹 Kartu informasi user
                    Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(20), // Sudut melengkung
                      ),
                      elevation: 12, // Bayangan (efek 3D)
                      color: Colors.white, // Warna dasar putih
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24, vertical: 32), // Padding dalam kartu
                        child: Column(
                          mainAxisSize: MainAxisSize.min, // Ukuran menyesuaikan isi
                          children: [
                            // Gambar avatar user
                            const CircleAvatar(
                              radius: 45, // Ukuran lingkaran
                              backgroundColor: Color(0xFF2980B9), // Warna biru
                              child: Icon(
                                Icons.person, // Ikon orang
                                size: 50, // Ukuran ikon
                                color: Colors.white, // Warna ikon
                              ),
                            ),
                            const SizedBox(height: 20), // Spasi

                            // Teks sambutan
                            const Text(
                              "Selamat Datang 👋", // Teks sapaan
                              style: TextStyle(
                                fontSize: 20, // Ukuran teks
                                fontWeight: FontWeight.w600, // Tebal sedang
                                color: Colors.black87, // Warna teks
                              ),
                            ),
                            const SizedBox(height: 8), // Spasi

                            // Menampilkan email user
                            Text(
                              email, // Email dari Firestore
                              style: TextStyle(
                                fontSize: 16,
                                color: Colors.grey[700], // Warna abu
                              ),
                            ),
                            const SizedBox(height: 16), // Spasi

                            // Menampilkan UID user (ID unik dari Firebase)
                            Text(
                              "User ID: ${user.uid}", // Menampilkan UID
                              textAlign: TextAlign.center, // Tengah
                              style: TextStyle(
                                fontSize: 13, // Ukuran kecil
                                color: Colors.grey[600], // Warna abu
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),

                    const Spacer(), // Dorong elemen berikutnya ke bawah

                    // 🔹 Tombol logout di bagian bawah halaman
                    SizedBox(
                      width: double.infinity, // Lebar penuh
                      height: 50, // Tinggi tombol
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white, // Warna tombol putih
                          foregroundColor: const Color(0xFF2980B9), // Warna teks biru
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12), // Sudut melengkung
                          ),
                          elevation: 5, // Efek bayangan
                        ),
                        onPressed: () async {
                          await auth.logout(); // Proses logout lagi
                          if (mounted) {
                            // Setelah logout, kembali ke halaman login
                            Navigator.pushNamedAndRemoveUntil(
                                context, '/login', (route) => false);
                          }
                        },
                        icon: const Icon(Icons.exit_to_app), // Ikon logout
                        label: const Text(
                          'Logout', // Teks tombol
                          style: TextStyle(
                            fontSize: 18, // Ukuran teks
                            fontWeight: FontWeight.bold, // Tebal
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24), // Spasi bawah
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
