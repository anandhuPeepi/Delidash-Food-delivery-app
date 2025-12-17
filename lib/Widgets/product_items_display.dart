import 'package:delidash/Core/models/product_model.dart';
import 'package:delidash/Core/provider/favorite_provider.dart';
import 'package:delidash/Screens/food_detail_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProductItemsDisplay extends ConsumerWidget {
  final FoodModel foodModel;
  const ProductItemsDisplay({super.key, required this.foodModel});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = ref.watch(favoriteProvider);
    return LayoutBuilder(
      builder: (context, constraints) {
        // Width available from parent (Grid/List)
        final w = constraints.maxWidth.isFinite
            ? constraints.maxWidth
            : MediaQuery.of(context).size.width * 0.5;

        // Responsive values (tuned for small->large screens)
        final imageH = (w * 0.70).clamp(90.0, 160.0);
        final cardTopSpace = (imageH * 0.40).clamp(40.0, 85.0);
        final radius = (w * 0.12).clamp(18.0, 30.0);

        final titleSize = (w * 0.09).clamp(12.0, 18.0);
        final subSize = (w * 0.07).clamp(11.0, 14.0);
        final priceSize = (w * 0.09).clamp(14.0, 18.0);

        final paddingH = (w * 0.08).clamp(12.0, 18.0);
        final paddingBottom = (w * 0.10).clamp(14.0, 20.0);
        final paddingTopInside = (imageH * 0.55).clamp(55.0, 90.0);

        final fireRadius = (w * 0.07).clamp(12.0, 15.0);
        final fireIconSize = (fireRadius * 1.25).clamp(16.0, 19.0);
        final fireTop = (cardTopSpace + (w * 0.10)).clamp(55.0, 95.0);
        final fireRight = (w * 0.08).clamp(12.0, 22.0);

        return SizedBox(
          width: w,
          child: AspectRatio(
            aspectRatio: 0.78,
            child: GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  PageRouteBuilder(
                    transitionDuration: Duration(seconds: 1),
                    pageBuilder: (__, _, _) =>
                        FoodDetailScreen(product: foodModel),
                  ),
                );
              },
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.topCenter,
                children: [
                  // 🔹 White Card
                  Positioned.fill(
                    top: cardTopSpace,
                    child: Container(
                      padding: EdgeInsets.fromLTRB(
                        paddingH,
                        paddingTopInside,
                        paddingH,
                        paddingBottom,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(radius),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.08),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // 🔹 Title
                          Text(
                            foodModel.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: titleSize,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: (w * 0.03).clamp(4.0, 6.0)),

                          // 🔹 Subtitle
                          Text(
                            foodModel.specialitems,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: subSize,
                              color: Colors.grey.shade600,
                            ),
                          ),
                          SizedBox(height: (w * 0.06).clamp(10.0, 14.0)),

                          // 🔹 Price
                          RichText(
                            text: TextSpan(
                              children: [
                                const TextSpan(
                                  text: "\€ ",
                                  style: TextStyle(
                                    fontSize: 14,
                                    color: Colors.red,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                TextSpan(
                                  text: foodModel.price.toString(),
                                  style: TextStyle(
                                    fontSize: priceSize,
                                    color: Colors.black,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),

                  // 🔹 Product Image (floating)
                  Positioned(
                    top: 0,
                    child: SizedBox(
                      height: imageH,
                      width: w * 0.85,
                      child: Hero(
                        tag: foodModel.imageCard,
                        child: Image.network(
                          foodModel.imageCard,
                          fit: BoxFit.contain,
                        ),
                      ),
                    ),
                  ),

                  // 🔹 Fire Icon (top-right)
                  // 🔹 Fire Icon (top-right)
                  Positioned(
                    top: fireTop,
                    right: fireRight,
                    child: GestureDetector(
                      onTap: () {
                        final isAlreadyFavorite = provider.isExist(
                          foodModel.name,
                        );

                        ref
                            .read(favoriteProvider)
                            .toggleFavorite(foodModel.name);

                        ScaffoldMessenger.of(context).hideCurrentSnackBar();
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              isAlreadyFavorite
                                  ? "Removed from favorites"
                                  : "Added to favorites",
                            ),
                            backgroundColor: isAlreadyFavorite
                                ? Colors.red
                                : Colors.green, // 👈 COLOR
                            duration: const Duration(seconds: 1),
                          ),
                        );
                      },
                      child: CircleAvatar(
                        radius: fireRadius,
                        backgroundColor: Colors.transparent,
                        child: Icon(
                          provider.isExist(foodModel.name)
                              ? Icons
                                    .favorite // ❤️ when favorite
                              : Icons.favorite_border, // 🤍 when not favorite
                          size: fireIconSize,
                          color: provider.isExist(foodModel.name)
                              ? Colors.red
                              : Colors.grey,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
