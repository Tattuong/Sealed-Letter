import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../core/navigation/app_navigator.dart';
import '../../core/services/sound_service.dart';
import '../../models/app_theme_preset.dart';
import '../../widgets/app_scaffold.dart';
import '../../widgets/letter_nav_bar.dart';
import '../desk/desk_screen.dart';
import '../shop/shop_screen.dart';
import 'settings_screen.dart';

class MainShell extends StatefulWidget {
  const MainShell({super.key});

  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _index = 0;

  @override
  void initState() {
    super.initState();
    _index = AppTabs.index.value;
    AppTabs.index.addListener(_onTab);
  }

  @override
  void dispose() {
    AppTabs.index.removeListener(_onTab);
    super.dispose();
  }

  void _onTab() {
    final next = AppTabs.index.value;
    if (mounted && _index != next) setState(() => _index = next);
  }

  @override
  Widget build(BuildContext context) {
    final ftr = context.ftrTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
        systemNavigationBarColor: ftr.navBar,
        systemNavigationBarIconBrightness: Brightness.light,
        systemStatusBarContrastEnforced: false,
        systemNavigationBarContrastEnforced: false,
      ),
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: IndexedStack(
          index: _index,
          children: [
            const DeskScreen(),
            TickerMode(
              enabled: _index == 1,
              child: FtrBackground(
                child: ShopScreen(embedded: true, active: _index == 1),
              ),
            ),
            TickerMode(
              enabled: _index == 2,
              child: FtrBackground(
                child: SettingsScreen(active: _index == 2),
              ),
            ),
          ],
        ),
        bottomNavigationBar: LetterNavBar(
          index: _index,
          onSelect: (i) {
            SoundService.instance.tap();
            AppTabs.index.value = i;
          },
        ),
      ),
    );
  }
}
