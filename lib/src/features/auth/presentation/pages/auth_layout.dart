import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/widgets/common.dart';

/// Shared look of the login, sign-up and code screens: a faded food pattern,
/// a big red title and the form underneath.
class AuthLayout extends StatelessWidget {
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final bool showBack;

  const AuthLayout({
    super.key,
    required this.title,
    this.subtitle,
    required this.children,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            top: 0,
            left: 0,
            right: 0,
            child: Opacity(
              opacity: context.isDark ? 0.5 : 1,
              child: Image.asset('assets/images/food_pattern.png', fit: BoxFit.cover),
            ),
          ),
          SafeArea(
            child: CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(8, 4, 8, 0),
                    child: SizedBox(
                      height: 48,
                      child: showBack
                          ? const Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: BackButton(),
                            )
                          : null,
                    ),
                  ),
                ),
                SliverPadding(
                  padding: Insets.screen.copyWith(bottom: Insets.xl),
                  sliver: SliverList.list(
                    children: [
                      const SizedBox(height: Insets.xl),
                      const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: AppLogo(size: 44),
                      ),
                      const SizedBox(height: Insets.lg),
                      Text(
                        title,
                        style: context.textTheme.headlineMedium?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (subtitle != null) ...[
                        const SizedBox(height: Insets.sm),
                        Text(
                          subtitle!,
                          style: context.textTheme.bodyMedium
                              ?.copyWith(color: context.colors.onSurfaceVariant),
                        ),
                      ],
                      const SizedBox(height: Insets.xl),
                      ...children,
                    ],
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

/// A small note telling testers which demo values the local server accepts.
class DemoHint extends StatelessWidget {
  final String text;

  const DemoHint(this.text, {super.key});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: context.colors.tertiaryContainer.withValues(alpha: 0.55),
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Row(
          children: [
            Icon(Icons.info_outline_rounded, size: 18, color: context.colors.onTertiaryContainer),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                text,
                style: context.textTheme.bodySmall
                    ?.copyWith(color: context.colors.onTertiaryContainer),
              ),
            ),
          ],
        ),
      );
}
