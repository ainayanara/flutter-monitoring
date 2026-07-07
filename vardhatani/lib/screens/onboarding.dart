import 'package:flutter/material.dart';
import '../utils/constants.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  // Controller untuk mengatur perpindahan halaman
  final PageController _pageController = PageController();
  int _currentIndex = 0;

  // Data konten onboarding (bisa kamu sesuaikan teksnya)
  final List<Map<String, String>> _onboardingData = [
    {
      "image": "assets/img/ob1.jpeg",
      "title": "Selamat datang di VardhaTani!",
      "description": "Pantau dan catat proses budidaya kamu secara terstruktur mulai dari persiapan hingga panen."
    },
    {
      "image": "assets/img/ob2.jpeg", // Pastikan file ini ada di assets
      "title": "Pantau Aktivitas Mudah",
      "description": "Catat aktivitas harian dan ikuti SOP budidaya agar hasil panen lebih optimal."
    },
    {
      "image": "assets/img/ob3.jpeg", // Pastikan file ini ada di assets
      "title": "Siap Memulai?",
      "description": "Gabung sekarang dan kelola kegiatan budidayamu dalam satu aplikasi praktis."
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          // 1. PAGEVIEW: Bagian yang bisa digeser
          PageView.builder(
            controller: _pageController,
            onPageChanged: (index) {
              setState(() {
                _currentIndex = index;
              });
            },
            itemCount: _onboardingData.length,
            itemBuilder: (context, index) {
              return Image.asset(
                _onboardingData[index]["image"]!,
                fit: BoxFit.cover,
                width: double.infinity,
                height: double.infinity,
              );
            },
          ),

          // 2. KONTEN PUTIH DI BAWAH
          Align(
            alignment: Alignment.bottomCenter,
            child: Container(
              padding: const EdgeInsets.all(32),
              decoration: const BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Indikator Titik (Dots)
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      _onboardingData.length,
                      (index) => _buildDot(index),
                    ),
                  ),
                  const SizedBox(height: 24),
                  
                  // Judul (Dinamis sesuai slide)
                  Text(
                    _onboardingData[_currentIndex]["title"]!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  
                  // Deskripsi (Dinamis sesuai slide)
                  Text(
                    _onboardingData[_currentIndex]["description"]!,
                    textAlign: TextAlign.center,
                    style: const TextStyle(color: Colors.grey),
                  ),
                  const SizedBox(height: 32),
                  
                  // Tombol Next / Start
                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentIndex == _onboardingData.length - 1) {
                          // Jika di slide terakhir, pindah ke Login
                          Navigator.pushReplacementNamed(context, '/login');
                        } else {
                          // Jika belum terakhir, geser ke slide berikutnya
                          _pageController.nextPage(
                            duration: const Duration(milliseconds: 300),
                            curve: Curves.easeIn,
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppConstants.greenLight,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(
                        _currentIndex == _onboardingData.length - 1 ? "Get Started" : "Next",
                        style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Widget kecil untuk membuat titik indikator
  Widget _buildDot(int index) {
    return Container(
      height: 8,
      width: _currentIndex == index ? 24 : 8, // Titik aktif lebih panjang
      margin: const EdgeInsets.only(right: 5),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        color: _currentIndex == index 
            ? AppConstants.greenMain 
            : Colors.grey[300],
      ),
    );
  }
}