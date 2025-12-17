import 'package:delidash/Core/provider/cart_provider.dart';
import 'package:delidash/Core/provider/favorite_provider.dart';
import 'package:delidash/Service/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class ProfileScreen extends ConsumerWidget {
  final AuthService authService = AuthService();
  ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      appBar: AppBar(title: Text("Profile")),
      body: Center(
        child: ElevatedButton.icon(
          onPressed: () {
            authService.logout(context);
            ref.invalidate(favoriteProvider);
            ref.invalidate(cartProvider);
          },
          icon: Icon(Icons.logout_rounded, color: Colors.white),
          label: Text(
            "Logout",
            style: TextStyle(
              color: Colors.white,
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.orange,
            padding: EdgeInsets.symmetric(horizontal: 24, vertical: 14),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
      ),
    );
  }
}
