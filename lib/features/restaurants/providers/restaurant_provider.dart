import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lucaya_customer/features/restaurants/models/restaurant_model.dart';
import 'package:lucaya_customer/features/restaurants/services/restaurant_service.dart';

// ── Filter state ───────────────────────────────────────────────────────────────

class RestaurantFilter {
  final String? city;
  final String? category;
  final bool?   isOpen;
  final String  search;

  const RestaurantFilter({
    this.city,
    this.category,
    this.isOpen,
    this.search = '',
  });

  RestaurantFilter copyWith({
    String? city,
    String? category,
    bool?   isOpen,
    String? search,
    bool    clearCategory = false,
    bool    clearIsOpen   = false,
  }) => RestaurantFilter(
    city:     city     ?? this.city,
    category: clearCategory ? null : (category ?? this.category),
    isOpen:   clearIsOpen   ? null : (isOpen   ?? this.isOpen),
    search:   search   ?? this.search,
  );
}

final restaurantFilterProvider =
    StateProvider<RestaurantFilter>((_) => const RestaurantFilter());

// ── Restaurant list ────────────────────────────────────────────────────────────

final restaurantsProvider = FutureProvider.autoDispose
    .family<List<RestaurantModel>, RestaurantFilter>((ref, filter) async {
  final service = ref.read(restaurantServiceProvider);
  final all = await service.fetchRestaurants(
    city:     filter.city,
    category: filter.category,
    isOpen:   filter.isOpen,
  );
  if (filter.search.isEmpty) return all;
  final q = filter.search.toLowerCase();
  return all
      .where((r) =>
          r.name.toLowerCase().contains(q) ||
          r.category.toLowerCase().contains(q) ||
          r.city.toLowerCase().contains(q))
      .toList();
});

// ── Restaurant detail ──────────────────────────────────────────────────────────

final restaurantDetailProvider =
    FutureProvider.autoDispose.family<RestaurantModel, int>((ref, id) {
  return ref.read(restaurantServiceProvider).fetchRestaurantDetail(id);
});

// ── Featured restaurants ───────────────────────────────────────────────────────

final featuredRestaurantsProvider =
    FutureProvider.autoDispose<List<RestaurantModel>>((ref) async {
  final service = ref.read(restaurantServiceProvider);
  final all = await service.fetchRestaurants(limit: 10);
  return all.where((r) => r.isFeatured).toList();
});

// ── Open now ───────────────────────────────────────────────────────────────────

final openRestaurantsProvider =
    FutureProvider.autoDispose<List<RestaurantModel>>((ref) {
  return ref.read(restaurantServiceProvider).fetchRestaurants(isOpen: true);
});
