import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../localization/keys.g.dart';
import '../theme/app_colors.dart';
import '../theme/app_theme.dart';
import '../utils/app_context.dart';

class AppLogo extends StatelessWidget {
  final double size;

  /// On a red background the tile turns light, like the design's icon tile.
  final bool onRed;

  /// Adds the TALABATAK name next to the tile.
  final bool showName;

  const AppLogo({super.key, this.size = 40, this.onRed = false, this.showName = false});

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.12),
      decoration: BoxDecoration(
        color: onRed ? AppColors.paper : context.colors.primary,
        borderRadius: BorderRadius.circular(size * 0.24),
      ),
      // The delivery helmet from the design file.
      child: Image.asset(
        'assets/images/helmet.png',
        semanticLabel: showName ? null : LocaleKeys.app_name.tr(),
      ),
    );
    if (!showName) return tile;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        tile,
        SizedBox(width: size * 0.28),
        // The brand name is always Latin, so it keeps Poppins in Arabic too.
        Text(
          'TALABATAK',
          style: GoogleFonts.poppins(
            fontSize: size * 0.46,
            fontWeight: FontWeight.w800,
            letterSpacing: 0.5,
            color: onRed ? Colors.white : context.colors.primary,
          ),
        ),
      ],
    );
  }
}

/// A title with an optional "See all" link.
class SectionHeader extends StatelessWidget {
  final String title;
  final VoidCallback? onSeeAll;

  const SectionHeader(this.title, {super.key, this.onSeeAll});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(20, Insets.xl, 8, Insets.sm),
        child: Row(
          children: [
            Expanded(
              child: Text(
                title,
                style: context.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
              ),
            ),
            if (onSeeAll != null)
              TextButton(onPressed: onSeeAll, child: Text(LocaleKeys.home_see_all.tr())),
          ],
        ),
      );
}

/// Round avatar with the user's initials (the app has no profile photos).
class InitialsAvatar extends StatelessWidget {
  final String initials;
  final double radius;
  final bool onRed;

  const InitialsAvatar(this.initials, {super.key, this.radius = 32, this.onRed = false});

  @override
  Widget build(BuildContext context) => CircleAvatar(
        radius: radius,
        backgroundColor: onRed ? Colors.white : context.colors.primaryContainer,
        child: Text(
          initials.isEmpty ? '?' : initials,
          style: TextStyle(
            fontSize: radius * 0.7,
            fontWeight: FontWeight.w700,
            color: onRed ? AppColors.red : context.colors.onPrimaryContainer,
          ),
        ),
      );
}

/// − 2 + control for amounts.
class QuantityStepper extends StatelessWidget {
  final int value;
  final ValueChanged<int> onChanged;
  final int min;
  final int max;
  final bool compact;

  const QuantityStepper({
    super.key,
    required this.value,
    required this.onChanged,
    this.min = 1,
    this.max = 99,
    this.compact = false,
  });

  @override
  Widget build(BuildContext context) {
    final size = compact ? 32.0 : 44.0;
    Widget button(IconData icon, int next, bool enabled) => SizedBox(
          width: size,
          height: size,
          child: IconButton.filled(
            style: IconButton.styleFrom(
              backgroundColor: context.colors.primaryContainer,
              foregroundColor: context.colors.onPrimaryContainer,
              disabledBackgroundColor: context.colors.surfaceContainerHigh,
            ),
            padding: EdgeInsets.zero,
            iconSize: compact ? 18 : 22,
            onPressed: enabled ? () => onChanged(next) : null,
            icon: Icon(icon),
          ),
        );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        button(LucideIcons.minus, value - 1, value > min),
        SizedBox(
          width: compact ? 36 : 48,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: (compact ? context.textTheme.titleSmall : context.textTheme.titleLarge)
                ?.copyWith(fontWeight: FontWeight.w700),
          ),
        ),
        button(LucideIcons.plus, value + 1, value < max),
      ],
    );
  }
}

/// Small coloured label, such as "Open" or "Delivered".
class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;
  final Color background;
  final IconData? icon;

  const StatusBadge({
    super.key,
    required this.label,
    required this.color,
    required this.background,
    this.icon,
  });

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(color: background, borderRadius: BorderRadius.circular(99)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 14, color: color),
              const SizedBox(width: 4),
            ],
            Text(
              label,
              style: context.textTheme.labelMedium
                  ?.copyWith(color: color, fontWeight: FontWeight.w600),
            ),
          ],
        ),
      );
}

/// Asks before something that can't be undone. Returns true when confirmed.
Future<bool> confirmAction(
  BuildContext context, {
  required String title,
  required String body,
  required String confirmLabel,
  String? cancelLabel,
  bool destructive = true,
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      title: Text(title),
      content: Text(body),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, false),
          child: Text(cancelLabel ?? LocaleKeys.common_cancel.tr()),
        ),
        FilledButton(
          style: destructive
              ? FilledButton.styleFrom(
                  backgroundColor: context.colors.error,
                  foregroundColor: context.colors.onError,
                  minimumSize: const Size(64, 44),
                )
              : FilledButton.styleFrom(minimumSize: const Size(64, 44)),
          onPressed: () => Navigator.pop(context, true),
          child: Text(confirmLabel),
        ),
      ],
    ),
  );
  return result ?? false;
}
