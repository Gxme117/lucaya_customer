import 'package:equatable/equatable.dart';

class MenuItemModel extends Equatable {
  final int     id;
  final int     restaurantId;
  final int?    categoryId;
  final String  name;
  final String? description;
  final double  price;
  final double? discountPrice;
  final String? imageUrl;
  final bool    isAvailable;
  final bool    isFeatured;
  final bool    isVegetarian;
  final bool    isSpicy;
  final int?    calories;
  final int     preparationTime;

  const MenuItemModel({
    required this.id,
    required this.restaurantId,
    this.categoryId,
    required this.name,
    this.description,
    required this.price,
    this.discountPrice,
    this.imageUrl,
    required this.isAvailable,
    required this.isFeatured,
    required this.isVegetarian,
    required this.isSpicy,
    this.calories,
    required this.preparationTime,
  });

  factory MenuItemModel.fromJson(Map<String, dynamic> json) => MenuItemModel(
    id:              json['id'] as int,
    restaurantId:    json['restaurant_id'] as int,
    categoryId:      json['category_id'] as int?,
    name:            json['name'] as String,
    description:     json['description'] as String?,
    price:           (json['price'] as num).toDouble(),
    discountPrice:   (json['discount_price'] as num?)?.toDouble(),
    imageUrl:        json['image_url'] as String?,
    isAvailable:     json['is_available'] as bool? ?? true,
    isFeatured:      json['is_featured'] as bool? ?? false,
    isVegetarian:    json['is_vegetarian'] as bool? ?? false,
    isSpicy:         json['is_spicy'] as bool? ?? false,
    calories:        json['calories'] as int?,
    preparationTime: json['preparation_time'] as int? ?? 15,
  );

  double get effectivePrice => discountPrice ?? price;

  bool get hasDiscount => discountPrice != null && discountPrice! < price;

  String get priceText => '\$${effectivePrice.toStringAsFixed(2)}';

  String get originalPriceText => '\$${price.toStringAsFixed(2)}';

  @override
  List<Object?> get props => [id, restaurantId];
}
