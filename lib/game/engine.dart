import 'dart:math';

enum Direction { up, down, left, right }

class GameState {
  const GameState({required this.board, this.score = 0, this.won = false, this.over = false});
  final List<List<int>> board;
  final int score;
  final bool won;
  final bool over;
  int get highestTile => board.expand((r) => r).fold(0, max);
  bool get has2048 => highestTile >= 2048;
  GameState copyWith({List<List<int>>? board, int? score, bool? won, bool? over}) =>
      GameState(board: board ?? this.board, score: score ?? this.score, won: won ?? this.won, over: over ?? this.over);
  Map<String, Object> toJson() => {'board': board, 'score': score, 'won': won, 'over': over};
  factory GameState.fromJson(Map<String, dynamic> json) => GameState(
    board: (json['board'] as List).map((r) => (r as List).cast<int>()).toList(),
    score: json['score'] as int? ?? 0, won: json['won'] as bool? ?? false, over: json['over'] as bool? ?? false);
}

class MoveResult {
  const MoveResult(this.state, this.changed);
  final GameState state;
  final bool changed;
}

class GameEngine {
  static List<List<int>> emptyBoard() => List.generate(4, (_) => List.filled(4, 0));
  static GameState newGame({Random? random}) {
    final rng = random ?? Random();
    var board = emptyBoard();
    board = _spawn(board, rng);
    board = _spawn(board, rng);
    return GameState(board: board);
  }
  static List<List<int>> _copy(List<List<int>> b) => b.map((r) => List<int>.from(r)).toList();
  static List<List<int>> _spawn(List<List<int>> source, Random rng) {
    final b = _copy(source);
    final empty = <(int,int)>[];
    for (var r=0;r<4;r++) { for (var c=0;c<4;c++) { if (b[r][c] == 0) empty.add((r,c)); } }
    if (empty.isEmpty) return b;
    final p = empty[rng.nextInt(empty.length)];
    b[p.$1][p.$2] = rng.nextInt(10) == 0 ? 4 : 2;
    return b;
  }
  static MoveResult move(GameState state, Direction direction, {Random? random}) {
    if (state.over) return MoveResult(state, false);
    final b = _copy(state.board);
    var gained = 0;
    for (var i=0;i<4;i++) {
      final line = List<int>.generate(4, (j) {
        final index = direction == Direction.left || direction == Direction.up ? j : 3-j;
        return direction == Direction.left || direction == Direction.right ? b[i][index] : b[index][i];
      });
      final compact = line.where((v) => v != 0).toList();
      final merged = <int>[];
      for (var j=0;j<compact.length;j++) {
        if (j+1<compact.length && compact[j] == compact[j+1]) {
          final value = compact[j]*2; merged.add(value); gained += value; j++;
        } else { merged.add(compact[j]); }
      }
      while (merged.length<4) { merged.add(0); }
      for (var j=0;j<4;j++) {
        final index = direction == Direction.left || direction == Direction.up ? j : 3-j;
        if (direction == Direction.left || direction == Direction.right) { b[i][index] = merged[j]; }
        else { b[index][i] = merged[j]; }
      }
    }
    var changed = false;
    for (var r=0;r<4;r++) { for (var c=0;c<4;c++) { if (b[r][c] != state.board[r][c]) changed = true; } }
    if (!changed) return MoveResult(state, false);
    final spawned = _spawn(b, random ?? Random());
    final won = state.won || spawned.expand((r)=>r).any((v)=>v>=2048);
    final over = !canMove(spawned);
    return MoveResult(GameState(board: spawned, score: state.score+gained, won: won, over: over), true);
  }
  static bool canMove(List<List<int>> b) {
    for (var r=0;r<4;r++) { for (var c=0;c<4;c++) {
      if (b[r][c] == 0) return true;
      if (r<3 && b[r][c] == b[r+1][c]) return true;
      if (c<3 && b[r][c] == b[r][c+1]) return true;
    }}
    return false;
  }
}
