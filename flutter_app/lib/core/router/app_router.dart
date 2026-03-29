import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../../features/auth/presentation/login_screen.dart';
import '../../features/client/presentation/client_showcase_screen.dart';
import '../../features/client/presentation/product_detail_screen.dart';
import '../../features/client/presentation/cart_screen.dart';
import '../../features/client/presentation/my_orders_screen.dart';
import '../../features/franchisee/presentation/franchisee_dashboard_screen.dart';
import '../../features/production/presentation/production_tablet_screen.dart';
import '../auth/auth_provider.dart';

part 'app_router.g.dart';

/// Listenable object to trigger router recalculation when auth state changes.
class RouterNotifier extends ChangeNotifier {
  RouterNotifier(Ref ref) {
    ref.listen<AsyncValue<AuthState>>(
      authStateProvider,
      (previous, next) => notifyListeners(),
    );
  }
}

@riverpod
GoRouter appRouter(Ref ref) {
  final notifier = RouterNotifier(ref);

  return GoRouter(
    initialLocation: '/',
    refreshListenable: notifier,
    redirect: (context, state) {
      final session = Supabase.instance.client.auth.currentSession;
      final isGoingToLogin = state.matchedLocation == '/';

      if (session == null) {
        return isGoingToLogin ? null : '/';
      }

      final role = ref.read(userRoleProvider);

      if (isGoingToLogin) {
        if (role == 'client') return '/client';
        if (role == 'franchisee') return '/franchisee';
        if (role == 'production') return '/production';
        return '/'; // fallback
      }

      if (state.matchedLocation.startsWith('/client') && role != 'client') return '/';
      if (state.matchedLocation.startsWith('/franchisee') && role != 'franchisee') return '/';
      if (state.matchedLocation.startsWith('/production') && role != 'production') return '/';

      return null;
    },
    routes: [
      GoRoute(
        path: '/',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/client',
        builder: (context, state) => const ClientShowcaseScreen(),
        routes: [
          GoRoute(
            path: 'product/:productId',
            builder: (context, state) => ProductDetailScreen(
              productId: state.pathParameters['productId']!,
            ),
          ),
          GoRoute(
            path: 'cart',
            builder: (context, state) => const CartScreen(),
          ),
          GoRoute(
            path: 'orders',
            builder: (context, state) => const MyOrdersScreen(),
          ),
        ],
      ),
      GoRoute(
        path: '/franchisee',
        builder: (context, state) => const FranchiseeDashboardScreen(),
      ),
      GoRoute(
        path: '/production',
        builder: (context, state) => const ProductionTabletScreen(),
      ),
    ],
  );
}
