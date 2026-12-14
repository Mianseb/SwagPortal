import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:swagportal/core/network/connectivity_service.dart';
import 'package:swagportal/core/storage/secure_session_storage.dart';
import 'package:swagportal/features/auth/data/mock_auth_repository.dart';
import 'package:swagportal/features/auth/domain/auth_repository.dart';
import 'package:swagportal/features/auth/domain/sign_in.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/cart/presentation/cart_cubit.dart';
import 'package:swagportal/features/catalog/data/mock_catalog_data_source.dart';
import 'package:swagportal/features/catalog/data/mock_catalog_repository.dart';
import 'package:swagportal/features/catalog/domain/catalog_repository.dart';
import 'package:swagportal/features/catalog/domain/search_products.dart';
import 'package:swagportal/features/catalog/presentation/catalog_bloc.dart';
import 'package:swagportal/features/checkout/domain/redeem_cart.dart';
import 'package:swagportal/features/checkout/presentation/checkout_cubit.dart';
import 'package:swagportal/features/favorites/presentation/favorites_cubit.dart';
import 'package:swagportal/features/orders/data/mock_order_repository.dart';
import 'package:swagportal/features/orders/domain/load_orders.dart';
import 'package:swagportal/features/orders/domain/order_repository.dart';
import 'package:swagportal/features/orders/presentation/orders_bloc.dart';
import 'package:swagportal/features/points/data/mock_points_repository.dart';
import 'package:swagportal/features/points/domain/calculate_balance.dart';
import 'package:swagportal/features/points/domain/points_repository.dart';
import 'package:swagportal/features/points/presentation/points_cubit.dart';
import 'package:swagportal/features/settings/presentation/theme_cubit.dart';
import 'package:swagportal/features/settings/presentation/locale_cubit.dart';

final sl = GetIt.instance;

Future<void> configureDependencies() async {
  final preferences = await SharedPreferences.getInstance();
  sl
    ..registerSingleton<SharedPreferences>(preferences)
    ..registerLazySingleton<FlutterSecureStorage>(FlutterSecureStorage.new)
    ..registerLazySingleton<SecureSessionStorage>(
      () => FlutterSecureSessionStorage(sl()),
    )
    ..registerLazySingleton<ConnectivityService>(
      () => ConnectivityServiceImpl(Connectivity()),
    )
    ..registerLazySingleton<CatalogDataSource>(MockCatalogDataSource.new)
    ..registerLazySingleton<MockCatalogRepository>(
      () => MockCatalogRepository(sl()),
    )
    ..registerLazySingleton<CatalogRepository>(
      () => sl<MockCatalogRepository>(),
    )
    ..registerLazySingleton<SearchProducts>(() => SearchProducts(sl()))
    ..registerLazySingleton<PointsRepository>(MockPointsRepository.new)
    ..registerLazySingleton<CalculateBalance>(() => CalculateBalance(sl()))
    ..registerLazySingleton<OrderRepository>(() => MockOrderRepository(sl()))
    ..registerLazySingleton<LoadOrders>(() => LoadOrders(sl()))
    ..registerLazySingleton<AuthRepository>(() => MockAuthRepository(sl()))
    ..registerLazySingleton<SignIn>(() => SignIn(sl()))
    ..registerLazySingleton<RedeemCart>(() => RedeemCart(sl(), sl()))
    ..registerFactory<ThemeCubit>(() => ThemeCubit(sl()))
    ..registerFactory<LocaleCubit>(() => LocaleCubit(sl()))
    ..registerFactory<AuthBloc>(() => AuthBloc(sl(), sl()))
    ..registerFactory<CartCubit>(CartCubit.new)
    ..registerFactory<FavoritesCubit>(FavoritesCubit.new)
    ..registerFactory<CatalogBloc>(() => CatalogBloc(sl()))
    ..registerFactory<PointsCubit>(() => PointsCubit(sl()))
    ..registerFactory<OrdersBloc>(() => OrdersBloc(sl()))
    ..registerFactory<CheckoutCubit>(() => CheckoutCubit(sl(), sl()));
}
