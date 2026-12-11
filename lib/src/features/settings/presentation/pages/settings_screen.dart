import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../home/presentation/bloc/theme_notifier.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = context.watch<ThemeNotifier>();
    Widget section(IconData icon, String title, Widget control) => Card(
          child: Padding(
            padding: const EdgeInsets.all(Insets.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Icon(icon, color: context.colors.primary),
                    const SizedBox(width: Insets.sm),
                    Text(title,
                        style:
                            context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                  ],
                ),
                const SizedBox(height: Insets.md),
                SizedBox(width: double.infinity, child: control),
              ],
            ),
          ),
        );

    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.settings_title.tr())),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        children: [
          section(
            LucideIcons.languages,
            LocaleKeys.settings_language.tr(),
            SegmentedButton<String>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: 'ar', label: Text(LocaleKeys.settings_arabic.tr())),
                ButtonSegment(value: 'en', label: Text(LocaleKeys.settings_english.tr())),
              ],
              selected: {context.locale.languageCode},
              onSelectionChanged: (v) => context.setLocale(Locale(v.first)),
            ),
          ),
          const SizedBox(height: Insets.md),
          section(
            LucideIcons.palette,
            LocaleKeys.settings_theme.tr(),
            SegmentedButton<ThemeMode>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(
                  value: ThemeMode.system,
                  icon: const Icon(LucideIcons.sunMoon),
                  label: Text(LocaleKeys.settings_system.tr()),
                ),
                ButtonSegment(
                  value: ThemeMode.light,
                  icon: const Icon(LucideIcons.sun),
                  label: Text(LocaleKeys.settings_light.tr()),
                ),
                ButtonSegment(
                  value: ThemeMode.dark,
                  icon: const Icon(LucideIcons.moon),
                  label: Text(LocaleKeys.settings_dark.tr()),
                ),
              ],
              selected: {theme.themeMode},
              onSelectionChanged: (v) => theme.setThemeMode(v.first),
            ),
          ),
        ],
      ),
    );
  }
}
