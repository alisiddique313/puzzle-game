import 'dart:math';

enum Direction { up, down, left, right }

class GameTile {
  const GameTile({
    required this.id,
    required this.value,
    required this.row,
    required this.col,
    this.previousRow,
    this.previousCol,
    this.isNew = false,
    this.merged = false,
  });

  final int id;
  final int value;
  final int row;
  final int col;
  final int? previousRow;
  final int? previousCol;
  final bool isNew;
  final bool merged;

  GameTile copyWith({
    int? id,
    int? value,
    int? row,
    int? col,
    int? previousRow,
    int? previousCol,
    bool? isNew,
    bool? merged,
  }) {
    return GameTile(
      id: id ?? this.id,
      value: value ?? this.value,
      row: row ?? this.row,
      col: col ?? this.col,
      previousRow: previousRow ?? this.previousRow,
      previousCol: previousCol ?? this.previousCol,
      isNew: isNew ?? this.isNew,
      merged: merged ?? this.merged,
    );
  }

  Map<String, Object?> toJson() => {
        'id': id,
        'value': value,
        'row': row,
        'col': col,
      };

  factory GameTile.fromJson(Map<String, dynamic> json) => GameTile(
        id: json['id'] as int? ?? 0,
        value: json['value'] as int? ?? 0,
        row: json['row'] as int? ?? 0,
        col: json['col'] as int? ?? 0,
      );
}

class GameState {
  const GameState({
    required this.board,
    this.score = 0,
    this.won = false,
    this.over = false,
    this.keepPlaying = false,
    this.tiles = const <GameTile>[],
    this.nextTileId = 1,
    this.moves = 0,
  });

  final List<List<int>> board;
  final int score;
  final bool won;
  final bool over;
  final bool keepPlaying;
  final List<GameTile> tiles;
  final int nextTileId;
  final int moves;

  int get highestTile => board.expand((r) => r).fold(0, max);
  bool get has2048 => highestTile >= 2048;
  bool get hasProgress => moves > 0 || score > 0;

  GameState copyWith({
    List<List<int>>? board,
    int? score,
    bool? won,
    bool? over,
    bool? keepPlaying,
    List<GameTile>? tiles,
    int? nextTileId,
    int? moves,
  }) =>
      GameState(
        board: board ?? this.board,
        score: score ?? this.score,
        won: won ?? this.won,
        over: over ?? this.over,
        keepPlaying: keepPlaying ?? this.keepPlaying,
        tiles: tiles ?? this.tiles,
        nextTileId: nextTileId ?? this.nextTileId,
        moves: moves ?? this.moves,
      );

  Map<String, Object> toJson() => {
        'board': board,
        'score': score,
        'won': won,
        'over': over,
        'keepPlaying': keepPlaying,
        'tiles': tiles.map((tile) => tile.toJson()).toList(),
        'nextTileId': nextTileId,
        'moves': moves,
      };

  factory GameState.fromJson(Map<String, dynamic> json) {
    final board =
        (json['board'] as List).map((r) => (r as List).cast<int>()).toList();
    final rawTiles = json['tiles'];
    var tiles = <GameTile>[];
    if (rawTiles is List) {
      for (final item in rawTiles) {
        if (item is Map<String, dynamic>) {
          tiles.add(GameTile.fromJson(item));
        } else if (item is Map) {
          tiles.add(GameTile.fromJson(Map<String, dynamic>.from(item)));
        }
      }
    }
    if (tiles.isEmpty) {
      tiles = GameEngine.tilesFromBoard(board);
    }
    final nextId = json['nextTileId'] as int? ??
        (tiles.fold<int>(0, (maxId, tile) => max(maxId, tile.id)) + 1);
    return GameState(
      board: board,
      score: json['score'] as int? ?? 0,
      won: json['won'] as bool? ?? false,
      over: json['over'] as bool? ?? false,
      keepPlaying: json['keepPlaying'] as bool? ?? false,
      tiles: tiles,
      nextTileId: nextId,
      moves: json['moves'] as int? ?? 0,
    );
  }
}

class MoveResult {
  const MoveResult(this.state, this.changed,
      {this.gained = 0, this.merged = false});
  final GameState state;
  final bool changed;
  final int gained;
  final bool merged;
}

class GameEngine {
  static List<List<int>> emptyBoard() =>
      List.generate(4, (_) => List.filled(4, 0));

  static List<GameTile> tilesFromBoard(List<List<int>> board,
      {int startId = 1}) {
    final tiles = <GameTile>[];
    var id = startId;
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (board[r][c] != 0) {
          tiles.add(GameTile(id: id++, value: board[r][c], row: r, col: c));
        }
      }
    }
    return tiles;
  }

  static List<List<int>> boardFromTiles(List<GameTile> tiles) {
    final board = emptyBoard();
    for (final tile in tiles) {
      board[tile.row][tile.col] = tile.value;
    }
    return board;
  }

  static GameState newGame({Random? random}) {
    final rng = random ?? Random();
    var state = GameState(
        board: emptyBoard(), tiles: const <GameTile>[], nextTileId: 1);
    state = _spawn(state, rng);
    state = _spawn(state, rng);
    return state;
  }

  static GameState _spawn(GameState source, Random rng) {
    final empty = <(int, int)>[];
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (source.board[r][c] == 0) empty.add((r, c));
      }
    }
    if (empty.isEmpty) return source;
    final point = empty[rng.nextInt(empty.length)];
    final value = rng.nextInt(10) == 0 ? 4 : 2;
    final tile = GameTile(
      id: source.nextTileId,
      value: value,
      row: point.$1,
      col: point.$2,
      isNew: true,
    );
    final tiles = [
      ...source.tiles.map((item) => item.copyWith(isNew: false, merged: false)),
      tile
    ];
    return source.copyWith(
      board: boardFromTiles(tiles),
      tiles: tiles,
      nextTileId: source.nextTileId + 1,
    );
  }

  static MoveResult move(GameState state, Direction direction,
      {Random? random}) {
    if (state.over) return MoveResult(state, false);

    final workingTiles =
        state.tiles.isEmpty ? tilesFromBoard(state.board) : state.tiles;
    var nextId = state.nextTileId;
    if (state.tiles.isEmpty) {
      nextId =
          workingTiles.fold<int>(0, (maxId, tile) => max(maxId, tile.id)) + 1;
    }

    final grid = List.generate(4, (_) => List<GameTile?>.filled(4, null));
    for (final tile in workingTiles) {
      grid[tile.row][tile.col] = tile;
    }

    var gained = 0;
    var mergedAny = false;
    final moved = <GameTile>[];

    for (var i = 0; i < 4; i++) {
      final line = <GameTile>[];
      for (var j = 0; j < 4; j++) {
        final index = direction == Direction.left || direction == Direction.up
            ? j
            : 3 - j;
        final tile = direction == Direction.left || direction == Direction.right
            ? grid[i][index]
            : grid[index][i];
        if (tile != null) line.add(tile);
      }

      final compacted = <GameTile>[];
      for (var j = 0; j < line.length; j++) {
        if (j + 1 < line.length && line[j].value == line[j + 1].value) {
          final value = line[j].value * 2;
          gained += value;
          mergedAny = true;
          compacted.add(GameTile(
            id: nextId++,
            value: value,
            row: 0,
            col: 0,
            merged: true,
            previousRow: line[j].row,
            previousCol: line[j].col,
          ));
          j++;
        } else {
          compacted.add(line[j]);
        }
      }

      for (var j = 0; j < compacted.length; j++) {
        final index = direction == Direction.left || direction == Direction.up
            ? j
            : 3 - j;
        final row = direction == Direction.left || direction == Direction.right
            ? i
            : index;
        final col = direction == Direction.left || direction == Direction.right
            ? index
            : i;
        final tile = compacted[j];
        moved.add(tile.copyWith(
          row: row,
          col: col,
          previousRow: tile.previousRow ?? tile.row,
          previousCol: tile.previousCol ?? tile.col,
          isNew: false,
        ));
      }
    }

    final nextBoard = boardFromTiles(moved);
    var changed = false;
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (nextBoard[r][c] != state.board[r][c]) changed = true;
      }
    }
    if (!changed) return MoveResult(state, false);

    var nextState = GameState(
      board: nextBoard,
      score: state.score + gained,
      won: state.won,
      over: false,
      keepPlaying: state.keepPlaying,
      tiles: moved,
      nextTileId: nextId,
      moves: state.moves + 1,
    );
    nextState = _spawn(nextState, random ?? Random());
    final won = state.won || nextState.highestTile >= 2048;
    final over = !canMove(nextState.board);
    nextState = nextState.copyWith(won: won, over: over);
    return MoveResult(nextState, true, gained: gained, merged: mergedAny);
  }

  static bool canMove(List<List<int>> b) {
    for (var r = 0; r < 4; r++) {
      for (var c = 0; c < 4; c++) {
        if (b[r][c] == 0) return true;
        if (r < 3 && b[r][c] == b[r + 1][c]) return true;
        if (c < 3 && b[r][c] == b[r][c + 1]) return true;
      }
    }
    return false;
  }
}
