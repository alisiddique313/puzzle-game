import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../widgets/premium_background.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key, required this.onFinished});

  final VoidCallback onFinished;

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1600))
      ..forward().whenComplete(() {
        if (mounted) widget.onFinished();
      });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return PremiumBackground(
      child: SafeArea(
        child: FadeTransition(
          opacity: CurvedAnimation(
              parent: _controller,
              curve: const Interval(0, 0.4, curve: Curves.easeOut)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
            child: Column(
              children: [
                const Spacer(),
                ScaleTransition(
                  scale: CurvedAnimation(
                      parent: _controller, curve: Curves.easeOutBack),
                  child: Column(
                    children: [
                      Image.asset('assets/logo/logo.png',
                          width: 300, fit: BoxFit.contain),
                      const SizedBox(height: 12),
                      Image.asset('assets/logo/mascot.png',
                          height: 150, fit: BoxFit.contain),
                    ],
                  ),
                ),
                const Spacer(),
                const Text(
                  'Play  ·  Merge  ·  Win',
                  style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.6),
                ),
                const SizedBox(height: 16),
                ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: AnimatedBuilder(
                    animation: _controller,
                    builder: (context, _) => LinearProgressIndicator(
                      value: _controller.value,
                      minHeight: 8,
                      backgroundColor: Colors.white.withValues(alpha: 0.22),
                      valueColor: const AlwaysStoppedAnimation<Color>(
                          AppPalette.adventure),
                    ),
                  ),
                ),
                const SizedBox(height: 18),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
