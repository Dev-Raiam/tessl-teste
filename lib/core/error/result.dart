import 'failures.dart';

/// Resultado de uma operação que pode falhar com uma [Failure].
sealed class Result<T> {
  const Result();

  bool get isSuccess => this is Success<T>;

  /// O valor em caso de sucesso, ou `null`.
  T? get valueOrNull => switch (this) {
        Success<T>(:final value) => value,
        Fail<T>() => null,
      };

  /// A falha, ou `null` em caso de sucesso.
  Failure? get failureOrNull => switch (this) {
        Success<T>() => null,
        Fail<T>(:final failure) => failure,
      };

  R fold<R>(R Function(T value) onSuccess, R Function(Failure failure) onFailure) =>
      switch (this) {
        Success<T>(:final value) => onSuccess(value),
        Fail<T>(:final failure) => onFailure(failure),
      };
}

class Success<T> extends Result<T> {
  const Success(this.value);

  final T value;
}

class Fail<T> extends Result<T> {
  const Fail(this.failure);

  final Failure failure;
}

/// Executa [action] e converte exceções inesperadas em [StorageFailure].
Future<Result<T>> guard<T>(Future<T> Function() action, {String message = 'Não foi possível acessar os dados locais.'}) async {
  try {
    return Success(await action());
  } on Failure catch (failure) {
    return Fail(failure);
  } catch (error) {
    return Fail(StorageFailure(message, error));
  }
}
