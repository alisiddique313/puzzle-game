import 'package:material_ui/material_ui.dart';

import '../game/engine.dart';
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
            color: const Color(0xFF1558C4),
            borderRadius: BorderRadius.circular(28),
            border: Border.all(
                color: Colors.white.withValues(alpha: 0.28), width: 1.4),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.18),
                blurRadius: 22,
                offset: const Offset(0, 10),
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
