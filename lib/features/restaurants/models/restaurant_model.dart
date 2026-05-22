import 'package:equatable/equatable.dart';
import 'package:lucaya_customer/features/restaurants/models/menu_item_model.dart';

class RestaurantModel extends Equatable {
  final int     id;
  final String  name;
  final String? slug;
  final String? description;
  final String  category;
  final String? logoUrl;
  final String? bannerUrl;
  final String  address;
  final String  city;
  final double? latitude;
  final double? longitude;
  final bool    isOpen;
  final bool    isFeatured;
  final double  rating;
  final int     totalReviews;
  final double  deliveryFee;
  final double  minOrder;
  final int     deliveryTimeMin;
  final List<MenuCategoryModel> menuCategories;

  const RestaurantModel({
    required this.id,
    required this.name,
    this.slug,
    this.description,
    required this.category,
    this.logoUrl,
    this.bannerUrl,
    required this.address,
    required this.city,
    this.latitude,
    this.longitude,
    required this.isOpen,
    required this.isFeatured,
    required this.rating,
    required this.totalReviews,
    required this.deliveryFee,
    required this.minOrder,
    required this.deliveryTimeMin,
    this.menuCategories = const [],
  });

  factory RestaurantModel.fromJson(Map<String, dynamic> json) => RestaurantModel(
    id:              json['id'] as int,
    name:            json['name'] as String,
    slug:            json['slug'] as String?,
    description:     json['description'] as String?,
    category:        json['category'] as String? ?? 'other',
    logoUrl:         json['logo_url'] as String?,
    bannerUrl:       json['banner_url'] as String?,
    address:         json['address'] as String,
    city:            json['city'] as String,
    latitude:        (json['latitude'] as num?)?.toDouble(),
    longitude:       (json['longitude'] as num?)?.toDouble(),
    isOpen:          json['is_open'] as bool? ?? false,
    isFeatured:      json['is_featured'] as bool? ?? false,
    rating:          (json['rating'] as num?)?.toDouble() ?? 0.0,
    totalReviews:    json['total_reviews'] as int? ?? 0,
    deliveryFee:     (json['delivery_fee'] as num?)?.toDouble() ?? 0.0,
    minOrder:        (json['min_order'] as num?)?.toDouble() ?? 0.0,
    deliveryTimeMin: json['delivery_time_min'] as int? ?? 30,
    menuCategories: (json['menu_categories'] as List<dynamic>? ?? [])
        .map((c) => MenuCategoryModel.fromJson(c as Map<String, dynamic>))
        .toList(),
  );

  String get deliveryFeeText =>
      deliveryFee == 0 ? 'Free delivery' : '\$${deliveryFee.toStringAsFixed(2)}';

  String get deliveryTimeText => '$deliveryTimeMin–${deliveryTimeMin + 10} min';

  @override
  List<Object?> get props => [id, name];
}

class MenuCategoryModel extends Equatable {
  final int    id;
  final String name;
  final int    sortOrder;
  final List<MenuItemModel> items;

  const MenuCategoryModel({
    required this.id,
    required this.name,
    required this.sortOrder,
    required this.items,
  });

  factory MenuCategoryModel.fromJson(Map<String, dynamic> json) => MenuCategoryModel(
    id:        json['id'] as int,
    name:      json['name'] as String,
    sortOrder: json['sort_order'] as int? ?? 0,
    items: (json['items'] as List<dynamic>? ?? [])
        .map((i) => MenuItemModel.fromJson(i as Map<String, dynamic>))
        .toList(),
  );

  @override
  List<Object?> get props => [id];
}
