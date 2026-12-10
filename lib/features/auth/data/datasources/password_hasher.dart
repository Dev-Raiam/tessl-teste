import 'dart:convert';
import 'dart:math';

import 'package:crypto/crypto.dart';

/// Hash de senha com sal aleatório (SHA-256). A senha nunca é gravada em texto.
class PasswordHasher {
  PasswordHasher({Random? random}) : _random = random ?? Random.secure();

  final Random _random;

  String newSalt() => base64UrlEncode(List.generate(16, (_) => _random.nextInt(256)));

  String hash(String password, String salt) => sha256.convert(utf8.encode('$salt:$password')).toString();

  bool verify(String password, String salt, String expectedHash) => hash(password, salt) == expectedHash;
}
