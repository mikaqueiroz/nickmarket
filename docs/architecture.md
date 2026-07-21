# Arquitetura

Clean Architecture feature-based com Riverpod para estado/DI e Repository Pattern para acesso a
dados. Este documento é a convenção que a Fase 1 (e todas as seguintes) segue ao criar uma feature
nova — o objetivo é que cada feature seja parecida o suficiente com as outras para que trocar de
uma para outra não exija reaprender a estrutura.

## Camadas de uma feature

```
lib/features/<feature>/
  data/
    datasources/    # fala com Firestore/Storage/ML Kit diretamente (ex.: ShoppingListFirestoreDataSource)
    models/         # DTOs com fromJson/toMap para os documentos do Firestore
    repositories/   # implementa a interface de domain/, traduz Model <-> Entity, trata exceções -> Failure
  domain/
    entities/       # objetos de negócio puros, sem depender de Firestore/Flutter
    repositories/   # interface abstrata (contrato) que domain/presentation conhecem
    usecases/       # uma classe por ação de negócio (ex.: MarkItemAsPurchased), só quando a
                     # lógica é mais que "chamar um método do repositório" — não criar usecase
                     # de passagem direta só para seguir o padrão
  presentation/
    pages/          # telas (Scaffold)
    widgets/        # componentes reutilizáveis dentro da feature
    providers/      # Riverpod: StateNotifier/AsyncNotifier + providers que a UI consome
```

Regra de dependência: `presentation` conhece `domain`, `domain` não conhece ninguém, `data`
implementa as interfaces de `domain`. `presentation` nunca importa `data` diretamente.

## Repository Pattern + tratamento de erro

Toda operação que pode falhar (rede, permissão, Firestore) retorna `Future<Result<T>>`
([lib/core/error/result.dart](../lib/core/error/result.dart)) em vez de lançar exceção — a
camada de apresentação decide o que mostrar para cada `Failure`
([lib/core/error/failure.dart](../lib/core/error/failure.dart)).

```dart
abstract class ShoppingListRepository {
  Future<Result<List<ShoppingItem>>> watchItems(String listId);
  Future<Result<void>> markAsPurchased(String itemId, {required double registeredPrice});
}
```

## Injeção de dependência (Riverpod)

Nada de service locator manual: cada repositório/datasource é exposto por um `Provider` em
`presentation/providers/`, e a implementação concreta é resolvida ali (não em `main.dart`). Os
providers de infraestrutura (instâncias do Firebase) já existem em
[lib/core/firebase/firebase_providers.dart](../lib/core/firebase/firebase_providers.dart) — um
repositório depende deles, nunca de `FirebaseFirestore.instance` direto, para poder ser
sobrescrito por um fake nos testes (`ProviderScope(overrides: [...])`).

## Convenção de nomes

- Entity: `ShoppingItem`. Model: `ShoppingItemModel`. Firestore doc id: sempre `String` (nunca
  `DocumentReference` exposto fora de `data/`).
- Um provider de leitura reativa usa `StreamProvider`/`streamProvider.family` (ex.: lista em tempo
  real); uma ação usa um método num `Notifier`, nunca um `Provider` que já dispara side effect ao
  ser lido.

## O que NÃO fazer

- Não criar `usecases/` para todo método do repositório "só para ter" — só quando há lógica de
  negócio real acontecendo ali (combinar mais de uma fonte, aplicar uma regra, etc.).
- Não deixar widgets de `presentation/` chamarem `FirebaseFirestore`/`FirebaseAuth` diretamente.
- Não duplicar o schema do Firestore em código — [docs/firestore-schema.md](firestore-schema.md)
  é a fonte de verdade dos campos; os `Model`s de `data/` devem espelhá-lo.
