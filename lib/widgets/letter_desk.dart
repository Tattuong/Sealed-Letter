import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../models/app_theme_preset.dart';
import '../painters/desk_painters.dart';
import '../theme/letter_theme.dart';

class DeskScene extends StatelessWidget {
  final Widget child;
  final double flicker;

  const DeskScene({super.key, required this.child, this.flicker = 0.42});

  @override
  Widget build(BuildContext context) {
    final ftr = context.ftrTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
        statusBarBrightness: Brightness.dark,
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: IgnorePointer(
              child: RepaintBoundary(
                child: CustomPaint(
                  painter: WoodDeskPainter(
                    flicker: flicker,
                    glow: ftr.glowColor,
                    woodTop: Color.lerp(ftr.surface, ftr.primary, 0.16) ?? ftr.surface,
                    woodMid: ftr.surface,
                    woodBottom: Color.lerp(ftr.surface, Colors.black, 0.38) ?? ftr.surface,
                  ),
                ),
              ),
            ),
          ),
          child,
        ],
      ),
    );
  }
}

class LetterPaper extends StatelessWidget {
  final Widget child;
  final bool lined;
  final EdgeInsets padding;

  const LetterPaper({
    super.key,
    required this.child,
    this.lined = true,
    this.padding = const EdgeInsets.fromLTRB(36, 22, 20, 20),
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.45), blurRadius: 28, offset: const Offset(0, 16)),
          BoxShadow(color: AppColors.accent.withValues(alpha: 0.08), blurRadius: 36),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Stack(
          fit: StackFit.expand,
          children: [
            Positioned.fill(child: CustomPaint(painter: PaperPainter(lined: lined, radius: 0, lineStart: 108))),
            Positioned.fill(child: Padding(padding: padding, child: child)),
          ],
        ),
      ),
    );
  }
}

class GhostIconButton extends StatelessWidget {
  final IconData icon;
  final VoidCallback onTap;

  const GhostIconButton({super.key, required this.icon, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFFF3E6C8).withValues(alpha: 0.1),
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 42,
          height: 42,
          child: Icon(icon, color: AppColors.textPrimary, size: 22),
        ),
      ),
    );
  }
}

class SealActionButton extends StatelessWidget {
  final WaxKind wax;
  final String label;
  final VoidCallback? onPressed;

  const SealActionButton({
    super.key,
    required this.wax,
    required this.label,
    this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    final enabled = onPressed != null;
    return Opacity(
      opacity: enabled ? 1 : 0.55,
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onPressed,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            height: 54,
            decoration: BoxDecoration(
              color: wax.color,
              borderRadius: BorderRadius.circular(18),
              boxShadow: [
                BoxShadow(
                  color: wax.color.withValues(alpha: 0.42),
                  blurRadius: 18,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                SizedBox(
                  width: 28,
                  height: 28,
                  child: CustomPaint(painter: WaxSealPainter(kind: wax, monogram: '')),
                ),
                const SizedBox(width: 10),
                Text(label.toUpperCase(), style: LetterType.button()),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
