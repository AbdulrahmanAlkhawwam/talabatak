import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/constants/strings.dart';
import '../../../../core/helpers/storage_helper.dart';
import '../../../../core/localization/keys.g.dart';
import '../../../../core/service_locator/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/widgets/common.dart';
import 'login_screen.dart';

/// First-run screen. After "Get started" it is not shown again.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _start(BuildContext context) async {
    await sl<StorageHelper>().setBool(welcomeSeenKey, true);
    if (!context.mounted) return;
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => const LoginScreen()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return AnnotatedRegion<SystemUiOverlayStyle>(
      value: SystemUiOverlayStyle.light,
      child: Scaffold(
        backgroundColor: AppColors.red,
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(28, 24, 28, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const AppLogo(size: 44, onRed: true, showName: true),
                const SizedBox(height: Insets.xl),
                Text(
                  LocaleKeys.welcome_title.tr(),
                  style: text.displaySmall?.copyWith(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    height: 1.1,
                  ),
                ),
                const SizedBox(height: Insets.md),
                Text(
                  LocaleKeys.welcome_body.tr(),
                  style: text.bodyLarge?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                ),
                Expanded(
                  child: Center(child: Image.asset('assets/images/welcome.png')),
                ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.red,
                    ),
                    onPressed: () => _start(context),
                    child: Text(LocaleKeys.welcome_start.tr()),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
