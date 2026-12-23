import 'package:flutter_test/flutter_test.dart';
import 'package:thuchanh5/user_model.dart';

void main() {
  test('Đọc lại đầy đủ thông tin', () {
    const user = UserModel(
      id: 'a',
      name: 'Phúc',
      email: 'a@example.com',
      age: 20,
    );
    expect(UserModel.fromJson(user.toMap()).toMap(), user.toMap());
  });
}
