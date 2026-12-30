import 'package:material_ui/material_ui.dart';

class AppPalette {
  const AppPalette._();

  static const gold = Color(0xFFFFC44D);
  static const goldDeep = Color(0xFFF0A020);
  static const purple = Color(0xFFB14DFF);
  static const purpleDeep = Color(0xFF6A1BB8);
  static const navy = Color(0xFF0B0618);
  static const navyCard = Color(0xFF1A1033);
  static const ink = Color(0xFF171923);
  static const muted = Color(0xFFB7B0C9);
  static const cream = Color(0xFFFFF4DC);
  static const lightOrange = Color(0xFFFFD19A);
  static const orange = Color(0xFFFF9A3C);
  static const redOrange = Color(0xFFFF6B3D);
  static const red = Color(0xFFFF3D4E);
  static const pink = Color(0xFFFF5FBF);
  static const tileGold = Color(0xFFFFD24A);
  static const tilePurple = Color(0xFFB56BFF);
  static const blue = Color(0xFF4D8DFF);
  static const deepPurple = Color(0xFF6B2BD6);

  static const sky = Color(0xFF1C6BE0);
  static const skyDeep = Color(0xFF1558C4);
  static const adventure = Color(0xFFFF9A2E);
  static const classic = Color(0xFF2ED3B7);
  static const more = Color(0xFFC44DFF);

  static const darkGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF2A7AF0), Color(0xFF1C6BE0), Color(0xFF1558C4)],
  );

  static const lightGradient = LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color(0xFF3B8CFF), Color(0xFF1C6BE0), Color(0xFF1760D0)],
  );

  static const neonButton = LinearGradient(
    begin: Alignment.centerLeft,
    end: Alignment.centerRight,
    colors: [Color(0xFFFFB14A), Color(0xFFFF8A1F)],
  );

  static TileStyle tileStyle(int value, {required bool dark}) {
    switch (value) {
      case 2:
        return const TileStyle(
            Color(0xFFFFF1D2), Color(0xFF6B4A22), Color(0xFFFFE7B8));
      case 4:
        return const TileStyle(
            Color(0xFFFFD19A), Color(0xFF6A3A12), Color(0xFFFFE0B8));
      case 8:
        return const TileStyle(
            Color(0xFFFF9A3C), Colors.white, Color(0xFFFFC27A));
      case 16:
        return const TileStyle(
            Color(0xFFFF6B3D), Colors.white, Color(0xFFFF9A78));
      case 32:
        return const TileStyle(
            Color(0xFFFF3D4E), Colors.white, Color(0xFFFF7A86));
      case 64:
        return const TileStyle(
            Color(0xFFFF5FBF), Colors.white, Color(0xFFFF97D4));
      case 128:
        return const TileStyle(
            Color(0xFFFFD24A), Color(0xFF5A3A00), Color(0xFFFFE59A));
      case 256:
        return const TileStyle(
            Color(0xFFB56BFF), Colors.white, Color(0xFFD4A4FF));
      case 512:
        return const TileStyle(
            Color(0xFF4D8DFF), Colors.white, Color(0xFF8BB4FF));
      case 1024:
        return const TileStyle(
            Color(0xFF6B2BD6), Colors.white, Color(0xFF9A68F0));
      case 2048:
        return const TileStyle(
            Color(0xFFFFC44D), Color(0xFF5A3400), Color(0xFFFFE59A));
      default:
        if (value > 2048) {
          return const TileStyle(
              Color(0xFF2A1050), Colors.white, Color(0xFF6A3AA8));
        }
        return const TileStyle(
          Color(0xFF0F469E),
          Colors.transparent,
          Color(0xFF1454B8),
        );
    }
  }
}

class TileStyle {
  const TileStyle(this.fill, this.foreground, this.highlight);
  final Color fill;
  final Color foreground;
  final Color highlight;
}

String formatScore(int value) {
  final digits = value.abs().toString();
  final buffer = StringBuffer();
  for (var i = 0; i < digits.length; i++) {
    final remaining = digits.length - i;
    buffer.write(digits[i]);
    if (remaining > 1 && remaining % 3 == 1) buffer.write(',');
  }
  return value < 0 ? '-$buffer' : buffer.toString();
}
