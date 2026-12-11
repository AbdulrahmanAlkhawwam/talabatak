import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/service_locator/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/app_search_bar.dart';
import '../../../../core/widgets/state_views.dart';
import '../../../product/presentation/widgets/product_tile.dart';
import '../../../shop/presentation/widgets/shop_card.dart';
import '../bloc/search_cubit.dart';

class SearchScreen extends StatelessWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
        create: (_) => sl<SearchCubit>(),
        child: const _SearchView(),
      );
}

class _SearchView extends StatefulWidget {
  const _SearchView();

  @override
  State<_SearchView> createState() => _SearchViewState();
}

class _SearchViewState extends State<_SearchView> with SingleTickerProviderStateMixin {
  final _field = TextEditingController();
  late final _tabs = TabController(length: 2, vsync: this);

  /// When the open tab has nothing but the other one has results, show those.
  void _showTabWithResults(SearchState state) {
    if (state.status != SearchStatus.done) return;
    final counts = [state.shops.length, state.products.length];
    final current = _tabs.index;
    if (counts[current] == 0 && counts[1 - current] > 0) _tabs.animateTo(1 - current);
  }

  @override
  void dispose() {
    _field.dispose();
    _tabs.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SearchCubit>().state;
    final cubit = context.read<SearchCubit>();
    return BlocListener<SearchCubit, SearchState>(
      listener: (_, state) => _showTabWithResults(state),
      child: Scaffold(
        appBar: AppBar(
          toolbarHeight: AppSearchBar.height + 16,
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsetsDirectional.only(end: 20),
            child: AppSearchBar.field(
              hint: LocaleKeys.home_search.tr(),
              controller: _field,
              autofocus: true,
              onChanged: cubit.queryChanged,
              onClear: () => cubit.queryChanged(''),
            ),
          ),
          bottom: state.query.isEmpty
              ? null
              : TabBar(
                  controller: _tabs,
                  tabs: [
                    Tab(text: LocaleKeys.search_shops.tr(args: ['${state.shops.length}'])),
                    Tab(text: LocaleKeys.search_products.tr(args: ['${state.products.length}'])),
                  ],
                ),
        ),
        body: switch (state.status) {
          SearchStatus.idle => EmptyView(
              icon: LucideIcons.search,
              title: LocaleKeys.search_start.tr(),
            ),
          SearchStatus.error => ErrorView(
              message: state.message,
              onRetry: context.read<SearchCubit>().retry,
            ),
          _ => Column(
              children: [
                if (state.status == SearchStatus.searching)
                  const LinearProgressIndicator(minHeight: 2),
                Expanded(
                  child: TabBarView(
                    controller: _tabs,
                    children: [
                      _results(
                        context,
                        state,
                        state.shops.length,
                        (i) => ShopCard(state.shops[i], height: 150),
                      ),
                      _results(
                        context,
                        state,
                        state.products.length,
                        (i) => ProductTile(state.products[i]),
                      ),
                    ],
                  ),
                ),
              ],
            ),
        },
      ),
    );
  }

  Widget _results(BuildContext context, SearchState state, int count, Widget Function(int) item) {
    if (count == 0) {
      return state.status == SearchStatus.searching
          ? const SizedBox.shrink()
          : EmptyView(
              icon: LucideIcons.searchX,
              title: LocaleKeys.search_none.tr(args: [state.query]),
            );
    }
    return ListView.separated(
      padding: const EdgeInsets.all(20),
      keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
      itemCount: count,
      separatorBuilder: (_, __) => const SizedBox(height: Insets.md),
      itemBuilder: (_, i) => item(i),
    );
  }
}
