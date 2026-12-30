import 'package:material_ui/material_ui.dart';

import '../game/engine.dart';
import '../theme/app_palette.dart';
import 'glossy_tile.dart';

class GameBoard extends StatelessWidget {
  const GameBoard({
    super.key,
    required this.game,
    required this.onMove,
    this.dark = true,
  });

  final GameState game;
  final ValueChanged<Direction> onMove;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onVerticalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() > 80) {
          onMove(velocity < 0 ? Direction.up : Direction.down);
        }
      },
      onHorizontalDragEnd: (details) {
        final velocity = details.primaryVelocity ?? 0;
        if (velocity.abs() > 80) {
          onMove(velocity < 0 ? Direction.left : Direction.right);
        }
      },
      child: AspectRatio(
        aspectRatio: 1,
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: dark ? const Color(0xFF140C28) : const Color(0xFFE7DCF8),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
                color: dark ? const Color(0x66C9A6FF) : const Color(0x55B14DFF),
                width: 1.4),
            boxShadow: [
              BoxShadow(
                color: AppPalette.purple.withValues(alpha: dark ? 0.28 : 0.16),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: LayoutBuilder(
            builder: (context, constraints) {
              const gap = 8.0;
              final cell = (constraints.maxWidth - gap * 3) / 4;
              final tiles = game.tiles.isEmpty
                  ? GameEngine.tilesFromBoard(game.board)
                  : game.tiles;
              return Stack(
                children: [
                  for (var row = 0; row < 4; row++)
                    for (var col = 0; col < 4; col++)
                      Positioned(
                        left: col * (cell + gap),
                        top: row * (cell + gap),
                        width: cell,
                        height: cell,
                        child: GlossyTile(value: 0, dark: dark),
                      ),
                  for (final tile in tiles)
                    AnimatedPositioned(
                      key: ValueKey<int>(tile.id),
                      duration: const Duration(milliseconds: 150),
                      curve: Curves.easeOutCubic,
                      left: tile.col * (cell + gap),
                      top: tile.row * (cell + gap),
                      width: cell,
                      height: cell,
                      child: GlossyTile(
                        value: tile.value,
                        dark: dark,
                        pop: tile.isNew,
                        merged: tile.merged,
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
