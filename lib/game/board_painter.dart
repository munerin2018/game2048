// =============================================================
// board_painter.dart
// 2048 の盤面の描画担当（CustomPainter）。
//   ・背景の枠とマス
//   ・タイル（数字に応じた色）と数字
// 値に応じた色分けで 2048 らしい見た目にします。
// =============================================================

import 'package:flutter/material.dart';

class BoardPainter extends CustomPainter {
  final List<List<int>> board;

  BoardPainter({required this.board});

  // タイルの値→背景色
  static const Map<int, Color> _tileColors = {
    2: Color(0xFFEEE4DA),
    4: Color(0xFFEDE0C8),
    8: Color(0xFFF2B179),
    16: Color(0xFFF59563),
    32: Color(0xFFF67C5F),
    64: Color(0xFFF65E3B),
    128: Color(0xFFEDCF72),
    256: Color(0xFFEDCC61),
    512: Color(0xFFEDC850),
    1024: Color(0xFFEDC53F),
    2048: Color(0xFFEDC22E),
  };

  static const double _gap = 8.0;

  @override
  void paint(Canvas canvas, Size size) {
    // 背景の枠
    canvas.drawRRect(
      RRect.fromRectAndRadius(Offset.zero & size, const Radius.circular(8)),
      Paint()..color = const Color(0xFFBBADA0),
    );

    // 4マス＋すき間(両端＋間)から1マスの大きさを求める
    final n = board.length; // 盤面の一辺のマス数（4）
    final cellSize = (size.width - _gap * (n + 1)) / n;
    for (int r = 0; r < n; r++) {
      for (int col = 0; col < n; col++) {
        final x = _gap + col * (cellSize + _gap);
        final y = _gap + r * (cellSize + _gap);
        final v = board[r][col];
        final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(x, y, cellSize, cellSize), const Radius.circular(6));
        canvas.drawRRect(
          rect,
          Paint()
            ..color = v == 0
                ? const Color(0xFFCDC1B4)
                : (_tileColors[v] ?? const Color(0xFF3C3A32)),
        );
        if (v != 0) _drawNumber(canvas, v, Rect.fromLTWH(x, y, cellSize, cellSize));
      }
    }
  }

  void _drawNumber(Canvas canvas, int v, Rect rect) {
    final color = v <= 4 ? const Color(0xFF776E65) : Colors.white;
    final fontSize = v < 100
        ? rect.width * 0.4
        : (v < 1000 ? rect.width * 0.32 : rect.width * 0.26);
    final tp = TextPainter(
      text: TextSpan(
          text: '$v',
          style: TextStyle(
              color: color, fontSize: fontSize, fontWeight: FontWeight.bold)),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, rect.center - Offset(tp.width / 2, tp.height / 2));
  }

  @override
  bool shouldRepaint(covariant BoardPainter oldDelegate) => true;
}
