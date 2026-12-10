import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/service_locator/service_locator.dart';
import '../../../../core/theme/app_theme.dart';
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

class _SearchViewState extends State<_SearchView> {
  final _field = TextEditingController();

  @override
  void dispose() {
    _field.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<SearchCubit>().state;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          titleSpacing: 0,
          title: Padding(
            padding: const EdgeInsetsDirectional.only(end: 16),
            child: TextField(
              controller: _field,
              autofocus: true,
              textInputAction: TextInputAction.search,
              onChanged: (v) {
                setState(() {});
                context.read<SearchCubit>().queryChanged(v);
              },
              decoration: InputDecoration(
                hintText: LocaleKeys.search_hint.tr(),
                prefixIcon: const Icon(Icons.search_rounded),
                contentPadding: const EdgeInsets.symmetric(vertical: 12),
                suffixIcon: _field.text.isEmpty
                    ? null
                    : IconButton(
                        tooltip: LocaleKeys.common_close.tr(),
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _field.clear();
                          context.read<SearchCubit>().queryChanged('');
                          setState(() {});
                        },
                      ),
                border: const OutlineInputBorder(
                  borderRadius: BorderRadius.all(Radius.circular(99)),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          bottom: state.query.isEmpty
              ? null
              : TabBar(
                  tabs: [
                    Tab(text: LocaleKeys.search_shops.tr(args: ['${state.shops.length}'])),
                    Tab(text: LocaleKeys.search_products.tr(args: ['${state.products.length}'])),
                  ],
                ),
        ),
        body: switch (state.status) {
          SearchStatus.idle => EmptyView(
              icon: Icons.search_rounded,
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
              icon: Icons.search_off_rounded,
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
