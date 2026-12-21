import 'package:flutter_test/flutter_test.dart';
import 'package:thuchanh4/main.dart';

void main() {
  testWidgets('Trang đầu mở được màn hình đăng ký', (tester) async {
    await tester.pumpWidget(const ThucHanh4App());
    expect(find.text('Đăng ký'), findsOneWidget);
    expect(find.text('Đăng nhập'), findsOneWidget);

    await tester.tap(find.text('Đăng ký'));
    await tester.pumpAndSettle();
    expect(find.text('Tạo tài khoản'), findsOneWidget);
  });

  testWidgets('Biểu mẫu đăng ký kiểm tra dữ liệu trước khi gửi', (
    tester,
  ) async {
    await tester.pumpWidget(const ThucHanh4App());
    await tester.tap(find.text('Đăng ký'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Tạo tài khoản'));
    await tester.pumpAndSettle();

    expect(find.text('Nhập họ tên.'), findsOneWidget);
    expect(find.text('Nhập email hợp lệ.'), findsOneWidget);
    expect(find.text('Mật khẩu cần ít nhất 6 ký tự.'), findsOneWidget);
  });
}
