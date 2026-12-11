import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../home/presentation/pages/main_screen.dart';
import '../../domain/entities/order.dart';
import '../bloc/order_bloc.dart';
import '../widgets/order_card.dart';
import '../widgets/order_status_badge.dart';

class OrdersScreen extends StatefulWidget {
  const OrdersScreen({super.key});

  @override
  State<OrdersScreen> createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  /// null shows every order.
  OrderStatus? _filter;

  @override
  Widget build(BuildContext context) {
    final state = context.watch<OrderBloc>().state;
    final bloc = context.read<OrderBloc>();
    final orders =
        _filter == null ? state.orders : state.orders.where((o) => o.status == _filter).toList();

    Future<void> refresh() async {
      bloc.add(OrdersRequested());
      await bloc.stream.firstWhere((s) => s.status != LoadStatus.loading);
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.orders_title.tr()),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              children: [
                for (final status in <OrderStatus?>[null, ...OrderStatus.values]) ...[
                  if (status != null) const SizedBox(width: Insets.sm),
                  ChoiceChip(
                    label: Text(status?.label ?? LocaleKeys.orders_all.tr()),
                    selected: _filter == status,
                    onSelected: (_) => setState(() => _filter = status),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: switch (state.status) {
        LoadStatus.loading => const SkeletonList(itemHeight: 120),
        LoadStatus.error =>
          ErrorView(message: state.message, onRetry: () => bloc.add(OrdersRequested())),
        LoadStatus.ready when state.orders.isEmpty => EmptyView(
            icon: LucideIcons.receiptText,
            title: LocaleKeys.orders_empty_title.tr(),
            body: LocaleKeys.orders_empty_body.tr(),
            actionLabel: LocaleKeys.cart_browse.tr(),
            onAction: () => MainScreen.goTo(MainTab.shops),
          ),
        LoadStatus.ready => RefreshIndicator(
            onRefresh: refresh,
            child: orders.isEmpty
                ? ListView(children: [
                    const SizedBox(height: 80),
                    EmptyView(
                        icon: LucideIcons.funnelX, title: LocaleKeys.orders_empty_filter.tr()),
                  ])
                : ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: orders.length,
                    separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
                    itemBuilder: (_, i) => OrderCard(orders[i]),
                  ),
          ),
      },
    );
  }
}
