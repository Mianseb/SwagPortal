import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/app_router.dart';
import 'package:swagportal/app/service_locator.dart';
import 'package:swagportal/core/theme/app_theme.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/cart/presentation/cart_cubit.dart';
import 'package:swagportal/features/checkout/presentation/checkout_cubit.dart';
import 'package:swagportal/features/favorites/presentation/favorites_cubit.dart';
import 'package:swagportal/features/points/presentation/points_cubit.dart';
import 'package:swagportal/features/settings/presentation/locale_cubit.dart';
import 'package:swagportal/features/settings/presentation/theme_cubit.dart';
import 'package:swagportal/features/splash/presentation/splash_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  runApp(const SwagHubApp());
}

class SwagHubApp extends StatefulWidget {
  const SwagHubApp({super.key});

  @override
  State<SwagHubApp> createState() => _SwagHubAppState();
}

class _SwagHubAppState extends State<SwagHubApp> {
  late final AuthBloc _authBloc;
  late final ThemeCubit _themeCubit;
  late final LocaleCubit _localeCubit;
  late final CartCubit _cartCubit;
  late final PointsCubit _pointsCubit;
  late final CheckoutCubit _checkoutCubit;
  late final FavoritesCubit _favoritesCubit;
  late final GoRouter router = createRouter(_authBloc);

  @override
  void initState() {
    super.initState();
    _authBloc = sl<AuthBloc>();
    _themeCubit = sl<ThemeCubit>();
    _themeCubit.load();
    _localeCubit = sl<LocaleCubit>();
    _localeCubit.load();
    _cartCubit = sl<CartCubit>();
    _pointsCubit = sl<PointsCubit>();
    _checkoutCubit = sl<CheckoutCubit>();
    _favoritesCubit = sl<FavoritesCubit>();
    _authBloc.add(AuthStarted());
    unawaited(_pointsCubit.load());
  }

  @override
  void dispose() {
    router.dispose();
    unawaited(_favoritesCubit.close());
    unawaited(_checkoutCubit.close());
    unawaited(_pointsCubit.close());
    unawaited(_cartCubit.close());
    unawaited(_localeCubit.close());
    unawaited(_themeCubit.close());
    unawaited(_authBloc.close());
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: _authBloc),
      BlocProvider.value(value: _themeCubit),
      BlocProvider.value(value: _localeCubit),
      BlocProvider.value(value: _cartCubit),
      BlocProvider.value(value: _pointsCubit),
      BlocProvider.value(value: _checkoutCubit),
      BlocProvider.value(value: _favoritesCubit),
    ],
    child: BlocBuilder<ThemeCubit, ThemeState>(
      builder: (context, themeState) => BlocBuilder<LocaleCubit, LocaleState>(
        builder: (context, localeState) => SplashGate(
          child: MaterialApp.router(
            title: 'Swag Hub',
            debugShowCheckedModeBanner: false,
            theme: AppTheme.light(),
            darkTheme: AppTheme.dark(),
            themeMode: themeState.themeMode,
            locale: localeState.locale,
            supportedLocales:
                AppLanguage.all.map((item) => item.locale).toList(),
            localizationsDelegates: GlobalMaterialLocalizations.delegates,
            localeResolutionCallback: (locale, supportedLocales) {
              if (locale != null &&
                  GlobalMaterialLocalizations.delegate.isSupported(locale)) {
                return locale;
              }
              return const Locale('en');
            },
            routerConfig: router,
          ),
        ),
      ),
    ),
  );
}
