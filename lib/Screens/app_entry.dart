import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AppEntry extends StatefulWidget {
  final Widget home;
  final Widget splash;

  const AppEntry({super.key, required this.home, required this.splash});

  @override
  State<AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<AppEntry> {
  bool? _showSplash;

  @override
  void initState() {
    super.initState();
    _checkFirstLaunch();
  }

  Future<void> _checkFirstLaunch() async {
    final prefs = await SharedPreferences.getInstance();
    final seen = prefs.getBool('seen_splash') ?? false;

    if (!seen) {
      await prefs.setBool('seen_splash', true);

      // ✅ show splash for 2 seconds, then go home
      setState(() => _showSplash = true);
      await Future.delayed(const Duration(seconds: 2));

      if (!mounted) return;
      setState(() => _showSplash = false);
      return;
    }

    // ✅ not first time -> go home directly
    setState(() => _showSplash = false);
  }

  @override
  Widget build(BuildContext context) {
    if (_showSplash == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    return _showSplash! ? widget.splash : widget.home;
  }
}
