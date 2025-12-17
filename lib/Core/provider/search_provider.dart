import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_riverpod/legacy.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:delidash/Core/models/product_model.dart';

// what user types
final searchQueryProvider = StateProvider<String>((ref) => "");

// fetch ALL foods once (for searching)
final allFoodsProvider = FutureProvider<List<FoodModel>>((ref) async {
  final response = await Supabase.instance.client.from("food_product").select();

  return (response as List)
      .map((json) => FoodModel.fromJson(json as Map<String, dynamic>))
      .toList();
});

// filtered list based on query
final filteredFoodsProvider = Provider<List<FoodModel>>((ref) {
  final query = ref.watch(searchQueryProvider).trim().toLowerCase();
  final foodsAsync = ref.watch(allFoodsProvider);

  final items = foodsAsync.maybeWhen(
    data: (list) => list,
    orElse: () => <FoodModel>[],
  );

  if (query.isEmpty) return items;

  return items.where((f) {
    final name = f.name.toLowerCase();
    final category = f.category.toLowerCase();
    final desc = f.desc.toLowerCase();
    final specials = f.specialitems.toLowerCase();

    return name.contains(query) ||
        category.contains(query) ||
        desc.contains(query) ||
        specials.contains(query);
  }).toList();
});
