# NickMarket

App colaborativo de lista de compras e histórico de preços por supermercado, para famílias/casais.
Flutter + Firebase, Clean Architecture, Material 3.

## Stack e decisões desta fase

- **Bundle/App ID**: `com.prologapp.nickmarket` (Android e iOS).
- **Firebase**: projeto `nickmarket-prologapp`, plano **Spark** (free) — sem Cloud Functions por
  enquanto. A regra de bloqueio "sem preço não marca como comprado" é validada em
  [firebase/firestore.rules](firebase/firestore.rules), não só no client.
- **Plataformas**: Android primeiro; iOS entra quando houver Mac/CI disponível.
- **OCR/IA**: ML Kit on-device (Fase 4) — nenhum scanner de código de barras.
- **Schema completo do Firestore**: [docs/firestore-schema.md](docs/firestore-schema.md).

## Rodando o projeto

```bash
flutter pub get
flutter run           # dispositivo/emulador Android conectado
flutter analyze
flutter test
```

Variáveis de ambiente já configuradas nesta máquina (`JAVA_HOME`, `ANDROID_HOME`, `PATH` com
`flutter/bin` e `Android/sdk/platform-tools`) — uma nova sessão de terminal já deve reconhecer
os comandos `flutter`, `dart`, `adb`.

## Firebase

- Console: https://console.firebase.google.com/project/nickmarket-prologapp/overview
- `lib/firebase_options.dart` foi gerado via `flutterfire configure` (Android + iOS).
- Para reconfigurar ou adicionar uma plataforma: `flutterfire configure --project=nickmarket-prologapp`.
- Deploy de regras/índices: `firebase deploy --only firestore:rules,firestore:indexes,storage` (a
  partir da raiz do projeto, usando o `firebase.json` já presente).

## Estrutura de pastas

```
lib/
  core/            # tema, erros, DI (Firebase providers) — compartilhado entre features
    theme/
    error/
    firebase/
    router/
  features/        # uma pasta por feature (Fase 1+), cada uma com data/domain/presentation
  app.dart         # widget raiz (MaterialApp + tema)
  main.dart        # bootstrap (Firebase.initializeApp + ProviderScope)
firebase/          # firestore.rules, firestore.indexes.json, storage.rules
docs/              # schema do Firestore e outras decisões de arquitetura
```

Convenção de cada feature (Clean Architecture): ver [docs/architecture.md](docs/architecture.md).
