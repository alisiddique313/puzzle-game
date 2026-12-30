import 'dart:convert';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../game/engine.dart';

final gameProvider =
    StateNotifierProvider<GameController, GameState>((ref) => GameController());
final bestProvider = StateProvider<int>((ref) => 0);
final themeModeProvider = StateProvider<String>((ref) => 'light');
final soundProvider = StateProvider<bool>((ref) => true);
final musicProvider = StateProvider<bool>((ref) => true);
final hapticProvider = StateProvider<bool>((ref) => true);
final gamesProvider = StateProvider<int>((ref) => 0);
final winsProvider = StateProvider<int>((ref) => 0);
final lossesProvider = StateProvider<int>((ref) => 0);
final highestTileProvider = StateProvider<int>((ref) => 0);
final totalScoreProvider = StateProvider<int>((ref) => 0);
final historyProvider = StateProvider<List<String>>((ref) => []);
final sessionClosedProvider = StateProvider<bool>((ref) => false);

class GameController extends StateNotifier<GameState> {
  GameController({GameState? initial}) : super(initial ?? GameEngine.newGame());

  GameState? _previous;
  MoveResult? lastMove;

  Future<void> _save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('current_game', jsonEncode(state.toJson()));
  }

  void start({int? seed}) {
    _previous = null;
    lastMove = null;
    state = GameEngine.newGame(random: seed == null ? null : Random(seed));
    _save();
  }

  void undo() {
    if (_previous == null) return;
    state = _previous!;
    _previous = null;
    lastMove = null;
    _save();
  }

  bool get canUndo => _previous != null;

  MoveResult move(Direction direction) {
    final result = GameEngine.move(state, direction);
    lastMove = result;
    if (!result.changed) return result;
    _previous = state;
    state = result.state;
    _save();
    return result;
  }

  void continuePlaying() {
    if (!state.won || state.keepPlaying) return;
    state = state.copyWith(keepPlaying: true);
    _save();
  }
}

Future<void> persistInt(String key, int value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setInt(key, value);
}

Future<void> persistBool(String key, bool value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setBool(key, value);
}

Future<void> persistString(String key, String value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(key, value);
}

Future<void> persistStringList(String key, List<String> value) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setStringList(key, value);
}
