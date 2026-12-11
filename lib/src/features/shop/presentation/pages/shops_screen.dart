import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/app_context.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../home/presentation/pages/search_screen.dart';
import '../bloc/catalog_cubit.dart';
import '../widgets/shop_card.dart';
import '../widgets/type_icon.dart';

class ShopsScreen extends StatelessWidget {
  const ShopsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final catalog = context.watch<CatalogCubit>().state;
    final cubit = context.read<CatalogCubit>();
    return Scaffold(
      appBar: AppBar(
        title: Text(LocaleKeys.shops_title.tr()),
        actions: [
          IconButton(
            tooltip: LocaleKeys.search_hint.tr(),
            onPressed: () => context.push(const SearchScreen()),
            icon: const Icon(LucideIcons.search),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(56),
          child: SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 12),
              children: [
                ChoiceChip(
                  label: Text(LocaleKeys.shops_all.tr()),
                  selected: catalog.typeId == null,
                  onSelected: (_) => cubit.selectType(null),
                ),
                for (final type in catalog.types) ...[
                  const SizedBox(width: Insets.sm),
                  ChoiceChip(
                    avatar: Icon(
                      shopTypeIcon(type.name),
                      size: 18,
                      color: catalog.typeId == type.id ? Colors.white : context.colors.primary,
                    ),
                    label: Text(type.name),
                    selected: catalog.typeId == type.id,
                    onSelected: (_) => cubit.selectType(type.id),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
      body: Column(
        children: [
          if (catalog.filtering) const LinearProgressIndicator(minHeight: 2),
          Expanded(
            child: switch (catalog.status) {
              LoadStatus.loading => const SkeletonList(itemHeight: 170),
              LoadStatus.error => ErrorView(message: catalog.message, onRetry: cubit.load),
              _ when catalog.filterFailed && !catalog.filtering =>
                ErrorView(message: catalog.message, onRetry: cubit.retryFilter),
              LoadStatus.ready when catalog.shops.isEmpty && !catalog.filtering => EmptyView(
                  icon: LucideIcons.store,
                  title: LocaleKeys.shops_empty.tr(),
                ),
              LoadStatus.ready => RefreshIndicator(
                  onRefresh: cubit.load,
                  child: ListView.separated(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                    itemCount: catalog.shops.length,
                    separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
                    itemBuilder: (_, i) => ShopCard(catalog.shops[i]),
                  ),
                ),
            },
          ),
        ],
      ),
    );
  }
}
