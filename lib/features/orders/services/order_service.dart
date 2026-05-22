import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucaya_customer/core/constants/api_constants.dart';
import 'package:lucaya_customer/core/errors/api_exception.dart';
import 'package:lucaya_customer/core/network/api_client.dart';
import 'package:lucaya_customer/features/cart/models/cart_item.dart';
import 'package:lucaya_customer/features/orders/models/order_model.dart';

final orderServiceProvider = Provider<OrderService>(
  (ref) => OrderService(ref.read(apiClientProvider)),
);

class OrderService {
  final ApiClient _client;
  OrderService(this._client);

  Future<OrderModel> createOrder({
    required int restaurantId,
    required String deliveryAddress,
    required List<CartItem> items,
    double? deliveryLatitude,
    double? deliveryLongitude,
    String? notes,
    String? promoCode,
  }) async {
    try {
      final res = await _client.post(
        ApiConstants.orders,
        data: {
          'restaurant_id':     restaurantId,
          'order_type':        'food',
          'delivery_address':  deliveryAddress,
          if (deliveryLatitude  != null) 'delivery_latitude':  deliveryLatitude,
          if (deliveryLongitude != null) 'delivery_longitude': deliveryLongitude,
          if (notes      != null) 'notes':      notes,
          if (promoCode  != null) 'promo_code': promoCode,
          'items': items.map((i) => {
            'menu_item_id': i.menuItemId,
            'quantity':     i.quantity,
            if (i.specialInstructions != null)
              'special_instructions': i.specialInstructions,
          }).toList(),
        },
      );
      return OrderModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<OrderModel>> listOrders({String? status}) async {
    try {
      final res = await _client.get(
        ApiConstants.orders,
        params: {if (status != null) 'status': status},
      );
      return (res.data as List)
          .map((e) => OrderModel.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<OrderModel> getOrder(int id) async {
    try {
      final res = await _client.get(ApiConstants.orderDetail(id));
      return OrderModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> cancelOrder(int id, {String reason = 'customer_request'}) async {
    try {
      await _client.post(ApiConstants.orderCancel(id), data: {'reason': reason});
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<void> rateOrder(int id, int rating, {String? review}) async {
    try {
      await _client.post(ApiConstants.orderRate(id), data: {
        'customer_rating': rating,
        if (review != null) 'customer_review': review,
      });
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
