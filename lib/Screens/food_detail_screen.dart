import 'package:delidash/Core/models/product_model.dart';
import 'package:delidash/Core/provider/cart_provider.dart';
import 'package:delidash/Core/provider/favorite_provider.dart';

import 'package:delidash/Widgets/snack_bar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:readmore/readmore.dart';

class FoodDetailScreen extends ConsumerStatefulWidget {
  final FoodModel product;
  const FoodDetailScreen({super.key, required this.product});

  @override
  ConsumerState<FoodDetailScreen> createState() => _FoodDetailScreenState();
}

class _FoodDetailScreenState extends ConsumerState<FoodDetailScreen> {
  late String desc;
  int quantity = 1;

  @override
  void initState() {
    super.initState();
    desc = widget.product.desc;
  }

  @override
  Widget build(BuildContext context) {
    Size size = MediaQuery.of(context).size;

    return Scaffold(
      appBar: appbarParts(context),
      extendBodyBehindAppBar: true,
      body: Stack(
        alignment: AlignmentDirectional.bottomCenter,
        children: [
          Container(
            width: size.width,
            height: size.height,
            color: Colors.orange,
            child: Image.asset(
              "assets/images/products_bg.png",
              repeat: ImageRepeat.repeat,
            ),
          ),

          Container(
            width: size.width,
            height: size.height * 0.75,
            decoration: const BoxDecoration(
              color: Color.fromARGB(203, 255, 255, 255),
              borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
            ),
          ),

          Container(
            width: size.width,
            height: size.height,
            padding: const EdgeInsets.symmetric(horizontal: 25),
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 80),
              scrollDirection: Axis.vertical,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  const SizedBox(height: 90),

                  Center(
                    child: Hero(
                      tag: widget.product.imageCard,
                      child: Image.network(
                        widget.product.imageDetails,
                        height: 320,
                        fit: BoxFit.fill,
                      ),
                    ),
                  ),

                  const SizedBox(height: 30),

                  Center(
                    child: Container(
                      height: 45,
                      width: 120,
                      decoration: BoxDecoration(
                        color: Colors.orange,
                        borderRadius: BorderRadius.circular(30),
                      ),
                      child: Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            GestureDetector(
                              onTap: () => setState(() {
                                quantity = quantity > 1 ? quantity - 1 : 1;
                              }),
                              child: const Icon(
                                Icons.remove,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(width: 15),
                            Text(
                              quantity.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 20,
                              ),
                            ),
                            const SizedBox(width: 15),
                            GestureDetector(
                              onTap: () => setState(() {
                                quantity++;
                              }),
                              child: const Icon(Icons.add, color: Colors.white),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 40),

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [
                            Text(
                              widget.product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 25,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              widget.product.specialitems,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w300,
                                color: Colors.black,
                                letterSpacing: 1.1,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.topRight,
                          child: RichText(
                            text: TextSpan(
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                              ),
                              children: [
                                const TextSpan(
                                  text: "\€ ",
                                  style: TextStyle(
                                    color: Colors.orange,
                                    fontSize: 20,
                                  ),
                                ),
                                TextSpan(
                                  text: "${widget.product.price}",
                                  style: const TextStyle(
                                    fontSize: 30,
                                    color: Colors.black,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 35),

                  // ✅ FIXED OVERFLOW: info row
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: foodInfo(
                          "assets/images/star.png",
                          widget.product.rate.toString(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: foodInfo(
                          "assets/images/fire.png",
                          "${widget.product.kcal} Kcal",
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: foodInfo(
                          "assets/images/clock.png",
                          "${widget.product.time}",
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 20),

                  ReadMoreText(
                    desc,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w300,
                      height: 1.5,
                      color: Colors.black,
                    ),
                    trimLength: 110,
                    trimCollapsedText: " Read More",
                    trimExpandedText: " Read Less",
                    colorClickableText: Colors.orange,
                    moreStyle: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.orange,
                    ),
                  ),

                  const SizedBox(height: 30),
                ],
              ),
            ),
          ),
        ],
      ),
      floatingActionButtonLocation: FloatingActionButtonLocation.centerFloat,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () async {
          final messenger = ScaffoldMessenger.of(context);

          await ref
              .read(cartProvider.notifier)
              .addCart(widget.product.name, widget.product.toMap(), quantity);

          if (!mounted) return;

          messenger.hideCurrentSnackBar();
          messenger.showSnackBar(
            SnackBar(
              content: Row(
                children: const [
                  Icon(Icons.check_circle, color: Colors.white),
                  SizedBox(width: 10),
                  Text("Added to cart"),
                ],
              ),
              behavior: SnackBarBehavior.floating,
              backgroundColor: Colors.green,
              margin: const EdgeInsets.fromLTRB(
                26,
                0,
                16,
                15,
              ), // 👈 pops above button
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              duration: const Duration(seconds: 2),
            ),
          );
        },

        // ❌ REMOVE ALL MATERIAL SHADOW / FLASH
        elevation: 0,
        highlightElevation: 0,
        focusElevation: 0,
        hoverElevation: 0,
        splashColor: Colors.transparent,

        hoverColor: Colors.transparent,
        focusColor: Colors.transparent,

        backgroundColor: Colors.transparent,

        label: Container(
          height: 65,
          width: 350,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: Colors.red,
            borderRadius: BorderRadius.circular(40),
          ),
          child: const Text(
            "Add to Cart",
            style: TextStyle(
              color: Colors.white,
              fontSize: 18,
              letterSpacing: 1.3,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ),
    );
  }

  // ✅ FIXED OVERFLOW: foodInfo can shrink text and not overflow
  Row foodInfo(image, value) {
    return Row(
      children: [
        Image.asset(image, width: 26),
        const SizedBox(width: 8),
        Expanded(
          child: Text(
            value.toString(),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontWeight: FontWeight.w500,
              color: Colors.black,
            ),
          ),
        ),
      ],
    );
  }

  AppBar appbarParts(BuildContext context) {
    final favorite = ref.watch(favoriteProvider);

    return AppBar(
      backgroundColor: Colors.transparent,
      forceMaterialTransparency: true,
      leadingWidth: 50,

      // 🔙 Back button
      leading: GestureDetector(
        onTap: () => Navigator.pop(context),
        child: const Icon(Icons.arrow_back, color: Colors.orange, size: 20),
      ),

      // ❤️ Favorite icon (right side)
      actions: [
        IconButton(
          onPressed: () {
            final isAlreadyFavorite = favorite.isExist(widget.product.name);

            ref.read(favoriteProvider).toggleFavorite(widget.product.name);

            ScaffoldMessenger.of(context).hideCurrentSnackBar();
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                  isAlreadyFavorite
                      ? "Removed from favorites"
                      : "Added to favorites",
                ),
                backgroundColor: isAlreadyFavorite ? Colors.red : Colors.green,
                duration: const Duration(seconds: 1),
              ),
            );
          },
          icon: Icon(
            favorite.isExist(widget.product.name)
                ? Icons.favorite
                : Icons.favorite_border,
            color: favorite.isExist(widget.product.name)
                ? Colors.red
                : Colors.grey,
          ),
        ),
        const SizedBox(width: 6),
      ],
    );
  }
}
