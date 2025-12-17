// ignore_for_file: avoid_print

import 'package:delidash/Core/provider/models/cart_model.dart' show CartItem;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class CartProvider extends ChangeNotifier {
  final SupabaseClient _supabaseClient = Supabase.instance.client;
  List<CartItem> _items = [];
  List<CartItem> get items => _items;

  double get totalPrice => _items.fold(
    0,
    (sum, item) => sum + ((item.productData['price'] ?? 0) * item.quantity),
  );

  CartProvider() {
    loadCart();
  }

  Future<void> loadCart() async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final response = await _supabaseClient
          .from("cart")
          .select()
          .eq("user_id", userId);

      _items = (response as List)
          .map((item) => CartItem.fromMap(item))
          .toList();

      notifyListeners();
    } catch (e) {
      print("Error loading cart:$e");
    }
  }

  Future<void> addCart(
    String productId,
    Map<String, dynamic> productData,
    int selectedQuantity,
  ) async {
    final userId = _supabaseClient.auth.currentUser?.id;
    if (userId == null) return;

    try {
      final existing = await _supabaseClient
          .from("cart")
          .select()
          .eq("user_id", userId)
          .eq("product_id", productId)
          .maybeSingle();

      if (existing != null) {
        // ✅ already exists -> update quantity
        final newQuantity = (existing['quantity'] ?? 0) + selectedQuantity;

        await _supabaseClient
            .from("cart")
            .update({'quantity': newQuantity})
            .eq("product_id", productId)
            .eq("user_id", userId);

        final index = _items.indexWhere(
          (item) => item.productId == productId && item.userId == userId,
        );

        if (index != -1) {
          _items[index].quantity = newQuantity;
        } else {
          // ✅ row exists in DB but not in local list -> just add locally (DON'T insert)
          _items.add(
            CartItem(
              id: existing['id']?.toString() ?? '',
              productId: productId,
              productData: Map<String, dynamic>.from(
                existing['product_data'] ?? productData,
              ),
              quantity: newQuantity,
              userId: userId,
            ),
          );
        }
      } else {
        // ✅ NOT existing -> insert new row
        final response = await _supabaseClient
            .from('cart')
            .insert({
              'product_id': productId,
              'product_data': productData,
              'quantity': selectedQuantity,
              'user_id': userId,
            })
            .select()
            .single();

        _items.add(
          CartItem(
            id: response['id']?.toString() ?? '',
            productId: productId,
            productData: productData,
            quantity: selectedQuantity,
            userId: userId,
          ),
        );
      }

      notifyListeners();
    } catch (e) {
      print("Error:$e");
      rethrow;
    }
  }

  Future<void> removeItem(String itemId) async {
    try {
      await _supabaseClient.from('cart').delete().eq('id', itemId);
      _items.removeWhere((item) => item.id == itemId);
      notifyListeners();
    } catch (e) {
      print("Error removing item: $e");
    }
  }
}

final cartProvider = ChangeNotifierProvider<CartProvider>(
  (ref) => CartProvider(),
);
