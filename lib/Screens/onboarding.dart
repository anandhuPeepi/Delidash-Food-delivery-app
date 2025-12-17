import 'package:delidash/Screens/app_main_screen.dart';
import 'package:flutter/material.dart';

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _controller = PageController();
  int _currentPage = 0;

  final List<_OnboardPageData> _pages = const [
    _OnboardPageData(
      imagePath: 'assets/images/onboarding_chef.png',
      titlePrefix: 'The ',
      titleHighlight: 'Fastest',
      titleSuffix: '\nIn Delivery Food',
      subtitle: 'fast and delicious delivery.',
      buttonText: 'Next',
    ),
    _OnboardPageData(
      imagePath: 'assets/images/onboarding_track.png',
      titlePrefix: 'Live ',
      titleHighlight: 'Tracking',
      titleSuffix: '\nFor Every Order',
      subtitle: 'know exactly when your food arrives.',
      buttonText: 'Next',
    ),
    _OnboardPageData(
      imagePath: 'assets/images/onboarding_payment.png',
      titlePrefix: 'Easy & ',
      titleHighlight: 'Secure',
      titleSuffix: '\nPayments Every Time',
      subtitle: 'pay safely with one tap.',
      buttonText: 'Start Ordering',
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onNext() {
    if (_currentPage < _pages.length - 1) {
      _controller.nextPage(
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    } else {
      // TODO: navigate to home / auth

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => AppMainScreen()),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    const Color primaryorange = Colors.orange;
    const Color bgBeige = Color(0xFFFDE8C8);

    final size = MediaQuery.of(context).size;
    final double cardTopOffset = size.height * 0.45; // where white card starts
    final double imageHeight = size.height * 0.55;

    return Scaffold(
      backgroundColor: Colors.white, // 👈 ensure bottom is pure white
      body: SafeArea(
        top: true,
        bottom: false, // 👈 allow content to go under system gesture area
        child: PageView.builder(
          controller: _controller,
          itemCount: _pages.length,
          onPageChanged: (index) {
            setState(() => _currentPage = index);
          },
          itemBuilder: (context, index) {
            final page = _pages[index];

            return Stack(
              children: [
                // 🍔 Beige background behind top area
                Positioned.fill(child: Container(color: bgBeige)),

                // 👨‍🍳 Top image section
                Positioned(
                  top: 0,
                  left: 0,
                  right: 0,
                  height: imageHeight,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 24,
                      vertical: 16,
                    ),
                    child: Image.asset(page.imagePath, fit: BoxFit.contain),
                  ),
                ),

                // ⚪ White curved card – covers EVERYTHING from cardTopOffset to bottom
                Positioned.fill(
                  top: cardTopOffset,
                  child: Container(
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.only(
                        topLeft: Radius.elliptical(500, 220),
                        topRight: Radius.elliptical(500, 220),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(24, 40, 24, 28),
                      child: Column(
                        children: [
                          // Title like screenshot
                          RichText(
                            textAlign: TextAlign.center,
                            text: TextSpan(
                              style: const TextStyle(
                                fontSize: 45,
                                fontWeight: FontWeight.w800,
                                color: Colors.black,
                                height: 1.25,
                              ),
                              children: [
                                TextSpan(text: page.titlePrefix),
                                TextSpan(
                                  text: page.titleHighlight,
                                  style: const TextStyle(color: primaryorange),
                                ),
                                TextSpan(text: page.titleSuffix),
                              ],
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            page.subtitle,
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              fontSize: 20,
                              color: Colors.grey.shade700,
                              height: 1.4,
                            ),
                          ),

                          const Spacer(),

                          // dots
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: List.generate(
                              _pages.length,
                              (i) => AnimatedContainer(
                                duration: const Duration(milliseconds: 250),
                                margin: const EdgeInsets.symmetric(
                                  horizontal: 4,
                                ),
                                height: 8,
                                width: _currentPage == i ? 18 : 8,
                                decoration: BoxDecoration(
                                  color: _currentPage == i
                                      ? primaryorange
                                      : Colors.grey.shade400,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 24),

                          // red pill button
                          SizedBox(
                            width: 210,
                            height: 48,
                            child: ElevatedButton(
                              onPressed: _onNext,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryorange,
                                foregroundColor: Colors.white,
                                shape: const StadiumBorder(),
                                elevation: 0,
                              ),
                              child: Text(
                                page.buttonText,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _OnboardPageData {
  final String imagePath;
  final String titlePrefix;
  final String titleHighlight;
  final String titleSuffix;
  final String subtitle;
  final String buttonText;

  const _OnboardPageData({
    required this.imagePath,
    required this.titlePrefix,
    required this.titleHighlight,
    required this.titleSuffix,
    required this.subtitle,
    required this.buttonText,
  });
}
