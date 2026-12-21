import 'package:flutter_test/flutter_test.dart';
import 'package:thuchanh4/fact_model.dart';

void main() {
  test('Fact ánh xạ trường fact từ JSON', () {
    final result = Fact.fromJson({'fact': 'Cats sleep many hours.'});

    expect(result.fact, 'Cats sleep many hours.');
  });
}
