// =============================================================
// game_screen.dart
// 2048 本体（画面・入力・進行）。
//   ・スワイプ／矢印キーでタイルを寄せる
//   ・同じ数字は合体、移動できたら新タイル出現
//   ・2048で勝ち、動かせなくなったら終了
// 計算は logic.dart、描画は board_painter.dart に分けています。
// =============================================================

import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'board_painter.dart';
import 'logic.dart';

class GameScreen extends StatefulWidget {
  const GameScreen({super.key});

  @override
  State<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends State<GameScreen> {
  final Random _random = Random();
  final FocusNode _focusNode = FocusNode();

  late List<List<int>> _board;
  int _score = 0;
  bool _won = false;
  bool _over = false;

  @override
  void initState() {
    super.initState();
    _newGame();
  }

  @override
  void dispose() {
    _focusNode.dispose();
    super.dispose();
  }

  void _newGame() {
    _board = List.generate(size, (_) => List.filled(size, 0));
    _score = 0;
    _won = false;
    _over = false;
    spawnTile(_board, _random);
    spawnTile(_board, _random);
    setState(() {});
  }

  // 4方向の移動を共通処理にまとめる
  void _move(MoveResult Function(List<List<int>>) mover) {
    if (_over) return;
    final res = mover(_board);
    if (!res.moved) return; // 動かなければ何もしない

    _board = res.board;
    _score += res.gained;
    spawnTile(_board, _random); // 動いたら新タイル

    if (hasWon(_board)) _won = true;
    if (!canMove(_board)) _over = true;
    setState(() {});
  }

  void _onKey(KeyEvent e) {
    if (e is! KeyDownEvent) return;
    final k = e.logicalKey;
    if (k == LogicalKeyboardKey.arrowLeft) _move(moveLeft);
    if (k == LogicalKeyboardKey.arrowRight) _move(moveRight);
    if (k == LogicalKeyboardKey.arrowUp) _move(moveUp);
    if (k == LogicalKeyboardKey.arrowDown) _move(moveDown);
  }

  // スワイプ方向の判定（縦横どちらが大きいか）
  void _onSwipe(Offset velocity) {
    if (velocity.dx.abs() > velocity.dy.abs()) {
      _move(velocity.dx > 0 ? moveRight : moveLeft);
    } else {
      _move(velocity.dy > 0 ? moveDown : moveUp);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFFAF8EF),
      body: SafeArea(
        child: KeyboardListener(
          focusNode: _focusNode,
          autofocus: true,
          onKeyEvent: _onKey,
          child: Column(
            children: [
              _buildTopBar(),
              Expanded(child: Center(child: _buildBoard())),
              const SizedBox(height: 8),
              const Text('スワイプ または 矢印キーで操作',
                  style: TextStyle(color: Color(0xFF776E65))),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar() {
    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Text('2048',
              style: TextStyle(
                  fontSize: 32, fontWeight: FontWeight.bold, color: Color(0xFF776E65))),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                decoration: BoxDecoration(
                  color: const Color(0xFFBBADA0),
                  borderRadius: BorderRadius.circular(6),
                ),
                child: Column(
                  children: [
                    const Text('SCORE', style: TextStyle(color: Colors.white70, fontSize: 12)),
                    Text('$_score',
                        style: const TextStyle(
                            color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              ElevatedButton(
                onPressed: _newGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8F7A66),
                  foregroundColor: Colors.white,
                ),
                child: const Text('New'),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBoard() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: AspectRatio(
        aspectRatio: 1,
        child: GestureDetector(
          onPanEnd: (d) => _onSwipe(d.velocity.pixelsPerSecond),
          child: Stack(
            children: [
              Positioned.fill(child: CustomPaint(painter: BoardPainter(board: _board))),
              if (_won || _over) _buildOverlay(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverlay() {
    return Positioned.fill(
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.75),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(_won ? '🎉 2048 達成！' : 'ゲームオーバー',
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.bold, color: Color(0xFF776E65))),
              const SizedBox(height: 8),
              Text('SCORE $_score', style: const TextStyle(fontSize: 18)),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _newGame,
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF8F7A66),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 12),
                ),
                child: const Text('もう一度'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
