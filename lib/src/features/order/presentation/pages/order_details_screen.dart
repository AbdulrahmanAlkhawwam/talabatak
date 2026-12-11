import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/common.dart';
import '../../domain/entities/order.dart';
import '../bloc/order_bloc.dart';
import '../widgets/order_status_badge.dart';

class OrderDetailsScreen extends StatelessWidget {
  final int orderId;

  const OrderDetailsScreen({super.key, required this.orderId});

  Future<void> _cancel(BuildContext context) async {
    final ok = await confirmAction(
      context,
      title: LocaleKeys.orders_cancel_title.tr(),
      body: LocaleKeys.orders_cancel_body.tr(),
      confirmLabel: LocaleKeys.orders_cancel.tr(),
      cancelLabel: LocaleKeys.orders_keep.tr(),
    );
    if (ok && context.mounted) context.read<OrderBloc>().add(OrderCancelled(orderId));
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<OrderBloc, OrderState>(
      listenWhen: (_, s) => s.message != null || s.cancelled,
      listener: (context, s) => s.message != null
          ? context.showError(s.message!)
          : context.showSuccess(LocaleKeys.orders_cancelled_done.tr()),
      builder: (context, state) {
        final order = state.byId(orderId);
        if (order == null) return Scaffold(appBar: AppBar());
        final text = context.textTheme;
        return Scaffold(
          appBar: AppBar(title: Text(LocaleKeys.orders_number.tr(args: ['${order.id}']))),
          body: ListView(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(Insets.lg),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              LocaleKeys.orders_details.tr(),
                              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
                            Text(
                              LocaleKeys.orders_placed
                                  .tr(args: [order.createdAt.friendly(context)]),
                              style:
                                  text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                            ),
                          ],
                        ),
                      ),
                      OrderStatusBadge(order.status),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: Insets.md),
              Card(
                child: Column(
                  children: [
                    for (final p in order.products)
                      ListTile(
                        contentPadding:
                            const EdgeInsets.symmetric(horizontal: Insets.lg, vertical: 4),
                        leading: AppImage(p.image,
                            width: 48, height: 48, borderRadius: BorderRadius.circular(Radii.sm)),
                        title: Text(p.name,
                            style: text.titleSmall?.copyWith(fontWeight: FontWeight.w600)),
                        subtitle: Text('${p.price.asPrice} × ${p.quantity}'),
                        trailing: Text(p.total.asPrice, style: text.titleSmall),
                      ),
                    const Divider(indent: Insets.lg, endIndent: Insets.lg),
                    Padding(
                      padding: const EdgeInsets.all(Insets.lg),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              LocaleKeys.cart_total.tr(),
                              style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                            ),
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
                    ),
                  ],
                ),
              ),
            ],
          ),
          bottomNavigationBar: order.status != OrderStatus.pending
              ? null
              : SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: context.colors.error,
                        side: BorderSide(color: context.colors.error),
                      ),
                      onPressed: state.cancellingId == order.id ? null : () => _cancel(context),
                      icon: state.cancellingId == order.id
                          ? const SizedBox.square(
                              dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                          : const Icon(LucideIcons.circleX),
                      label: Text(LocaleKeys.orders_cancel.tr()),
                    ),
                  ),
                ),
        );
      },
    );
  }
}
