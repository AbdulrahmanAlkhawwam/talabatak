import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_image.dart';
import '../../domain/entities/order.dart';
import '../pages/order_details_screen.dart';
import 'order_status_badge.dart';

class OrderCard extends StatelessWidget {
  final Order order;

  const OrderCard(this.order, {super.key});

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    final pictures = order.products.take(4).toList();
    return Card(
      child: InkWell(
        onTap: () => context.push(OrderDetailsScreen(orderId: order.id)),
        child: Padding(
          padding: const EdgeInsets.all(Insets.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.orders_number.tr(args: ['${order.id}']),
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  OrderStatusBadge(order.status),
                ],
              ),
              const SizedBox(height: Insets.xs),
              Text(
                order.createdAt.friendly(context),
                style: text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
              ),
              const SizedBox(height: Insets.md),
              Row(
                children: [
                  for (final p in pictures)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: 6),
                      child: AppImage(p.image,
                          width: 40, height: 40, borderRadius: BorderRadius.circular(Radii.sm)),
                    ),
                  const Spacer(),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        LocaleKeys.orders_items.tr(args: ['${order.itemCount}']),
                        style: text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                      Text(
                        order.price.asPrice,
                        style: text.titleMedium?.copyWith(
                          color: context.colors.primary,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
