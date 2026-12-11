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
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../home/presentation/pages/main_screen.dart';
import '../../../shop/presentation/bloc/catalog_cubit.dart';
import '../../domain/entities/product.dart';
import '../widgets/product_tile.dart';

class ProductDetailsScreen extends StatefulWidget {
  final Product product;

  const ProductDetailsScreen({super.key, required this.product});

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _amount = 1;

  void _add() {
    context.read<CartBloc>().add(CartItemAdded(widget.product, amount: _amount));
    context.showSuccess(
      LocaleKeys.product_added.tr(),
      action: SnackBarAction(
        label: LocaleKeys.product_view_cart.tr(),
        onPressed: () => MainScreen.goTo(MainTab.cart),
      ),
    );
    context.pop();
  }

  @override
  Widget build(BuildContext context) {
    final product = widget.product;
    final text = context.textTheme;
    final category = context.select<CatalogCubit, String?>(
      (c) => c.state.dishCategoryName(product.categoryId),
    );
    final inCart = context.select<CartBloc, int>((b) => b.state.quantityOf(product.id));

    return Scaffold(
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            pinned: true,
            expandedHeight: 320,
            foregroundColor: Colors.white,
            iconTheme: const IconThemeData(color: Colors.white),
            backgroundColor: context.colors.primary,
            actions: [
              Padding(
                padding: const EdgeInsetsDirectional.only(end: 8),
                child: FavoriteButton(product, filledBackground: true),
              ),
            ],
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  Hero(tag: 'product-${product.id}', child: AppImage(product.image)),
                  const DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.center,
                        colors: [Color(0x80000000), Colors.transparent],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          SliverPadding(
            padding: Insets.screen.copyWith(top: Insets.xl, bottom: Insets.xl),
            sliver: SliverList.list(children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Text(
                      product.name,
                      style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: Insets.md),
                  Text(
                    product.price.asPrice,
                    style: text.headlineSmall?.copyWith(
                      color: context.colors.primary,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ],
              ),
              if (category != null || inCart > 0) ...[
                const SizedBox(height: Insets.md),
                Wrap(
                  spacing: Insets.sm,
                  runSpacing: Insets.sm,
                  children: [
                    if (category != null)
                      StatusBadge(
                        label: category,
                        color: context.colors.onTertiaryContainer,
                        background: context.colors.tertiaryContainer,
                        icon: LucideIcons.chefHat,
                      ),
                    if (inCart > 0)
                      StatusBadge(
                        label: '${LocaleKeys.nav_cart.tr()} · $inCart',
                        color: context.colors.onPrimaryContainer,
                        background: context.colors.primaryContainer,
                        icon: LucideIcons.shoppingBag,
                      ),
                  ],
                ),
              ],
              if ((product.description ?? '').isNotEmpty) ...[
                const SizedBox(height: Insets.xl),
                Text(
                  LocaleKeys.product_description.tr(),
                  style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: Insets.sm),
                Text(
                  product.description!,
                  style: text.bodyLarge?.copyWith(color: context.colors.onSurfaceVariant),
                ),
              ],
              const SizedBox(height: Insets.xl),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      LocaleKeys.product_amount.tr(),
                      style: text.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                  ),
                  QuantityStepper(
                    value: _amount,
                    onChanged: (v) => setState(() => _amount = v),
                  ),
                ],
              ),
            ]),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          child: FilledButton.icon(
            onPressed: _add,
            icon: const Icon(LucideIcons.shoppingCart),
            label: Text(LocaleKeys.product_add.tr(args: [(product.price * _amount).asPrice])),
          ),
        ),
      ),
    );
  }
}
