import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../core/constants/app_strings.dart';
import '../models/app_theme_preset.dart';
import '../models/letter.dart';
import '../painters/desk_painters.dart';
import '../theme/letter_theme.dart';

class EnvelopeMail extends StatelessWidget {
  final Letter letter;
  final CardStyle skin;
  final Color accent;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  const EnvelopeMail({
    super.key,
    required this.letter,
    this.skin = CardStyle.defaultStyle,
    this.accent = const Color(0xFFE4C56A),
    required this.onTap,
    required this.onLongPress,
  });

  String get _status {
    if (letter.isOpened) return AppStrings.tCode('letterOpened');
    if (letter.isDue) return AppStrings.tCode('readyToOpen');
    if (!letter.sealed) return AppStrings.tCode('unsealed');
    if (letter.isLocked) return AppStrings.tCode('untilDate', {'date': letter.untilLabel ?? ''});
    return AppStrings.tCode('traySealed');
  }

  Color get _stamp {
    if (letter.isDue) return const Color(0xFFC9A227);
    if (!letter.sealed) return const Color(0xFF8B1E3F);
    if (letter.isOpened) return const Color(0xFF6B5344);
    return const Color(0xFF8B1E3F);
  }

  @override
  Widget build(BuildContext context) {
    final to = letter.to.isEmpty ? AppStrings.t(context, 'untitled') : letter.to;
    final radius = skin.id == 'skin_soft' ? 12.0 : 8.0;
    final giltEdge = skin.id == 'skin_neon';
    final from = letter.from.trim();

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        onLongPress: () {
          HapticFeedback.mediumImpact();
          onLongPress();
        },
        borderRadius: BorderRadius.circular(radius),
        child: Ink(
          height: 108,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(radius),
            gradient: const LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [Color(0xFFFFF6E8), Color(0xFFF3E2C4), Color(0xFFE6D0A8)],
              stops: [0.0, 0.55, 1.0],
            ),
            border: Border.all(
              color: giltEdge ? accent.withValues(alpha: 0.72) : const Color(0xFFC9B48A).withValues(alpha: 0.8),
              width: giltEdge ? 1.4 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.38),
                blurRadius: 18,
                offset: const Offset(0, 10),
              ),
              BoxShadow(
                color: accent.withValues(alpha: 0.08),
                blurRadius: 22,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Stack(
            children: [
              Positioned(
                top: 0,
                left: 16,
                right: 16,
                child: Container(
                  height: 1,
                  margin: const EdgeInsets.only(top: 11),
                  color: const Color(0xFFC9B48A).withValues(alpha: 0.45),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 12, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              if (letter.pinned) ...[
                                Icon(Icons.push_pin_rounded, size: 12, color: _stamp),
                                const SizedBox(width: 5),
                              ],
                              Text(
                                _status.toUpperCase(),
                                style: LetterType.engraved.copyWith(
                                  fontSize: 8,
                                  letterSpacing: 1.8,
                                  color: _stamp,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                DateFormat.MMMd().format(letter.createdAt),
                                style: LetterType.caption(color: const Color(0xFF8A7358)),
                              ),
                            ],
                          ),
                          const Spacer(),
                          Text(
                            to,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: LetterType.script(size: 30),
                          ),
                          if (from.isNotEmpty)
                            Text(
                              from,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: LetterType.caption(color: const Color(0xFF8A7358)).copyWith(fontSize: 13),
                            ),
                        ],
                      ),
                    ),
                    if (letter.sealed)
                      Padding(
                        padding: const EdgeInsets.only(left: 8),
                        child: RepaintBoundary(
                          child: SizedBox(
                            width: 48,
                            height: 48,
                            child: CustomPaint(
                              painter: WaxSealPainter(
                                kind: letter.wax,
                                monogram: letter.monogram,
                              ),
                            ),
                          ),
                        ),
                      )
                    else
                      const SizedBox(width: 8),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
