import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../core/services/sound_service.dart';
import '../painters/desk_painters.dart';
import '../providers/desk_provider.dart';
import '../theme/letter_theme.dart';
import 'home/main_shell.dart';
import 'onboarding/onboarding_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _enterCtrl;
  late final Animation<double> _fade;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _enterCtrl = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));
    _fade = CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOut);
    _scale = Tween<double>(begin: 0.82, end: 1).animate(CurvedAnimation(parent: _enterCtrl, curve: Curves.easeOutBack));
    _enterCtrl.forward();
    _boot();
  }

  @override
  void dispose() {
    _enterCtrl.dispose();
    super.dispose();
  }

  Future<void> _boot() async {
    try {
      await Future.wait([
        context.read<DeskProvider>().init(),
        Future<void>.delayed(const Duration(milliseconds: 1400)),
      ]).timeout(const Duration(seconds: 8));
    } catch (e) {
      debugPrint('Splash boot timeout/error: $e');
    }
    if (!mounted) return;
    SoundService.instance.navigate();
    final onboarded = context.read<DeskProvider>().onboardingComplete;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (_) => onboarded ? const MainShell() : const OnboardingScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: Stack(
        fit: StackFit.expand,
        children: [
          const DecoratedBox(decoration: BoxDecoration(gradient: AppColors.gameGradient)),
          const RepaintBoundary(
            child: CustomPaint(painter: _SplashWood()),
          ),
          SafeArea(
            child: Column(
              children: [
                const Spacer(flex: 3),
                FadeTransition(
                  opacity: _fade,
                  child: ScaleTransition(
                    scale: _scale,
                    child: Column(
                      children: [
                        ClipRRect(
                          borderRadius: BorderRadius.circular(22),
                          child: Image.asset(
                            'assets/logo.png',
                            width: 96,
                            height: 96,
                            filterQuality: FilterQuality.medium,
                          ),
                        ),
                        const SizedBox(height: 20),
                        Text(AppStrings.t(context, 'appName').toUpperCase(), style: LetterType.engraved.copyWith(fontSize: 13, letterSpacing: 5)),
                        const SizedBox(height: 8),
                        Text(
                          AppStrings.t(context, 'appTagline'),
                          textAlign: TextAlign.center,
                          style: LetterType.caption(color: AppColors.textSecondary).copyWith(fontSize: 18),
                        ),
                      ],
                    ),
                  ),
                ),
                const Spacer(flex: 4),
                Text(AppStrings.t(context, 'loading'), style: LetterType.caption(color: AppColors.textMuted)),
                const SizedBox(height: 36),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SplashWood extends CustomPainter {
  const _SplashWood();

  @override
  void paint(Canvas canvas, Size size) {
    WoodDeskPainter(flicker: 0.42, glow: AppColors.accent).paint(canvas, size);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
