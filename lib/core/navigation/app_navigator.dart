import 'package:flutter/material.dart';

final GlobalKey<NavigatorState> rootNavigatorKey = GlobalKey<NavigatorState>();
final GlobalKey<ScaffoldMessengerState> rootMessengerKey = GlobalKey<ScaffoldMessengerState>();

BuildContext? get rootContext => rootNavigatorKey.currentContext;

class AppTabs {
  static const desk = 0;
  static const shop = 1;
  static const you = 2;

  static final index = ValueNotifier<int>(0);
  static final shopFilter = ValueNotifier<String?>(null);

  static void goShop({String filter = 'all'}) {
    shopFilter.value = filter;
    index.value = shop;
  }
}

Future<T?> pushAppRoute<T>(Widget page) {
  final ctx = rootContext;
  if (ctx == null) return Future.value(null);
  return Navigator.of(ctx).push<T>(MaterialPageRoute(builder: (_) => page));
}

Future<T?> pushAppNamed<T>(String route) {
  final ctx = rootContext;
  if (ctx == null) return Future.value(null);
  return Navigator.of(ctx).pushNamed<T>(route);
}

Future<T?> showAppModal<T>(Widget sheet) {
  final ctx = rootContext;
  if (ctx == null) return Future.value(null);
  return showModalBottomSheet<T>(
    context: ctx,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (_) => sheet,
  );
}

void showAppSnack(String message) {
  final ctx = rootContext;
  if (ctx == null) return;
  ScaffoldMessenger.of(ctx).showSnackBar(
    SnackBar(content: Text(message), behavior: SnackBarBehavior.floating),
  );
}
