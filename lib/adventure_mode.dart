import 'dart:convert';
import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'game/engine.dart';
import 'theme/app_palette.dart';
import 'widgets/game_board.dart';
import 'widgets/neon_controls.dart';
import 'widgets/premium_background.dart';

const _progressKey = 'adventure_progress_v1';

class AdventureLevel {
  const AdventureLevel(this.number, this.targetTile);
  final int number;
  final int targetTile;

  int get oneStarScore => targetTile;
  int get twoStarScore => targetTile * 2;
  int get threeStarScore => targetTile * 3;

  static final List<AdventureLevel> all = List.generate(30, (index) {
    const targets = <int>[
      32,
      32,
      64,
      64,
      128,
      128,
      256,
      256,
      512,
      512,
      1024,
      1024,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
      2048,
    ];
    return AdventureLevel(index + 1, targets[index]);
  });
}

class AdventureProgress {
  const AdventureProgress({
    this.highestUnlocked = 1,
    this.stars = const <int, int>{},
  });

  final int highestUnlocked;
  final Map<int, int> stars;

  int get completedLevels => stars.length;
  int get totalStars => stars.values.fold(0, (sum, value) => sum + value);

  bool isUnlocked(int level) => level <= highestUnlocked;
  int starsFor(int level) => stars[level] ?? 0;

  AdventureProgress complete(int level, int earnedStars) {
    final nextStars = Map<int, int>.from(stars);
    final previous = nextStars[level] ?? 0;
    if (earnedStars > previous) nextStars[level] = earnedStars;
    return AdventureProgress(
      highestUnlocked: max(highestUnlocked, min(30, level + 1)),
      stars: nextStars,
    );
  }

  Map<String, Object> toJson() => {
        'highestUnlocked': highestUnlocked,
        'stars': stars.map((key, value) => MapEntry(key.toString(), value)),
      };

  factory AdventureProgress.fromJson(Map<String, dynamic> json) {
    final rawStars = json['stars'];
    final parsedStars = <int, int>{};
    if (rawStars is Map) {
      for (final entry in rawStars.entries) {
        final level = int.tryParse(entry.key.toString());
        final count = entry.value;
        if (level != null && level >= 1 && level <= 30 && count is int) {
          parsedStars[level] = count.clamp(0, 3).toInt();
        }
      }
    }
    final unlocked = json['highestUnlocked'];
    return AdventureProgress(
      highestUnlocked: unlocked is int ? unlocked.clamp(1, 30).toInt() : 1,
      stars: parsedStars,
    );
  }
}

Future<AdventureProgress> loadAdventureProgress() async {
  final prefs = await SharedPreferences.getInstance();
  final raw = prefs.getString(_progressKey);
  if (raw == null) return const AdventureProgress();
  try {
    return AdventureProgress.fromJson(jsonDecode(raw) as Map<String, dynamic>);
  } catch (_) {
    return const AdventureProgress();
  }
}

Future<void> saveAdventureProgress(AdventureProgress progress) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_progressKey, jsonEncode(progress.toJson()));
}

class AdventureMapScreen extends StatefulWidget {
  const AdventureMapScreen({super.key});

  @override
  State<AdventureMapScreen> createState() => _AdventureMapScreenState();
}

class _AdventureMapScreenState extends State<AdventureMapScreen> {
  AdventureProgress _progress = const AdventureProgress();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final progress = await loadAdventureProgress();
    if (!mounted) return;
    setState(() {
      _progress = progress;
      _loading = false;
    });
  }

  Future<void> _openLevel(AdventureLevel level) async {
    if (!_progress.isUnlocked(level.number)) return;
    await Navigator.of(context).push(MaterialPageRoute<void>(
      builder: (_) => AdventureGameScreen(level: level),
    ));
    await _load();
  }

  @override
  Widget build(BuildContext context) {
    const dark = false;
    return PremiumBackground(
      dark: dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: _loading
              ? const Center(child: CircularProgressIndicator())
              : Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 520),
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
                      children: [
                        Row(
                          children: [
                            CircleIconButton(
                              tooltip: 'Back',
                              icon: Icons.arrow_back_rounded,
                              dark: dark,
                              onPressed: () => Navigator.maybePop(context),
                            ),
                            const Expanded(
                              child: Text('Adventure',
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.w800,
                                      color: Colors.white)),
                            ),
                            const SizedBox(width: 42),
                          ],
                        ),
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            gradient: const LinearGradient(
                                colors: [Color(0xFFFFB14A), Color(0xFFFF8A1F)]),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Row(
                                children: [
                                  Icon(Icons.explore_rounded,
                                      color: Colors.white, size: 25),
                                  SizedBox(width: 9),
                                  Text('NUMBER QUEST',
                                      style: TextStyle(
                                          color: Colors.white,
                                          fontWeight: FontWeight.w900,
                                          letterSpacing: 1.5,
                                          fontSize: 11)),
                                ],
                              ),
                              const SizedBox(height: 13),
                              const Text('Your journey starts here.',
                                  style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 23,
                                      fontWeight: FontWeight.w900)),
                              const SizedBox(height: 6),
                              Text(
                                '${_progress.completedLevels} of 30 levels completed  ·  ${_progress.totalStars}/90 stars',
                                style: const TextStyle(
                                    color: Color(0xF2FFFFFF), fontSize: 12),
                              ),
                              const SizedBox(height: 14),
                              ClipRRect(
                                borderRadius: BorderRadius.circular(20),
                                child: LinearProgressIndicator(
                                  value: _progress.completedLevels / 30,
                                  minHeight: 8,
                                  backgroundColor:
                                      Colors.white.withValues(alpha: .35),
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          Colors.white),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 22),
                        Row(
                          children: [
                            const Expanded(
                                child: Text('LEVEL PATH',
                                    style: TextStyle(
                                        fontSize: 11,
                                        letterSpacing: 1.4,
                                        fontWeight: FontWeight.w900,
                                        color: Colors.white))),
                            Text('${_progress.highestUnlocked}/30 unlocked',
                                style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.white,
                                    fontWeight: FontWeight.w700)),
                          ],
                        ),
                        const SizedBox(height: 15),
                        Container(
                          padding: const EdgeInsets.fromLTRB(10, 20, 10, 20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: Column(
                            children: List.generate(10, (row) {
                              final first = row * 3 + 1;
                              final order = row.isEven
                                  ? <int>[first, first + 1, first + 2]
                                  : <int>[first + 2, first + 1, first];
                              return Padding(
                                padding:
                                    EdgeInsets.only(bottom: row == 9 ? 0 : 18),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceAround,
                                  children: order.map((number) {
                                    final level =
                                        AdventureLevel.all[number - 1];
                                    final unlocked =
                                        _progress.isUnlocked(number);
                                    final earned = _progress.starsFor(number);
                                    final completed = earned > 0;
                                    final current =
                                        number == _progress.highestUnlocked &&
                                            !completed;
                                    return _LevelNode(
                                      level: level,
                                      unlocked: unlocked,
                                      completed: completed,
                                      current: current,
                                      stars: earned,
                                      onTap: () => _openLevel(level),
                                    );
                                  }).toList(),
                                ),
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 14),
                        const Text(
                          'Complete a level to unlock the next one. Replay any unlocked level to improve your stars.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Color(0xE6FFFFFF),
                              fontSize: 11,
                              height: 1.5),
                        ),
                      ],
                    ),
                  ),
                ),
        ),
      ),
    );
  }
}

class _LevelNode extends StatelessWidget {
  const _LevelNode({
    required this.level,
    required this.unlocked,
    required this.completed,
    required this.current,
    required this.stars,
    required this.onTap,
  });

  final AdventureLevel level;
  final bool unlocked;
  final bool completed;
  final bool current;
  final int stars;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final fill = completed
        ? const Color(0xFF42A879)
        : current
            ? AppPalette.gold
            : unlocked
                ? const Color(0xFF6975A5)
                : const Color(0xFF858A98).withValues(alpha: .22);
    final foreground =
        unlocked ? (current ? AppPalette.ink : Colors.white) : AppPalette.muted;
    return SizedBox(
      width: 82,
      child: Column(
        children: [
          Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: unlocked ? onTap : null,
              customBorder: const CircleBorder(),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 220),
                width: 62,
                height: 62,
                decoration: BoxDecoration(
                  color: fill,
                  shape: BoxShape.circle,
                  border: current
                      ? Border.all(
                          color: AppPalette.gold.withValues(alpha: .55),
                          width: 5)
                      : null,
                  boxShadow: unlocked
                      ? [
                          BoxShadow(
                              color: fill.withValues(alpha: .25),
                              blurRadius: 13,
                              offset: const Offset(0, 5))
                        ]
                      : null,
                ),
                child: Icon(
                  completed
                      ? Icons.check_rounded
                      : unlocked
                          ? Icons.play_arrow_rounded
                          : Icons.lock_rounded,
                  color: foreground,
                  size: completed ? 27 : 24,
                ),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text('LEVEL ${level.number}',
              style: TextStyle(
                  fontSize: 9,
                  fontWeight: FontWeight.w900,
                  color: unlocked ? null : AppPalette.muted)),
          const SizedBox(height: 3),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
                3,
                (index) => Icon(
                      Icons.star_rounded,
                      size: 12,
                      color: index < stars
                          ? AppPalette.gold
                          : AppPalette.muted.withValues(alpha: .25),
                    )),
          ),
        ],
      ),
    );
  }
}

class AdventureGameScreen extends StatefulWidget {
  const AdventureGameScreen({super.key, required this.level});
  final AdventureLevel level;

  @override
  State<AdventureGameScreen> createState() => _AdventureGameScreenState();
}

class _AdventureGameScreenState extends State<AdventureGameScreen> {
  late GameState _game;
  bool _completed = false;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _newBoard();
  }

  void _newBoard() {
    _game = GameEngine.newGame(random: Random());
    _completed = false;
  }

  void _move(Direction direction) {
    if (_completed || _game.over) return;
    final result = GameEngine.move(_game, direction);
    if (!result.changed) return;
    setState(() => _game = result.state);
    if (_game.highestTile >= widget.level.targetTile) {
      _finishLevel();
    } else if (_game.over) {
      setState(() {});
    }
  }

  Future<void> _finishLevel() async {
    if (_completed || _saving) return;
    _completed = true;
    _saving = true;
    final target = widget.level.targetTile;
    final stars = _game.score >= widget.level.threeStarScore
        ? 3
        : _game.score >= widget.level.twoStarScore
            ? 2
            : 1;
    final progress =
        (await loadAdventureProgress()).complete(widget.level.number, stars);
    await saveAdventureProgress(progress);
    if (!mounted) return;
    setState(() => _saving = false);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) => AlertDialog(
        icon: const Icon(Icons.emoji_events_rounded,
            color: AppPalette.gold, size: 42),
        title: const Text('Level complete!'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('You created the $target tile!', textAlign: TextAlign.center),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(
                  3,
                  (index) => Icon(
                        Icons.star_rounded,
                        size: 34,
                        color: index < stars
                            ? AppPalette.gold
                            : AppPalette.muted.withValues(alpha: .25),
                      )),
            ),
            const SizedBox(height: 6),
            Text('$stars / 3 stars · Score ${_game.score}',
                style: const TextStyle(fontWeight: FontWeight.w800)),
            const SizedBox(height: 5),
            const Text('The next level is now unlocked.',
                style: TextStyle(fontSize: 12, color: AppPalette.muted)),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
                Navigator.pop(context);
              },
              child: const Text('LEVEL MAP')),
          FilledButton(
            onPressed: () {
              Navigator.pop(dialogContext);
              if (widget.level.number < 30) {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute<void>(
                    builder: (_) => AdventureGameScreen(
                      level: AdventureLevel.all[widget.level.number],
                    ),
                  ),
                );
              } else {
                Navigator.pop(context);
              }
            },
            child: Text(widget.level.number == 30 ? 'FINISH' : 'NEXT LEVEL'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final target = widget.level.targetTile;
    const dark = false;
    return PremiumBackground(
      dark: dark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        body: SafeArea(
          child: LayoutBuilder(builder: (context, constraints) {
            final boardSize = min(min(constraints.maxWidth - 36, 484),
                    constraints.maxHeight * .52)
                .toDouble();
            return Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 520),
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(18, 8, 18, 22),
                  children: [
                    Row(
                      children: [
                        CircleIconButton(
                          tooltip: 'Back',
                          icon: Icons.arrow_back_rounded,
                          dark: dark,
                          onPressed: () => Navigator.maybePop(context),
                        ),
                        Expanded(
                          child: Text('Level ${widget.level.number}',
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                  fontWeight: FontWeight.w900,
                                  fontSize: 22,
                                  color: Colors.white)),
                        ),
                        CircleIconButton(
                          tooltip: 'Restart level',
                          icon: Icons.refresh_rounded,
                          dark: dark,
                          onPressed: () => setState(_newBoard),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: AppPalette.gold.withValues(alpha: .15),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                            color: AppPalette.gold.withValues(alpha: .35)),
                      ),
                      child: Row(
                        children: [
                          const Icon(Icons.flag_rounded,
                              color: AppPalette.gold, size: 28),
                          const SizedBox(width: 12),
                          Expanded(
                              child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('LEVEL OBJECTIVE',
                                  style: TextStyle(
                                      fontSize: 10,
                                      letterSpacing: 1.2,
                                      fontWeight: FontWeight.w900,
                                      color: Color(0xFF6B4A12))),
                              const SizedBox(height: 4),
                              Text('Create a $target tile',
                                  style: const TextStyle(
                                      fontSize: 19,
                                      fontWeight: FontWeight.w900)),
                            ],
                          )),
                          Text('${_game.highestTile}/$target',
                              style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w900,
                                  color: AppPalette.gold)),
                        ],
                      ),
                    ),
                    const SizedBox(height: 15),
                    Row(
                      children: [
                        Expanded(
                            child: AnimatedScoreBadge(
                                label: 'SCORE',
                                value: _game.score,
                                icon: Icons.stars_rounded,
                                dark: dark)),
                        const SizedBox(width: 10),
                        Expanded(
                            child: AnimatedScoreBadge(
                                label: 'BEST TILE',
                                value: _game.highestTile,
                                icon: Icons.diamond_rounded,
                                dark: dark)),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Center(
                      child: SizedBox(
                        width: boardSize,
                        height: boardSize,
                        child:
                            GameBoard(game: _game, dark: dark, onMove: _move),
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_game.over && !_completed)
                      Container(
                        padding: const EdgeInsets.all(15),
                        decoration: BoxDecoration(
                            color: Colors.redAccent.withValues(alpha: .1),
                            borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          children: [
                            const Text('No more moves!',
                                style: TextStyle(fontWeight: FontWeight.w900)),
                            const SizedBox(height: 8),
                            NeonPrimaryButton(
                                label: 'TRY AGAIN',
                                icon: Icons.refresh_rounded,
                                onPressed: () => setState(_newBoard)),
                          ],
                        ),
                      )
                    else
                      const Text(
                          'Swipe in any direction to combine matching tiles.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                              color: Color(0xE6FFFFFF), fontSize: 12)),
                    const SizedBox(height: 8),
                    Text(
                        'Earn up to 3 stars: ${widget.level.oneStarScore} / ${widget.level.twoStarScore} / ${widget.level.threeStarScore} score',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                            color: Color(0xE6FFFFFF), fontSize: 10)),
                  ],
                ),
              ),
            );
          }),
        ),
      ),
    );
  }
}
