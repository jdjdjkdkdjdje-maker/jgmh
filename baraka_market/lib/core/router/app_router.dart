import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../providers/auth_provider.dart';
import '../../screens/auth/login_screen.dart';
import '../../screens/auth/otp_verify_screen.dart';
import '../../screens/home/home_screen.dart';
import '../../screens/catalog/catalog_screen.dart';
import '../../screens/catalog/category_products_screen.dart';
import '../../screens/product/product_detail_screen.dart';
import '../../screens/cart/cart_screen.dart';
import '../../screens/checkout/checkout_screen.dart';
import '../../screens/order/order_tracking_screen.dart';
import '../../screens/favorites/favorites_screen.dart';
import '../../screens/profile/profile_screen.dart';
import '../../screens/search/search_screen.dart';
import '../../screens/addresses/address_form_screen.dart';

/// Ilova bo'ylab barcha navigatsiya yo'llari. Auth holatiga qarab
/// login/home orasida avtomatik yo'naltiradi (redirect).
final appRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _AuthRefreshNotifier(ref),
    redirect: (context, state) {
      final authStatus = ref.read(authProvider).status;
      final isAuthRoute = state.matchedLocation == '/login' || state.matchedLocation == '/otp-verify';

      if (authStatus == AuthStatus.unknown) return null; // sessiya tekshirilmoqda
      if (authStatus == AuthStatus.unauthenticated && !isAuthRoute) return '/login';
      if (authStatus == AuthStatus.authenticated && isAuthRoute) return '/home';
      return null;
    },
    routes: [
      GoRoute(path: '/login', builder: (context, state) => const LoginScreen()),
      GoRoute(
        path: '/otp-verify',
        builder: (context, state) {
          final extra = state.extra as Map<String, dynamic>? ?? {};
          return OtpVerifyScreen(
            phone: extra['phone'] as String? ?? '',
            purpose: extra['purpose'] as String? ?? 'LOGIN',
          );
        },
      ),
      GoRoute(path: '/home', builder: (context, state) => const HomeScreen()),
      GoRoute(path: '/catalog', builder: (context, state) => const CatalogScreen()),
      GoRoute(
        path: '/category-products/:categoryId',
        builder: (context, state) => CategoryProductsScreen(categoryId: state.pathParameters['categoryId']!),
      ),
      GoRoute(
        path: '/product/:id',
        builder: (context, state) => ProductDetailScreen(productId: state.pathParameters['id']!),
      ),
      GoRoute(path: '/cart', builder: (context, state) => const CartScreen()),
      GoRoute(path: '/checkout', builder: (context, state) => const CheckoutScreen()),
      GoRoute(
        path: '/order-tracking/:orderId',
        builder: (context, state) => OrderTrackingScreen(orderId: state.pathParameters['orderId']!),
      ),
      GoRoute(path: '/favorites', builder: (context, state) => const FavoritesScreen()),
      GoRoute(path: '/profile', builder: (context, state) => const ProfileScreen()),
      GoRoute(path: '/search', builder: (context, state) => const SearchScreen()),
      GoRoute(path: '/addresses/new', builder: (context, state) => const AddressFormScreen()),
    ],
  );
});

/// GoRouter'ga Riverpod auth holatidagi o'zgarishlarni bildirib turadi,
/// shunda `redirect` avtomatik qayta ishlaydi.
class _AuthRefreshNotifier extends ChangeNotifier {
  _AuthRefreshNotifier(Ref ref) {
    ref.listen(authProvider, (_, __) => notifyListeners());
  }
}
