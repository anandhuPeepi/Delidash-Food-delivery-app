import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:delidash/Core/provider/search_provider.dart';
import 'package:delidash/Widgets/product_items_display.dart';

class SearchScreen extends ConsumerWidget {
  const SearchScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final query = ref.watch(searchQueryProvider);
    final allFoodsAsync = ref.watch(allFoodsProvider);
    final filtered = ref.watch(filteredFoodsProvider);

    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        title: const Text("Search"),
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      extendBodyBehindAppBar: true,
      body: Stack(
        children: [
          // ✅ Background image
          Positioned.fill(
            child: Image.asset(
              "assets/images/products_bg.png",
              fit: BoxFit.cover,
            ),
          ),

          // ✅ Dark overlay (optional but makes text readable)
          Positioned.fill(
            child: Container(color: Colors.black.withOpacity(0.05)),
          ),

          // ✅ Foreground content
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  // Search field
                  TextField(
                    autofocus: true,
                    onChanged: (v) =>
                        ref.read(searchQueryProvider.notifier).state = v,
                    decoration: InputDecoration(
                      hintText: "Search items...",
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: query.isNotEmpty
                          ? IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  ref.read(searchQueryProvider.notifier).state =
                                      "",
                            )
                          : null,
                      filled: true,
                      fillColor: Colors.white,
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(16),
                        borderSide: BorderSide.none,
                      ),
                    ),
                  ),

                  const SizedBox(height: 16),

                  // Results
                  Expanded(
                    child: allFoodsAsync.when(
                      loading: () =>
                          const Center(child: CircularProgressIndicator()),
                      error: (e, _) => Center(child: Text("Error: $e")),
                      data: (_) {
                        if (filtered.isEmpty) {
                          return const Center(
                            child: Text(
                              "No items found",
                              style: TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }

                        return GridView.builder(
                          physics: const BouncingScrollPhysics(),
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2, // ✅ 2 items per row
                                mainAxisSpacing: 12,
                                crossAxisSpacing: 12,
                                childAspectRatio: 0.72, // compact card
                              ),
                          itemCount: filtered.length,
                          itemBuilder: (context, i) {
                            return ProductItemsDisplay(foodModel: filtered[i]);
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
