import 'package:delidash/Core/models/product_model.dart';
import 'package:delidash/Widgets/product_items_display.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class ViewAllScreen extends StatefulWidget {
  const ViewAllScreen({super.key});

  @override
  State<ViewAllScreen> createState() => _ViewAllScreenState();
}

class _ViewAllScreenState extends State<ViewAllScreen> {
  final supabase = Supabase.instance.client;
  List<FoodModel> products = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchFoodProducts();
  }

  // ✅ Fetch product data from Supabase (UNCHANGED)
  Future<void> fetchFoodProducts() async {
    try {
      final response = await Supabase.instance.client
          .from("food_product")
          .select();
      final data = response as List;

      setState(() {
        products = data.map((json) => FoodModel.fromJson(json)).toList();
        isLoading = false;
      });
    } catch (error) {
      // ignore: avoid_print
      print("Error fetching Prodcut : $error");
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("All Products"),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ✅ Background image (full screen)
          Positioned.fill(
            child: Image.asset(
              "assets/images/products_bg.png",
              fit: BoxFit.cover,
            ),
          ),

          // ✅ Soft overlay (NO BLUR)
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.05)),
          ),

          // ✅ Foreground content
          SafeArea(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : GridView.builder(
                    physics: const BouncingScrollPhysics(),
                    padding: const EdgeInsets.all(16),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.73,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                        ),
                    itemBuilder: (context, index) {
                      return ProductItemsDisplay(foodModel: products[index]);
                    },
                  ),
          ),
        ],
      ),
    );
  }
}
