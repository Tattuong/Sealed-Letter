import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_navigator.dart';
import '../../models/letter.dart';
import '../../painters/desk_painters.dart';
import '../../providers/desk_provider.dart';
import '../../theme/letter_theme.dart';
import '../../widgets/letter_desk.dart';

class ComposeScreen extends StatefulWidget {
  final Letter letter;

  const ComposeScreen({super.key, required this.letter});

  @override
  State<ComposeScreen> createState() => _ComposeScreenState();
}

class _ComposeScreenState extends State<ComposeScreen> {
  late final TextEditingController _to;
  late final TextEditingController _from;
  late final TextEditingController _body;
  late WaxKind _wax;
  SealUntil _until = SealUntil.now;
  bool _busy = false;
  bool _saved = false;

  InputDecoration _ink({required String hint, required TextStyle hintStyle}) {
    return InputDecoration(
      isDense: true,
      hintText: hint,
      hintStyle: hintStyle,
      border: InputBorder.none,
      filled: false,
      contentPadding: EdgeInsets.zero,
    );
  }

  @override
  void initState() {
    super.initState();
    _to = TextEditingController(text: widget.letter.to);
    _from = TextEditingController(text: widget.letter.from);
    _body = TextEditingController(text: widget.letter.body);
    _wax = widget.letter.wax;
  }

  @override
  void dispose() {
    _to.dispose();
    _from.dispose();
    _body.dispose();
    super.dispose();
  }

  bool get _hasInk => _to.text.trim().isNotEmpty || _body.text.trim().isNotEmpty;

  Letter _build({required bool sealed}) {
    final to = _to.text.trim();
    return widget.letter.copyWith(
      to: to.isEmpty ? AppStrings.tCode('untitled') : to,
      from: _from.text.trim(),
      body: _body.text.trim(),
      sealed: sealed,
      wax: _wax,
      openAt: sealed ? _until.openAt : null,
      clearOpenAt: !sealed || _until == SealUntil.now,
    );
  }

  void _flash(String key, [Map<String, String>? params]) {
    rootMessengerKey.currentState?.hideCurrentSnackBar();
    rootMessengerKey.currentState?.showSnackBar(
      SnackBar(
        content: Text(AppStrings.t(context, key, params), style: const TextStyle(color: AppColors.textPrimary)),
        behavior: SnackBarBehavior.floating,
        backgroundColor: AppColors.surfaceElevated,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _save({required bool sealed}) async {
    if (_busy) return;
    FocusManager.instance.primaryFocus?.unfocus();
    final desk = context.read<DeskProvider>();
    if (sealed && !desk.waxUnlocked(_wax)) {
      _flash('waxLocked');
      AppTabs.goShop(filter: 'features');
      return;
    }
    if (!_hasInk) {
      _flash('emptyLetter');
      return;
    }
    setState(() => _busy = true);
    HapticFeedback.mediumImpact();
    try {
      await desk.upsert(_build(sealed: sealed));
      _saved = true;
      if (!mounted) return;
      if (sealed && _until.openAt != null) {
        _flash('letterSealedUntil', {'date': DateFormat.MMMd().format(_until.openAt!)});
      } else {
        _flash(sealed ? 'letterSealed' : 'letterSaved');
      }
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      setState(() => _busy = false);
      _flash('saveFailed');
    }
  }

  Future<void> _leave() async {
    if (_busy) return;
    if (!_saved && _hasInk) {
      await _save(sealed: false);
      return;
    }
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<DeskProvider>();
    const ink = Color(0xFF2C2118);
    return Scaffold(
      backgroundColor: AppColors.background,
      resizeToAvoidBottomInset: true,
      body: DeskScene(
        child: Column(
          children: [
            SafeArea(
              bottom: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(14, 6, 10, 8),
                child: Row(
                  children: [
                    GhostIconButton(icon: Icons.close_rounded, onTap: _leave),
                    Expanded(
                      child: Text(
                        AppStrings.t(context, 'writeLetter'),
                        textAlign: TextAlign.center,
                        style: LetterType.engraved.copyWith(fontSize: 13, letterSpacing: 3.4),
                      ),
                    ),
                    TextButton(
                      onPressed: _busy ? null : () => _save(sealed: false),
                      child: Text(
                        AppStrings.t(context, 'saveUnsealed'),
                        style: LetterType.caption(color: AppColors.goldSoft).copyWith(
                          fontStyle: FontStyle.normal,
                          fontWeight: FontWeight.w700,
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 4, 18, 10),
                child: LetterPaper(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _AddressLine(
                        label: AppStrings.t(context, 'toLabel'),
                        child: TextField(
                          controller: _to,
                          style: LetterType.script(size: 30, color: ink),
                          textInputAction: TextInputAction.next,
                          cursorColor: AppColors.primary,
                          decoration: _ink(
                            hint: AppStrings.t(context, 'toHint'),
                            hintStyle: LetterType.script(size: 30, color: const Color(0xFFC4B08A)),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      _AddressLine(
                        label: AppStrings.t(context, 'fromLabel'),
                        child: TextField(
                          controller: _from,
                          style: LetterType.body(size: 18, color: ink),
                          textInputAction: TextInputAction.next,
                          cursorColor: AppColors.primary,
                          decoration: _ink(
                            hint: AppStrings.t(context, 'fromHint'),
                            hintStyle: LetterType.body(size: 18, color: const Color(0xFFC4B08A)),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        child: Divider(color: const Color(0xFFC9B48A).withValues(alpha: 0.55), height: 1),
                      ),
                      Expanded(
                        child: TextField(
                          controller: _body,
                          expands: true,
                          maxLines: null,
                          minLines: null,
                          style: LetterType.body(size: 18, color: ink, height: 1.67),
                          cursorColor: AppColors.primary,
                          decoration: _ink(
                            hint: AppStrings.t(context, 'bodyHint'),
                            hintStyle: LetterType.body(size: 18, color: const Color(0xFFC4B08A), height: 1.67),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Material(
              color: const Color(0xFF140E0A).withValues(alpha: 0.92),
              child: SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          for (final w in WaxKind.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 10),
                              child: _WaxDot(
                                kind: w,
                                selected: _wax == w,
                                locked: !desk.waxUnlocked(w),
                                onTap: () {
                                  if (!desk.waxUnlocked(w)) {
                                    _flash('waxLocked');
                                    AppTabs.goShop(filter: 'features');
                                    return;
                                  }
                                  setState(() => _wax = w);
                                },
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 34,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          children: [
                            for (final u in SealUntil.values)
                              Padding(
                                padding: const EdgeInsets.only(right: 8),
                                child: ChoiceChip(
                                  label: Text(AppStrings.t(context, u.labelKey)),
                                  selected: _until == u,
                                  onSelected: (_) => setState(() => _until = u),
                                  showCheckmark: false,
                                  labelStyle: LetterType.caption(
                                    color: _until == u ? const Color(0xFF2C2118) : AppColors.textSecondary,
                                  ).copyWith(fontStyle: FontStyle.normal, fontWeight: FontWeight.w700),
                                  selectedColor: AppColors.goldSoft,
                                  backgroundColor: const Color(0xFF2A1A12),
                                  side: BorderSide(
                                    color: _until == u ? AppColors.goldSoft : AppColors.border,
                                  ),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SealActionButton(
                        wax: _wax,
                        label: _busy ? '…' : AppStrings.t(context, 'sealLetter'),
                        onPressed: _busy ? null : () => _save(sealed: true),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddressLine extends StatelessWidget {
  final String label;
  final Widget child;

  const _AddressLine({required this.label, required this.child});

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: SizedBox(
            width: 48,
            child: Text(label, style: LetterType.caption(color: const Color(0xFF8A7358))),
          ),
        ),
        Expanded(child: child),
      ],
    );
  }
}

class _WaxDot extends StatelessWidget {
  final WaxKind kind;
  final bool selected;
  final bool locked;
  final VoidCallback onTap;

  const _WaxDot({
    required this.kind,
    required this.selected,
    required this.locked,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        width: 44,
        height: 44,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.goldSoft : Colors.transparent,
            width: 2,
          ),
        ),
        child: Opacity(
          opacity: locked ? 0.38 : 1,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(size: const Size(36, 36), painter: WaxSealPainter(kind: kind, monogram: '')),
              if (locked) const Icon(Icons.lock_rounded, size: 12, color: Color(0xFFF3E6C8)),
            ],
          ),
        ),
      ),
    );
  }
}
