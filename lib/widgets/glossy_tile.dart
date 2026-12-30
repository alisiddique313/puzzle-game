import 'package:material_ui/material_ui.dart';

import '../theme/app_palette.dart';

class GlossyTile extends StatelessWidget {
  const GlossyTile({
    super.key,
    required this.value,
    this.dark = true,
    this.pop = false,
    this.merged = false,
  });

  final int value;
  final bool dark;
  final bool pop;
  final bool merged;

  @override
  Widget build(BuildContext context) {
    final style = AppPalette.tileStyle(value, dark: dark);
    final tile = Container(
      alignment: Alignment.center,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [style.highlight, style.fill],
        ),
        boxShadow: value == 0
            ? null
            : [
                BoxShadow(
                    color: style.fill.withValues(alpha: 0.45),
                    blurRadius: 12,
                    offset: const Offset(0, 6)),
                BoxShadow(
                    color: Colors.black.withValues(alpha: 0.18),
                    blurRadius: 8,
                    offset: const Offset(0, 3)),
              ],
        border: value == 0
            ? null
            : Border.all(color: Colors.white.withValues(alpha: 0.18)),
      ),
      child: value == 0
          ? const SizedBox.expand()
          : FittedBox(
              fit: BoxFit.scaleDown,
              child: Padding(
                padding: const EdgeInsets.all(4),
                child: Text(
                  '$value',
                  style: TextStyle(
                    fontSize: value >= 1024
                        ? 26
                        : value >= 128
                            ? 30
                            : 34,
                    fontWeight: FontWeight.w800,
                    color: style.foreground,
                    letterSpacing: -0.8,
                    height: 1,
                  ),
                ),
              ),
            ),
    );

    if (value == 0) return tile;

    return TweenAnimationBuilder<double>(
      key: ValueKey<String>('tile-$value-$pop-$merged'),
      tween: Tween<double>(begin: pop ? 0.35 : (merged ? 0.86 : 1), end: 1),
      duration: Duration(milliseconds: pop || merged ? 220 : 0),
      curve: Curves.easeOutBack,
      builder: (context, scale, child) =>
          Transform.scale(scale: scale, child: child),
      child: tile,
    );
  }
}
