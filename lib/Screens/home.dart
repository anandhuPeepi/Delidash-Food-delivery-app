import 'dart:ui'; // ✅ for blur (BackdropFilter)

import 'package:delidash/Core/models/categories_model.dart';
import 'package:delidash/Core/models/product_model.dart';
import 'package:delidash/Screens/view_all.dart';
import 'package:delidash/Widgets/product_items_display.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const Homepage());
}

class Homepage extends StatelessWidget {
  const Homepage({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'DeliDash UI',
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: const Color(0xFFF7F7F7),
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFFFF9800)),
      ),
      home: const HomePage(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<CategoriesModel>> futureCategories;
  late Future<List<FoodModel>> futureFoodProducts = Future.value([]);
  List<CategoriesModel> categories = [];
  String? selectedcategroies;

  final Color orange = const Color(0xFFFF9800);

  static const EdgeInsets _pagePadding = EdgeInsets.fromLTRB(18, 14, 18, 110);
  static const double _gap12 = 12;
  static const double _gap16 = 16;
  static const double _gap18 = 18;

  @override
  void initState() {
    super.initState();
    futureCategories = fetchCategories();
    _initializeData();
  }

  void _initializeData() async {
    try {
      final fetched = await futureCategories;
      if (fetched.isNotEmpty) {
        setState(() {
          categories = fetched;
          selectedcategroies = fetched.first.name;
          futureFoodProducts = fetchFoodProducts(selectedcategroies!);
        });
      }
    } catch (error) {
      // ignore: avoid_print
      print("initialize Error  : $error");
    }
  }

  Future<List<FoodModel>> fetchFoodProducts(String category) async {
    try {
      final response = await Supabase.instance.client
          .from("food_product")
          .select()
          .eq("category", category);
      return (response as List)
          .map((json) => FoodModel.fromJson(json))
          .toList();
    } catch (error) {
      // ignore: avoid_print
      print("Error fetching Prodcut : $error");
      return [];
    }
  }

  Future<List<CategoriesModel>> fetchCategories() async {
    try {
      final response = await Supabase.instance.client.from("category").select();
      return (response as List)
          .map((json) => CategoriesModel.fromJson(json))
          .toList();
    } catch (error) {
      // ignore: avoid_print
      print("Error fetching categories : $error");
      return [];
    }
  }

  void handleCategory(String category) {
    if (selectedcategroies == category) return;
    setState(() {
      selectedcategroies = category;
      futureFoodProducts = fetchFoodProducts(category);
    });
  }

  Widget _buildCategoryList() {
    return FutureBuilder<List<CategoriesModel>>(
      future: futureCategories,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 60,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError ||
            !snapshot.hasData ||
            snapshot.data == null ||
            snapshot.data!.isEmpty) {
          return const SizedBox.shrink();
        }

        final data = snapshot.data!;
        return SizedBox(
          height: 60,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.only(left: 2, right: 2),
            itemCount: data.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              final category = data[index];
              final bool isSelected = selectedcategroies == category.name;

              return GestureDetector(
                onTap: () => handleCategory(category.name),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? orange
                        : const Color.fromARGB(100, 255, 153, 0),
                    borderRadius: BorderRadius.circular(30),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 34,
                        height: 34,
                        padding: const EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: isSelected ? Colors.white : Colors.transparent,
                          shape: BoxShape.circle,
                        ),
                        child: Image.network(
                          category.image,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) =>
                              const Icon(Icons.fastfood, size: 18),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        category.name,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.black,
                          fontSize: 15,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildProductSection() {
    return SizedBox(
      height: 280,
      child: FutureBuilder<List<FoodModel>>(
        future: futureFoodProducts,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text("Error : ${snapshot.error}"));
          }

          final products = snapshot.data ?? [];
          if (products.isEmpty) {
            return const Center(child: Text("No products found"));
          }

          return ListView.separated(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: const EdgeInsets.symmetric(horizontal: 2),
            itemCount: products.length,
            separatorBuilder: (_, __) => const SizedBox(width: 12),
            itemBuilder: (context, index) {
              return SizedBox(
                width: MediaQuery.of(context).size.width * 0.55,
                child: ProductItemsDisplay(foodModel: products[index]),
              );
            },
          );
        },
      ),
    );
  }

  Row viewAll() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        const Text(
          "Popular",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.w800),
        ),
        GestureDetector(
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => ViewAllScreen()),
            );
          },
          child: const Text(
            "View All",
            style: TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w700,
              color: Color(0xFFFF9800),
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // ✅ same SearchScreen style
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ✅ BG image
          Positioned.fill(
            child: Image.asset(
              "assets/images/products_bg.png",
              fit: BoxFit.cover,
            ),
          ),

          // ✅ 20% blur feel (sigma controls blur strength)
          Positioned.fill(
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 1, sigmaY: 1),
              child: Container(color: Colors.transparent),
            ),
          ),

          // ✅ soft overlay for readability
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.05)),
          ),

          // ✅ your original content (unchanged)
          SafeArea(
            child: ListView(
              padding: _pagePadding,
              physics: const BouncingScrollPhysics(),
              children: [
                Row(
                  children: [
                    _roundIconButton(icon: Icons.grid_view_rounded),
                    const SizedBox(width: _gap12),
                    Expanded(child: _locationPill()),
                    const SizedBox(width: _gap12),
                    _avatarCircle(),
                  ],
                ),
                const SizedBox(height: _gap16),
                Container(
                  height: 160,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    gradient: const LinearGradient(
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                      colors: [Color(0xFFFFE8C9), Color(0xFFFFD6D6)],
                    ),
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Text(
                              "The Fastest In\nDelivery Food",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w800,
                                height: 1.15,
                              ),
                            ),
                            const SizedBox(height: 10),
                            SizedBox(
                              height: 38,
                              child: ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: orange,
                                  foregroundColor: Colors.white,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(24),
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 16,
                                  ),
                                ),
                                onPressed: () {
                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (_) => ViewAllScreen(),
                                    ),
                                  );
                                },
                                child: const Text(
                                  "Order Now",
                                  style: TextStyle(fontWeight: FontWeight.w700),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      Container(
                        width: 92,
                        height: 92,
                        decoration: BoxDecoration(
                          color: Colors.white.withOpacity(0.6),
                          borderRadius: BorderRadius.circular(22),
                        ),
                        child: Icon(
                          Icons.delivery_dining_rounded,
                          size: 48,
                          color: orange,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: _gap18),
                const Text(
                  "Categories",
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
                ),
                const SizedBox(height: _gap12),
                _buildCategoryList(),
                const SizedBox(height: _gap18),
                viewAll(),
                const SizedBox(height: _gap12),
                _buildProductSection(),
                const SizedBox(height: 22),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _locationPill() {
    return Container(
      height: 44,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(26),
      ),
      child: const Row(
        children: [
          Icon(Icons.location_on, color: Color(0xFFFF9800), size: 18),
          SizedBox(width: 8),
          Expanded(
            child: Text(
              "Berlin, Germany",
              style: TextStyle(fontWeight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          Icon(Icons.keyboard_arrow_down),
        ],
      ),
    );
  }

  Widget _avatarCircle() {
    return CircleAvatar(
      backgroundColor: Colors.white.withOpacity(0.92),
      child: const Icon(Icons.person),
    );
  }

  Widget _roundIconButton({required IconData icon}) {
    return Container(
      width: 44,
      height: 44,
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.92),
        borderRadius: BorderRadius.circular(16),
      ),
      alignment: Alignment.center,
      child: Icon(icon),
    );
  }
}
