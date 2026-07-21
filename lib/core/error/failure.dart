/// Erros de domínio que um repositório pode retornar. Deliberadamente pequeno:
/// cresce conforme features reais (Fase 1+) precisarem de um caso novo, em vez
/// de antecipar categorias que ainda não têm nenhum chamador.
sealed class Failure {
  const Failure(this.message);
  final String message;
}

class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão com a internet.']);
}

class PermissionFailure extends Failure {
  const PermissionFailure([super.message = 'Você não tem permissão para esta ação.']);
}

class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'Registro não encontrado.']);
}

class ValidationFailure extends Failure {
  const ValidationFailure(super.message);
}

class UnknownFailure extends Failure {
  const UnknownFailure([super.message = 'Algo deu errado.']);
}
