import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:lucaya_customer/features/cart/models/cart_item.dart';
import 'package:lucaya_customer/features/restaurants/models/menu_item_model.dart';

const _kCartKey         = 'cart_items';
const _kRestaurantIdKey = 'cart_restaurant_id';
const _kRestaurantName  = 'cart_restaurant_name';

// ── State ──────────────────────────────────────────────────────────────────────

class CartState {
  final List<CartItem> items;
  final int?           restaurantId;
  final String?        restaurantName;

  const CartState({
    this.items         = const [],
    this.restaurantId,
    this.restaurantName,
  });

  int    get count    => items.fold(0, (s, i) => s + i.quantity);
  double get subtotal => items.fold(0.0, (s, i) => s + i.subtotal);
  bool   get isEmpty  => items.isEmpty;

  CartState copyWith({
    List<CartItem>? items,
    int?            restaurantId,
    String?         restaurantName,
  }) => CartState(
    items:          items          ?? this.items,
    restaurantId:   restaurantId   ?? this.restaurantId,
    restaurantName: restaurantName ?? this.restaurantName,
  );
}

// ── Notifier ───────────────────────────────────────────────────────────────────

class CartNotifier extends StateNotifier<CartState> {
  CartNotifier() : super(const CartState()) {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    final json  = prefs.getString(_kCartKey);
    final rId   = prefs.getInt(_kRestaurantIdKey);
    final rName = prefs.getString(_kRestaurantName);
    if (json != null) {
      final list = (jsonDecode(json) as List)
          .map((e) => CartItem.fromJson(e as Map<String, dynamic>))
          .toList();
      state = CartState(items: list, restaurantId: rId, restaurantName: rName);
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_kCartKey, jsonEncode(state.items.map((i) => i.toJson()).toList()));
    if (state.restaurantId != null) {
      await prefs.setInt(_kRestaurantIdKey, state.restaurantId!);
    }
    if (state.restaurantName != null) {
      await prefs.setString(_kRestaurantName, state.restaurantName!);
    }
  }

  /// Returns true if added, false if cart belongs to a different restaurant.
  bool add(MenuItemModel item, int restaurantId, String restaurantName) {
    if (state.restaurantId != null && state.restaurantId != restaurantId) {
      return false; // different restaurant
    }
    final existing = state.items.indexWhere((i) => i.menuItemId == item.id);
    List<CartItem> updated;
    if (existing >= 0) {
      updated = [...state.items];
      updated[existing] = updated[existing].copyWith(
        quantity: updated[existing].quantity + 1,
      );
    } else {
      updated = [
        ...state.items,
        CartItem(
          menuItemId:   item.id,
          restaurantId: restaurantId,
          name:         item.name,
          unitPrice:    item.effectivePrice,
          imageUrl:     item.imageUrl,
          quantity:     1,
        ),
      ];
    }
    state = state.copyWith(
      items:          updated,
      restaurantId:   restaurantId,
      restaurantName: restaurantName,
    );
    _save();
    return true;
  }

  void increment(int menuItemId) {
    final idx = state.items.indexWhere((i) => i.menuItemId == menuItemId);
    if (idx < 0) return;
    final updated = [...state.items];
    updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity + 1);
    state = state.copyWith(items: updated);
    _save();
  }

  void decrement(int menuItemId) {
    final idx = state.items.indexWhere((i) => i.menuItemId == menuItemId);
    if (idx < 0) return;
    final updated = [...state.items];
    if (updated[idx].quantity <= 1) {
      updated.removeAt(idx);
    } else {
      updated[idx] = updated[idx].copyWith(quantity: updated[idx].quantity - 1);
    }
    state = state.copyWith(items: updated);
    if (updated.isEmpty) _clearPrefs();
    _save();
  }

  void remove(int menuItemId) {
    final updated = state.items.where((i) => i.menuItemId != menuItemId).toList();
    state = state.copyWith(items: updated);
    if (updated.isEmpty) _clearPrefs();
    _save();
  }

  Future<void> clear() async {
    state = const CartState();
    await _clearPrefs();
  }

  Future<void> _clearPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kCartKey);
    await prefs.remove(_kRestaurantIdKey);
    await prefs.remove(_kRestaurantName);
  }
}

// ── Provider ───────────────────────────────────────────────────────────────────

final cartProvider = StateNotifierProvider<CartNotifier, CartState>(
  (_) => CartNotifier(),
);
