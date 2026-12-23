import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game/engine.dart';
import 'adventure_mode.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(
    overrides: [
      bestProvider.overrideWith((ref) => prefs.getInt('best_score') ?? 0),
      darkProvider.overrideWith((ref) => prefs.getBool('dark_theme') ?? false),
      soundProvider.overrideWith((ref) => prefs.getBool('sound') ?? true),
      hapticProvider.overrideWith((ref) => prefs.getBool('haptic') ?? true),
      gamesProvider.overrideWith((ref) => prefs.getInt('games_played') ?? 0),
      historyProvider.overrideWith((ref) => prefs.getStringList('game_history') ?? <String>[]),
      winsProvider.overrideWith((ref) => prefs.getInt('games_won') ?? 0),
    ],
    child: const PuzzleApp(),
  ));
}

const _gold = Color(0xFFF4B942);
const _ink = Color(0xFF171923);
const _muted = Color(0xFF858A98);
const _lightCanvas = Color(0xFFF7F5F0);
const _darkCanvas = Color(0xFF11131A);

final gameProvider = StateNotifierProvider<GameController, GameState>((ref) => GameController());
final bestProvider = StateProvider<int>((ref) => 0);
final darkProvider = StateProvider<bool>((ref) => false);
final soundProvider = StateProvider<bool>((ref) => true);
final hapticProvider = StateProvider<bool>((ref) => true);
final gamesProvider = StateProvider<int>((ref) => 0);
final historyProvider = StateProvider<List<String>>((ref) => []);
final winsProvider = StateProvider<int>((ref) => 0);

class GameController extends StateNotifier<GameState> {
  GameController() : super(GameEngine.newGame()) { _restore(); }
  GameState? _previous;
  int _generation = 0;

  Future<void> _restore() async {
    final generation = _generation;
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('current_game');
    if (raw != null && generation == _generation) {
      try { state = GameState.fromJson(jsonDecode(raw)); } catch (_) {}
    }
  }

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_game', jsonEncode(state.toJson()));
  }

  void start({int? seed}) {
    _generation++;
    _previous = null;
    state = GameEngine.newGame(random: seed == null ? null : Random(seed));
    _save();
  }

  void undo() {
    if (_previous == null) {
      return;
    }
    state = _previous!;
    _previous = null;
    _save();
  }

  bool get canUndo => _previous != null;

  void move(Direction direction) {
    final result = GameEngine.move(state, direction);
    if (!result.changed) {
      return;
    }
    _previous = state;
    state = result.state;
    _save();
  }
}

class PuzzleApp extends ConsumerWidget {
  const PuzzleApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dark = ref.watch(darkProvider);
    ref.listen(bestProvider, (previous, value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('best_score', value);
    });
    ref.listen(darkProvider, (previous, value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('dark_theme', value);
    });
    ref.listen(soundProvider, (previous, value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('sound', value);
    });
    ref.listen(hapticProvider, (previous, value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('haptic', value);
    });
    ref.listen(gamesProvider, (previous, value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('games_played', value);
    });
    ref.listen(winsProvider, (previous, value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setInt('games_won', value);
    });
    ref.listen(historyProvider, (previous, value) async {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setStringList('game_history', value);
    });

    final light = ThemeData(
      useMaterial3: true,
      brightness: Brightness.light,
      scaffoldBackgroundColor: _lightCanvas,
      colorScheme: ColorScheme.fromSeed(seedColor: _gold, brightness: Brightness.light),
      appBarTheme: const AppBarTheme(backgroundColor: _lightCanvas, surfaceTintColor: Colors.transparent),
    );
    final darkTheme = ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: _darkCanvas,
      colorScheme: ColorScheme.fromSeed(seedColor: _gold, brightness: Brightness.dark),
      appBarTheme: const AppBarTheme(backgroundColor: _darkCanvas, surfaceTintColor: Colors.transparent),
    );

    return MaterialApp(
      title: '2048 Puzzle',
      debugShowCheckedModeBanner: false,
      theme: light,
      darkTheme: darkTheme,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      home: const HomeScreen(),
    );
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final best = ref.watch(bestProvider);
    final games = ref.watch(gamesProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final textColor = dark ? Colors.white : _ink;

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: Padding(
              padding: const EdgeInsets.fromLTRB(24, 22, 24, 24),
              child: SingleChildScrollView(
                child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 46, height: 46,
                        decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(15)),
                        child: const Icon(Icons.grid_view_rounded, color: _ink, size: 26),
                      ),
                      const SizedBox(width: 12),
                      Text('NUMBER LAB', style: TextStyle(fontSize: 13, letterSpacing: 2.4, fontWeight: FontWeight.w900, color: textColor)),
                      const Spacer(),
                      IconButton.filledTonal(
                        tooltip: 'Settings',
                        onPressed: () => _push(context, const SettingsScreen()),
                        icon: const Icon(Icons.tune_rounded),
                      ),
                    ],
                  ),
                  const SizedBox(height: 28),
                  Center(
                    child: Container(
                      padding: const EdgeInsets.all(22),
                      decoration: BoxDecoration(
                        color: _gold.withValues(alpha: .14),
                        borderRadius: BorderRadius.circular(30),
                        border: Border.all(color: _gold.withValues(alpha: .35)),
                      ),
                      child: const Text('2048', style: TextStyle(fontSize: 72, height: 1, letterSpacing: -5, fontWeight: FontWeight.w900, color: _gold)),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Text('Make every move count.', textAlign: TextAlign.center, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w900, color: textColor)),
                  const SizedBox(height: 8),
                  Text('Slide, combine, and chase the 2048 tile.', textAlign: TextAlign.center, style: TextStyle(color: _muted, fontSize: 14)),
                  const SizedBox(height: 30),
                  Row(
                    children: [
                      Expanded(child: _HomeStat(icon: Icons.emoji_events_rounded, label: 'PERSONAL BEST', value: '$best')),
                      const SizedBox(width: 12),
                      Expanded(child: _HomeStat(icon: Icons.bolt_rounded, label: 'GAMES PLAYED', value: '$games')),
                    ],
                  ),
                  const SizedBox(height: 22),
                  SizedBox(
                    height: 60,
                    child: FilledButton.icon(
                      style: FilledButton.styleFrom(backgroundColor: _gold, foregroundColor: _ink, shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                      onPressed: () => _push(context, const AdventureMapScreen()),
                      icon: const Icon(Icons.explore_rounded, size: 24),
                      label: const Text('ADVENTURE MODE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    height: 54,
                    child: OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18))),
                      onPressed: () => _push(context, const GameScreen()),
                      icon: const Icon(Icons.grid_view_rounded, size: 21),
                      label: const Text('CLASSIC MODE', style: TextStyle(fontWeight: FontWeight.w900, letterSpacing: 1.1)),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(child: _SecondaryAction(icon: Icons.insights_rounded, label: 'Statistics', onTap: () => _push(context, const StatisticsScreen()))),
                      const SizedBox(width: 10),
                      Expanded(child: _SecondaryAction(icon: Icons.lightbulb_outline_rounded, label: 'How to play', onTap: () => _push(context, const HelpScreen()))),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Text('A little strategy. A lot of satisfaction.', textAlign: TextAlign.center, style: TextStyle(color: _muted.withValues(alpha: .8), fontSize: 12, fontWeight: FontWeight.w600)),
                ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

void _push(BuildContext context, Widget page) {
  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
}

class _HomeStat extends StatelessWidget {
  const _HomeStat({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: .25))),
    child: Row(children: [
      Icon(icon, color: _gold, size: 22),
      const SizedBox(width: 10),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: _muted, fontSize: 9, letterSpacing: .7, fontWeight: FontWeight.w800)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900)),
      ])),
    ]),
  );
}

class _SecondaryAction extends StatelessWidget {
  const _SecondaryAction({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16), shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16))),
    onPressed: onTap,
    icon: Icon(icon, size: 19),
    label: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
  );
}

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final best = ref.watch(bestProvider);
    final dark = Theme.of(context).brightness == Brightness.dark;
    final foreground = dark ? Colors.white : _ink;

    if (game.score > best) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref.read(bestProvider.notifier).state = game.score;
      });
    }

    ref.listen(gameProvider, (previous, next) {
      if (previous != null && !previous.won && next.won) {
        ref.read(winsProvider.notifier).state++;
      }
      if (previous != null && !previous.over && next.over) {
        final history = [...ref.read(historyProvider)];
        history.insert(0, jsonEncode({'date': DateTime.now().toIso8601String(), 'score': next.score, 'highest': next.highestTile, 'won': next.won}));
        ref.read(historyProvider.notifier).state = history.take(20).toList();
      }
    });

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(tooltip: 'Back to home', onPressed: () => Navigator.maybePop(context), icon: const Icon(Icons.arrow_back_rounded)),
        title: Text('2048', style: TextStyle(fontWeight: FontWeight.w900, color: foreground, letterSpacing: -.5)),
        centerTitle: true,
        actions: [
          IconButton(tooltip: 'Undo last move', onPressed: controller.canUndo ? controller.undo : null, icon: const Icon(Icons.undo_rounded)),
          IconButton(tooltip: 'New game', onPressed: () => _confirmRestart(context, controller), icon: const Icon(Icons.refresh_rounded)),
          const SizedBox(width: 6),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 520),
            child: LayoutBuilder(builder: (context, constraints) {
              final boardSize = min(constraints.maxWidth, max(160.0, constraints.maxHeight - 250));
              return Padding(
                padding: const EdgeInsets.fromLTRB(18, 8, 18, 18),
                child: Column(
                  children: [
                    Row(children: [
                      Expanded(child: _ScoreCard(label: 'CURRENT SCORE', value: game.score.toString(), icon: Icons.stars_rounded)),
                      const SizedBox(width: 12),
                      Expanded(child: _ScoreCard(label: 'BEST SCORE', value: best.toString(), icon: Icons.emoji_events_rounded)),
                    ]),
                    const SizedBox(height: 18),
                    Row(children: [
                      Text('YOUR BOARD', style: TextStyle(fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w900, color: _muted)),
                      const Spacer(),
                      Icon(Icons.swipe_rounded, size: 16, color: _muted),
                      const SizedBox(width: 5),
                      const Text('SWIPE TO MOVE', style: TextStyle(fontSize: 10, letterSpacing: .8, fontWeight: FontWeight.w800, color: _muted)),
                    ]),
                    const SizedBox(height: 10),
                    Expanded(
                      child: Center(
                        child: SizedBox(
                          width: boardSize,
                          height: boardSize,
                          child: GestureDetector(
                            behavior: HitTestBehavior.opaque,
                            onVerticalDragEnd: (details) {
                              final velocity = details.primaryVelocity ?? 0;
                              if (velocity.abs() > 80) {
                                _move(ref, velocity < 0 ? Direction.up : Direction.down);
                              }
                            },
                            onHorizontalDragEnd: (details) {
                              final velocity = details.primaryVelocity ?? 0;
                              if (velocity.abs() > 80) {
                                _move(ref, velocity < 0 ? Direction.left : Direction.right);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.all(9),
                              decoration: BoxDecoration(
                                color: dark ? const Color(0xFF292D38) : const Color(0xFFB8AA9A),
                                borderRadius: BorderRadius.circular(22),
                                boxShadow: [BoxShadow(color: Colors.black.withValues(alpha: dark ? .22 : .09), blurRadius: 24, offset: const Offset(0, 12))],
                              ),
                              child: Column(children: List.generate(4, (row) => Expanded(
                                child: Row(children: List.generate(4, (column) => Expanded(
                                  child: Padding(
                                    padding: const EdgeInsets.all(4),
                                    child: _Tile(value: game.board[row][column], dark: dark),
                                  ),
                                ))),
                              ))),
                            ),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    if (game.won || game.over)
                      _GameNotice(game: game, onNewGame: controller.start)
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
                        decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(16)),
                        child: Row(children: [
                          const Icon(Icons.tips_and_updates_rounded, color: _gold),
                          const SizedBox(width: 10),
                          Expanded(child: Text('Match equal numbers to create a bigger tile. Reach 2048!', style: TextStyle(color: foreground, fontSize: 12, fontWeight: FontWeight.w600))),
                        ]),
                      ),
                    const SizedBox(height: 10),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      Icon(Icons.touch_app_rounded, size: 15, color: _muted),
                      const SizedBox(width: 6),
                      const Flexible(
                        child: Text(
                          'Swipe in any direction · Undo if you need a second chance',
                          textAlign: TextAlign.center,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 10, color: _muted),
                        ),
                      ),
                    ]),
                  ],
                ),
              );
            }),
          ),
        ),
      ),
    );
  }

  void _move(WidgetRef ref, Direction direction) {
    final before = ref.read(gameProvider);
    ref.read(gameProvider.notifier).move(direction);
    final after = ref.read(gameProvider);
    if (identical(before, after)) return;
    if (ref.read(hapticProvider)) {
      HapticFeedback.selectionClick();
    }
    if (ref.read(soundProvider)) {
      SystemSound.play(SystemSoundType.click);
    }
  }

  void _confirmRestart(BuildContext context, GameController controller) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start a fresh game?'),
        content: const Text('Your current board will be replaced. Your best score will stay safe.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Keep playing')),
          FilledButton(onPressed: () { controller.start(); Navigator.pop(dialogContext); }, child: const Text('New game')),
        ],
      ),
    );
  }
}

class _ScoreCard extends StatelessWidget {
  const _ScoreCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 13),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(17), border: Border.all(color: Theme.of(context).dividerColor.withValues(alpha: .2))),
    child: Row(children: [
      Container(width: 34, height: 34, decoration: BoxDecoration(color: _gold.withValues(alpha: .17), borderRadius: BorderRadius.circular(11)), child: Icon(icon, color: _gold, size: 19)),
      const SizedBox(width: 9),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: _muted, fontSize: 9, letterSpacing: .6, fontWeight: FontWeight.w800)),
        const SizedBox(height: 3),
        FittedBox(alignment: Alignment.centerLeft, fit: BoxFit.scaleDown, child: Text(value, style: const TextStyle(fontSize: 21, fontWeight: FontWeight.w900))),
      ])),
    ]),
  );
}

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.dark});
  final int value;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    const colors = <int, Color>{
      0: Color(0xFFCDC4B8), 2: Color(0xFFEEE8DF), 4: Color(0xFFEDE0C8),
      8: Color(0xFFF4B36D), 16: Color(0xFFF4935D), 32: Color(0xFFF47759),
      64: Color(0xFFE95B3D), 128: Color(0xFFEACB65), 256: Color(0xFFE8C24D),
      512: Color(0xFFE7B936), 1024: Color(0xFFE6AD25), 2048: Color(0xFFF4B942),
    };
    final color = value == 0
        ? (dark ? const Color(0xFF383D49) : const Color(0xFFD0C8BD))
        : (colors[value] ?? const Color(0xFF34313C));
    final textColor = value <= 4 ? const Color(0xFF645B52) : Colors.white;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      curve: Curves.easeOutCubic,
      width: double.infinity,
      height: double.infinity,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(13),
        boxShadow: value == 0
            ? null
            : [
                BoxShadow(
                  color: Colors.black.withValues(alpha: .10),
                  blurRadius: 7,
                  offset: const Offset(0, 3),
                ),
              ],
      ),
      child: AnimatedSwitcher(
        duration: const Duration(milliseconds: 190),
        reverseDuration: const Duration(milliseconds: 120),
        switchInCurve: Curves.easeOutBack,
        switchOutCurve: Curves.easeIn,
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(scale: animation, child: child),
        ),
        child: value == 0
            ? const SizedBox.shrink(key: ValueKey<int>(0))
            : FittedBox(
                key: ValueKey<int>(value),
                fit: BoxFit.scaleDown,
                child: Padding(
                  padding: const EdgeInsets.all(2),
                  child: Text(
                    '$value',
                    style: TextStyle(
                      fontSize: value >= 1024 ? 25 : value >= 128 ? 29 : 32,
                      fontWeight: FontWeight.w900,
                      color: textColor,
                      letterSpacing: -1,
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}

class _GameNotice extends StatelessWidget {
  const _GameNotice({required this.game, required this.onNewGame});
  final GameState game;
  final VoidCallback onNewGame;

  @override
  Widget build(BuildContext context) {
    final won = game.won && !game.over;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(color: _gold.withValues(alpha: .16), borderRadius: BorderRadius.circular(18), border: Border.all(color: _gold.withValues(alpha: .55))),
      child: Row(children: [
        Icon(won ? Icons.celebration_rounded : Icons.flag_rounded, color: _gold, size: 26),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(won ? '2048 unlocked!' : 'No more moves', style: const TextStyle(fontWeight: FontWeight.w900)),
          Text(won ? 'Amazing work. Keep playing or start again.' : 'Great effort! Give it another try.', style: const TextStyle(fontSize: 11, color: _muted)),
        ])),
        TextButton(onPressed: onNewGame, child: const Text('PLAY AGAIN')),
      ]),
    );
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    appBar: AppBar(title: const Text('Settings', style: TextStyle(fontWeight: FontWeight.w900))),
    body: ListView(padding: const EdgeInsets.all(18), children: [
      _SettingsGroup(title: 'EXPERIENCE', children: [
        SwitchListTile(secondary: const Icon(Icons.dark_mode_outlined), title: const Text('Dark appearance'), subtitle: const Text('Play comfortably in low light'), value: ref.watch(darkProvider), onChanged: (v) => ref.read(darkProvider.notifier).state = v),
        SwitchListTile(secondary: const Icon(Icons.volume_up_outlined), title: const Text('Sound effects'), subtitle: const Text('Subtle feedback on each move'), value: ref.watch(soundProvider), onChanged: (v) => ref.read(soundProvider.notifier).state = v),
        SwitchListTile(secondary: const Icon(Icons.vibration_rounded), title: const Text('Haptic feedback'), subtitle: const Text('A small vibration on moves'), value: ref.watch(hapticProvider), onChanged: (v) => ref.read(hapticProvider.notifier).state = v),
      ]),
      const SizedBox(height: 18),
      _SettingsGroup(title: 'YOUR DATA', children: [
        const ListTile(leading: Icon(Icons.lock_outline_rounded), title: Text('Private by design'), subtitle: Text('Your game and scores stay on this device. No account or internet connection is needed.')),
        ListTile(leading: const Icon(Icons.delete_outline_rounded, color: Colors.redAccent), title: const Text('Reset statistics'), subtitle: const Text('Clear your best score and game totals'), onTap: () => _confirmReset(context, ref)),
      ]),
      const SizedBox(height: 18),
      const Center(child: Text('2048 PUZZLE  ·  VERSION 1.0.3', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1, fontWeight: FontWeight.w800))),
    ]),
  );

  void _confirmReset(BuildContext context, WidgetRef ref) {
    showDialog<void>(context: context, builder: (dialogContext) => AlertDialog(
      title: const Text('Reset your stats?'),
      content: const Text('This clears your best score and statistics. Your current game will remain saved.'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('Cancel')),
        FilledButton(onPressed: () {
          ref.read(gamesProvider.notifier).state = 0;
          ref.read(winsProvider.notifier).state = 0;
          ref.read(bestProvider.notifier).state = 0;
          Navigator.pop(dialogContext);
        }, child: const Text('Reset stats')),
      ],
    ));
  }
}

class _SettingsGroup extends StatelessWidget {
  const _SettingsGroup({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Padding(padding: const EdgeInsets.only(left: 5, bottom: 9), child: Text(title, style: const TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900))),
    Container(decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18)), child: Column(children: children)),
  ]);
}

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final games = ref.watch(gamesProvider);
    final wins = ref.watch(winsProvider);
    final best = ref.watch(bestProvider);
    final rate = games == 0 ? 0 : (wins * 100 / games).round();
    return Scaffold(
      appBar: AppBar(title: const Text('Your progress', style: TextStyle(fontWeight: FontWeight.w900))),
      body: ListView(padding: const EdgeInsets.all(20), children: [
        Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: _gold, borderRadius: BorderRadius.circular(22)), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Icon(Icons.emoji_events_rounded, color: _ink, size: 30),
          const SizedBox(height: 16),
          const Text('PERSONAL BEST', style: TextStyle(color: _ink, fontSize: 11, letterSpacing: 1.4, fontWeight: FontWeight.w900)),
          Text('$best', style: const TextStyle(color: _ink, fontSize: 44, fontWeight: FontWeight.w900, height: 1.1)),
        ])),
        const SizedBox(height: 14),
        Row(children: [
          Expanded(child: _ProgressCard(label: 'Games played', value: '$games', icon: Icons.grid_view_rounded)),
          const SizedBox(width: 12),
          Expanded(child: _ProgressCard(label: '2048 reached', value: '$wins', icon: Icons.flag_rounded)),
        ]),
        const SizedBox(height: 12),
        _ProgressCard(label: 'Win rate', value: '$rate%', icon: Icons.trending_up_rounded),
        const SizedBox(height: 24),
        const Text('RECENT GAMES', style: TextStyle(color: _muted, fontSize: 10, letterSpacing: 1.3, fontWeight: FontWeight.w900)),
        const SizedBox(height: 8),
        ...ref.watch(historyProvider).take(10).map((entry) {
          try {
            final item = jsonDecode(entry) as Map<String, dynamic>;
            final date = DateTime.tryParse(item['date'] as String? ?? '')?.toLocal();
            return Card(child: ListTile(
              leading: CircleAvatar(backgroundColor: _gold.withValues(alpha: .2), child: const Icon(Icons.sports_esports_rounded, color: _gold)),
              title: Text('Score  ${item['score'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(date == null ? 'Completed game' : '${date.day}/${date.month}/${date.year}'),
              trailing: Text('${item['highest'] ?? 0}', style: const TextStyle(fontWeight: FontWeight.w900)),
            ));
          } catch (_) { return const SizedBox.shrink(); }
        }),
        if (ref.watch(historyProvider).isEmpty)
          const Padding(padding: EdgeInsets.symmetric(vertical: 28), child: Center(child: Text('Your completed games will appear here.', style: TextStyle(color: _muted)))),
      ]),
    );
  }
}

class _ProgressCard extends StatelessWidget {
  const _ProgressCard({required this.label, required this.value, required this.icon});
  final String label;
  final String value;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(18),
    decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18)),
    child: Row(children: [
      Icon(icon, color: _gold, size: 24),
      const SizedBox(width: 12),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: _muted, fontSize: 11, fontWeight: FontWeight.w700)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w900)),
      ])),
    ]),
  );
}

class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('How to play', style: TextStyle(fontWeight: FontWeight.w900))),
    body: ListView(padding: const EdgeInsets.all(20), children: [
      Container(padding: const EdgeInsets.all(22), decoration: BoxDecoration(color: _gold.withValues(alpha: .17), borderRadius: BorderRadius.circular(22)), child: const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('THE GOAL', style: TextStyle(color: _gold, fontWeight: FontWeight.w900, letterSpacing: 1.2)),
        SizedBox(height: 8),
        Text('Build your way to 2048.', style: TextStyle(fontSize: 26, fontWeight: FontWeight.w900)),
        SizedBox(height: 6),
        Text('Combine matching number tiles. Plan ahead, keep space open, and beat your best score.'),
      ])),
      const SizedBox(height: 18),
      const _HelpStep(number: '01', icon: Icons.swipe_rounded, title: 'Swipe to move', description: 'Swipe up, down, left, or right. Every tile slides as far as it can in that direction.'),
      const _HelpStep(number: '02', icon: Icons.join_inner_rounded, title: 'Combine matching tiles', description: 'Two tiles with the same number merge into one tile worth double. Each tile can merge only once per move.'),
      const _HelpStep(number: '03', icon: Icons.psychology_alt_rounded, title: 'Think ahead', description: 'Keep your largest tile in a corner and avoid filling the board with disconnected numbers.'),
      const _HelpStep(number: '04', icon: Icons.emoji_events_rounded, title: 'Reach 2048', description: 'Make the 2048 tile to win. You can keep playing after your first win and aim for an even higher score.'),
    ]),
  );
}

class _HelpStep extends StatelessWidget {
  const _HelpStep({required this.number, required this.icon, required this.title, required this.description});
  final String number;
  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Container(padding: const EdgeInsets.all(17), decoration: BoxDecoration(color: Theme.of(context).cardColor, borderRadius: BorderRadius.circular(18)), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(number, style: const TextStyle(color: _gold, fontSize: 13, fontWeight: FontWeight.w900)),
      const SizedBox(width: 14),
      Icon(icon, color: _gold, size: 24),
      const SizedBox(width: 13),
      Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title, style: const TextStyle(fontWeight: FontWeight.w900, fontSize: 15)),
        const SizedBox(height: 5),
        Text(description, style: const TextStyle(color: _muted, height: 1.45, fontSize: 12)),
      ])),
    ])),
  );
}
