import 'package:flutter_test/flutter_test.dart';
import 'package:chess_maestro/main.dart';

void main() {
  testWidgets('Chess Maestro app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const ChessMaestroApp());
    expect(find.text('CHESS'), findsOneWidget);
  });
}
