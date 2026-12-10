import '../utils/formatters.dart';

/// Validadores reutilizados pelos formulários. Retornam a mensagem de erro ou `null`.
abstract final class Validators {
  static final _email = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');
  static final _harvest = RegExp(r'^\d{4}/\d{2}$');

  static String? required(String? value, [String field = 'Campo']) =>
      (value == null || value.trim().isEmpty) ? '$field é obrigatório.' : null;

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) return 'E-mail é obrigatório.';
    return _email.hasMatch(value.trim()) ? null : 'Informe um e-mail válido.';
  }

  static String? optionalEmail(String? value) =>
      (value == null || value.trim().isEmpty) ? null : email(value);

  static String? password(String? value) =>
      (value == null || value.length < 6) ? 'A senha deve ter ao menos 6 caracteres.' : null;

  static String? price(String? value) {
    final cents = parseCents(value ?? '');
    if (cents == null) return 'Informe o preço.';
    return cents > 0 ? null : 'O preço deve ser maior que zero.';
  }

  static String? volume(String? value) {
    final volume = parseDecimal(value ?? '');
    if (volume == null) return 'Informe o volume disponível.';
    return volume >= 0 ? null : 'O volume não pode ser negativo.';
  }

  static String? optionalPercent(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final percent = parseDecimal(value);
    if (percent == null) return 'Número inválido.';
    return isPercent(percent) ? null : 'Informe um valor entre 0 e 100.';
  }

  static String? optionalPositive(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    final number = parseDecimal(value);
    if (number == null) return 'Número inválido.';
    return number >= 0 ? null : 'Não pode ser negativo.';
  }

  static String? harvest(String? value) {
    if (value == null || value.trim().isEmpty) return null;
    return _harvest.hasMatch(value.trim()) ? null : 'Use o formato 2025/26.';
  }

  static bool isPercent(double value) => value >= 0 && value <= 100;

  static bool isHarvest(String value) => value.isEmpty || _harvest.hasMatch(value);
}
