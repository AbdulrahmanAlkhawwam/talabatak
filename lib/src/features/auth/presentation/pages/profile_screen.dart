import 'dart:ui' as ui;

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../home/presentation/bloc/user_bloc.dart';
import '../bloc/auth_bloc.dart';
import 'edit_profile_screen.dart';
import 'location_preview.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _delete(BuildContext context) async {
    final ok = await confirmAction(
      context,
      title: LocaleKeys.profile_delete_title.tr(),
      body: LocaleKeys.profile_delete_body.tr(),
      confirmLabel: LocaleKeys.common_delete.tr(),
    );
    if (ok && context.mounted) context.read<UserBloc>().add(AccountDeleted());
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<UserBloc>().state;
    final user = state.user;
    final text = context.textTheme;
    return BlocListener<UserBloc, UserState>(
      listenWhen: (_, s) => s.message != null,
      listener: (context, s) => context.showError(s.message!),
      child: Scaffold(
        appBar: AppBar(
          title: Text(LocaleKeys.profile_title.tr()),
          actions: [
            if (user != null)
              IconButton(
                tooltip: LocaleKeys.profile_edit.tr(),
                onPressed: () => context.push(EditProfileScreen(user: user)),
                icon: const Icon(LucideIcons.pencil),
              ),
          ],
        ),
        body: switch (state.status) {
          _ when user != null => ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
              children: [
                Center(child: InitialsAvatar(user.initials, radius: 48)),
                const SizedBox(height: Insets.md),
                Text(
                  user.fullName,
                  textAlign: TextAlign.center,
                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: Insets.xl),
                Card(
                  child: Column(
                    children: [
                      ListTile(
                        leading: const Icon(LucideIcons.user),
                        title: Text(user.fullName),
                      ),
                      const Divider(indent: 56),
                      ListTile(
                        leading: const Icon(LucideIcons.phone),
                        title: Text(user.displayPhone,
                            textDirection: ui.TextDirection.ltr, textAlign: TextAlign.start),
                      ),
                    ],
                  ),
                ),
                SectionHeaderPadding(LocaleKeys.profile_location.tr()),
                LocationPreview(
                  location: user.location,
                  onTap: () => context.push(EditProfileScreen(user: user)),
                ),
                const SizedBox(height: Insets.xxl),
                FilledButton.icon(
                  onPressed: () => context.read<AuthBloc>().add(LogoutRequested()),
                  icon: const Icon(LucideIcons.logOut),
                  label: Text(LocaleKeys.profile_logout.tr()),
                ),
                const SizedBox(height: Insets.sm),
                TextButton.icon(
                  style: TextButton.styleFrom(foregroundColor: context.colors.error),
                  onPressed: state.saving ? null : () => _delete(context),
                  icon: const Icon(LucideIcons.trash2),
                  label: Text(LocaleKeys.profile_delete.tr()),
                ),
              ],
            ),
          LoadStatus.error => ErrorView(
              message: state.message,
              onRetry: () => context.read<UserBloc>().add(ProfileRequested()),
            ),
          _ => const LoadingView(),
        },
      ),
    );
  }
}

/// A small label above a card, aligned with the card's edge.
class SectionHeaderPadding extends StatelessWidget {
  final String title;

  const SectionHeaderPadding(this.title, {super.key});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, Insets.xl, 4, Insets.sm),
        child: Text(
          title,
          style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
      );
}
