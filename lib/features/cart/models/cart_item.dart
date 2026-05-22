import 'package:equatable/equatable.dart';

class CartItem extends Equatable {
  final int    menuItemId;
  final int    restaurantId;
  final String name;
  final double unitPrice;
  final String? imageUrl;
  final int    quantity;
  final String? specialInstructions;

  const CartItem({
    required this.menuItemId,
    required this.restaurantId,
    required this.name,
    required this.unitPrice,
    this.imageUrl,
    required this.quantity,
    this.specialInstructions,
  });

  double get subtotal => unitPrice * quantity;

  CartItem copyWith({int? quantity, String? specialInstructions}) => CartItem(
    menuItemId:           menuItemId,
    restaurantId:         restaurantId,
    name:                 name,
    unitPrice:            unitPrice,
    imageUrl:             imageUrl,
    quantity:             quantity            ?? this.quantity,
    specialInstructions:  specialInstructions ?? this.specialInstructions,
  );

  Map<String, dynamic> toJson() => {
    'menu_item_id':         menuItemId,
    'restaurant_id':        restaurantId,
    'name':                 name,
    'unit_price':           unitPrice,
    'image_url':            imageUrl,
    'quantity':             quantity,
    'special_instructions': specialInstructions,
  };

  factory CartItem.fromJson(Map<String, dynamic> json) => CartItem(
    menuItemId:           json['menu_item_id'] as int,
    restaurantId:         json['restaurant_id'] as int,
    name:                 json['name'] as String,
    unitPrice:            (json['unit_price'] as num).toDouble(),
    imageUrl:             json['image_url'] as String?,
    quantity:             json['quantity'] as int,
    specialInstructions:  json['special_instructions'] as String?,
  );

  @override
  List<Object?> get props => [menuItemId];
}
