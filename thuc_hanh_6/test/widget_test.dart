import 'package:flutter_test/flutter_test.dart';
import 'package:thuchanh6/models/user_model.dart';
import 'package:thuchanh6/services/user_service.dart';

void main() {
  test('Hồ sơ mới dùng quyền User', () {
    const u = UserModel(
      id: 'abc',
      fullName: 'An',
      phone: '0901234567',
      email: 'an@example.com',
      createdAt: '2026-12-22',
    );
    expect(u.toMap()['role'], 'User');
    expect(u.toMap()['status'], 'Active');
    expect(u.toMap().containsKey('id'), false);
  });
  test('Kiểm tra số điện thoại', () {
    expect(validPhone('0901234567'), isNull);
    expect(validPhone('abc'), isNotNull);
  });
}
