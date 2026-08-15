import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';

import 'core/navigation/app_navigator.dart';
import 'core/services/sound_service.dart';
import 'core/services/storage_service.dart';
import 'models/app_theme_preset.dart';
import 'providers/desk_provider.dart';
import 'providers/shop_provider.dart';
import 'providers/theme_provider.dart';
import 'screens/privacy_policy_screen.dart';
import 'screens/shop/shop_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/letter_theme.dart';
import 'widgets/coin_reward_listener.dart';

late final ThemeProvider appThemeProvider;
late final ShopProvider appShopProvider;
late final DeskProvider appDeskProvider;

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
  await SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
  SystemChrome.setSystemUIOverlayStyle(const SystemUiOverlayStyle(
    statusBarColor: Colors.transparent,
    statusBarIconBrightness: Brightness.light,
    statusBarBrightness: Brightness.dark,
    systemNavigationBarColor: Colors.transparent,
    systemNavigationBarIconBrightness: Brightness.light,
    systemStatusBarContrastEnforced: false,
    systemNavigationBarContrastEnforced: false,
  ));
  await StorageService.instance.init();
  await SoundService.instance.init();
  try {
    await LetterType.preload().timeout(const Duration(seconds: 3));
  } catch (_) {}

  appThemeProvider = ThemeProvider();
  await appThemeProvider.init();

  appShopProvider = ShopProvider();
  await appShopProvider.init();

  appDeskProvider = DeskProvider(appShopProvider);
  await appDeskProvider.init();

  runApp(const SealedLetterApp());
}

class SealedLetterApp extends StatelessWidget {
  const SealedLetterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider.value(value: appThemeProvider),
        ChangeNotifierProvider.value(value: appShopProvider),
        ChangeNotifierProvider.value(value: appDeskProvider),
        ChangeNotifierProvider.value(value: SoundService.instance),
      ],
      child: const _RootApp(),
    );
  }
}

class _RootApp extends StatelessWidget {
  const _RootApp();

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      navigatorKey: rootNavigatorKey,
      scaffoldMessengerKey: rootMessengerKey,
      title: 'Sealed Letter',
      debugShowCheckedModeBanner: false,
      theme: AppThemePresets.defaultPreset.lightTheme(),
      darkTheme: AppThemePresets.defaultPreset.darkTheme(),
      themeMode: ThemeMode.dark,
      locale: const Locale('en'),
      builder: (context, child) {
        final isDark = context.select<ThemeProvider, bool>((t) => t.isDarkMode);
        final themeId = context.select<ShopProvider, String>((s) => s.activeThemeId);
        final preset = AppThemePresets.get(themeId);
        return Theme(
          data: isDark ? preset.darkTheme() : preset.lightTheme(),
          child: CoinRewardListener(child: child ?? const SizedBox.shrink()),
        );
      },
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      supportedLocales: const [Locale('en')],
      home: const SplashScreen(),
      routes: {
        '/shop': (_) => const ShopScreen(),
        '/privacy': (_) => const PrivacyPolicyScreen(),
      },
    );
  }
}
