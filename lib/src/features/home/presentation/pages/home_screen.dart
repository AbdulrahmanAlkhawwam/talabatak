import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/app_image.dart';
import '../../../../core/widgets/common.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../favorite/presentation/bloc/favorite_bloc.dart';
import '../../../favorite/presentation/pages/favorites_screen.dart';
import '../../../product/domain/entities/product.dart';
import '../../../product/presentation/pages/product_details_screen.dart';
import '../../../shop/domain/entities/category.dart';
import '../../../shop/presentation/bloc/catalog_cubit.dart';
import '../../../shop/presentation/widgets/shop_card.dart';
import '../../../shop/presentation/widgets/type_icon.dart';
import '../bloc/user_bloc.dart';
import 'main_screen.dart';
import 'search_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  Future<void> _refresh(BuildContext context) async {
    context.read<FavoriteBloc>().add(FavoritesRequested());
    await context.read<CatalogCubit>().load();
  }

  void _openType(BuildContext context, Category type) {
    context.read<CatalogCubit>().selectType(type.id);
    MainScreen.goTo(MainTab.shops);
  }

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogCubit>().state;
    final firstName = context.select<UserBloc, String>((b) => b.state.user?.firstName ?? '');
    final text = context.textTheme;

    return SafeArea(
      bottom: false,
      child: RefreshIndicator(
        onRefresh: () => _refresh(context),
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 20, 0),
                child: Row(
                  children: [
                    IconButton(
                      tooltip: MaterialLocalizations.of(context).openAppDrawerTooltip,
                      onPressed: () => Scaffold.of(context).openDrawer(),
                      icon: const Icon(Icons.menu_rounded),
                    ),
                    const Spacer(),
                    const AppLogo(size: 30),
                  ],
                ),
              ),
            ),
            SliverPadding(
              padding: Insets.screen.copyWith(top: Insets.sm),
              sliver: SliverList.list(children: [
                Text(
                  firstName.isEmpty ? '' : LocaleKeys.home_greeting.tr(args: [firstName]),
                  style: text.titleMedium?.copyWith(color: context.colors.onSurfaceVariant),
                ),
                Text(
                  LocaleKeys.home_question.tr(),
                  style: text.headlineSmall?.copyWith(fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: Insets.lg),
                const _SearchPill(),
              ]),
            ),
            if (catalog.status == LoadStatus.error)
              SliverFillRemaining(
                hasScrollBody: false,
                child: ErrorView(
                  message: catalog.message,
                  onRetry: context.read<CatalogCubit>().load,
                ),
              )
            else ...[
              SliverToBoxAdapter(child: SectionHeader(LocaleKeys.home_categories.tr())),
              SliverToBoxAdapter(
                  child: _TypesRow(catalog: catalog, onTap: (t) => _openType(context, t))),
              SliverToBoxAdapter(
                child: SectionHeader(
                  LocaleKeys.home_shops.tr(),
                  onSeeAll: () {
                    context.read<CatalogCubit>().selectType(null);
                    MainScreen.goTo(MainTab.shops);
                  },
                ),
              ),
              SliverToBoxAdapter(child: _ShopsRow(catalog: catalog)),
              const SliverToBoxAdapter(child: _Banner()),
              SliverToBoxAdapter(
                child: SectionHeader(
                  LocaleKeys.home_favorites.tr(),
                  onSeeAll: () => context.push(const FavoritesScreen()),
                ),
              ),
              const SliverToBoxAdapter(child: _FavoritesRow()),
              const SliverToBoxAdapter(child: SizedBox(height: Insets.xxl)),
            ],
          ],
        ),
      ),
    );
  }
}

class _SearchPill extends StatelessWidget {
  const _SearchPill();

  @override
  Widget build(BuildContext context) => Material(
        color: context.colors.surfaceContainerLow,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => context.push(const SearchScreen()),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(
              children: [
                Icon(Icons.search_rounded, color: context.colors.onSurfaceVariant),
                const SizedBox(width: Insets.md),
                Text(
                  LocaleKeys.home_search.tr(),
                  style: context.textTheme.bodyLarge?.copyWith(color: context.colors.outline),
                ),
              ],
            ),
          ),
        ),
      );
}

class _TypesRow extends StatelessWidget {
  final CatalogState catalog;
  final ValueChanged<Category> onTap;

  const _TypesRow({required this.catalog, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final loading = catalog.status == LoadStatus.loading;
    return SizedBox(
      height: 104,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: Insets.screen,
        itemCount: loading ? 5 : catalog.types.length,
        separatorBuilder: (_, __) => const SizedBox(width: Insets.lg),
        itemBuilder: (context, i) {
          if (loading) {
            return const Align(
              alignment: Alignment.topCenter,
              child: SkeletonBox(width: 68, height: 68, radius: 34),
            );
          }
          final type = catalog.types[i];
          return InkWell(
            borderRadius: BorderRadius.circular(Radii.md),
            onTap: () => onTap(type),
            child: SizedBox(
              width: 72,
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 34,
                    backgroundColor: context.colors.primaryContainer,
                    child: Icon(shopTypeIcon(type.name), color: context.colors.primary, size: 30),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    type.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: context.textTheme.labelMedium,
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ShopsRow extends StatelessWidget {
  final CatalogState catalog;

  const _ShopsRow({required this.catalog});

  @override
  Widget build(BuildContext context) {
    final loading = catalog.status == LoadStatus.loading;
    final shops = catalog.shops;
    return SizedBox(
      height: 170,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: Insets.screen,
        itemCount: loading ? 2 : shops.length,
        separatorBuilder: (_, __) => const SizedBox(width: Insets.md),
        itemBuilder: (context, i) => SizedBox(
          width: 290,
          child: loading ? const SkeletonBox(height: 170) : ShopCard(shops[i]),
        ),
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final text = context.textTheme;
    return Padding(
      padding: Insets.screen.copyWith(top: Insets.xl),
      child: Container(
        padding: const EdgeInsets.all(Insets.xl),
        decoration: BoxDecoration(
          color: AppColors.red,
          borderRadius: BorderRadius.circular(Radii.lg),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    LocaleKeys.home_banner_title.tr(),
                    style: text.headlineSmall
                        ?.copyWith(color: Colors.white, fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: Insets.xs),
                  Text(
                    LocaleKeys.home_banner_body.tr(),
                    style: text.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.9)),
                  ),
                  const SizedBox(height: Insets.md),
                  FilledButton(
                    style: FilledButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.red,
                      minimumSize: const Size(0, 42),
                    ),
                    onPressed: () {
                      context.read<CatalogCubit>().selectType(null);
                      MainScreen.goTo(MainTab.shops);
                    },
                    child: Text(LocaleKeys.home_banner_button.tr()),
                  ),
                ],
              ),
            ),
            const SizedBox(width: Insets.md),
            Image.asset('assets/images/welcome.png', width: 104),
          ],
        ),
      ),
    );
  }
}

class _FavoritesRow extends StatelessWidget {
  const _FavoritesRow();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FavoriteBloc>().state;
    if (state.status == LoadStatus.ready && state.favorites.isEmpty) {
      return Padding(
        padding: Insets.screen,
        child: Text(
          LocaleKeys.home_no_favorites.tr(),
          style: context.textTheme.bodyMedium?.copyWith(color: context.colors.onSurfaceVariant),
        ),
      );
    }
    final loading = state.status == LoadStatus.loading;
    return SizedBox(
      height: 190,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: Insets.screen,
        itemCount: loading ? 3 : state.favorites.length,
        separatorBuilder: (_, __) => const SizedBox(width: Insets.md),
        itemBuilder: (context, i) => SizedBox(
          width: 150,
          child: loading ? const SkeletonBox(height: 190) : _FavoriteCard(state.favorites[i]),
        ),
      ),
    );
  }
}

class _FavoriteCard extends StatelessWidget {
  final Product product;

  const _FavoriteCard(this.product);

  @override
  Widget build(BuildContext context) => Card(
        child: InkWell(
          onTap: () => context.push(ProductDetailsScreen(product: product)),
          child: Stack(
            fit: StackFit.expand,
            children: [
              AppImage(product.image),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Color(0xCC000000)],
                    stops: [0.4, 1],
                  ),
                ),
              ),
              PositionedDirectional(
                start: 12,
                end: 12,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: context.textTheme.titleSmall
                          ?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
                    ),
                    Text(
                      product.price.asPrice,
                      style: context.textTheme.labelLarge?.copyWith(color: Colors.white70),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
