import 'package:flutter_test/flutter_test.dart';
import 'package:game_2048/core/game_engine.dart'; // adapte "game_2048" à ton package

void main() {
  test('newGame creates a 4x4 board with 2 tiles', () {
    final ge = GameEngine(size: 4);
    ge.newGame();
    expect(ge.board.length, 4);
    expect(ge.board[0].length, 4);
    final nonZero = ge.board.expand((e) => e).where((v) => v != 0).length;
    expect(nonZero, 2);
    expect(ge.score, 0);
  });
}
