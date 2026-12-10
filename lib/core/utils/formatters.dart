import 'package:intl/intl.dart';

final _currency = NumberFormat.currency(locale: 'pt_BR', symbol: r'R$');
final _decimal = NumberFormat.decimalPattern('pt_BR');

/// Formata um valor em centavos como moeda brasileira, por exemplo `R$ 135,50`.
String formatCents(int cents) => _currency.format(cents / 100);

/// Formata números com separadores brasileiros, por exemplo `1.250,5`.
String formatNumber(num value) => _decimal.format(value);

String formatPercent(double? value) => value == null ? 'Não informado' : '${formatNumber(value)}%';

String formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';

/// Converte um texto digitado como `135,50` ou `1.350,00` em centavos.
int? parseCents(String text) {
  final value = parseDecimal(text);
  return value == null ? null : (value * 100).round();
}

/// Converte um número digitado no formato brasileiro ou com ponto decimal.
double? parseDecimal(String text) {
  var normalized = text.trim().replaceAll(r'R$', '').replaceAll(' ', '');
  if (normalized.isEmpty) return null;
  if (normalized.contains(',')) {
    normalized = normalized.replaceAll('.', '').replaceAll(',', '.');
  }
  return double.tryParse(normalized);
}
