import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import 'message.dart';

extension AppNavigation on BuildContext {
  Future<T?> push<T>(Widget page) =>
      Navigator.of(this).push<T>(MaterialPageRoute(builder: (_) => page));

  /// Opens [page] and removes every screen behind it.
  Future<T?> pushAndClear<T>(Widget page) => Navigator.of(this).pushAndRemoveUntil<T>(
        MaterialPageRoute(builder: (_) => page),
        (_) => false,
      );

  void pop<T>([T? value]) => Navigator.of(this).pop<T>(value);
}

extension AppThemeContext on BuildContext {
  ColorScheme get colors => Theme.of(this).colorScheme;

  TextTheme get textTheme => Theme.of(this).textTheme;

  bool get isDark => Theme.of(this).brightness == Brightness.dark;
}

extension AppSnackBar on BuildContext {
  void showSuccess(String text, {SnackBarAction? action}) => _show(
        text,
        icon: LucideIcons.circleCheck,
        background: colors.inverseSurface,
        foreground: colors.onInverseSurface,
        iconColor: colors.secondary,
        action: action,
      );

  void showError(Message message) => _show(
        message.text,
        icon: LucideIcons.circleAlert,
        background: colors.errorContainer,
        foreground: colors.onErrorContainer,
        iconColor: colors.onErrorContainer,
      );

  void _show(
    String text, {
    required IconData icon,
    required Color background,
    required Color foreground,
    required Color iconColor,
    SnackBarAction? action,
  }) {
    final messenger = ScaffoldMessenger.of(this);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: background,
        duration: const Duration(seconds: 3),
        action: action,
        // Flutter keeps snackbars that have an action until they are closed;
        // these are short notices, so let them go after [duration].
        persist: false,
        content: Row(
          children: [
            Icon(icon, color: iconColor),
            const SizedBox(width: 12),
            Expanded(
              child: Text(text, style: textTheme.bodyMedium?.copyWith(color: foreground)),
            ),
          ],
        ),
      ),
    );
  }
}
