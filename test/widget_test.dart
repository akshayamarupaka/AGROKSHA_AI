import 'package:flutter_test/flutter_test.dart';
import 'package:agrokshaai/models/models.dart';

void main() {
  test('AgroKsha core models smoke test', () {
    const user = UserModel(
      id: 'test_user',
      name: 'Farmer Test',
      email: 'farmer@agroksha.ai',
    );
    expect(user.id, 'test_user');
    expect(user.name, 'Farmer Test');
    expect(user.preferredCrops, isEmpty);
  });

  test('AgroKsha risk level and soil type definitions remain valid', () {
    expect(RiskLevel.values.length, 4);
    expect(SoilType.values.length, 6);
    expect(Season.values.length, 3);
  });
}
