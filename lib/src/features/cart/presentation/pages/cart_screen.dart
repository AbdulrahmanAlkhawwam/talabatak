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
import '../../../../core/widgets/state_views.dart';
import '../../../auth/presentation/pages/password_field.dart' show SubmitButton;
import '../../../home/presentation/pages/main_screen.dart';
import '../../../product/domain/entities/product.dart';
import '../bloc/cart_bloc.dart';

class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<CartBloc>().state;
    return BlocListener<CartBloc, CartState>(
      listenWhen: (_, s) => s.message != null,
      listener: (context, s) => context.showError(s.message!),
      child: Scaffold(
        appBar: AppBar(title: Text(LocaleKeys.cart_title.tr())),
        body: state.loading
            ? const SkeletonList(itemHeight: 88)
            : state.items.isEmpty
                ? EmptyView(
                    icon: LucideIcons.shoppingBag,
                    title: LocaleKeys.cart_empty_title.tr(),
                    body: LocaleKeys.cart_empty_body.tr(),
                    actionLabel: LocaleKeys.cart_browse.tr(),
                    onAction: () => MainScreen.goTo(MainTab.shops),
                  )
                : ListView(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    children: [
                      for (final item in state.items) ...[
                        _CartLine(item),
                        const SizedBox(height: Insets.md),
                      ],
                      const SizedBox(height: Insets.sm),
                      _Summary(state),
                    ],
                  ),
        bottomNavigationBar: state.items.isEmpty
            ? null
            : Padding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
                child: SubmitButton(
                  label: '${LocaleKeys.cart_order_now.tr()} · ${state.total.asPrice}',
                  busy: state.placingOrder,
                  onPressed: () => context.read<CartBloc>().add(OrderPlaced()),
                ),
              ),
      ),
    );
  }
}

class _CartLine extends StatelessWidget {
  final Product item;

  const _CartLine(this.item);

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<CartBloc>();
    final text = context.textTheme;
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      onDismissed: (_) => bloc.add(CartItemRemoved(item.id, all: true)),
      background: Container(
        alignment: AlignmentDirectional.centerEnd,
        padding: const EdgeInsets.symmetric(horizontal: Insets.xl),
        decoration: BoxDecoration(
          color: context.colors.errorContainer,
          borderRadius: BorderRadius.circular(Radii.md),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(LocaleKeys.cart_remove.tr(),
                style: text.labelLarge?.copyWith(color: context.colors.onErrorContainer)),
            const SizedBox(width: Insets.sm),
            Icon(LucideIcons.trash2, color: context.colors.onErrorContainer),
          ],
        ),
      ),
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(Insets.sm),
          child: Row(
            children: [
              AppImage(item.image,
                  width: 72, height: 72, borderRadius: BorderRadius.circular(Radii.sm)),
              const SizedBox(width: Insets.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      item.price.asPrice,
                      style: text.bodySmall?.copyWith(color: context.colors.onSurfaceVariant),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      item.total.asPrice,
                      style: text.titleSmall?.copyWith(
                        color: context.colors.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              QuantityStepper(
                compact: true,
                min: 0,
                value: item.quantity,
                onChanged: (v) => v > item.quantity
                    ? bloc.add(CartItemAdded(item))
                    : bloc.add(CartItemRemoved(item.id)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  final CartState state;

  const _Summary(this.state);

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(Insets.lg),
        child: Column(
          children: [
            Row(
              children: [
                Text(
                  LocaleKeys.cart_summary.tr(),
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
            const SizedBox(height: Insets.sm),
            for (final item in state.items)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 3),
                child: Row(
                  children: [
                    Expanded(
                      child: Text(
                        '${item.name} × ${item.quantity}',
                        style: text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    ),
                    Text(item.total.asPrice, style: text.bodyMedium),
                  ],
                ),
              ),
            const Padding(padding: EdgeInsets.symmetric(vertical: Insets.sm), child: Divider()),
            Row(
              children: [
                Expanded(
                  child: Text(
                    LocaleKeys.cart_total.tr(),
                    style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                Text(
                  state.total.asPrice,
                  style: text.titleMedium?.copyWith(
                    color: context.colors.primary,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
