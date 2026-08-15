import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_navigator.dart';
import '../../models/app_theme_preset.dart';
import '../../models/letter.dart';
import '../../painters/desk_painters.dart';
import '../../providers/desk_provider.dart';
import '../../providers/shop_provider.dart';
import '../../theme/letter_theme.dart';
import '../../widgets/coin_balance_chip.dart';
import '../../widgets/coin_purchase_sheet.dart';
import '../../widgets/envelope_card.dart';
import 'compose_screen.dart';
import 'read_screen.dart';

enum _DeskFilter { all, ready, drafts, waiting, opened }

class DeskScreen extends StatefulWidget {
  const DeskScreen({super.key});

  @override
  State<DeskScreen> createState() => _DeskScreenState();
}

class _DeskScreenState extends State<DeskScreen> {
  _DeskFilter _filter = _DeskFilter.all;
  final _query = TextEditingController();
  Timer? _searchDebounce;

  @override
  void dispose() {
    _searchDebounce?.cancel();
    _query.dispose();
    super.dispose();
  }

  Future<void> _open(Letter letter) async {
    HapticFeedback.selectionClick();
    final page = !letter.sealed ? ComposeScreen(letter: letter) : ReadScreen(letter: letter);
    await Navigator.of(context, rootNavigator: true).push(
      MaterialPageRoute<void>(fullscreenDialog: true, builder: (_) => page),
    );
  }

  List<Letter> _visible(List<Letter> letters) {
    final q = _query.text.trim().toLowerCase();
    var list = letters.where((l) {
      if (q.isNotEmpty && !l.to.toLowerCase().contains(q) && !l.from.toLowerCase().contains(q)) {
        return false;
      }
      return switch (_filter) {
        _DeskFilter.all => true,
        _DeskFilter.ready => l.isDue,
        _DeskFilter.drafts => !l.sealed,
        _DeskFilter.waiting => l.isLocked,
        _DeskFilter.opened => l.isOpened,
      };
    }).toList();

    int rank(Letter l) {
      if (l.pinned) return -1;
      if (l.isDue) return 0;
      if (!l.sealed) return 1;
      if (l.isLocked) return 2;
      if (l.isOpened) return 3;
      return 4;
    }

    list.sort((a, b) {
      final r = rank(a).compareTo(rank(b));
      if (r != 0) return r;
      return b.createdAt.compareTo(a.createdAt);
    });
    return list;
  }

  Future<void> _actions(Letter letter) async {
    final desk = context.read<DeskProvider>();
    final ftr = context.ftrTheme;
    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: ftr.surface,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(18))),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(8, 12, 8, 8),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Center(
                  child: Container(
                    width: 36,
                    height: 3,
                    margin: const EdgeInsets.only(bottom: 10),
                    decoration: BoxDecoration(
                      color: ftr.primaryLight.withValues(alpha: 0.45),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                ListTile(
                  leading: Icon(letter.pinned ? Icons.push_pin_rounded : Icons.push_pin_outlined, color: ftr.primaryLight),
                  title: Text(
                    AppStrings.t(context, letter.pinned ? 'unpinLetter' : 'pinLetter'),
                    style: LetterType.body(size: 18, color: AppColors.textPrimary),
                  ),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await desk.togglePin(letter.id);
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.local_fire_department_outlined, color: Color(0xFFFF6B7A)),
                  title: Text(AppStrings.t(context, 'burnLetter'), style: LetterType.body(size: 18, color: AppColors.textPrimary)),
                  onTap: () async {
                    Navigator.pop(ctx);
                    await desk.delete(letter.id);
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final desk = context.watch<DeskProvider>();
    final claimedDaily = context.select<ShopProvider, bool>((s) => s.claimedDailyToday);
    final billingOff = context.select<ShopProvider, bool>((s) => s.isBillingDisabled);
    final themeId = context.select<ShopProvider, String>((s) => s.activeThemeId);
    final bgId = context.select<ShopProvider, String>((s) => s.activeBackgroundId);
    final skin = context.select<ShopProvider, CardStyle>((s) => s.activeCardStyle);
    final preset = AppThemePresets.get(themeId);
    final deskBg = preset.deskGradient(AppBackground.get(bgId));
    final ftr = context.ftrTheme;
    final accent = ftr.primaryLight;
    final letters = _visible(desk.letters);

    return DecoratedBox(
      decoration: BoxDecoration(gradient: deskBg),
      child: Stack(
        fit: StackFit.expand,
        children: [
          IgnorePointer(
            child: RepaintBoundary(
              child: CustomPaint(painter: DeskAtmospherePainter(glow: ftr.glowColor)),
            ),
          ),
          SafeArea(
            bottom: false,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 16, 0),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              alignment: Alignment.centerLeft,
                              child: Text(
                                AppStrings.t(context, 'appName').toUpperCase(),
                                maxLines: 1,
                                style: LetterType.display(size: 26).copyWith(letterSpacing: 1.1),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              AppStrings.t(context, 'appTagline'),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: LetterType.caption(color: accent.withValues(alpha: 0.72)),
                            ),
                          ],
                        ),
                      ),
                      _GiltWriteButton(accent: accent, onTap: () => _open(desk.draft())),
                      const SizedBox(width: 8),
                      CoinBalanceChip(
                        onTap: billingOff ? () => AppTabs.goShop() : () => CoinPurchaseSheet.show(context),
                      ),
                    ],
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                  child: Container(height: 1, color: accent.withValues(alpha: 0.22)),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 14, 22, 0),
                  child: GestureDetector(
                    onTap: () => _open(desk.draft()),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${AppStrings.t(context, 'todayInk').toUpperCase()}  ',
                            style: LetterType.engraved.copyWith(fontSize: 9, letterSpacing: 2.4, color: accent),
                          ),
                          TextSpan(
                            text: desk.todayPrompt,
                            style: LetterType.caption(color: AppColors.textSecondary).copyWith(fontSize: 16),
                          ),
                        ],
                      ),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ),
                if (!claimedDaily)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(22, 8, 22, 0),
                    child: GestureDetector(
                      onTap: () async {
                        HapticFeedback.selectionClick();
                        await context.read<ShopProvider>().claimDailyReward();
                      },
                      child: Text(
                        AppStrings.t(context, 'claimDaily').toUpperCase(),
                        style: LetterType.engraved.copyWith(fontSize: 9, letterSpacing: 2, color: accent.withValues(alpha: 0.8)),
                      ),
                    ),
                  ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(22, 16, 22, 0),
                  child: _DeskSearch(
                    controller: _query,
                    accent: accent,
                    surface: ftr.surface,
                    onChanged: () {
                      _searchDebounce?.cancel();
                      _searchDebounce = Timer(const Duration(milliseconds: 140), () {
                        if (mounted) setState(() {});
                      });
                    },
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
                  child: _FilterRail(
                    value: _filter,
                    accent: accent,
                    onSelect: (f) => setState(() => _filter = f),
                  ),
                ),
                Expanded(
                  child: letters.isEmpty
                      ? _EmptyDesk(
                          accent: accent,
                          label: AppStrings.t(context, desk.letters.isEmpty ? 'emptyDesk' : 'noMatches'),
                        )
                      : ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          cacheExtent: 320,
                          padding: const EdgeInsets.fromLTRB(18, 8, 18, 24),
                          itemCount: letters.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 14),
                          itemBuilder: (context, i) {
                            final letter = letters[i];
                            return RepaintBoundary(
                              child: EnvelopeMail(
                                key: ValueKey(letter.id),
                                letter: letter,
                                skin: skin,
                                accent: accent,
                                onTap: () => _open(letter),
                                onLongPress: () => _actions(letter),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GiltWriteButton extends StatelessWidget {
  final Color accent;
  final VoidCallback onTap;

  const _GiltWriteButton({required this.accent, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Ink(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: accent.withValues(alpha: 0.55)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [accent.withValues(alpha: 0.18), accent.withValues(alpha: 0.04)],
            ),
          ),
          child: Text(
            AppStrings.t(context, 'writeLetter').toUpperCase(),
            style: LetterType.button(size: 10, color: accent),
          ),
        ),
      ),
    );
  }
}

class _DeskSearch extends StatelessWidget {
  final TextEditingController controller;
  final Color accent;
  final Color surface;
  final VoidCallback onChanged;

  const _DeskSearch({
    required this.controller,
    required this.accent,
    required this.surface,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: surface.withValues(alpha: 0.72),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.18)),
      ),
      child: TextField(
        controller: controller,
        onChanged: (_) => onChanged(),
        style: LetterType.body(size: 16, color: AppColors.textPrimary),
        cursorColor: accent,
        decoration: InputDecoration(
          isDense: true,
          hintText: AppStrings.t(context, 'searchLetters'),
          hintStyle: LetterType.caption(color: AppColors.textMuted).copyWith(fontStyle: FontStyle.italic, fontSize: 15),
          prefixIcon: Icon(Icons.search_rounded, color: accent.withValues(alpha: 0.55), size: 18),
          prefixIconConstraints: const BoxConstraints(minWidth: 40, minHeight: 40),
          filled: false,
          contentPadding: const EdgeInsets.fromLTRB(0, 11, 14, 11),
          border: InputBorder.none,
        ),
      ),
    );
  }
}

class _FilterRail extends StatelessWidget {
  final _DeskFilter value;
  final Color accent;
  final ValueChanged<_DeskFilter> onSelect;

  const _FilterRail({required this.value, required this.accent, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 40,
      child: Row(
        children: [
          for (final f in _DeskFilter.values)
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => onSelect(f),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      AppStrings.t(context, switch (f) {
                        _DeskFilter.all => 'filterAll',
                        _DeskFilter.ready => 'filterReady',
                        _DeskFilter.drafts => 'filterDrafts',
                        _DeskFilter.waiting => 'filterWaiting',
                        _DeskFilter.opened => 'filterOpened',
                      }).toUpperCase(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: LetterType.engraved.copyWith(
                        fontSize: 8,
                        letterSpacing: 0.8,
                        color: value == f ? accent : AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 6),
                    AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      height: 1.5,
                      width: value == f ? 18 : 0,
                      color: accent,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _EmptyDesk extends StatelessWidget {
  final Color accent;
  final String label;

  const _EmptyDesk({required this.accent, required this.label});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 36),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SizedBox(
              width: 52,
              height: 52,
              child: CustomPaint(painter: WaxSealPainter(kind: WaxKind.oxblood, monogram: 'S')),
            ),
            const SizedBox(height: 16),
            Text(
              label,
              textAlign: TextAlign.center,
              style: LetterType.caption(color: AppColors.textSecondary).copyWith(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }
}
