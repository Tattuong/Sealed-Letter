import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/services/sound_service.dart';
import '../../painters/desk_painters.dart';
import '../../providers/desk_provider.dart';
import '../../theme/letter_theme.dart';
import '../../widgets/letter_desk.dart';
import '../home/main_shell.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _pageController = PageController();
  int _page = 0;

  static const _pages = [
    ('onboardTitle1', 'onboardDesc1', WaxKind.oxblood, 'S'),
    ('onboardTitle2', 'onboardDesc2', WaxKind.gold, 'W'),
    ('onboardTitle3', 'onboardDesc3', WaxKind.forest, 'D'),
  ];

  Future<void> _finish() async {
    SoundService.instance.levelComplete();
    await context.read<DeskProvider>().completeOnboarding();
    if (!mounted) return;
    Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(builder: (_) => const MainShell()),
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final last = _page == _pages.length - 1;
    final wax = _pages[_page].$3;

    return Scaffold(
      backgroundColor: AppColors.background,
      body: DeskScene(
        child: SafeArea(
          child: Column(
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: _finish,
                  child: Text(
                    AppStrings.t(context, 'skipOnboard'),
                    style: LetterType.caption(color: AppColors.goldSoft).copyWith(
                      fontStyle: FontStyle.normal,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: PageView.builder(
                  controller: _pageController,
                  itemCount: _pages.length,
                  onPageChanged: (i) => setState(() => _page = i),
                  itemBuilder: (context, index) {
                    final (titleKey, descKey, pageWax, mono) = _pages[index];
                    return Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          SizedBox(
                            width: 128,
                            height: 128,
                            child: CustomPaint(painter: WaxSealPainter(kind: pageWax, monogram: mono)),
                          ),
                          const SizedBox(height: 32),
                          Text(AppStrings.t(context, titleKey), textAlign: TextAlign.center, style: LetterType.display(size: 30)),
                          const SizedBox(height: 14),
                          Text(
                            AppStrings.t(context, descKey),
                            textAlign: TextAlign.center,
                            style: LetterType.body(size: 18, color: AppColors.textSecondary),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: List.generate(
                  _pages.length,
                  (i) => AnimatedContainer(
                    duration: const Duration(milliseconds: 220),
                    width: _page == i ? 22 : 7,
                    height: 7,
                    margin: const EdgeInsets.symmetric(horizontal: 4, vertical: 16),
                    decoration: BoxDecoration(
                      color: _page == i ? AppColors.goldSoft : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
                child: SealActionButton(
                  wax: wax,
                  label: AppStrings.t(context, last ? 'getStarted' : 'next'),
                  onPressed: () {
                    if (last) {
                      _finish();
                    } else {
                      _pageController.nextPage(duration: const Duration(milliseconds: 320), curve: Curves.easeOut);
                    }
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
