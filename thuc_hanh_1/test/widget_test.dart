import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/main.dart';

void main() {
  testWidgets('Hiển thị hồ sơ và mở hộp thoại liên hệ', (tester) async {
    await tester.pumpWidget(const ProfileApp());
    expect(find.text('Thực hành 01'), findsOneWidget);
    expect(find.text('Võ Trần Thanh Phúc'), findsOneWidget);
    expect(find.text('Lập trình di động'), findsOneWidget);

    await tester.ensureVisible(find.text('Xem liên hệ'));
    await tester.tap(find.text('Xem liên hệ'));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin liên hệ'), findsOneWidget);
    expect(find.text('votranthanhphuc@gmail.com'), findsOneWidget);
    await tester.tap(find.text('Đóng'));
    await tester.pumpAndSettle();
    expect(find.text('Thông tin liên hệ'), findsNothing);
  });
}
