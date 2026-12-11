import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/widgets/common.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../auth/presentation/pages/profile_screen.dart';
import '../../../favorite/presentation/pages/favorites_screen.dart';
import '../../../settings/presentation/pages/settings_screen.dart';
import '../../domain/entities/user.dart';
import '../bloc/user_bloc.dart';

/// The red side menu from the design.
class AppDrawer extends StatelessWidget {
  const AppDrawer({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select<UserBloc, User?>((b) => b.state.user);
    void open(Widget page) {
      Navigator.pop(context);
      context.push(page);
    }

    Widget item(IconData icon, String label, VoidCallback onTap) => ListTile(
          leading: Icon(icon, color: Colors.white),
          title: Text(
            label,
            style: context.textTheme.titleMedium?.copyWith(color: Colors.white),
          ),
          contentPadding: const EdgeInsets.symmetric(horizontal: Insets.xl),
          onTap: onTap,
        );

    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Drawer(
        child: SafeArea(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Insets.xl, Insets.xl, Insets.xl, Insets.lg),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    InitialsAvatar(user?.initials ?? '', radius: 34, onRed: true),
                    const SizedBox(height: Insets.md),
                    Text(
                      user?.fullName ?? '',
                      style: context.textTheme.titleLarge
                          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                    if (user != null)
                      Text(
                        user.displayPhone,
                        textDirection: ui.TextDirection.ltr,
                        style: context.textTheme.bodyMedium?.copyWith(color: Colors.white70),
                      ),
                  ],
                ),
              ),
              const Divider(color: Colors.white24, indent: Insets.xl, endIndent: Insets.xl),
              const SizedBox(height: Insets.sm),
              item(LucideIcons.user, LocaleKeys.drawer_profile.tr(),
                  () => open(const ProfileScreen())),
              item(LucideIcons.heart, LocaleKeys.drawer_favorites.tr(),
                  () => open(const FavoritesScreen())),
              item(LucideIcons.settings, LocaleKeys.drawer_settings.tr(),
                  () => open(const SettingsScreen())),
              const Spacer(),
              Padding(
                padding: const EdgeInsets.only(bottom: Insets.lg),
                child: item(LucideIcons.logOut, LocaleKeys.drawer_sign_out.tr(), () {
                  Navigator.pop(context);
                  context.read<AuthBloc>().add(LogoutRequested());
                }),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
