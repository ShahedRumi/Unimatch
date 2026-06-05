import 'dart:math';
import 'package:flutter/material.dart';

// ✅ IMPORTANT: Update this import path to where your LoginScreen is.
// Example (common in your project):
import '../login_and_register/login.dart';

class FeaturePages extends StatefulWidget {
  const FeaturePages({super.key});

  @override
  State<FeaturePages> createState() => _FeaturePagesState();
}

class _FeaturePagesState extends State<FeaturePages>
    with SingleTickerProviderStateMixin {
  final PageController _pageController = PageController();
  int currentPage = 0;

  late AnimationController _bubbleController;

  @override
  void initState() {
    super.initState();
    _bubbleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _bubbleController.dispose();
    _pageController.dispose();
    super.dispose();
  }

  // ✅ Premium navigation animation to LoginScreen
  void _goToLogin() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) =>
        const LoginScreen(),
        transitionsBuilder: (context, animation, secondaryAnimation, child) {
          final slide = Tween<Offset>(
            begin: const Offset(0.0, 0.08), // slight slide up
            end: Offset.zero,
          ).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
          );

          final fade = Tween<double>(begin: 0.0, end: 1.0).animate(
            CurvedAnimation(parent: animation, curve: Curves.easeOut),
          );

          return FadeTransition(
            opacity: fade,
            child: SlideTransition(position: slide, child: child),
          );
        },
      ),
    );
  }

  void nextPage() {
    if (currentPage < 2) {
      _pageController.nextPage(
        duration: const Duration(milliseconds: 400),
        curve: Curves.easeInOut,
      );
    } else {
      // ✅ On "Get Started" go to login
      _goToLogin();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            AnimatedBubbles(animation: _bubbleController),

            Column(
              children: [
                const SizedBox(height: 32),

                // Logo
                Column(
                  children: const [
                    Icon(
                      Icons.school_rounded,
                      size: 54,
                      color: Color(0xFF2563EB),
                    ),
                    SizedBox(height: 8),
                    Text(
                      "UniMatch",
                      style: TextStyle(
                        fontSize: 26,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF111827),
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 24),

                // FEATURES
                Expanded(
                  child: PageView(
                    controller: _pageController,
                    onPageChanged: (index) {
                      setState(() => currentPage = index);
                    },
                    children: const [
                      FeatureCard(
                        icon: Icons.person_search_rounded,
                        title: "Profile-Based Recommendations",
                        description:
                        "Get university recommendations personalized to your academic background and goals.",
                      ),
                      FeatureCard(
                        icon: Icons.tune_rounded,
                        title: "Smart Filtering",
                        description:
                        "Refine your choices using intelligent filters for faster and clearer decisions.",
                      ),
                      FeatureCard(
                        icon: Icons.flash_on_rounded,
                        title: "One-Tap Apply",
                        description:
                        "Apply instantly to your selected universities with a single tap.",
                      ),
                    ],
                  ),
                ),

                // Indicators
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: List.generate(
                    3,
                        (index) => AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.symmetric(horizontal: 4),
                      width: currentPage == index ? 24 : 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: currentPage == index
                            ? const Color(0xFF2563EB)
                            : Colors.blue.shade100,
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                // Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 28),
                  child: SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF2563EB),
                        foregroundColor: Colors.white,
                        elevation: 6,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(18),
                        ),
                      ),
                      onPressed: nextPage,
                      child: Text(
                        currentPage == 2 ? "Get Started" : "Next",
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ),
                ),

                const SizedBox(height: 24),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= FEATURE CARD ================= */

class FeatureCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String description;

  const FeatureCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Container(
        padding: const EdgeInsets.all(28),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(26),
          boxShadow: const [
            BoxShadow(
              color: Color(0x22000000),
              blurRadius: 24,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: const Color(0xFF2563EB).withOpacity(0.12),
              ),
              child: Icon(
                icon,
                size: 42,
                color: const Color(0xFF2563EB),
              ),
            ),
            const SizedBox(height: 26),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: Color(0xFF111827),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              description,
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 15,
                color: Color(0xFF6B7280),
                height: 1.6,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/* ================= BACKGROUND BUBBLES ================= */

class AnimatedBubbles extends AnimatedWidget {
  const AnimatedBubbles({super.key, required Animation<double> animation})
      : super(listenable: animation);

  Animation<double> get animation => listenable as Animation<double>;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final t = animation.value;

    return Stack(
      children: List.generate(6, (index) {
        final random = Random(index);
        final bubbleSize = 200 + random.nextInt(140).toDouble();
        final dx = size.width * (0.1 + random.nextDouble() * 0.8);
        final dy = size.height * (0.1 + random.nextDouble() * 0.7);

        return Positioned(
          left: dx + sin(t * pi * 2) * 40,
          top: dy + cos(t * pi * 2) * 40,
          child: Container(
            width: bubbleSize,
            height: bubbleSize,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.blue.withOpacity(0.18),
            ),
          ),
        );
      }),
    );
  }
}
