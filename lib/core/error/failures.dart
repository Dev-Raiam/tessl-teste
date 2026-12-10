/// Erros de domínio retornados pelos repositórios e casos de uso.
sealed class Failure {
  const Failure(this.message);

  final String message;

  @override
  String toString() => '$runtimeType: $message';
}

/// Dados inválidos informados pelo usuário.
class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});

  /// Mensagens por campo, quando a validação identifica o campo.
  final Map<String, String> fieldErrors;
}

/// O usuário não tem permissão para executar a ação.
class PermissionFailure extends Failure {
  const PermissionFailure(super.message);
}

/// O registro procurado não existe.
class NotFoundFailure extends Failure {
  const NotFoundFailure(super.message);
}

/// Credenciais inválidas ou conta já existente.
class AuthFailure extends Failure {
  const AuthFailure(super.message);
}

/// Falha de leitura ou escrita no banco ou no armazenamento de arquivos.
class StorageFailure extends Failure {
  const StorageFailure(super.message, [this.cause]);

  final Object? cause;
}
