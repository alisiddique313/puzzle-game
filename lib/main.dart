import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'audio/game_audio.dart';
import 'game/engine.dart';
import 'screens/play_screen.dart';
import 'screens/splash_screen.dart';
import 'state/app_state.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SystemChrome.setPreferredOrientations(
      [DeviceOrientation.portraitUp, DeviceOrientation.portraitDown]);
  final prefs = await SharedPreferences.getInstance();
  final legacyDark = prefs.getBool('dark_theme');
  final themeMode = prefs.getString('theme_mode') ??
      ((legacyDark ?? true) ? 'dark' : 'light');
  GameState? savedGame;
  final rawGame = prefs.getString('current_game');
  if (rawGame != null) {
    try {
      savedGame =
          GameState.fromJson(jsonDecode(rawGame) as Map<String, dynamic>);
    } catch (_) {}
  }

  runApp(ProviderScope(
    overrides: [
      gameProvider.overrideWith((ref) => GameController(initial: savedGame)),
      bestProvider.overrideWith((ref) => prefs.getInt('best_score') ?? 0),
      themeModeProvider.overrideWith((ref) => themeMode),
      soundProvider.overrideWith((ref) => prefs.getBool('sound') ?? true),
      musicProvider.overrideWith((ref) => prefs.getBool('music') ?? true),
      hapticProvider.overrideWith((ref) => prefs.getBool('haptic') ?? true),
      gamesProvider.overrideWith((ref) => prefs.getInt('games_played') ?? 0),
      winsProvider.overrideWith((ref) => prefs.getInt('games_won') ?? 0),
      lossesProvider.overrideWith((ref) => prefs.getInt('games_lost') ?? 0),
      highestTileProvider
          .overrideWith((ref) => prefs.getInt('highest_tile') ?? 0),
      totalScoreProvider
          .overrideWith((ref) => prefs.getInt('total_score') ?? 0),
      historyProvider.overrideWith(
          (ref) => prefs.getStringList('game_history') ?? <String>[]),
    ],
    child: const PuzzleApp(),
  ));
}

class PuzzleApp extends ConsumerStatefulWidget {
  const PuzzleApp({super.key, this.showSplash = true});

  final bool showSplash;

  @override
  ConsumerState<PuzzleApp> createState() => _PuzzleAppState();
}

class _PuzzleAppState extends ConsumerState<PuzzleApp> {
  late bool _showSplash;

  @override
  void initState() {
    super.initState();
    _showSplash = widget.showSplash;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      GameAudio.instance.configure(
        sound: ref.read(soundProvider),
        music: ref.read(musicProvider),
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);

    ref.listen(
        bestProvider, (previous, value) => persistInt('best_score', value));
    ref.listen(themeModeProvider,
        (previous, value) => persistString('theme_mode', value));
    ref.listen(soundProvider, (previous, value) => persistBool('sound', value));
    ref.listen(musicProvider, (previous, value) => persistBool('music', value));
    ref.listen(
        hapticProvider, (previous, value) => persistBool('haptic', value));
    ref.listen(
        gamesProvider, (previous, value) => persistInt('games_played', value));
    ref.listen(
        winsProvider, (previous, value) => persistInt('games_won', value));
    ref.listen(
        lossesProvider, (previous, value) => persistInt('games_lost', value));
    ref.listen(highestTileProvider,
        (previous, value) => persistInt('highest_tile', value));
    ref.listen(totalScoreProvider,
        (previous, value) => persistInt('total_score', value));
    ref.listen(historyProvider,
        (previous, value) => persistStringList('game_history', value));

    return MaterialApp(
      title: 'Puzzle Game',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: switch (themeMode) {
        'light' => ThemeMode.light,
        'system' => ThemeMode.system,
        _ => ThemeMode.dark,
      },
      home: _showSplash
          ? SplashScreen(onFinished: () => setState(() => _showSplash = false))
          : const PlayScreen(),
    );
  }
}
