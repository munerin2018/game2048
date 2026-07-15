// 画面が表示されることを確認する簡単なテストです。

import 'package:flutter_test/flutter_test.dart';

import 'package:game2048/main.dart';

void main() {
  testWidgets('タイトルとスコアが表示される', (WidgetTester tester) async {
    await tester.pumpWidget(const Game2048App());
    await tester.pump();

    expect(find.text('2048'), findsOneWidget);
    expect(find.text('SCORE'), findsOneWidget);
    expect(find.text('New'), findsOneWidget);
  });
}
