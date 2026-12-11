import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/order.dart';

extension OrderStatusLabel on OrderStatus {
  String get label => switch (this) {
        OrderStatus.pending => LocaleKeys.orders_pending.tr(),
        OrderStatus.completed => LocaleKeys.orders_completed.tr(),
        OrderStatus.cancelled => LocaleKeys.orders_cancelled.tr(),
      };
}

/// Amber for pending, green for delivered, red for cancelled.
class OrderStatusBadge extends StatelessWidget {
  final OrderStatus status;

  const OrderStatusBadge(this.status, {super.key});

  @override
  Widget build(BuildContext context) {
    final dark = context.isDark;
    final (Color fg, Color bg, IconData icon) = switch (status) {
      OrderStatus.pending => (
          dark ? const Color(0xFFFFD08A) : const Color(0xFF8A5300),
          dark ? const Color(0xFF4A3510) : const Color(0xFFFFEBC7),
          LucideIcons.clock,
        ),
      OrderStatus.completed => (
          dark ? const Color(0xFFA2F5D5) : const Color(0xFF0B6B47),
          dark ? const Color(0xFF0F5139) : const Color(0xFFD6F8EA),
          LucideIcons.circleCheck,
        ),
      OrderStatus.cancelled => (
          context.colors.onErrorContainer,
          context.colors.errorContainer,
          LucideIcons.circleX,
        ),
    };
    return StatusBadge(label: status.label, color: fg, background: bg, icon: icon);
  }
}
