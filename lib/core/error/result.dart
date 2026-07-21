import 'failure.dart';

/// Either simplificado para o Repository Pattern: toda operação de repositório
/// retorna `Future<Result<T>>` em vez de lançar exceções, para que a camada de
/// apresentação trate falhas de forma explícita (sem depender de um pacote
/// externo como dartz/fpdart para um caso de uso tão pontual).
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;

  R when<R>({
    required R Function(T value) ok,
    required R Function(Failure failure) err,
  }) {
    final self = this;
    if (self is Ok<T>) return ok(self.value);
    if (self is Err<T>) return err(self.failure);
    throw StateError('unreachable');
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}
