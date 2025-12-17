import 'package:delidash/Core/provider/cart_provider.dart';
import 'package:delidash/Screens/home.dart';
import 'package:delidash/Screens/profile_screen.dart';
import 'package:delidash/Screens/user_activity/cart_screen.dart';
import 'package:delidash/Screens/user_activity/favorite_screen.dart';
import 'package:delidash/Screens/search_screen.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:iconsax/iconsax.dart';

class AppMainScreen extends ConsumerStatefulWidget {
  const AppMainScreen({super.key});

  @override
  ConsumerState<AppMainScreen> createState() => _AppMainScreenState();
}

class _AppMainScreenState extends ConsumerState<AppMainScreen> {
  int currentIndex = 0;

  late final List<Widget> _pages = [
    HomePage(), // 0
    FavoriteScreen(), // 1
    const SearchScreen(), // 2 ✅
    ProfileScreen(), // 3
    CartScreen(), // 4
  ];

  @override
  Widget build(BuildContext context) {
    final cp = ref.watch(cartProvider);

    return WillPopScope(
      onWillPop: () async => false,
      child: Scaffold(
        body: _pages[currentIndex],
        bottomNavigationBar: SizedBox(
          height: 90,
          child: Stack(
            clipBehavior: Clip.none,
            children: [
              // ✅ Bottom bar background + row (full width)
              Container(
                height: 90,
                color: Colors.white,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    _buildNavItems(Iconsax.home_15, 0),
                    const SizedBox(width: 10),
                    _buildNavItems(Iconsax.heart, 1),

                    const SizedBox(width: 90), // space for center search button

                    _buildNavItems(Icons.person_3_outlined, 3),
                    const SizedBox(width: 10),

                    // ✅ Cart icon + badge (normal)
                    Stack(
                      clipBehavior: Clip.none,
                      children: [
                        _buildNavItems(Iconsax.shopping_cart, 4),
                        Positioned(
                          right: -7,
                          top: 16,
                          child: CircleAvatar(
                            radius: 8,
                            backgroundColor: Colors.orange,
                            child: Text(
                              cp.items.length.toString(),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),

              // ✅ CENTER SEARCH BUTTON (now fully tappable)
              Positioned(
                top: -25,
                left: 0,
                right: 0,
                child: Center(
                  child: GestureDetector(
                    onTap: () {
                      setState(() {
                        currentIndex = 2; // ✅ open Search tab
                      });
                    },
                    child: CircleAvatar(
                      backgroundColor: Colors.orange,
                      radius: 35,
                      child: const Icon(
                        CupertinoIcons.search,
                        size: 35,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildNavItems(IconData icon, int index) {
    return InkWell(
      onTap: () {
        setState(() {
          currentIndex = index;
        });
      },
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            icon,
            size: 28,
            color: currentIndex == index ? Colors.orange : Colors.grey,
          ),
          const SizedBox(height: 3),
          CircleAvatar(
            radius: 3,
            backgroundColor: currentIndex == index
                ? Colors.orange
                : Colors.transparent,
          ),
        ],
      ),
    );
  }
}
