import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/service_locator/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../product/presentation/widgets/product_tile.dart';
import '../../domain/entities/shop.dart';
import '../bloc/catalog_cubit.dart';
import '../bloc/shop_details_cubit.dart';
import '../widgets/shop_card.dart';

class ShopDetailsScreen extends StatelessWidget {
  final Shop shop;

  const ShopDetailsScreen({super.key, required this.shop});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => ShopDetailsCubit(
          shopId: shop.id,
          initialShop: shop,
          getShopDetailsUC: sl(),
          productRepository: sl(),
        )..load(),
        child: const _ShopDetailsView(),
      );
}

class _ShopDetailsView extends StatelessWidget {
  const _ShopDetailsView();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ShopDetailsCubit>().state;
    final cubit = context.read<ShopDetailsCubit>();
    final catalog = context.watch<CatalogCubit>().state;
    final shop = state.shop!;
    final text = context.textTheme;

    final categories =
        catalog.dishCategories.where((c) => state.categoryIds.contains(c.id)).toList();

    return Scaffold(
      body: RefreshIndicator(
        onRefresh: cubit.load,
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              pinned: true,
              expandedHeight: 220,
              foregroundColor: Colors.white,
              iconTheme: const IconThemeData(color: Colors.white),
              actionsIconTheme: const IconThemeData(color: Colors.white),
              titleTextStyle: context.textTheme.titleLarge
                  ?.copyWith(color: Colors.white, fontWeight: FontWeight.w600),
              backgroundColor: context.colors.primary,
              title: Text(shop.name),
              flexibleSpace: FlexibleSpaceBar(
                collapseMode: CollapseMode.parallax,
                background: Stack(
                  fit: StackFit.expand,
                  children: [
                    Hero(tag: 'shop-${shop.id}', child: AppImage(shop.imagePath)),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [Color(0x99000000), Colors.transparent, Color(0x66000000)],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: Insets.screen.copyWith(top: Insets.lg),
              sliver: SliverList.list(children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        shop.name,
                        style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                      ),
                    ),
                    ShopStatusBadge(isOpen: shop.isOpen),
                  ],
                ),
                const SizedBox(height: Insets.xs),
                Row(
                  children: [
                    Icon(LucideIcons.mapPin, size: 18, color: context.colors.onSurfaceVariant),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        shop.address,
                        style: text.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
                      ),
                    ),
                  ],
                ),
                if (shop.description.isNotEmpty) ...[
                  const SizedBox(height: Insets.md),
                  Text(shop.description, style: text.bodyMedium),
                ],
                if (!shop.isOpen) ...[
                  const SizedBox(height: Insets.md),
                  Container(
                    padding: const EdgeInsets.all(Insets.md),
                    decoration: BoxDecoration(
                      color: context.colors.errorContainer,
                      borderRadius: BorderRadius.circular(Radii.md),
                    ),
                    child: Row(
                      children: [
                        Icon(LucideIcons.clock, color: context.colors.onErrorContainer),
                        const SizedBox(width: Insets.sm),
                        Expanded(
                          child: Text(
                            LocaleKeys.shops_closed_note.tr(),
                            style:
                                text.bodyMedium?.copyWith(color: context.colors.onErrorContainer),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: Insets.lg),
              ]),
            ),
            if (categories.length > 1)
              SliverToBoxAdapter(
                child: SizedBox(
                  height: 44,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: Insets.screen,
                    children: [
                      ChoiceChip(
                        label: Text(LocaleKeys.shops_all_dishes.tr()),
                        selected: state.categoryId == null,
                        onSelected: (_) => cubit.selectCategory(null),
                      ),
                      for (final c in categories) ...[
                        const SizedBox(width: Insets.sm),
                        ChoiceChip(
                          label: Text(c.name),
                          selected: state.categoryId == c.id,
                          onSelected: (_) => cubit.selectCategory(c.id),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ...switch (state.status) {
              LoadStatus.loading => [
                  SliverPadding(
                    padding: const EdgeInsets.all(20),
                    sliver: SliverList.separated(
                      itemCount: 4,
                      separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
                      itemBuilder: (_, __) => const SkeletonBox(height: 100),
                    ),
                  ),
                ],
              LoadStatus.error => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: ErrorView(message: state.message, onRetry: cubit.load),
                  ),
                ],
              LoadStatus.ready when state.products.isEmpty => [
                  SliverFillRemaining(
                    hasScrollBody: false,
                    child: EmptyView(
                      icon: LucideIcons.utensilsCrossed,
                      title: LocaleKeys.shops_no_products.tr(),
                    ),
                  ),
                ],
              LoadStatus.ready => [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
                    sliver: SliverList.separated(
                      itemCount: state.visibleProducts.length,
                      separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
                      itemBuilder: (_, i) => ProductTile(state.visibleProducts[i]),
                    ),
                  ),
                ],
            },
          ],
        ),
      ),
    );
  }
}
