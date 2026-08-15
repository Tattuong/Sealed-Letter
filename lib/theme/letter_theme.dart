import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

enum WaxKind { oxblood, gold, forest, midnight, ivory }

extension WaxKindX on WaxKind {
  Color get color => switch (this) {
        WaxKind.oxblood => const Color(0xFF8B1E3F),
        WaxKind.gold => const Color(0xFFC9A227),
        WaxKind.forest => const Color(0xFF1E4D3A),
        WaxKind.midnight => const Color(0xFF1B2A4A),
        WaxKind.ivory => const Color(0xFFE8D5B0),
      };

  Color get dark => switch (this) {
        WaxKind.oxblood => const Color(0xFF4A0E22),
        WaxKind.gold => const Color(0xFF7A5C10),
        WaxKind.forest => const Color(0xFF0C281C),
        WaxKind.midnight => const Color(0xFF0A1224),
        WaxKind.ivory => const Color(0xFFB8A078),
      };

  Color get light => switch (this) {
        WaxKind.oxblood => const Color(0xFFC44A6A),
        WaxKind.gold => const Color(0xFFF0D78A),
        WaxKind.forest => const Color(0xFF4A8F6E),
        WaxKind.midnight => const Color(0xFF4A6AA0),
        WaxKind.ivory => const Color(0xFFFFF6E4),
      };

  String get labelKey => switch (this) {
        WaxKind.oxblood => 'waxOxblood',
        WaxKind.gold => 'waxGilt',
        WaxKind.forest => 'waxMoss',
        WaxKind.midnight => 'waxNight',
        WaxKind.ivory => 'waxIvory',
      };

  bool get isFree => this == WaxKind.oxblood;
}

class LetterType {
  LetterType._();

  static TextStyle? _cinzel;
  static TextStyle? _script;
  static TextStyle? _serif;

  static Future<void> preload() async {
    _cinzel = GoogleFonts.cinzel();
    _script = GoogleFonts.greatVibes();
    _serif = GoogleFonts.cormorantGaramond();
    await GoogleFonts.pendingFonts([_cinzel!, _script!, _serif!]);
  }

  static TextStyle get _c => _cinzel ?? GoogleFonts.cinzel();
  static TextStyle get _s => _script ?? GoogleFonts.greatVibes();
  static TextStyle get _b => _serif ?? GoogleFonts.cormorantGaramond();

  static TextStyle get engraved => _c.copyWith(
        fontSize: 11,
        letterSpacing: 4.2,
        fontWeight: FontWeight.w600,
        color: const Color(0xFFE4C56A).withValues(alpha: 0.88),
      );

  static TextStyle display({double size = 34, Color? color}) => _c.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w600,
        height: 1.05,
        color: color ?? const Color(0xFFF3E6C8),
      );

  static TextStyle script({double size = 22, Color? color}) => _s.copyWith(
        fontSize: size,
        height: 1.1,
        color: color ?? const Color(0xFF2C2118),
      );

  static TextStyle body({double size = 18, Color? color, double height = 1.65}) => _b.copyWith(
        fontSize: size,
        height: height,
        fontWeight: FontWeight.w500,
        color: color ?? const Color(0xFF2C2118),
      );

  static TextStyle caption({Color? color}) => _b.copyWith(
        fontSize: 13,
        fontStyle: FontStyle.italic,
        color: color ?? const Color(0xFF6B5344),
      );

  static TextStyle button({double size = 13, Color? color}) => _c.copyWith(
        fontSize: size,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.8,
        color: color ?? const Color(0xFFFFF6E8),
      );
}
