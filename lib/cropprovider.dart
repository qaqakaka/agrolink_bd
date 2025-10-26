import 'package:flutter/material.dart';
import 'crop.dart';

class CartItem {
  final Crop crop;
  int quantity;
  CartItem({required this.crop, required this.quantity});
}

class CropProvider with ChangeNotifier {
  List<Crop> _crops = [];
  final Map<String, int> _cart = {};

  List<Crop> get crops => _crops;
  Map<String, int> get cart => Map.unmodifiable(_cart);

  void setCrops(List<Crop> list) {
    _crops = list;
    notifyListeners();
  }

  void addToCart(Crop crop, {int qty = 1}) {
    _cart[crop.id] = (_cart[crop.id] ?? 0) + qty;
    notifyListeners();
  }

  void removeFromCart(String cropId) {
    _cart.remove(cropId);
    notifyListeners();
  }

  void setCartQuantity(String cropId, int qty) {
    if (qty <= 0) {
      _cart.remove(cropId);
    } else {
      _cart[cropId] = qty;
    }
    notifyListeners();
  }

  void clearCart() {
    _cart.clear();
    notifyListeners();
  }

  int get cartCount => _cart.values.fold(0, (a, b) => a + b);

  List<CartItem> get cartItems {
    final List<CartItem> items = [];
    for (final e in _cart.entries) {
      try {
        final crop = _crops.firstWhere((c) => c.id == e.key);
        items.add(CartItem(crop: crop, quantity: e.value));
      } catch (err) {
        // crop not found in current cache — skip safely
      }
    }
    return items;
  }
}