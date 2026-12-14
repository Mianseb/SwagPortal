import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'package:swagportal/app/service_locator.dart';
import 'package:swagportal/core/widgets/app_widgets.dart';
import 'package:swagportal/features/auth/presentation/auth_bloc.dart';
import 'package:swagportal/features/auth/presentation/forgot_password_page.dart';
import 'package:swagportal/features/auth/presentation/login_page.dart';
import 'package:swagportal/features/cart/presentation/cart_page.dart';
import 'package:swagportal/features/catalog/domain/product.dart';
import 'package:swagportal/features/catalog/presentation/catalog_bloc.dart';
import 'package:swagportal/features/checkout/presentation/checkout_page.dart';
import 'package:swagportal/features/checkout/presentation/order_placed_page.dart';
import 'package:swagportal/features/home/presentation/home_page.dart';
import 'package:swagportal/features/operator/presentation/operator_page.dart';
import 'package:swagportal/features/orders/domain/order.dart';
import 'package:swagportal/features/orders/presentation/orders_bloc.dart';
import 'package:swagportal/features/orders/presentation/orders_page.dart';
import 'package:swagportal/features/portal/presentation/help_support_page.dart';
import 'package:swagportal/features/portal/presentation/portal_pages.dart';
import 'package:swagportal/features/product/presentation/product_page.dart';
import 'package:swagportal/features/profile/presentation/profile_page.dart';
import 'package:swagportal/features/scan/presentation/scan_page.dart';
import 'package:swagportal/features/shop/presentation/shop_page.dart';
import 'package:swagportal/features/transaction/presentation/transaction_page.dart';

abstract final class AppRoutes {
  static const login = '/login';
  static const forgotPassword = '/forgot-password';
  static const home = '/home';
  static const shop = '/shop';
  static const scan = '/scan';
  static const orders = '/orders';
  static const profile = '/profile';
  static const cart = '/cart';
  static const checkout = '/checkout';
  static const product = '/product';
  static const transaction = '/transaction';
  static const orderPlaced = '/order-placed';
  static const operator = '/operator';
  static const help = '/help';
  static const notifications = '/notifications';
  static const account = '/account';
  static const preferences = '/preferences';
  static const about = '/about';
  static const transactions = '/transactions';
}

GoRouter createRouter(AuthBloc authBloc) {
  return GoRouter(
    initialLocation: AppRoutes.home,
    refreshListenable: GoRouterRefreshStream(authBloc.stream),
    redirect: (context, state) {
      final authenticated = authBloc.state is AuthAuthenticated;
      final isPublicAuthRoute =
          state.matchedLocation == AppRoutes.login ||
          state.matchedLocation == AppRoutes.forgotPassword;
      if (!authenticated && !isPublicAuthRoute) return AppRoutes.login;
      if (authenticated && isPublicAuthRoute) return AppRoutes.home;
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (context, state) => const LoginPage(),
      ),
      GoRoute(
        path: AppRoutes.forgotPassword,
        builder: (context, state) => const ForgotPasswordPage(),
      ),
      ShellRoute(
        builder: (context, state, child) => _Shell(child: child),
        routes: [
          GoRoute(
            path: AppRoutes.home,
            builder: (context, state) => const HomePage(),
          ),
          GoRoute(
            path: AppRoutes.shop,
            builder: (context, state) => BlocProvider(
              create: (_) => CatalogBloc(sl())..add(CatalogStarted()),
              child: const ShopPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.scan,
            builder: (context, state) => const ScanPage(),
          ),
          GoRoute(
            path: AppRoutes.orders,
            builder: (context, state) => BlocProvider(
              create: (_) => OrdersBloc(sl())..add(OrdersStarted()),
              child: const OrdersPage(),
            ),
          ),
          GoRoute(
            path: AppRoutes.profile,
            builder: (context, state) => const ProfilePage(),
          ),
          GoRoute(
            path: AppRoutes.help,
            builder: (context, state) => const HelpSupportPage(),
          ),
          GoRoute(
            path: AppRoutes.notifications,
            builder: (context, state) =>
                const PortalInfoPage(kind: PortalPageKind.notifications),
          ),
          GoRoute(
            path: AppRoutes.account,
            builder: (context, state) =>
                const PortalInfoPage(kind: PortalPageKind.account),
          ),
          GoRoute(
            path: AppRoutes.preferences,
            builder: (context, state) =>
                const PortalInfoPage(kind: PortalPageKind.preferences),
          ),
          GoRoute(
            path: AppRoutes.about,
            builder: (context, state) =>
                const PortalInfoPage(kind: PortalPageKind.about),
          ),
          GoRoute(
            path: AppRoutes.transactions,
            builder: (context, state) => const TransactionsPage(),
          ),
          GoRoute(
            path: AppRoutes.transaction,
            builder: (context, state) {
              final order = state.extra;
              if (order is! Order) return const _RouteErrorPage();
              return TransactionPage(order: order);
            },
          ),
          GoRoute(
            path: AppRoutes.orderPlaced,
            builder: (context, state) {
              final order = state.extra;
              if (order is! Order) return const _RouteErrorPage();
              return OrderPlacedPage(order: order);
            },
          ),
        ],
      ),
      GoRoute(
        path: AppRoutes.cart,
        builder: (context, state) => const CartPage(),
      ),
      GoRoute(
        path: AppRoutes.checkout,
        builder: (context, state) => const CheckoutPage(),
      ),
      GoRoute(
        path: AppRoutes.product,
        builder: (context, state) {
          final product = state.extra;
          if (product is! Product) {
            return const _RouteErrorPage();
          }
          return ProductPage(product: product);
        },
      ),
      GoRoute(
        path: AppRoutes.operator,
        builder: (context, state) => const OperatorPage(),
      ),
    ],
  );
}

class GoRouterRefreshStream extends ChangeNotifier {
  GoRouterRefreshStream(Stream<dynamic> stream) {
    _subscription = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _subscription;

  @override
  void dispose() {
    unawaited(_subscription.cancel());
    super.dispose();
  }
}

class _Shell extends StatelessWidget {
  const _Shell({required this.child});

  final Widget child;

  static const _tabs = <String>[
    AppRoutes.home,
    AppRoutes.shop,
    AppRoutes.orders,
    AppRoutes.profile,
  ];

  @override
  Widget build(BuildContext context) {
    final path = GoRouterState.of(context).matchedLocation;
    final index = _tabs.indexOf(path);
    return Scaffold(
      extendBody: true,
      body: child,
      bottomNavigationBar: AppBottomNav(
        // Detail routes keep the shared bar visible without selecting a tab.
        currentIndex: index < 0 ? null : index,
        onSelected: (value) => context.go(_tabs[value]),
      ),
    );
  }
}

class _RouteErrorPage extends StatelessWidget {
  const _RouteErrorPage();

  @override
  Widget build(BuildContext context) => const Scaffold(
    body: EmptyState(
      title: 'Page not found',
      message: 'The requested page is unavailable.',
    ),
  );
}
