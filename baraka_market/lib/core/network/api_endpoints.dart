/// Backend API manzillari. Muhitga qarab (dev/prod) o'zgartiriladi.
class ApiEndpoints {
  ApiEndpoints._();

  // Android emulyatorda lokal backend uchun 10.0.2.2, iOS simulyatorda localhost ishlatiladi.
  static const String baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://10.0.2.2:3000/api/v1',
  );

  static const String socketUrl = String.fromEnvironment(
    'SOCKET_URL',
    defaultValue: 'http://10.0.2.2:3000/orders',
  );

  // Auth
  static const String sendOtp = '/auth/otp/send';
  static const String verifyOtp = '/auth/otp/verify';
  static const String refreshToken = '/auth/refresh';
  static const String logout = '/auth/logout';

  // Catalog
  static const String categories = '/categories';
  static const String brands = '/brands';
  static const String products = '/products';
  static String productById(String id) => '/products/$id';
  static String productRelated(String id) => '/products/$id/related';
  static String productReviews(String productId) => '/reviews/product/$productId';

  // Cart
  static const String cart = '/cart';
  static const String cartItems = '/cart/items';
  static String cartItem(String productId) => '/cart/items/$productId';

  // Favorites
  static const String favorites = '/favorites';
  static String favoriteToggle(String productId) => '/favorites/$productId';

  // Addresses
  static const String addresses = '/addresses';
  static String addressById(String id) => '/addresses/$id';

  // Orders
  static const String orders = '/orders';
  static String orderById(String id) => '/orders/$id';
  static String orderCancel(String id) => '/orders/$id/cancel';

  // Coupons
  static String couponValidate(String code) => '/coupons/validate/$code';

  // Banners
  static const String banners = '/banners';
}
