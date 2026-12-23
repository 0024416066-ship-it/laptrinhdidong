import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:thuchanh5/main.dart';
import 'package:thuchanh5/database_service.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('Thêm, đọc, sửa và xóa trên SQLite', (tester) async {
    final db = DatabaseService.instance;
    final email = 'test${DateTime.now().millisecondsSinceEpoch}@example.com';
    Future<void> tap(Finder f) async {
      debugPrint(f.toString());
      await tester.ensureVisible(f);
      await tester.tap(f);
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 700));
      await tester.pump();
    }

    await tester.pumpWidget(const UserApp());
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    await tap(find.byTooltip('Thêm'));
    final fields = find.byType(TextFormField);
    await tester.enterText(fields.at(0), 'An');
    await tester.enterText(fields.at(1), email);
    await tester.enterText(fields.at(2), '21');
    await tap(find.text('Lưu'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    final id = (await db.getUsers()).singleWhere((u) => u.email == email).id;
    final card = find.widgetWithText(Card, email);
    expect(card, findsOneWidget);
    await tap(find.descendant(of: card, matching: find.byTooltip('Sửa')));
    await tester.enterText(fields.at(0), 'An Nguyễn');
    await tap(find.text('Lưu'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(
      (await db.getUsers()).singleWhere((u) => u.id == id).name,
      'An Nguyễn',
    );
    await tap(find.descendant(of: card, matching: find.byTooltip('Xóa')));
    await tap(find.text('Xóa'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 700));
    await tester.pump();
    expect(card, findsNothing);
    expect((await db.getUsers()).any((u) => u.id == id), false);
  });
}
