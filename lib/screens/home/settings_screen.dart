import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/constants/app_colors.dart';
import '../../core/constants/app_strings.dart';
import '../../core/navigation/app_navigator.dart';
import '../../core/services/sound_service.dart';
import '../../models/app_theme_preset.dart';
import '../../providers/shop_provider.dart';
import '../../providers/theme_provider.dart';
import '../../theme/letter_theme.dart';
import '../../widgets/app_ui.dart';
import '../privacy_policy_screen.dart';

class SettingsScreen extends StatelessWidget {
  final bool active;

  const SettingsScreen({super.key, this.active = true});

  @override
  Widget build(BuildContext context) {
    if (!active) return const SizedBox.expand();
    final theme = context.watch<ThemeProvider>();
    final sound = context.watch<SoundService>();
    final shop = context.watch<ShopProvider>();
    final ftr = context.ftrTheme;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text(AppStrings.t(context, 'settings'), style: LetterType.display(size: 32)),
          const SizedBox(height: 6),
          Text(
            AppStrings.t(context, 'appTagline'),
            style: LetterType.body(size: 16, color: AppColors.textSecondary),
          ),
          const SizedBox(height: 14),
          Container(height: 1, color: AppColors.goldSoft.withValues(alpha: 0.4)),
          const SizedBox(height: 2),
          Container(height: 1, color: AppColors.goldSoft.withValues(alpha: 0.16)),
          const SizedBox(height: 18),
          _SettingsTile(
            icon: Icons.storefront_outlined,
            title: AppStrings.t(context, 'shop'),
            surfaceColor: ftr.surface,
            onTap: () => AppTabs.goShop(),
          ),
          _SettingsTile(
            icon: Icons.volume_up_outlined,
            title: AppStrings.t(context, 'soundEffects'),
            surfaceColor: ftr.surface,
            trailing: Switch(
              value: sound.enabled,
              onChanged: sound.setEnabled,
              activeColor: ftr.primaryLight,
            ),
          ),
          _SettingsTile(
            icon: Icons.dark_mode_outlined,
            title: AppStrings.t(context, 'darkMode'),
            surfaceColor: ftr.surface,
            trailing: Switch(
              value: theme.isDarkMode,
              onChanged: (_) => theme.toggleTheme(),
              activeColor: ftr.primaryLight,
            ),
          ),
          if (!shop.isBillingDisabled)
            _SettingsTile(
              icon: Icons.restore_rounded,
              title: AppStrings.t(context, 'restorePurchases'),
              surfaceColor: ftr.surface,
              onTap: shop.restorePurchases,
            ),
          _SettingsTile(
            icon: Icons.privacy_tip_outlined,
            title: AppStrings.t(context, 'privacyPolicy'),
            surfaceColor: ftr.surface,
            onTap: () => Navigator.push(context, MaterialPageRoute<void>(builder: (_) => const PrivacyPolicyScreen())),
          ),
          _SettingsTile(
            icon: Icons.info_outline,
            title: AppStrings.t(context, 'about'),
            surfaceColor: ftr.surface,
            subtitle: AppStrings.t(context, 'version', {'v': '1.0.1'}),
          ),
        ],
      ),
    );
  }
}

class _SettingsTile extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? subtitle;
  final Widget? trailing;
  final VoidCallback? onTap;
  final Color? surfaceColor;

  const _SettingsTile({
    required this.icon,
    required this.title,
    this.subtitle,
    this.trailing,
    this.onTap,
    this.surfaceColor,
  });

  @override
  Widget build(BuildContext context) {
    final ftr = context.ftrTheme;
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: ftr.surfaceCard(radius: 16, elevated: false),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon, color: ftr.isPremium ? ftr.glowColor : ftr.primaryLight),
        title: Text(title, style: AppTypography.labelBold(size: 15, color: AppColors.textPrimary)),
        subtitle: subtitle != null ? Text(subtitle!, style: const TextStyle(color: AppColors.textMuted, fontSize: 12)) : null,
        trailing: trailing ?? (onTap != null ? const Icon(Icons.chevron_right_rounded, color: AppColors.textMuted) : null),
      ),
    );
  }
}
