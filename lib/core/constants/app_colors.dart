import 'package:flutter/material.dart';

/// Candlelit walnut — oxblood wax, gilt, cream paper.
class AppColors {
  static const Color primary = Color(0xFF8B1E3F);
  static const Color primaryLight = Color(0xFFE4C56A);
  static const Color primarySoft = Color(0xFF2A1410);
  static const Color primaryMuted = Color(0xFF8A6A3A);

  static const Color accent = Color(0xFFFFB14A);
  static const Color accentLight = Color(0xFFFFD78A);
  static const Color accentDeep = Color(0xFFE07B1A);
  static const Color success = Color(0xFF4A8F6E);
  static const Color successDeep = Color(0xFF1E4D3A);
  static const Color warning = Color(0xFFFFB347);
  static const Color error = Color(0xFFFF6B7A);
  static const Color coin = Color(0xFFE4C56A);
  static const Color onGold = Color(0xFF2A1F00);
  static const Color goldSoft = Color(0xFFE4C56A);

  static const Color background = Color(0xFF1A100A);
  static const Color surface = Color(0xFF1A100A);
  static const Color surfaceElevated = Color(0xFF2A1A12);
  static const Color surfaceVariant = Color(0xFF3D2418);
  static const Color border = Color(0xFF4A3224);
  static const Color borderBright = Color(0xFF6B4A32);

  static const Color textPrimary = Color(0xFFF3E6C8);
  static const Color textSecondary = Color(0xFFC4B08A);
  static const Color textMuted = Color(0xFF8A7358);
  static const Color onPrimary = Color(0xFF0E0906);
  static const Color onSurface = textPrimary;
  static const Color onSurfaceVariant = textSecondary;

  static const Color navBar = Color(0xFF120C08);
  static const Color navActive = primaryLight;
  static const Color navInactive = Color(0xFF8A7358);

  static const Color darkBackground = Color(0xFF1A100A);
  static const Color darkSurface = Color(0xFF1A100A);
  static const Color darkCard = Color(0xFF2A1A12);
  static const Color trueBlack = Color(0xFF120C08);

  static const Color lightBackground = Color(0xFFF4EDE0);
  static const Color lightSurface = Color(0xFFFFF8EC);
  static const Color lightPrimaryTint = Color(0xFFF3E6C8);
  static const Color lightWarmTint = Color(0xFFFFF5E6);
  static const Color lightTextPrimary = Color(0xFF2C2118);

  static const LinearGradient headerGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3D2418), Color(0xFF1A100A)],
  );

  static const LinearGradient gameGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF2A1A12), Color(0xFF1A100A), Color(0xFF2A1410)],
    stops: [0.0, 0.55, 1.0],
  );

  static const LinearGradient accentGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2A1A12), Color(0xFF0E0906)],
  );

  static const LinearGradient primaryGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF8B1E3F), Color(0xFFC9A227)],
  );

  static const LinearGradient heroGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFF3D2418), Color(0xFF2A1A12), Color(0xFF1A100A)],
    stops: [0.0, 0.5, 1.0],
  );

  static const LinearGradient goldShimmer = LinearGradient(
    colors: [Color(0xFFF0D78A), Color(0xFFC9A227)],
  );

  static const LinearGradient shopPromoGradient = LinearGradient(
    colors: [Color(0xFF2A1A12), Color(0xFF1A100A)],
  );

  static const LinearGradient vipGoldGradient = LinearGradient(
    begin: Alignment.topLeft,
    end: Alignment.bottomRight,
    colors: [Color(0xFFF0D78A), Color(0xFFC9A227), Color(0xFF8B1E3F)],
  );

  static const LinearGradient shopVipHeroGradient = LinearGradient(
    colors: [Color(0xFF8B1E3F), Color(0xFF2A1A12), Color(0xFF0E0906)],
  );

  static const LinearGradient successGradient = LinearGradient(
    colors: [Color(0xFF4A8F6E), Color(0xFF1E4D3A)],
  );

  static const LinearGradient cardGlow = LinearGradient(
    colors: [Color(0xFF3D2418), Color(0xFF2A1A12)],
  );

  static List<BoxShadow> softShadow({double opacity = 0.22}) => [
        BoxShadow(
          color: Colors.black.withValues(alpha: opacity),
          blurRadius: 20,
          offset: const Offset(0, 6),
        ),
      ];
}
