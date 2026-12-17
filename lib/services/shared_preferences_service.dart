import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';

class SharedPreferencesService {
  static const String _cartKey = 'cart';
  static const String _quantitiesKey = 'quantities';

  Future<List<CartItemModel>> getCartItems() async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = prefs.getString(_cartKey);

    if (cartJson == null) return [];

    final List<dynamic> cartList = json.decode(cartJson);
    return cartList.map((item) => CartItemModel.fromJson(item)).toList();
  }

  Future<void> saveCartItems(List<CartItemModel> cartItems) async {
    final prefs = await SharedPreferences.getInstance();
    final cartJson = json.encode(cartItems.map((item) => item.toJson()).toList());
    await prefs.setString(_cartKey, cartJson);
  }

  Future<void> clearCart() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_cartKey);
  }
  Future<Map<String, int>> getQuantities() async {
    final prefs = await SharedPreferences.getInstance();
    final quantitiesJson = prefs.getString(_quantitiesKey);

    if (quantitiesJson == null) return {};

    return Map<String, int>.from(json.decode(quantitiesJson));
  }

  Future<void> saveQuantities(Map<String, int> quantities) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_quantitiesKey, json.encode(quantities));
  }
}