import 'package:delidash/pages/auth/login.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class AuthService {
  // Supabase client
  final SupabaseClient _client = Supabase.instance.client;

  // 🔹 SIGNUP FUNCTION (updated with custom messages)
  Future<String?> signup(String email, String password) async {
    try {
      print("🟦 AuthService.signup called with $email");

      final response = await _client.auth.signUp(
        email: email,
        password: password,
      );

      if (response.user != null) {
        print("✅ Supabase signup SUCCESS for $email");
        return null; // success
      }

      print("⚠️ Supabase signup: user is null for $email");
      return "An unknown error occurred";
    } on AuthException catch (e) {
      final rawMessage = e.message ?? "Authentication error";
      final msgLower = rawMessage.toLowerCase();

      // 👉 Custom: email already registered
      if (msgLower.contains('already') && msgLower.contains('registered')) {
        return "This email is already registered. Please login instead.";
      }

      // 👉 Custom: invalid email format
      if (msgLower.contains('invalid') && msgLower.contains('email')) {
        return "Please enter a valid email address.";
      }

      print("❌ AuthException during signup: $rawMessage");
      return rawMessage;
    } catch (e) {
      print("❌ Unexpected error during signup: $e");
      return "Something went wrong. Please try again.";
    }
  }

  // 🔹 LOGIN FUNCTION (kept same logic, just using _client)
  Future<String?> login(String email, String password) async {
    try {
      final response = await _client.auth.signInWithPassword(
        password: password,
        email: email,
      );
      if (response.user != null) {
        return null;
      }
      return "Invalid username or password";
    } on AuthException catch (e) {
      return e.message;
    } catch (e) {
      return "Error: $e";
    }
  }

  // 🔹 LOGOUT FUNCTION (small safe fix: use signOut)
  Future<void> logout(BuildContext context) async {
    try {
      await _client.auth.signOut();
      Navigator.of(
        context,
      ).pushReplacement(MaterialPageRoute(builder: (_) => const LoginPage()));
    } catch (e) {
      debugPrint("Error: $e");
    }
  }
}
