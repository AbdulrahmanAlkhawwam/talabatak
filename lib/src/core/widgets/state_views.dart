import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:shimmer/shimmer.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../localization/keys.g.dart';
import '../theme/app_theme.dart';
import '../utils/app_context.dart';
import '../utils/message.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

/// A friendly message with an icon, for empty lists and errors.
class EmptyView extends StatelessWidget {
  final IconData icon;
  final String title;
  final String? body;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool isError;

  const EmptyView({
    super.key,
    required this.icon,
    required this.title,
    this.body,
    this.actionLabel,
    this.onAction,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.colors;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Insets.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                color: isError ? colors.errorContainer : colors.primaryContainer,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                size: 44,
                color: isError ? colors.onErrorContainer : colors.primary,
              ),
            ),
            const SizedBox(height: Insets.xl),
            Text(
              title,
              textAlign: TextAlign.center,
              style: context.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            if (body != null) ...[
              const SizedBox(height: Insets.sm),
              Text(
                body!,
                textAlign: TextAlign.center,
                style: context.textTheme.bodyMedium?.copyWith(color: colors.onSurfaceVariant),
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: Insets.xl),
              FilledButton(onPressed: onAction, child: Text(actionLabel!)),
            ],
          ],
        ),
      ),
    );
  }
}

/// Shown when loading failed, with a button to try again.
class ErrorView extends StatelessWidget {
  final Message? message;
  final VoidCallback onRetry;

  const ErrorView({super.key, required this.message, required this.onRetry});

  @override
  Widget build(BuildContext context) => EmptyView(
        icon: LucideIcons.wifiOff,
        title: message?.text ?? LocaleKeys.errors_generic.tr(),
        actionLabel: LocaleKeys.common_retry.tr(),
        onAction: onRetry,
        isError: true,
      );
}

/// Grey blocks that pulse while content loads.
class SkeletonBox extends StatelessWidget {
  final double? width;
  final double height;
  final double radius;

  const SkeletonBox({super.key, this.width, required this.height, this.radius = Radii.md});

  @override
  Widget build(BuildContext context) => Shimmer.fromColors(
        baseColor: context.colors.surfaceContainerHigh,
        highlightColor: context.colors.surfaceContainerLow,
        child: Container(
          width: width,
          height: height,
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHigh,
            borderRadius: BorderRadius.circular(radius),
          ),
        ),
      );
}

/// A column of skeleton cards, used while lists load.
class SkeletonList extends StatelessWidget {
  final int count;
  final double itemHeight;

  const SkeletonList({super.key, this.count = 5, this.itemHeight = 96});

  @override
  Widget build(BuildContext context) => ListView.separated(
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.all(20),
        itemCount: count,
        separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
        itemBuilder: (_, __) => SkeletonBox(height: itemHeight),
      );
}
