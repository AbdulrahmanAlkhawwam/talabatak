import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';

/// First-run screen, after the design file. "Get started" calls [onStart],
/// which remembers it was seen and shows the login screen.
class WelcomeScreen extends StatelessWidget {
  final VoidCallback onStart;

  const WelcomeScreen({super.key, required this.onStart});

  @override
  Widget build(BuildContext context) {
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.red,
        body: SafeArea(
          child: LayoutBuilder(
            builder: (context, box) {
              final w = box.maxWidth;
              final h = box.maxHeight;
              return Stack(
                clipBehavior: Clip.none,
                children: [
                  // The rider from the design, larger than the screen so it
                  // runs off both edges.
                  Positioned(
                    top: h * 0.16,
                    left: -w * 0.22,
                    width: w * 1.5,
                    child: Image.asset(
                      'assets/images/rider.webp',
                      excludeFromSemantics: true,
                      fit: BoxFit.contain,
                    ),
                  ),
                  Positioned(
                    top: h * 0.08,
                    left: Insets.xl,
                    right: Insets.xl,
                    child: Text(
                      LocaleKeys.welcome_title.tr(),
                      textAlign: TextAlign.center,
                      style: context.textTheme.displayMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                        height: 1.15,
                        shadows: const [Shadow(color: Color(0x55000000), blurRadius: 12)],
                      ),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: Insets.xl,
                    child: FractionallySizedBox(
                      widthFactor: 0.8,
                      child: FilledButton(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.red,
                        ),
                        onPressed: onStart,
                        child: Text(LocaleKeys.welcome_start.tr()),
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
