import 'package:equatable/equatable.dart';

class OrderItemModel extends Equatable {
  final int    id;
  final String name;
  final int    quantity;
  final double unitPrice;
  final double subtotal;

  const OrderItemModel({
    required this.id,
    required this.name,
    required this.quantity,
    required this.unitPrice,
    required this.subtotal,
  });

  factory OrderItemModel.fromJson(Map<String, dynamic> json) => OrderItemModel(
    id:        json['id'] as int,
    name:      json['name'] as String,
    quantity:  json['quantity'] as int,
    unitPrice: (json['unit_price'] as num).toDouble(),
    subtotal:  (json['subtotal'] as num).toDouble(),
  );

  @override
  List<Object?> get props => [id];
}

class OrderModel extends Equatable {
  final int     id;
  final String  orderNumber;
  final String  status;
  final String? restaurantName;
  final String  deliveryAddress;
  final double  subtotal;
  final double  deliveryFee;
  final double  taxAmount;
  final double  discountAmount;
  final double  total;
  final String? promoCode;
  final List<OrderItemModel> items;
  final String  createdAt;
  final String? deliveredAt;

  const OrderModel({
    required this.id,
    required this.orderNumber,
    required this.status,
    this.restaurantName,
    required this.deliveryAddress,
    required this.subtotal,
    required this.deliveryFee,
    required this.taxAmount,
    required this.discountAmount,
    required this.total,
    this.promoCode,
    required this.items,
    required this.createdAt,
    this.deliveredAt,
  });

  factory OrderModel.fromJson(Map<String, dynamic> json) => OrderModel(
    id:             json['id'] as int,
    orderNumber:    json['order_number'] as String,
    status:         json['status'] as String,
    restaurantName: (json['restaurant'] as Map<String, dynamic>?)?['name'] as String?,
    deliveryAddress: json['delivery_address'] as String? ?? '',
    subtotal:       (json['subtotal'] as num).toDouble(),
    deliveryFee:    (json['delivery_fee'] as num).toDouble(),
    taxAmount:      (json['tax_amount'] as num).toDouble(),
    discountAmount: (json['discount_amount'] as num? ?? 0).toDouble(),
    total:          (json['total'] as num).toDouble(),
    promoCode:      json['promo_code'] as String?,
    items: (json['items'] as List<dynamic>? ?? [])
        .map((e) => OrderItemModel.fromJson(e as Map<String, dynamic>))
        .toList(),
    createdAt:   json['created_at'] as String,
    deliveredAt: json['delivered_at'] as String?,
  );

  bool get isActive {
    const active = {'pending', 'payment_pending', 'confirmed', 'preparing',
        'ready_for_pickup', 'picked_up', 'on_the_way'};
    return active.contains(status);
  }

  String get statusLabel {
    switch (status) {
      case 'pending':          return 'Pending';
      case 'payment_pending':  return 'Awaiting payment';
      case 'confirmed':        return 'Confirmed';
      case 'preparing':        return 'Preparing';
      case 'ready_for_pickup': return 'Ready for pickup';
      case 'picked_up':        return 'Picked up';
      case 'on_the_way':       return 'On the way';
      case 'delivered':        return 'Delivered';
      case 'cancelled':        return 'Cancelled';
      case 'refunded':         return 'Refunded';
      default:                 return status;
    }
  }

  @override
  List<Object?> get props => [id, status];
}
