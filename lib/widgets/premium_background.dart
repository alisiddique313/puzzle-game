import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

class PremiumBackground extends StatelessWidget {
  const PremiumBackground({super.key, required this.child, this.dark = true});

  final Widget child;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    assert(() {
      dark;
      return true;
    }());
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppPalette.lightGradient),
      child: Stack(
        children: [
          const Positioned.fill(
              child: CustomPaint(painter: _ConfettiPainter())),
          child,
        ],
      ),
    );
  }
}

class _ConfettiPainter extends CustomPainter {
  const _ConfettiPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final random = Random(11);
    final colors = [
      const Color(0xFFFFD24A),
      const Color(0xFFFF6B8A),
      const Color(0xFF5EE0B0),
      const Color(0xFFFFA24A),
      const Color(0xFFC08CFF),
      Colors.white,
    ];
    for (var i = 0; i < 28; i++) {
      final paint = Paint()
        ..color = colors[i % colors.length].withValues(alpha: 0.85);
      final x = random.nextDouble() * size.width;
      final y = random.nextDouble() * size.height;
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(random.nextDouble() * pi);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
            const Rect.fromLTWH(0, 0, 10, 6), const Radius.circular(2)),
        paint,
      );
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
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
    assert(() {
      dark;
      return true;
    }());
    return Container(
      padding: padding,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.12),
            blurRadius: 16,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: DefaultTextStyle.merge(
        style: const TextStyle(color: AppPalette.ink),
        child: child,
      ),
    );
  }
}
