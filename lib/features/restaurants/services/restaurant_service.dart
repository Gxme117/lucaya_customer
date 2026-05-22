import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucaya_customer/core/constants/api_constants.dart';
import 'package:lucaya_customer/core/errors/api_exception.dart';
import 'package:lucaya_customer/core/network/api_client.dart';
import 'package:lucaya_customer/features/restaurants/models/restaurant_model.dart';
import 'package:lucaya_customer/features/restaurants/models/menu_item_model.dart';

final restaurantServiceProvider = Provider<RestaurantService>(
  (ref) => RestaurantService(ref.read(apiClientProvider)),
);

class RestaurantService {
  final ApiClient _client;
  RestaurantService(this._client);

  Future<List<RestaurantModel>> fetchRestaurants({
    String? city,
    String? category,
    bool?   isOpen,
    int     skip  = 0,
    int     limit = 40,
  }) async {
    try {
      final res = await _client.get(
        ApiConstants.restaurants,
        params: {
          if (city     != null) 'city':     city,
          if (category != null) 'category': category,
          if (isOpen   != null) 'is_open':  isOpen,
          'skip':  skip,
          'limit': limit,
        },
      );
      return (res.data as List)
          .map((r) => RestaurantModel.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<RestaurantModel> fetchRestaurantDetail(int id) async {
    try {
      final res = await _client.get(ApiConstants.restaurantDetail(id));
      return RestaurantModel.fromJson(res.data as Map<String, dynamic>);
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }

  Future<List<MenuItemModel>> fetchMenuItems(int restaurantId) async {
    try {
      final res = await _client.get(ApiConstants.restaurantItems(restaurantId));
      return (res.data as List)
          .map((i) => MenuItemModel.fromJson(i as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw ApiException.fromDioError(e);
    }
  }
}
