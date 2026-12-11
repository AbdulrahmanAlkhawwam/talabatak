import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../home/presentation/pages/main_screen.dart';
import '../../../product/presentation/widgets/product_tile.dart';
import '../bloc/favorite_bloc.dart';

class FavoritesScreen extends StatelessWidget {
  const FavoritesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = context.watch<FavoriteBloc>().state;
    final bloc = context.read<FavoriteBloc>();
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.favorites_title.tr())),
      body: switch (state.status) {
        LoadStatus.loading => const SkeletonList(itemHeight: 100),
        LoadStatus.error =>
          ErrorView(message: state.message, onRetry: () => bloc.add(FavoritesRequested())),
        LoadStatus.ready when state.favorites.isEmpty => EmptyView(
            icon: LucideIcons.heart,
            title: LocaleKeys.favorites_empty_title.tr(),
            body: LocaleKeys.favorites_empty_body.tr(),
            actionLabel: LocaleKeys.cart_browse.tr(),
            onAction: () => MainScreen.goTo(MainTab.shops),
          ),
        LoadStatus.ready => ListView.separated(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            itemCount: state.favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
            itemBuilder: (_, i) => ProductTile(state.favorites[i]),
          ),
      },
    );
  }
}
