import 'package:flutter/material.dart';
import 'package:animate_do/animate_do.dart';
import '../../core/theme/app_semantic_colors.dart';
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
    final theme = Theme.of(context);
    final semantic = context.semanticColors;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(gradient: semantic.backgroundGradient),
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                FadeInDown(
                  duration: const Duration(milliseconds: 900),
                  child: AppLogo(
                    size: 148,
                    onDarkBackground: context.isDarkContent,
                  ),
                ),
                const SizedBox(height: 28),
                FadeInUp(
                  duration: const Duration(milliseconds: 900),
                  delay: const Duration(milliseconds: 250),
                  child: Text(
                    'اتحاد الشعراء',
                    style: theme.textTheme.displaySmall?.copyWith(
                      color: semantic.brandText,
                      fontSize: 40,
                      letterSpacing: 1.2,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                FadeInUp(
                  duration: const Duration(milliseconds: 900),
                  delay: const Duration(milliseconds: 450),
                  child: Text(
                    'منصة الشعراء العرب',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: semantic.textSecondary,
                    ),
                  ),
                ),
                const SizedBox(height: 44),
                FadeIn(
                  duration: const Duration(milliseconds: 800),
                  delay: const Duration(milliseconds: 700),
                  child: const SizedBox(
                    width: 36,
                    height: 36,
                    child: CircularProgressIndicator(strokeWidth: 3),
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
