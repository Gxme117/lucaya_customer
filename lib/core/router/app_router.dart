import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucaya_customer/features/account/screens/account_screen.dart';
import 'package:lucaya_customer/features/auth/providers/auth_provider.dart';
import 'package:lucaya_customer/features/auth/screens/login_screen.dart';
import 'package:lucaya_customer/features/auth/screens/register_screen.dart';
import 'package:lucaya_customer/features/cart/screens/cart_screen.dart';
import 'package:lucaya_customer/features/checkout/screens/checkout_screen.dart';
import 'package:lucaya_customer/features/orders/screens/order_detail_screen.dart';
import 'package:lucaya_customer/features/orders/screens/orders_screen.dart';
import 'package:lucaya_customer/features/restaurants/screens/home_screen.dart';
import 'package:lucaya_customer/features/restaurants/screens/restaurant_detail_screen.dart';
import 'package:lucaya_customer/features/tracking/screens/tracking_screen.dart';

// ── Route names ────────────────────────────────────────────────────────────────

class AppRoutes {
  static const login            = '/login';
  static const register         = '/register';
  static const home             = '/';
  static const restaurantDetail = '/restaurant/:id';
  static const cart             = '/cart';
  static const checkout         = '/checkout';
  static const orders           = '/orders';
  static const orderDetail      = '/orders/:id';
  static const track            = '/track/:id';
  static const account          = '/account';
}

// ── Bottom nav shell ───────────────────────────────────────────────────────────

class _ShellScaffold extends StatelessWidget {
  final StatefulNavigationShell nav;
  const _ShellScaffold({required this.nav});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: nav,
    bottomNavigationBar: NavigationBar(
      selectedIndex: nav.currentIndex,
      onDestinationSelected: (i) => nav.goBranch(i,
          initialLocation: i == nav.currentIndex),
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.home_outlined),
          selectedIcon: Icon(Icons.home_rounded),
          label: 'Home',
        ),
        NavigationDestination(
          icon: Icon(Icons.receipt_long_outlined),
          selectedIcon: Icon(Icons.receipt_long_rounded),
          label: 'Orders',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline_rounded),
          selectedIcon: Icon(Icons.person_rounded),
          label: 'Account',
        ),
      ],
    ),
  );
}

// ── Router provider ────────────────────────────────────────────────────────────

final appRouterProvider = Provider<GoRouter>((ref) {
  final authState = ref.watch(authProvider);

  return GoRouter(
    initialLocation: AppRoutes.home,
    redirect: (context, state) {
      final isAuth   = authState.status == AuthStatus.authenticated;
      final isInit   = authState.status == AuthStatus.initial;
      final authPath = state.matchedLocation == AppRoutes.login ||
                       state.matchedLocation == AppRoutes.register;

      if (isInit) return null;
      if (!isAuth && !authPath) return AppRoutes.login;
      if (isAuth  &&  authPath) return AppRoutes.home;
      return null;
    },
    routes: [
      // Auth routes (no shell)
      GoRoute(
        path:    AppRoutes.login,
        builder: (_, __) => const LoginScreen(),
      ),
      GoRoute(
        path:    AppRoutes.register,
        builder: (_, __) => const RegisterScreen(),
      ),

      // Full-screen routes (no bottom nav)
      GoRoute(
        path: AppRoutes.restaurantDetail,
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          return RestaurantDetailScreen(restaurantId: id);
        },
      ),
      GoRoute(
        path:    AppRoutes.cart,
        builder: (_, __) => const CartScreen(),
      ),
      GoRoute(
        path:    AppRoutes.checkout,
        builder: (_, __) => const CheckoutScreen(),
      ),
      GoRoute(
        path: AppRoutes.track,
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          return TrackingScreen(orderId: id);
        },
      ),
      GoRoute(
        path: AppRoutes.orderDetail,
        builder: (_, state) {
          final id = int.parse(state.pathParameters['id']!);
          return OrderDetailScreen(orderId: id);
        },
      ),

      // Bottom nav shell
      StatefulShellRoute.indexedStack(
        builder: (_, __, nav) => _ShellScaffold(nav: nav),
        branches: [
          StatefulShellBranch(routes: [
            GoRoute(
              path:    AppRoutes.home,
              builder: (_, __) => const HomeScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path:    AppRoutes.orders,
              builder: (_, __) => const OrdersScreen(),
            ),
          ]),
          StatefulShellBranch(routes: [
            GoRoute(
              path:    AppRoutes.account,
              builder: (_, __) => const AccountScreen(),
            ),
          ]),
        ],
      ),
    ],
    errorBuilder: (_, state) => Scaffold(
      body: Center(child: Text('Page not found: ${state.error}')),
    ),
  );
});
