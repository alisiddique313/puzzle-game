import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

class PremiumBackground extends StatelessWidget {
  const PremiumBackground({super.key, required this.child, this.dark = true});

  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
          gradient: dark ? AppPalette.darkGradient : AppPalette.lightGradient),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -40,
            child: _Glow(
                color: dark ? const Color(0xFF7A2BFF) : const Color(0xFFD7B8FF),
                size: 220),
          ),
          Positioned(
            bottom: -60,
            left: -50,
            child: _Glow(
                color: dark ? const Color(0xFFB14DFF) : const Color(0xFFFFD59A),
                size: 260),
          ),
          Positioned(
            bottom: 80,
            right: -30,
            child: _Glow(
                color: dark ? const Color(0xFFFF4FA3) : const Color(0xFFFFC4E4),
                size: 180),
          ),
          child,
        ],
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [
            color.withValues(alpha: 0.38),
            color.withValues(alpha: 0)
          ]),
        ),
      ),
    );
  }
}

class PremiumCard extends StatelessWidget {
  const PremiumCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(14),
    this.dark = true,
  });

  final Widget child;
  final EdgeInsets padding;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: dark
            ? const Color(0xCC1A1033)
            : Colors.white.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
            color: dark ? const Color(0x55C9A6FF) : const Color(0x33B14DFF)),
        boxShadow: [
          BoxShadow(
            color: (dark ? AppPalette.purple : AppPalette.purpleDeep)
                .withValues(alpha: 0.18),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: child,
    );
  }
}
