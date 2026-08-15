import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../core/constants/app_colors.dart';
import '../core/constants/app_strings.dart';
import '../models/app_theme_preset.dart';
import '../theme/letter_theme.dart';

class LetterNavBar extends StatelessWidget {
  final int index;
  final ValueChanged<int> onSelect;

  const LetterNavBar({super.key, required this.index, required this.onSelect});

  static const _items = [
    (Icons.mail_outline_rounded, 'navDesk'),
    (Icons.storefront_outlined, 'navShop'),
    (Icons.person_outline_rounded, 'navYou'),
  ];

  @override
  Widget build(BuildContext context) {
    final ftr = context.ftrTheme;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: ftr.navBar,
        border: Border(top: BorderSide(color: ftr.navActive.withValues(alpha: 0.2))),
        boxShadow: [
          BoxShadow(color: Colors.black.withValues(alpha: 0.28), blurRadius: 16, offset: const Offset(0, -4)),
        ],
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 60,
          child: Row(
            children: [
              for (var i = 0; i < _items.length; i++)
                Expanded(
                  child: _NavItem(
                    icon: _items[i].$1,
                    label: AppStrings.t(context, _items[i].$2),
                    selected: index == i,
                    onTap: () {
                      HapticFeedback.selectionClick();
                      onSelect(i);
                    },
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final ftr = context.ftrTheme;
    final color = selected ? ftr.navActive : AppColors.navInactive;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 21, color: color),
          const SizedBox(height: 4),
          Text(
            label.toUpperCase(),
            style: LetterType.engraved.copyWith(
              fontSize: 8,
              letterSpacing: 1.4,
              color: color,
            ),
          ),
          const SizedBox(height: 5),
          AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 1.5,
            width: selected ? 16 : 0,
            color: ftr.navActive,
          ),
        ],
      ),
    );
  }
}
