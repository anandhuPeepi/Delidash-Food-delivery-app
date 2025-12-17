import 'package:delidash/Core/models/product_model.dart';
import 'package:delidash/Core/provider/favorite_provider.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:delidash/Screens/food_detail_screen.dart'; // ✅ adjust path if needed

final supabase = Supabase.instance.client;

class FavoriteScreen extends ConsumerStatefulWidget {
  const FavoriteScreen({super.key});

  @override
  ConsumerState<FavoriteScreen> createState() => _FavoriteScreenState();
}

class _FavoriteScreenState extends ConsumerState<FavoriteScreen> {
  @override
  Widget build(BuildContext context) {
    final userId = supabase.auth.currentUser?.id;
    final provider = ref.watch(favoriteProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text(
          "Favorites",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          Positioned.fill(
            child: Image.asset(
              "assets/images/products_bg.png",
              fit: BoxFit.cover,
            ),
          ),
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.05)),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: userId == null
                  ? const Center(child: Text("Please login to vew favorites"))
                  : StreamBuilder<List<Map<String, dynamic>>>(
                      stream: supabase
                          .from("favorites")
                          .stream(primaryKey: ['id'])
                          .eq("user_id", userId)
                          .map((data) => data.cast<Map<String, dynamic>>()),
                      builder: (context, snapshot) {
                        if (!snapshot.hasData) {
                          return const Center(
                            child: CircularProgressIndicator(),
                          );
                        }

                        final favorites = snapshot.data!;
                        if (favorites.isEmpty) {
                          return const Center(
                            child: Text("No favorites added"),
                          );
                        }

                        return FutureBuilder<List<FoodModel>>(
                          future: _fetchFavoriteItems(favorites),
                          builder: (context, snapshot) {
                            if (!snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(),
                              );
                            }

                            final favoriteitems = snapshot.data!;
                            if (favoriteitems.isEmpty) {
                              return const Center(
                                child: Text("No favorites added"),
                              );
                            }

                            return ListView.builder(
                              physics: const BouncingScrollPhysics(),
                              itemCount: favoriteitems.length,
                              itemBuilder: (context, index) {
                                final FoodModel items = favoriteitems[index];

                                return Stack(
                                  children: [
                                    Padding(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 6,
                                        vertical: 8,
                                      ),
                                      child: InkWell(
                                        borderRadius: BorderRadius.circular(20),
                                        onTap: () {
                                          Navigator.push(
                                            context,
                                            PageRouteBuilder(
                                              transitionDuration:
                                                  const Duration(
                                                    milliseconds: 450,
                                                  ), // 👈 SPEED HERE
                                              reverseTransitionDuration:
                                                  const Duration(
                                                    milliseconds: 350,
                                                  ),
                                              pageBuilder: (_, animation, __) =>
                                                  FoodDetailScreen(
                                                    product: items,
                                                  ),
                                              transitionsBuilder:
                                                  (_, animation, __, child) {
                                                    return FadeTransition(
                                                      opacity: animation,
                                                      child: child,
                                                    );
                                                  },
                                            ),
                                          );
                                        },
                                        child: Container(
                                          padding: const EdgeInsets.all(10),
                                          width: double.infinity,
                                          decoration: BoxDecoration(
                                            color: Colors.white,
                                            borderRadius: BorderRadius.circular(
                                              20,
                                            ),
                                            boxShadow: [
                                              BoxShadow(
                                                color: Colors.black.withOpacity(
                                                  0.06,
                                                ),
                                                blurRadius: 14,
                                                offset: const Offset(0, 6),
                                              ),
                                            ],
                                          ),
                                          child: Row(
                                            children: [
                                              // ✅ HERO ADDED HERE (cool transition)
                                              Hero(
                                                tag: items.imageCard,
                                                child: ClipRRect(
                                                  borderRadius:
                                                      BorderRadius.circular(20),
                                                  child: Image.network(
                                                    items.imageCard,
                                                    width: 110,
                                                    height: 110,
                                                    fit: BoxFit.cover,
                                                  ),
                                                ),
                                              ),

                                              const SizedBox(width: 10),
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Padding(
                                                      padding:
                                                          const EdgeInsets.only(
                                                            right: 40,
                                                          ),
                                                      child: Text(
                                                        items.name,
                                                        maxLines: 1,
                                                        overflow: TextOverflow
                                                            .ellipsis,
                                                        style: const TextStyle(
                                                          fontWeight:
                                                              FontWeight.w600,
                                                          fontSize: 17,
                                                        ),
                                                      ),
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Text(items.category),
                                                    const SizedBox(height: 6),
                                                    Text(
                                                      "€ ${items.price}",
                                                      style: const TextStyle(
                                                        fontWeight:
                                                            FontWeight.w600,
                                                        color: Colors.orange,
                                                      ),
                                                    ),
                                                  ],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),

                                    Positioned(
                                      top: 52,
                                      right: 18,
                                      child: GestureDetector(
                                        onTap: () {
                                          provider.toggleFavorite(items.name);

                                          ScaffoldMessenger.of(
                                            context,
                                          ).hideCurrentSnackBar();
                                          ScaffoldMessenger.of(
                                            context,
                                          ).showSnackBar(
                                            const SnackBar(
                                              content: Text(
                                                "Removed from favorites",
                                              ),
                                              backgroundColor: Colors.red,
                                              duration: Duration(seconds: 1),
                                            ),
                                          );
                                        },
                                        child: const Icon(
                                          Icons.delete,
                                          color: Colors.orange,
                                          size: 25,
                                        ),
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Future<List<FoodModel>> _fetchFavoriteItems(
    List<Map<String, dynamic>> favorites,
  ) async {
    final List<String> productNames = favorites
        .map((fav) => fav['product_id'].toString())
        .toList();

    if (productNames.isEmpty) return [];

    try {
      final response = await supabase
          .from("food_product")
          .select()
          .inFilter('name', productNames);

      if (response.isEmpty) return [];
      return response.map((data) => FoodModel.fromJson(data)).toList();
    } catch (e) {
      debugPrint('Error fetching favorite items:$e');
      return [];
    }
  }
}
