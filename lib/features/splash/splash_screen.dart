import 'package:flutter/material.dart';

import '../../core/router/app_router.dart';
import '../../core/theme/app_colors.dart';
// import '../../core/theme/app_text_styles.dart';
import '../../core/utils/convert_image.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _go();
  }

  Future<void> _go() async {
    await Future<void>.delayed(const Duration(milliseconds: 1200));
    if (!mounted) return;
    Navigator.pushReplacementNamed(context, AppRoutes.dashboard);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.navy,
      body: Center(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Spacer(flex: 3),
              ConvertImage(
                assetPath: 'assets/image/logo.png',
                width: 120,
                fit: BoxFit.contain,
              ),
              // Image.asset('assets/image/logo.png', width: 120, height: 120),
              const SizedBox(height: 20),
              const Text(
                'Khatmilku',
                style: TextStyle(
                  color: AppColors.white,
                  fontSize: 32,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.5,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Teman istiqomah tilawahmu',
                style: TextStyle(fontSize: 14, color: AppColors.beige),
              ),
              const Spacer(flex: 2),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.surface,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: AppColors.primary.withValues(alpha: 0.2),
                  ),
                ),
                child: Column(
                  children: [
                    Text(
                      '“Sesungguhnya orang-orang yang selalu membaca Kitab Allah (Al-Qur\'an), melaksanakan salat, dan menginfakkan sebagian rezeki yang Kami anugerahkan kepadanya dengan diam-diam dan terang-terangan, mereka itu mengharapkan perdagangan yang tidak akan rugi, agar Allah menyempurnakan pahalanya kepada mereka dan menambah karunia-Nya. Sungguh, Allah Maha Pengampun, Maha Mensyukuri.”',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 12.5,
                        height: 1.7,
                        color: AppColors.beige,
                        fontStyle: FontStyle.italic,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'QS. Fathir: 29–30',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                        color: AppColors.beige,
                      ),
                    ),
                  ],
                ),
              ),
              // const Text(
              //   'بِسْمِ اللَّهِ الرَّحْمَنِ الرَّحِيمِ',
              //   style: TextStyle(
              //     fontFamily: AppTextStyles.arabicFontFamily,
              //     color: AppColors.beige,
              //     fontSize: 24,
              //     height: 1.8,
              //   ),
              //   textDirection: TextDirection.rtl,
              // ),
            ],
          ),
        ),
      ),
    );
  }
}
