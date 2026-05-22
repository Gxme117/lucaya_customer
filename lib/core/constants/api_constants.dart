import 'package:flutter_dotenv/flutter_dotenv.dart';

class ApiConstants {
  static String get baseUrl => dotenv.env['API_BASE_URL'] ?? 'http://localhost:8000/api/v1';
  static String get wsBaseUrl => dotenv.env['WS_BASE_URL'] ?? 'ws://localhost:8000';
  static String get stripeKey => dotenv.env['STRIPE_PUBLISHABLE_KEY'] ?? '';

  // Auth
  static const String register      = '/auth/register';
  static const String login          = '/auth/login';
  static const String refresh        = '/auth/refresh';
  static const String me             = '/auth/me';

  // Users
  static const String myAddresses    = '/users/me/addresses';

  // Restaurants
  static const String restaurants    = '/restaurants';
  static String restaurantDetail(int id) => '/restaurants/$id';
  static String restaurantItems(int id)  => '/restaurants/$id/items';

  // Orders
  static const String orders         = '/orders';
  static String orderDetail(int id)  => '/orders/$id';
  static String orderStatus(int id)  => '/orders/$id/status';
  static String orderCancel(int id)  => '/orders/$id/cancel';
  static String orderRate(int id)    => '/orders/$id/rate';

  // Payments
  static const String createIntent   = '/payments/create-intent';
  static const String cashOnDelivery = '/payments/cash-on-delivery';
  static const String myPayments     = '/payments/my-payments';
  static String paymentByOrder(int id) => '/payments/order/$id';

  // Tracking
  static String riderPosition(int orderId) => '/tracking/order/$orderId/rider-position';
  static String wsTrack(int orderId, String token) => '/ws/track/$orderId?token=$token';
}
