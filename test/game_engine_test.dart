import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_game/game/engine.dart';

void main() {
  test('starts with exactly two tiles', () {
    final game = GameEngine.newGame();
    expect(game.board.expand((r) => r).where((v) => v != 0).length, 2);
  });
  test('merges equal tiles and scores correctly', () {
    final state = GameState(board: [[2,2,0,0],[0,0,0,0],[0,0,0,0],[0,0,0,0]]);
    final result = GameEngine.move(state, Direction.left);
    expect(result.changed, isTrue);
    expect(result.state.board[0][0], 4);
    expect(result.state.score, 4);
  });
  test('does not merge a tile twice in one move', () {
    final state = GameState(board: [[2,2,2,2],[0,0,0,0],[0,0,0,0],[0,0,0,0]]);
    final result = GameEngine.move(state, Direction.left);
    expect(result.state.board[0][0], 4);
    expect(result.state.board[0][1], 4);
    expect(result.state.score, 8);
  });
  test('rejects invalid moves', () {
    final state = GameState(board: [[2,0,0,0],[0,0,0,0],[0,0,0,0],[0,0,0,0]]);
    expect(GameEngine.move(state, Direction.left).changed, isFalse);
  });
  test('detects no legal moves on a full locked board', () {
    final board = [[2,4,2,4],[4,2,4,2],[2,4,2,4],[4,2,4,2]];
    expect(GameEngine.canMove(board), isFalse);
  });
  test('detects legal moves when matching neighbors exist', () {
    final board = [[2,2,4,8],[16,32,64,128],[256,512,1024,2],[4,8,16,32]];
    expect(GameEngine.canMove(board), isTrue);
  });
}
