import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:lucide_icons_flutter/lucide_icons_600.dart';

import '../../../../core/localization/keys.g.dart';
import '../../../../core/utils/app_context.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../../../cart/presentation/bloc/cart_bloc.dart';
import '../../../cart/presentation/pages/cart_screen.dart';
import '../../../favorite/presentation/bloc/favorite_bloc.dart';
import '../../../order/presentation/bloc/order_bloc.dart';
import '../../../order/presentation/pages/orders_screen.dart';
import '../../../shop/presentation/pages/shops_screen.dart';
import '../bloc/user_bloc.dart';
import '../widgets/app_drawer.dart';
import 'home_screen.dart';

enum MainTab { home, shops, orders, cart }

/// The signed-in app: four tabs and a side menu.
class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  static final _key = GlobalKey<_MainScreenState>();

  /// The one MainScreen of the signed-in session.
  static Widget create() => MainScreen(key: _key);

  /// Switches tab from anywhere, also from screens opened on top, and
  /// closes those screens. Used by "Browse shops", "View cart" and so on.
  static void goTo(MainTab tab) {
    final state = _key.currentState;
    if (state == null) return;
    state.select(tab);
    Navigator.of(state.context).popUntil((r) => r.isFirst);
  }

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  MainTab _tab = MainTab.home;

  void select(MainTab tab) {
    if (tab == MainTab.orders) context.read<OrderBloc>().add(OrdersRequested());
    setState(() => _tab = tab);
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.select<CartBloc, int>((b) => b.state.count);
    return MultiBlocListener(
      listeners: [
        // An order was sent from the cart: show it in Orders.
        BlocListener<CartBloc, CartState>(
          listenWhen: (_, s) => s.placedOrder != null,
          listener: (context, s) {
            context.showSuccess(LocaleKeys.cart_ordered.tr());
            select(MainTab.orders);
          },
        ),
        // Feedback for the heart buttons, and an error if the server refused.
        BlocListener<FavoriteBloc, FavoriteState>(
          listenWhen: (_, s) => s.toggledOn != null || s.message != null,
          listener: (context, s) => s.message != null
              ? context.showError(s.message!)
              : context.showSuccess(s.toggledOn!
                  ? LocaleKeys.favorites_added.tr()
                  : LocaleKeys.favorites_removed.tr()),
        ),
        BlocListener<UserBloc, UserState>(
          listenWhen: (a, b) => !a.deleted && b.deleted,
          listener: (context, _) => context.read<AuthBloc>().add(SessionEnded()),
        ),
      ],
      child: PopScope(
        // Back from another tab goes Home first instead of leaving the app.
        canPop: _tab == MainTab.home,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) select(MainTab.home);
        },
        child: Scaffold(
          drawer: const AppDrawer(),
          // Keyed by language: the kept-alive tabs are const, so they would
          // otherwise keep showing the old language after a switch.
          body: IndexedStack(
            key: ValueKey(context.locale.languageCode),
            index: _tab.index,
            // Only the visible tab takes part in hero animations: Home and
            // Shops show the same shops, and duplicate hero tags would clash.
            children: [
              for (final (i, page) in const [
                HomeScreen(),
                ShopsScreen(),
                OrdersScreen(),
                CartScreen(),
              ].indexed)
                HeroMode(enabled: i == _tab.index, child: page),
            ],
          ),
          bottomNavigationBar: NavigationBar(
            selectedIndex: _tab.index,
            onDestinationSelected: (i) => select(MainTab.values[i]),
            destinations: [
              NavigationDestination(
                icon: const Icon(LucideIcons.house),
                selectedIcon: const Icon(LucideIcons600.house),
                label: LocaleKeys.nav_home.tr(),
              ),
              NavigationDestination(
                icon: const Icon(LucideIcons.store),
                selectedIcon: const Icon(LucideIcons600.store),
                label: LocaleKeys.nav_shops.tr(),
              ),
              NavigationDestination(
                icon: const Icon(LucideIcons.receiptText),
                selectedIcon: const Icon(LucideIcons600.receiptText),
                label: LocaleKeys.nav_orders.tr(),
              ),
              NavigationDestination(
                icon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(LucideIcons.shoppingBag),
                ),
                selectedIcon: Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: const Icon(LucideIcons600.shoppingBag),
                ),
                label: LocaleKeys.nav_cart.tr(),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
