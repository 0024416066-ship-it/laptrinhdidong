import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:thuchanh3/main.dart';

Widget createApp() {
  return ChangeNotifierProvider(
    create: (context) => ContainerDimensionController(),
    child: const ThucHanh3App(),
  );
}

void main() {
  testWidgets('Điều hướng từ Page1 đến Page3 rồi quay lại Page1', (
    tester,
  ) async {
    await tester.pumpWidget(createApp());

    await tester.tap(find.text('Đến Page2'));
    await tester.pumpAndSettle();
    expect(find.text('Page2 - Trung gian'), findsOneWidget);

    await tester.tap(find.text('Đến Page3'));
    await tester.pumpAndSettle();
    expect(find.text('Page3 - Kết thúc'), findsOneWidget);

    await tester.tap(find.text('Quay về Page1'));
    await tester.pumpAndSettle();
    expect(find.text('Page1 - Bắt đầu'), findsOneWidget);
  });

  testWidgets('Chỉ cập nhật kích thước khi số nằm trong khoảng cho phép', (
    tester,
  ) async {
    await tester.pumpWidget(createApp());
    await tester.tap(find.text('Đến Page2'));
    await tester.pumpAndSettle();

    final circleFinder = find.byKey(const ValueKey('radiusContainer'));
    expect(tester.getSize(circleFinder).width, 50);

    await tester.enterText(find.byKey(const ValueKey('radiusInput')), '9');
    await tester.tap(find.text('Cập nhật'));
    await tester.pumpAndSettle();
    expect(find.text('Nhập số từ 10 đến 200.'), findsOneWidget);
    expect(tester.getSize(circleFinder).width, 50);

    await tester.enterText(find.byKey(const ValueKey('radiusInput')), '120');
    await tester.tap(find.text('Cập nhật'));
    await tester.pumpAndSettle();
    expect(tester.getSize(circleFinder).width, 120);
  });
}
