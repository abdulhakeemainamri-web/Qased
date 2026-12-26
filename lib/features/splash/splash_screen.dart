import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/theme/app_colors.dart';
import '../../core/widgets/app_logo.dart';

/// شاشة البداية - Splash Screen
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _navigateToNext();
  }

  Future<void> _navigateToNext() async {
    await Future.delayed(const Duration(seconds: 3));
    if (mounted) {
      Navigator.pushReplacementNamed(context, '/auth');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: isDark
              ? AppColors.darkPoeticGradient
              : const LinearGradient(
                  colors: [
                    Color(0xFFFFFDF8),
                    AppColors.secondaryCream,
                    AppColors.secondaryBeige,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
        ),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // شعار التطبيق الرسمي
                FadeInDown(
                  duration: const Duration(milliseconds: 900),
                  child: AppLogo(
                    size: 148,
                    onDarkBackground: isDark,
                  ),
                ),

                const SizedBox(height: 28),

                // اسم التطبيق الرسمي
                FadeInUp(
                  duration: const Duration(milliseconds: 900),
                  delay: const Duration(milliseconds: 250),
                  child: Text(
                    'اتحاد الشعراء',
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: isDark
                          ? AppColors.primaryGold
                          : AppColors.neutralBrown,
                      fontFamily: 'Amiri',
                      letterSpacing: 1.2,
                    ),
                  ),
                ),

                const SizedBox(height: 8),

                // الوصف
                FadeInUp(
                  duration: const Duration(milliseconds: 900),
                  delay: const Duration(milliseconds: 450),
                  child: Text(
                    'منصة الشعراء العرب',
                    style: TextStyle(
                      fontSize: 16,
                      color: isDark
                          ? AppColors.textLight.withValues(alpha: 0.85)
                          : AppColors.textSecondary,
                      fontFamily: 'Cairo',
                    ),
                  ),
                ),

                const SizedBox(height: 44),

                // مؤشر التحميل
                FadeIn(
                  duration: const Duration(milliseconds: 800),
                  delay: const Duration(milliseconds: 700),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(
                      valueColor: AlwaysStoppedAnimation<Color>(
                        AppColors.primaryGold,
                      ),
                      strokeWidth: 3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
