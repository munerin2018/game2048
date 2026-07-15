// =============================================================
// logic.dart
// 2048 の計算部分（純粋なロジック）。
//   ・1列を左へ寄せて合体する
//   ・上下左右の移動（盤面を新しく返す）
//   ・新タイルの出現・移動可能か・勝利判定
// 盤面は 4×4 の int 二次元配列（0は空）で表します。
// Flutter に依存しないので、test/logic_test.dart で検証できます。
// =============================================================

import 'dart:math';

const int size = 4; // 盤面の大きさ
const int winValue = 2048; // 目標のタイル

// 1列（4マス）を「左へ寄せて合体」した結果。
//   line   … 合体後の並び
//   gained … この移動で得た得点（合体した値の合計）
class LineResult {
  final List<int> line;
  final int gained;
  const LineResult(this.line, this.gained);
}

// 1列を左へ寄せる。
//   例：[2,2,4,0] → [4,4,0,0]（2+2=4、得点4）
LineResult slideLeft(List<int> line) {
  // 0を除いて詰める
  final nums = line.where((v) => v != 0).toList();
  final result = <int>[];
  int gained = 0;
  for (int i = 0; i < nums.length; i++) {
    // 次と同じ値なら合体（1回だけ）
    if (i + 1 < nums.length && nums[i] == nums[i + 1]) {
      final merged = nums[i] * 2;
      result.add(merged);
      gained += merged;
      i++; // 次はスキップ
    } else {
      result.add(nums[i]);
    }
  }
  // 後ろを0で埋める
  while (result.length < line.length) {
    result.add(0);
  }
  return LineResult(result, gained);
}

// 移動結果。
class MoveResult {
  final List<List<int>> board;
  final int gained;
  final bool moved; // 盤面が変化したか
  const MoveResult(this.board, this.gained, this.moved);
}

// 盤面のコピー。
List<List<int>> cloneBoard(List<List<int>> b) =>
    [for (final row in b) List<int>.from(row)];

// 2つの盤面が同じか。
bool _equal(List<List<int>> a, List<List<int>> b) {
  for (int r = 0; r < a.length; r++) {
    for (int c = 0; c < a[r].length; c++) {
      if (a[r][c] != b[r][c]) return false;
    }
  }
  return true;
}

// 左移動。
MoveResult moveLeft(List<List<int>> board) {
  final next = <List<int>>[];
  int gained = 0;
  for (final row in board) {
    final r = slideLeft(row);
    next.add(r.line);
    gained += r.gained;
  }
  return MoveResult(next, gained, !_equal(board, next));
}

// 右移動（各行を反転して左寄せ→戻す）。
MoveResult moveRight(List<List<int>> board) {
  final flipped = [for (final row in board) row.reversed.toList()];
  final res = moveLeft(flipped);
  final back = [for (final row in res.board) row.reversed.toList()];
  return MoveResult(back, res.gained, !_equal(board, back));
}

// 行列の転置（行↔列の入れ替え）。
List<List<int>> _transpose(List<List<int>> b) {
  return [
    for (int c = 0; c < b[0].length; c++)
      [for (int r = 0; r < b.length; r++) b[r][c]]
  ];
}

// 上移動（転置して左寄せ→戻す）。
MoveResult moveUp(List<List<int>> board) {
  final t = _transpose(board);
  final res = moveLeft(t);
  final back = _transpose(res.board);
  return MoveResult(back, res.gained, !_equal(board, back));
}

// 下移動（転置して右寄せ→戻す）。
MoveResult moveDown(List<List<int>> board) {
  final t = _transpose(board);
  final res = moveRight(t);
  final back = _transpose(res.board);
  return MoveResult(back, res.gained, !_equal(board, back));
}

// 空きマスの一覧（[r,c]）。
List<List<int>> emptyCells(List<List<int>> board) {
  final cells = <List<int>>[];
  for (int r = 0; r < board.length; r++) {
    for (int c = 0; c < board[r].length; c++) {
      if (board[r][c] == 0) cells.add([r, c]);
    }
  }
  return cells;
}

// 空きマスに新しいタイル（90%で2、10%で4）を1つ置く。
// 空きが無ければ何もしない。board を直接書き換える。
void spawnTile(List<List<int>> board, Random random) {
  final cells = emptyCells(board);
  if (cells.isEmpty) return;
  final cell = cells[random.nextInt(cells.length)];
  board[cell[0]][cell[1]] = random.nextDouble() < 0.9 ? 2 : 4;
}

// どこかに動かせる手があるか（空きがある or 隣に同じ値がある）。
bool canMove(List<List<int>> board) {
  if (emptyCells(board).isNotEmpty) return true;
  for (int r = 0; r < board.length; r++) {
    for (int c = 0; c < board[r].length; c++) {
      final v = board[r][c];
      if (c + 1 < board[r].length && board[r][c + 1] == v) return true;
      if (r + 1 < board.length && board[r + 1][c] == v) return true;
    }
  }
  return false;
}

// 2048 のタイルができたか。
bool hasWon(List<List<int>> board) {
  for (final row in board) {
    for (final v in row) {
      if (v >= winValue) return true;
    }
  }
  return false;
}
