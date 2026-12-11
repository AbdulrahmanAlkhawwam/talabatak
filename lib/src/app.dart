import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:provider/provider.dart';

import 'core/constants/strings.dart';
import 'core/helpers/storage_helper.dart';
import 'core/localization/keys.g.dart';
import 'core/service_locator/service_locator.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/pages/login_screen.dart';
import 'features/auth/presentation/pages/otp_screen.dart';
import 'features/auth/presentation/pages/splash_screen.dart';
import 'features/auth/presentation/pages/welcome_screen.dart';
import 'features/cart/presentation/bloc/cart_bloc.dart';
import 'features/favorite/presentation/bloc/favorite_bloc.dart';
import 'features/home/presentation/bloc/theme_notifier.dart';
import 'features/home/presentation/bloc/user_bloc.dart';
import 'features/home/presentation/pages/main_screen.dart';
import 'features/order/presentation/bloc/order_bloc.dart';
import 'features/shop/presentation/bloc/catalog_cubit.dart';

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _navigator = GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        BlocProvider(create: (_) => sl<AuthBloc>()..add(AuthStarted())),
        ChangeNotifierProvider(create: (_) => sl<ThemeNotifier>()),
      ],
      child: BlocConsumer<AuthBloc, AuthState>(
        // Any change of sign-in state closes the screens opened on top.
        listenWhen: (a, b) => a.status != b.status,
        listener: (_, __) => _navigator.currentState?.popUntil((r) => r.isFirst),
        buildWhen: (a, b) => _signedIn(a) != _signedIn(b),
        builder: (context, auth) => _SessionScope(
          // A new scope per session, so nothing from the last account is kept.
          key: ValueKey(_signedIn(auth)),
          signedIn: _signedIn(auth),
          child: Builder(builder: (context) {
            final locale = context.locale;
            return MaterialApp(
              navigatorKey: _navigator,
              debugShowCheckedModeBanner: false,
              onGenerateTitle: (_) => LocaleKeys.app_name.tr(),
              theme: AppTheme.light(locale),
              darkTheme: AppTheme.dark(locale),
              themeMode: context.watch<ThemeNotifier>().themeMode,
              localizationsDelegates: context.localizationDelegates,
              supportedLocales: context.supportedLocales,
              locale: locale,
              home: const _AuthGate(),
            );
          }),
        ),
      ),
    );
  }

  static bool _signedIn(AuthState s) => s.status == AuthStatus.signedIn;
}

/// The data of one signed-in session: profile, shops, cart, favorites and orders.
class _SessionScope extends StatelessWidget {
  final bool signedIn;
  final Widget child;

  const _SessionScope({super.key, required this.signedIn, required this.child});

  @override
  Widget build(BuildContext context) {
    if (!signedIn) return child;
    return MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => sl<UserBloc>()..add(ProfileRequested())),
        BlocProvider(create: (_) => sl<CatalogCubit>()..load()),
        BlocProvider(create: (_) => sl<CartBloc>()..add(CartRequested())),
        BlocProvider(create: (_) => sl<FavoriteBloc>()..add(FavoritesRequested())),
        BlocProvider(create: (_) => sl<OrderBloc>()..add(OrdersRequested())),
      ],
      child: child,
    );
  }
}

/// Picks the first screen from the sign-in state. When that state changes it
/// closes any screens opened on top (such as sign-up), so the new one shows.
class _AuthGate extends StatefulWidget {
  const _AuthGate();

  @override
  State<_AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<_AuthGate> {
  bool _welcomeSeen = sl<StorageHelper>().getBool(welcomeSeenKey) == true;

  Future<void> _start() async {
    await sl<StorageHelper>().setBool(welcomeSeenKey, true);
    if (mounted) setState(() => _welcomeSeen = true);
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listenWhen: (a, b) => a.status != b.status,
      listener: (context, _) => Navigator.of(context).popUntil((route) => route.isFirst),
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, auth) => switch (auth.status) {
        AuthStatus.checking => const SplashScreen(),
        AuthStatus.unverified => const OtpScreen(),
        AuthStatus.signedIn => MainScreen.create(),
        AuthStatus.signedOut => _welcomeSeen ? const LoginScreen() : WelcomeScreen(onStart: _start),
      },
    );
  }
}
