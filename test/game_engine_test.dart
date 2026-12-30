import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_game/game/engine.dart';

void main() {
  test('starts with exactly two tiles', () {
    final game = GameEngine.newGame();
    expect(
        game.board.expand((row) => row).where((value) => value != 0).length, 2);
  });

  test('merges equal tiles and scores correctly', () {
    final state = const GameState(
      board: [
        [2, 2, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ],
    );
    final result = GameEngine.move(state, Direction.left);
    expect(result.changed, isTrue);
    expect(result.state.board[0][0], 4);
    expect(result.state.score, 4);
  });

  test('does not merge a tile twice in one move', () {
    final state = const GameState(
      board: [
        [2, 2, 2, 2],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ],
    );
    final result = GameEngine.move(state, Direction.left);
    expect(result.state.board[0][0], 4);
    expect(result.state.board[0][1], 4);
    expect(result.state.score, 8);
  });

  test('rejects invalid moves without spawning a tile', () {
    final state = const GameState(
      board: [
        [2, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ],
    );
    final result = GameEngine.move(state, Direction.left);
    expect(result.changed, isFalse);
    expect(result.state, same(state));
  });

  test('detects no legal moves on a full locked board', () {
    final board = [
      [2, 4, 2, 4],
      [4, 2, 4, 2],
      [2, 4, 2, 4],
      [4, 2, 4, 2],
    ];
    expect(GameEngine.canMove(board), isFalse);
  });

  test('detects legal moves when matching neighbors exist', () {
    final board = [
      [2, 2, 4, 8],
      [16, 32, 64, 128],
      [256, 512, 1024, 2],
      [4, 8, 16, 32],
    ];
    expect(GameEngine.canMove(board), isTrue);
  });

  test('supports right and vertical moves', () {
    final right = GameEngine.move(
      const GameState(
        board: [
          [2, 2, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
          [0, 0, 0, 0],
        ],
      ),
      Direction.right,
      random: Random(1),
    );
    expect(right.state.board[0][3], 4);
    expect(right.state.score, 4);

    final up = GameEngine.move(
      const GameState(
        board: [
          [0, 0, 0, 0],
          [2, 0, 0, 0],
          [2, 0, 0, 0],
          [0, 0, 0, 0],
        ],
      ),
      Direction.up,
    );
    expect(up.state.board[0][0], 4);
    expect(up.state.score, 4);
  });

  test('round-trips saved game state', () {
    const original = GameState(
      board: [
        [2, 4, 8, 16],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ],
      score: 30,
      won: true,
    );
    final restored = GameState.fromJson(original.toJson());
    expect(restored.board, original.board);
    expect(restored.score, original.score);
    expect(restored.won, isTrue);
  });

  test('does not allow moves after game over', () {
    const board = [
      [2, 4, 2, 4],
      [4, 2, 4, 2],
      [2, 4, 2, 4],
      [4, 2, 4, 2],
    ];
    const state = GameState(board: board, over: true);
    final result = GameEngine.move(state, Direction.left);
    expect(result.changed, isFalse);
    expect(result.state, same(state));
  });
  test('reaching 2048 marks the game as won', () {
    const state = GameState(
      board: [
        [1024, 1024, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ],
    );

    final result = GameEngine.move(
      state,
      Direction.left,
      random: Random(7),
    );

    expect(result.changed, isTrue);
    expect(result.state.board[0][0], 2048);
    expect(result.state.won, isTrue);
    expect(result.state.score, 2048);
  });

  test('a move does not mutate the previous board snapshot', () {
    const originalBoard = [
      [2, 2, 0, 0],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
      [0, 0, 0, 0],
    ];
    const state = GameState(board: originalBoard);

    GameEngine.move(state, Direction.left, random: Random(3));

    expect(state.board, originalBoard);
  });
}
