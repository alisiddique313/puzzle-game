import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';
import '../widgets/neon_controls.dart';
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
                  child: const Column(
                    children: [
                      Center(child: PuzzleLogo()),
                      SizedBox(height: 28),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          _MiniTile(value: '16', color: AppPalette.tilePurple),
                          SizedBox(width: 18),
                          _MiniTile(
                              value: '128',
                              color: AppPalette.tileGold,
                              darkText: true),
                        ],
                      ),
                    ],
                  ),
                ),
                const Spacer(),
                const Text(
                  'Play  ·  Merge  ·  Win',
                  style: TextStyle(
                      color: AppPalette.gold,
                      fontWeight: FontWeight.w700,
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
                      backgroundColor: Colors.white.withValues(alpha: 0.12),
                      valueColor:
                          const AlwaysStoppedAnimation<Color>(AppPalette.gold),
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

class _MiniTile extends StatelessWidget {
  const _MiniTile(
      {required this.value, required this.color, this.darkText = false});
  final String value;
  final Color color;
  final bool darkText;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 72,
      height: 72,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
              color: color.withValues(alpha: 0.45),
              blurRadius: 16,
              offset: const Offset(0, 8))
        ],
      ),
      child: Text(
        value,
        style: TextStyle(
          color: darkText ? const Color(0xFF5A3400) : Colors.white,
          fontWeight: FontWeight.w900,
          fontSize: 24,
        ),
      ),
    );
  }
}
