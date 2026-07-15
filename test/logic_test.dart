// ロジック（logic.dart）の自動テストです。

import 'dart:math';

import 'package:flutter_test/flutter_test.dart';

import 'package:game2048/game/logic.dart';

void main() {
  group('1列の寄せ・合体', () {
    test('同じ数が合体する', () {
      final r = slideLeft([2, 2, 0, 0]);
      expect(r.line, [4, 0, 0, 0]);
      expect(r.gained, 4);
    });
    test('間が空いていても詰まる', () {
      expect(slideLeft([2, 0, 2, 0]).line, [4, 0, 0, 0]);
    });
    test('合体は1回だけ（2,2,2,2 → 4,4）', () {
      final r = slideLeft([2, 2, 2, 2]);
      expect(r.line, [4, 4, 0, 0]);
      expect(r.gained, 8);
    });
    test('違う数は合体しない', () {
      expect(slideLeft([2, 4, 0, 0]).line, [2, 4, 0, 0]);
    });
  });

  group('盤面の移動', () {
    test('左移動', () {
      final board = [
        [2, 2, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ];
      final res = moveLeft(board);
      expect(res.board[0], [4, 0, 0, 0]);
      expect(res.moved, isTrue);
      expect(res.gained, 4);
    });
    test('右移動', () {
      final board = [
        [2, 2, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ];
      expect(moveRight(board).board[0], [0, 0, 0, 4]);
    });
    test('上移動で縦に合体', () {
      final board = [
        [2, 0, 0, 0],
        [2, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ];
      expect(moveUp(board).board[0][0], 4);
    });
    test('動かない移動は moved=false', () {
      final board = [
        [2, 4, 8, 16],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
        [0, 0, 0, 0],
      ];
      expect(moveLeft(board).moved, isFalse);
    });
  });

  group('出現・判定', () {
    test('spawnで空きが1つ埋まる', () {
      final board = List.generate(size, (_) => List.filled(size, 0));
      spawnTile(board, Random(1));
      expect(emptyCells(board).length, size * size - 1);
    });
    test('埋まって合体不可なら canMove=false', () {
      final board = [
        [2, 4, 2, 4],
        [4, 2, 4, 2],
        [2, 4, 2, 4],
        [4, 2, 4, 2],
      ];
      expect(canMove(board), isFalse);
    });
    test('2048があれば勝ち', () {
      final board = List.generate(size, (_) => List.filled(size, 0));
      board[0][0] = 2048;
      expect(hasWon(board), isTrue);
    });
  });
}
