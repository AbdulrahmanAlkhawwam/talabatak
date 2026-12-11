import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';

/// Shared look of the login, sign-up and code screens, after the design file:
/// a big centred red title, a faded dish under it and the form below.
class AuthLayout extends StatelessWidget {
  final String title;
  final String? subtitle;

  /// The dish under the title (assets/images/*_dish.png); none on the code screen.
  final String? image;
  final List<Widget> children;
  final bool showBack;

  const AuthLayout({
    super.key,
    required this.title,
    this.subtitle,
    this.image,
    required this.children,
    this.showBack = false,
  });

  @override
  Widget build(BuildContext context) {
    // No app bar here, so set the status bar icons ourselves (the red
    // onboarding screen before this one leaves them white).
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: context.isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.only(bottom: Insets.xl),
            children: [
              SizedBox(
                height: 48,
                child: showBack
                    ? const Align(
                        alignment: AlignmentDirectional.centerStart,
                        child: Padding(
                          padding: EdgeInsetsDirectional.only(start: Insets.xs),
                          child: BackButton(),
                        ),
                      )
                    : null,
              ),
              const SizedBox(height: Insets.md),
              Padding(
                padding: Insets.screen,
                child: Text(
                  title,
                  textAlign: TextAlign.center,
                  style: context.textTheme.headlineLarge?.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              if (subtitle != null)
                Padding(
                  padding: Insets.screen.copyWith(top: Insets.sm),
                  child: Text(
                    subtitle!,
                    textAlign: TextAlign.center,
                    style: context.textTheme.bodyMedium
                        ?.copyWith(color: context.colors.onSurfaceVariant),
                  ),
                ),
              if (image != null) _Dish(image!) else const SizedBox(height: Insets.xxl),
              Padding(
                padding: Insets.screen,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: children,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// The dish faded into the page at the top and bottom, like the photos in
/// the design (softer in dark mode).
class _Dish extends StatelessWidget {
  final String asset;

  const _Dish(this.asset);

  @override
  Widget build(BuildContext context) => Opacity(
        opacity: context.isDark ? 0.4 : 0.75,
        child: ShaderMask(
          blendMode: BlendMode.dstIn,
          shaderCallback: (rect) => const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.transparent, Colors.black, Colors.black, Colors.transparent],
            stops: [0, 0.12, 0.72, 1],
          ).createShader(rect),
          child: Image.asset(asset, height: 250, width: double.infinity, fit: BoxFit.cover),
        ),
      );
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
            Icon(LucideIcons.info, size: 18, color: context.colors.onTertiaryContainer),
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
