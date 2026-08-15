import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../models/letter.dart';
import '../../painters/desk_painters.dart';
import '../../providers/desk_provider.dart';
import '../../theme/letter_theme.dart';
import '../../widgets/letter_desk.dart';
import 'compose_screen.dart';

class ReadScreen extends StatefulWidget {
  final Letter letter;

  const ReadScreen({super.key, required this.letter});

  @override
  State<ReadScreen> createState() => _ReadScreenState();
}

class _ReadScreenState extends State<ReadScreen> {
  late bool _open;

  @override
  void initState() {
    super.initState();
    _open = !widget.letter.sealed || widget.letter.isOpened;
  }

  Future<void> _breakSeal() async {
    if (widget.letter.isLocked) return;
    HapticFeedback.mediumImpact();
    await context.read<DeskProvider>().markOpened(widget.letter.id);
    if (mounted) setState(() => _open = true);
  }

  Future<void> _share(Letter letter) async {
    final text = [
      'To ${letter.to}',
      if (letter.from.isNotEmpty) 'From ${letter.from}',
      '',
      letter.body,
    ].join('\n');
    await Share.share(text);
  }

  @override
  Widget build(BuildContext context) {
    final letter = widget.letter;
    return Scaffold(
      backgroundColor: AppColors.background,
      body: DeskScene(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 10, 8),
                child: Row(
                  children: [
                    GhostIconButton(icon: Icons.close_rounded, onTap: () => Navigator.pop(context)),
                    const Spacer(),
                    if (!letter.sealed)
                      TextButton(
                        onPressed: () {
                          Navigator.pushReplacement(
                            context,
                            MaterialPageRoute<void>(builder: (_) => ComposeScreen(letter: letter)),
                          );
                        },
                        child: Text(
                          AppStrings.t(context, 'editDraft'),
                          style: LetterType.caption(color: AppColors.goldSoft).copyWith(
                            fontStyle: FontStyle.normal,
                            fontWeight: FontWeight.w700,
                            fontSize: 14,
                          ),
                        ),
                      ),
                    if (_open)
                      GhostIconButton(icon: Icons.ios_share_rounded, onTap: () => _share(letter)),
                    GhostIconButton(
                      icon: Icons.local_fire_department_outlined,
                      onTap: () async {
                        await context.read<DeskProvider>().delete(letter.id);
                        if (context.mounted) Navigator.pop(context);
                      },
                    ),
                  ],
                ),
              ),
            ),
            Expanded(child: _open ? _paper(letter) : _envelope(letter)),
          ],
        ),
      ),
    );
  }

  Widget _envelope(Letter letter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(28, 12, 28, 28),
      child: Column(
        children: [
          const Spacer(),
          GestureDetector(
            onTap: _breakSeal,
            child: AspectRatio(
              aspectRatio: 1.55,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Positioned.fill(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withValues(alpha: 0.4),
                            blurRadius: 24,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(14),
                        child: CustomPaint(
                          painter: EnvelopePainter(paper: const Color(0xFFF7ECD4), sealed: true),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 36,
                    child: Text(letter.to, style: LetterType.script(size: 34)),
                  ),
                  Positioned(
                    bottom: 18,
                    child: SizedBox(
                      width: 78,
                      height: 78,
                      child: CustomPaint(
                        painter: WaxSealPainter(kind: letter.wax, monogram: letter.monogram),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 28),
          if (letter.isLocked) ...[
            Text(
              AppStrings.t(context, 'sealedUntil', {'date': letter.untilLabel ?? ''}),
              textAlign: TextAlign.center,
              style: LetterType.display(size: 18, color: AppColors.goldSoft),
            ),
            const SizedBox(height: 8),
            Text(
              AppStrings.t(context, 'comeBackThen'),
              textAlign: TextAlign.center,
              style: LetterType.body(size: 16, color: AppColors.textSecondary),
            ),
          ] else
            SealActionButton(
              wax: letter.wax,
              label: AppStrings.t(context, 'tapToBreak'),
              onPressed: _breakSeal,
            ),
          const Spacer(flex: 2),
        ],
      ),
    );
  }

  Widget _paper(Letter letter) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 4, 18, 24),
      child: LetterPaper(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            Text(AppStrings.t(context, 'toLabel'), style: LetterType.caption(color: const Color(0xFF8A7358))),
            Text(letter.to, style: LetterType.script(size: 32)),
            if (letter.from.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(AppStrings.t(context, 'fromLabel'), style: LetterType.caption(color: const Color(0xFF8A7358))),
              Text(letter.from, style: LetterType.body(size: 18)),
            ],
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 14),
              child: Divider(color: const Color(0xFFC9B48A).withValues(alpha: 0.55), height: 1),
            ),
            Text(letter.body, style: LetterType.body(size: 19, height: 1.7)),
          ],
        ),
      ),
    );
  }
}
