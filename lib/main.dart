import 'dart:math';
import 'dart:convert';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'game/engine.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  runApp(ProviderScope(overrides: [
    bestProvider.overrideWith((ref) => prefs.getInt('best_score') ?? 0),
    darkProvider.overrideWith((ref) => prefs.getBool('dark_theme') ?? false),
    soundProvider.overrideWith((ref) => prefs.getBool('sound') ?? true),
    hapticProvider.overrideWith((ref) => prefs.getBool('haptic') ?? true),
    gamesProvider.overrideWith((ref) => prefs.getInt('games_played') ?? 0),
    historyProvider.overrideWith((ref) => prefs.getStringList('game_history') ?? <String>[]),
    winsProvider.overrideWith((ref) => prefs.getInt('games_won') ?? 0),
  ], child: const PuzzleApp()));
}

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
    final p = await SharedPreferences.getInstance();
    final raw = p.getString('current_game');
    if (raw != null && generation == _generation) { try { state = GameState.fromJson(jsonDecode(raw)); } catch (_) {} }
  }
  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_game', jsonEncode(state.toJson()));
  }
  void start({int? seed}) { _generation++; _previous = null; state = GameEngine.newGame(random: seed == null ? null : Random(seed)); _save(); }
  void undo() { if (_previous != null) { state = _previous!; _previous = null; _save(); } }
  bool get canUndo => _previous != null;
  void move(Direction d) {
    final result = GameEngine.move(state, d);
    if (!result.changed) return;
    _previous = state;
    state = result.state;
    _save();
  }
}

class PuzzleApp extends ConsumerWidget {
  const PuzzleApp({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) {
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
    return MaterialApp(title: '2048 Puzzle', debugShowCheckedModeBanner: false,
      themeMode: dark ? ThemeMode.dark : ThemeMode.light,
      theme: ThemeData(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffedc22e)), useMaterial3: true, scaffoldBackgroundColor: const Color(0xfffaf8ef)),
      darkTheme: ThemeData.dark(useMaterial3: true).copyWith(colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xffedc22e), brightness: Brightness.dark)),
      home: const HomeScreen());
  }
}

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) {
    final best = ref.watch(bestProvider);
    return Scaffold(body: SafeArea(child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 480), child: Padding(
      padding: const EdgeInsets.all(24), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
        const Text('2048', style: TextStyle(fontSize: 76, fontWeight: FontWeight.w900, letterSpacing: -5)),
        const Text('PUZZLE', style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, letterSpacing: 8)),
        const SizedBox(height: 14), Text('Best score  $best', style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: 34), _MenuButton(text: 'Play', icon: Icons.play_arrow_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()))),
        _MenuButton(text: 'Continue game', icon: Icons.restore_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const GameScreen()))),
        _MenuButton(text: 'Statistics', icon: Icons.insights_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const StatisticsScreen()))),
        _MenuButton(text: 'How to play', icon: Icons.help_outline_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const HelpScreen()))),
        _MenuButton(text: 'Settings', icon: Icons.settings_rounded, onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()))),
      ]))))));
  }
}

class _MenuButton extends StatelessWidget {
  const _MenuButton({required this.text, required this.icon, required this.onTap});
  final String text; final IconData icon; final VoidCallback onTap;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 10), child: SizedBox(width: double.infinity, height: 54, child: FilledButton.tonalIcon(onPressed: onTap, icon: Icon(icon), label: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)))));
}

class GameScreen extends ConsumerWidget {
  const GameScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = ref.watch(gameProvider);
    final controller = ref.read(gameProvider.notifier);
    final best = ref.watch(bestProvider);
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
        title: const Text('2048 Puzzle'),
        actions: [
          IconButton(
            tooltip: 'Undo',
            onPressed: controller.canUndo ? controller.undo : null,
            icon: const Icon(Icons.undo),
          ),
          IconButton(
            tooltip: 'New game',
            onPressed: () => _confirmRestart(context, controller),
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(child: _ScoreBox(label: 'SCORE', value: game.score)),
                      const SizedBox(width: 10),
                      Expanded(child: _ScoreBox(label: 'BEST', value: best)),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Expanded(
                    child: Center(
                      child: AspectRatio(
                        aspectRatio: 1,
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
                            padding: const EdgeInsets.all(8),
                            decoration: BoxDecoration(
                              color: const Color(0xffbbada0),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Column(
                              children: List.generate(4, (row) {
                                return Expanded(
                                  child: Row(
                                    children: List.generate(4, (column) {
                                      return Expanded(
                                        child: Padding(
                                          padding: const EdgeInsets.all(4),
                                          child: _Tile(value: game.board[row][column]),
                                        ),
                                      );
                                    }),
                                  ),
                                );
                              }),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Join the numbers and reach 2048.',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 12),
                  if (game.won || game.over)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(12),
                        child: Row(
                          children: [
                            Expanded(
                              child: Text(
                                game.over
                                    ? 'Game over!'
                                    : 'You reached 2048! Keep playing?',
                              ),
                            ),
                            TextButton(
                              onPressed: controller.start,
                              child: const Text('New game'),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  void _move(WidgetRef ref, Direction direction) {
    if (ref.read(hapticProvider)) HapticFeedback.selectionClick();
    if (ref.read(soundProvider)) SystemSound.play(SystemSoundType.click);
    ref.read(gameProvider.notifier).move(direction);
  }

  void _confirmRestart(BuildContext context, GameController controller) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Start a new game?'),
        content: const Text('Your current game will be replaced.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () {
              controller.start();
              Navigator.pop(dialogContext);
            },
            child: const Text('Restart'),
          ),
        ],
      ),
    );
  }
}

class _ScoreBox extends StatelessWidget {
  const _ScoreBox({required this.label, required this.value});
  final String label; final int value;
  @override Widget build(BuildContext context) => Container(padding: const EdgeInsets.symmetric(vertical: 12), decoration: BoxDecoration(color: const Color(0xffbbada0), borderRadius: BorderRadius.circular(10)), child: Column(children: [Text(label, style: const TextStyle(color: Colors.white70, fontWeight: FontWeight.bold)), Text('$value', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.w900))]));
}

class _Tile extends StatelessWidget {
  const _Tile({required this.value});
  final int value;
  @override Widget build(BuildContext context) {
    const colors = {0: Color(0xffcdc1b4), 2: Color(0xffeee4da), 4: Color(0xffede0c8), 8: Color(0xfff2b179), 16: Color(0xfff59563), 32: Color(0xfff67c5f), 64: Color(0xfff65e3b), 128: Color(0xffedcf72), 256: Color(0xffedcc61), 512: Color(0xffedc850), 1024: Color(0xffedc53f), 2048: Color(0xffedc22e)};
    final color = colors[value] ?? const Color(0xff3c3a32);
    return Container(width: double.infinity, height: double.infinity, alignment: Alignment.center, decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(8)), child: value == 0 ? const SizedBox() : FittedBox(fit: BoxFit.scaleDown, child: Text('$value', style: TextStyle(fontSize: 30, fontWeight: FontWeight.w900, color: value <= 4 ? const Color(0xff776e65) : Colors.white))));
  }
}

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) => Scaffold(appBar: AppBar(title: const Text('Settings')), body: ListView(children: [
    SwitchListTile(title: const Text('Dark theme'), value: ref.watch(darkProvider), onChanged: (v) => ref.read(darkProvider.notifier).state = v),
    SwitchListTile(title: const Text('Sound effects'), value: ref.watch(soundProvider), onChanged: (v) => ref.read(soundProvider.notifier).state = v),
    SwitchListTile(title: const Text('Haptic feedback'), value: ref.watch(hapticProvider), onChanged: (v) => ref.read(hapticProvider.notifier).state = v),
    const ListTile(title: Text('Privacy'), subtitle: Text('2048 Puzzle stores game data on this device. No account or internet connection is required.')),
    ListTile(title: const Text('Reset statistics'), leading: const Icon(Icons.delete_outline), onTap: () { ref.read(gamesProvider.notifier).state = 0; ref.read(winsProvider.notifier).state = 0; ref.read(bestProvider.notifier).state = 0; }),
  ]));
}

class StatisticsScreen extends ConsumerWidget {
  const StatisticsScreen({super.key});
  @override Widget build(BuildContext context, WidgetRef ref) => Scaffold(appBar: AppBar(title: const Text('Statistics')), body: ListView(children: [
    _StatTile('Games played', ref.watch(gamesProvider).toString()), _StatTile('Games won', ref.watch(winsProvider).toString()),
    _StatTile('Best score', ref.watch(bestProvider).toString()), _StatTile('Win rate', ref.watch(gamesProvider) == 0 ? '0%' : '${(ref.watch(winsProvider) * 100 / ref.watch(gamesProvider)).round()}%'),
  ]));
}
class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value); final String label; final String value;
  @override Widget build(BuildContext context) => ListTile(title: Text(label), trailing: Text(value, style: Theme.of(context).textTheme.titleLarge));
}
class HelpScreen extends StatelessWidget {
  const HelpScreen({super.key});
  @override Widget build(BuildContext context) => Scaffold(appBar: AppBar(title: const Text('How to play')), body: const Padding(padding: EdgeInsets.all(24), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
    Text('The goal', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('Reach the 2048 tile by combining matching numbers.'),
    SizedBox(height: 24), Text('Swipe to move', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('Swipe up, down, left, or right. Every tile slides as far as it can.'),
    SizedBox(height: 24), Text('Merge tiles', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('When two tiles with the same number touch, they merge into one tile with double the value. A tile can merge only once per move.'),
    SizedBox(height: 24), Text('Game over', style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)), SizedBox(height: 8), Text('The game ends when the board is full and no neighboring tiles can merge. You can continue after reaching 2048.'),
  ])));
}
