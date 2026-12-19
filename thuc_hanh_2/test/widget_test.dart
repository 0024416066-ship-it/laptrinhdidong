import 'package:flutter_test/flutter_test.dart';
import 'package:thuchanh2/main.dart';

void main() {
  testWidgets('Hiển thị các tab phương tiện và biểu mẫu', (tester) async {
    await tester.pumpWidget(const PracticeTwoApp());

    expect(find.text('Ô tô'), findsNWidgets(2));
    expect(find.text('Tàu hỏa'), findsOneWidget);
    expect(find.text('Xe đạp'), findsOneWidget);
    expect(find.text('Thông tin người dùng'), findsOneWidget);
    expect(find.text('Gửi thông tin'), findsOneWidget);

    await tester.tap(find.text('Tàu hỏa'));
    await tester.pumpAndSettle();
    expect(find.text('Tàu hỏa'), findsNWidgets(2));

    await tester.tap(find.text('Xe đạp'));
    await tester.pumpAndSettle();
    expect(find.text('Xe đạp'), findsNWidgets(2));
  });

  testWidgets('Kiểm tra họ và tên bắt buộc dài hơn ba ký tự', (tester) async {
    await tester.pumpWidget(const PracticeTwoApp());
    await tester.ensureVisible(find.text('Gửi thông tin'));
    await tester.tap(find.text('Gửi thông tin'));
    await tester.pumpAndSettle();

    expect(find.text('Nhập ít nhất 4 ký tự.'), findsNWidgets(2));
  });
}
