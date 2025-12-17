// ignore_for_file: avoid_print

import 'package:flutter/cupertino.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

final favoriteProvider = ChangeNotifierProvider<FavoriteProvider>((ref) {
  return FavoriteProvider();
});

class FavoriteProvider extends ChangeNotifier {
  final SupabaseClient _supabaseClient = Supabase.instance.client;

  List<String> _favoriteIds = [];

  List<String> get favorites => _favoriteIds;

  String? get userId => _supabaseClient.auth.currentUser?.id;

  FavoriteProvider() {
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    if (userId == null) return;

    final response = await _supabaseClient
        .from('favorites')
        .select('product_id')
        .eq('user_id', userId!);

    _favoriteIds = response
        .map<String>((e) => e['product_id'] as String)
        .toList();

    notifyListeners();
  }

  void reset() {
    _favoriteIds = [];
    notifyListeners();
  }

  Future<void> toggleFavorite(String productId) async {
    if (userId == null) return;

    if (_favoriteIds.contains(productId)) {
      _favoriteIds.remove(productId);

      await _supabaseClient
          .from('favorites')
          .delete()
          .eq('user_id', userId!)
          .eq('product_id', productId);
    } else {
      _favoriteIds.add(productId);

      await _supabaseClient.from('favorites').insert({
        'user_id': userId!,
        'product_id': productId,
      });
    }

    notifyListeners();
  }

  bool isExist(String productId) {
    return _favoriteIds.contains(productId);
  }

  Future<void> addFavoriteToSupabase(String productId) async {
    if (userId == null) return;

    try {
      await Supabase.instance.client.from('favorites').insert({
        'user_id': userId,
        'product_id': productId,
      });
    } catch (e) {
      print('Error adding favorite: $e');
    }
  }

  Future<void> removeFavoriteToSupabase(String productId) async {
    if (userId == null) return;

    try {
      await Supabase.instance.client.from('favorites').delete().match({
        'user_id': userId!,
        'product_id': productId,
      });
    } catch (e) {
      print('Error adding favorite: $e');
    }
  }

  Future<void> loadFavoritesFromSupabase() async {
    if (userId == null) return;
    try {
      // fix here if it fails
      final data = await _supabaseClient
          .from('favorites')
          .select('product_id')
          .eq('user_id', userId!);

      _favoriteIds = data
          .map<String>((Row) => Row['product_id'] as String)
          .toList();
    } catch (e) {
      debugPrint('Error loading favorites: $e');
    }
    notifyListeners();
  }
}
