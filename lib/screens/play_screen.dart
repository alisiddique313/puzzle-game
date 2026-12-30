import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../adventure_mode.dart';
import '../audio/game_audio.dart';
import '../game/engine.dart';
import '../state/app_state.dart';
import '../theme/app_palette.dart';
import '../widgets/game_board.dart';
import '../widgets/game_overlays.dart';
import '../widgets/neon_controls.dart';
import '../widgets/premium_background.dart';
import 'help_screen.dart';
import 'settings_screen.dart';
import 'statistics_screen.dart';

class PlayScreen extends ConsumerStatefulWidget {
  const PlayScreen({super.key});

  @override
  ConsumerState<PlayScreen> createState() => _PlayScreenState();
}

class _PlayScreenState extends ConsumerState<PlayScreen> {
  final FocusNode _focusNode = FocusNode();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _focusNode.requestFocus();
    });
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = ref.watch(gameProvider);
    final best = ref.watch(bestProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final controller = ref.read(gameProvider.notifier);

    if (game.score > best) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(bestProvider.notifier).state = game.score;
      });
    }
    if (game.highestTile > ref.read(highestTileProvider)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(highestTileProvider.notifier).state = game.highestTile;
      });
    }

    ref.listen(gameProvider, (previous, next) {
      if (previous == null) return;
      if (!previous.won && next.won) {
        GameAudio.instance.playWin();
      }
      if (!previous.over && next.over) {
        GameAudio.instance.playLose();
        _recordCompletedGame(next);
      }
    });

    final showWin = game.won && !game.keepPlaying && !game.over;
    final showWinThenOver = game.won && !game.keepPlaying && game.over;
    final showOver = game.over && (!game.won || game.keepPlaying);

    return KeyboardListener(
      focusNode: _focusNode,
      onKeyEvent: (event) {
        if (event is! KeyDownEvent) return;
        final direction = switch (event.logicalKey) {
          LogicalKeyboardKey.arrowUp => Direction.up,
          LogicalKeyboardKey.arrowDown => Direction.down,
          LogicalKeyboardKey.arrowLeft => Direction.left,
          LogicalKeyboardKey.arrowRight => Direction.right,
          _ => null,
        };
        if (direction != null) _handleMove(direction);
      },
      child: PremiumBackground(
        dark: dark,
        child: Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            child: Stack(
              children: [
                Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              const PuzzleLogo(compact: true),
                              const Spacer(),
                              CircleIconButton(
                                tooltip: 'Settings',
                                icon: Icons.settings_rounded,
                                dark: dark,
                                onPressed: () => _open(const SettingsScreen()),
                              ),
                              const SizedBox(width: 8),
                              CircleIconButton(
                                tooltip: 'Statistics',
                                icon: Icons.bar_chart_rounded,
                                dark: dark,
                                onPressed: () =>
                                    _open(const StatisticsScreen()),
                              ),
                              const SizedBox(width: 8),
                              CircleIconButton(
                                tooltip: 'Help',
                                icon: Icons.help_outline_rounded,
                                dark: dark,
                                onPressed: () => _open(const HelpScreen()),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                  child: AnimatedScoreBadge(
                                      label: 'SCORE',
                                      value: game.score,
                                      icon: Icons.emoji_events_rounded,
                                      dark: dark)),
                              const SizedBox(width: 8),
                              Expanded(
                                  child: AnimatedScoreBadge(
                                      label: 'BEST',
                                      value: best,
                                      icon: Icons.star_rounded,
                                      dark: dark)),
                              const SizedBox(width: 8),
                              _ModeChip(
                                  dark: dark,
                                  onAdventure: () =>
                                      _open(const AdventureMapScreen())),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Expanded(
                            child: Center(
                              child: GameBoard(
                                game: game,
                                dark: dark,
                                onMove: _handleMove,
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: ActionPill(
                                  label: 'Undo',
                                  icon: Icons.undo_rounded,
                                  dark: dark,
                                  enabled: controller.canUndo,
                                  onPressed: () {
                                    controller.undo();
                                    setState(() {});
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                child: ActionPill(
                                  label: 'Restart',
                                  icon: Icons.refresh_rounded,
                                  dark: dark,
                                  onPressed: () =>
                                      _confirmNewGame(restart: true),
                                ),
                              ),
                              const SizedBox(width: 8),
                              Expanded(
                                flex: 2,
                                child: ActionPill(
                                  label: 'New Game',
                                  icon: Icons.play_arrow_rounded,
                                  emphasized: true,
                                  dark: dark,
                                  onPressed: () =>
                                      _confirmNewGame(restart: false),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            '★  Reach 2048 and become a master!',
                            textAlign: TextAlign.center,
                            style: TextStyle(
                                color: dark
                                    ? AppPalette.muted
                                    : const Color(0xFF6B6280),
                                fontSize: 12,
                                fontWeight: FontWeight.w600),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                if (showWin || showWinThenOver)
                  WinOverlay(
                    score: game.score,
                    best: best < game.score ? game.score : best,
                    onContinue: controller.continuePlaying,
                    onNewGame: () => _startFreshGame(),
                  ),
                if (showOver)
                  GameOverOverlay(
                    score: game.score,
                    best: best < game.score ? game.score : best,
                    onTryAgain: _startFreshGame,
                    onNewGame: _startFreshGame,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _open(Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  void _handleMove(Direction direction) {
    final game = ref.read(gameProvider);
    if (game.over || (game.won && !game.keepPlaying)) return;
    final result = ref.read(gameProvider.notifier).move(direction);
    if (!result.changed) return;
    if (ref.read(hapticProvider)) {
      HapticFeedback.selectionClick();
    }
    GameAudio.instance.playMove(merged: result.merged);
    setState(() {});
  }

  Future<void> _confirmNewGame({required bool restart}) async {
    final game = ref.read(gameProvider);
    if (!game.hasProgress) {
      _startFreshGame();
      return;
    }
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(restart ? 'Restart this game?' : 'Start a new game?'),
        content: const Text(
            'Your current board will be replaced. Best score and statistics stay saved.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Keep playing')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: Text(restart ? 'Restart' : 'New Game')),
        ],
      ),
    );
    if (confirmed == true) _startFreshGame();
  }

  void _startFreshGame() {
    final current = ref.read(gameProvider);
    if (current.hasProgress &&
        !ref.read(sessionClosedProvider) &&
        !current.over) {
      _recordCompletedGame(current);
    }
    ref.read(sessionClosedProvider.notifier).state = false;
    ref.read(gameProvider.notifier).start();
    setState(() {});
  }

  void _recordCompletedGame(GameState game) {
    if (ref.read(sessionClosedProvider)) return;
    ref.read(sessionClosedProvider.notifier).state = true;
    ref.read(gamesProvider.notifier).state++;
    if (game.won) {
      ref.read(winsProvider.notifier).state++;
    } else {
      ref.read(lossesProvider.notifier).state++;
    }
    ref.read(totalScoreProvider.notifier).state += game.score;
    if (game.highestTile > ref.read(highestTileProvider)) {
      ref.read(highestTileProvider.notifier).state = game.highestTile;
    }
    if (game.score > ref.read(bestProvider)) {
      ref.read(bestProvider.notifier).state = game.score;
    }
    final history = [...ref.read(historyProvider)];
    history.insert(
        0,
        jsonEncode({
          'date': DateTime.now().toIso8601String(),
          'score': game.score,
          'highest': game.highestTile,
          'won': game.won,
        }));
    ref.read(historyProvider.notifier).state = history.take(20).toList();
  }
}

class _ModeChip extends StatelessWidget {
  const _ModeChip({required this.dark, required this.onAdventure});
  final bool dark;
  final VoidCallback onAdventure;

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<String>(
      tooltip: 'Classic Mode',
      onSelected: (value) {
        if (value == 'adventure') onAdventure();
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'classic', child: Text('Classic Mode')),
        PopupMenuItem(value: 'adventure', child: Text('Adventure Mode')),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
        decoration: BoxDecoration(
          color: dark
              ? const Color(0xCC1A1033)
              : Colors.white.withValues(alpha: 0.9),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
              color: dark ? const Color(0x44C9A6FF) : const Color(0x33B14DFF)),
        ),
        child: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.workspace_premium_rounded,
                color: AppPalette.gold, size: 16),
            SizedBox(width: 4),
            Text('Classic\nMode',
                style: TextStyle(
                    fontSize: 11, fontWeight: FontWeight.w800, height: 1.05)),
            Icon(Icons.expand_more_rounded, size: 16),
          ],
        ),
      ),
    );
  }
}
