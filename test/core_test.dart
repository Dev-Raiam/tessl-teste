import 'package:flutter_test/flutter_test.dart';
import 'package:sojavitrine/core/utils/formatters.dart';
import 'package:sojavitrine/core/validation/validators.dart';

void main() {
  test('parses prices typed in Brazilian or dotted format into cents', () {
    expect(parseCents('135,50'), 13550);
    expect(parseCents('1.350,00'), 135000);
    expect(parseCents('R\$ 12,3'), 1230);
    expect(parseCents('99.9'), 9990);
    expect(parseCents('abc'), isNull);
  });

  test('formats cents as BRL', () {
    expect(formatCents(13550).replaceAll(' ', ' '), r'R$ 135,50');
  });

  test('validators', () {
    expect(Validators.email('ana@fazenda.com'), isNull);
    expect(Validators.email('ana@'), isNotNull);
    expect(Validators.price('0'), isNotNull);
    expect(Validators.volume('-2'), isNotNull);
    expect(Validators.optionalPercent('12,5'), isNull);
    expect(Validators.optionalPercent('120'), isNotNull);
    expect(Validators.harvest('2025/26'), isNull);
    expect(Validators.harvest('25/26'), isNotNull);
  });
}
