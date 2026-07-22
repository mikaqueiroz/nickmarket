# NickMarket

App colaborativo de lista de compras e histórico de preços por supermercado, para famílias/casais.
Flutter + Firebase, Clean Architecture, Material 3.

Todas as 9 fases do roteiro original (0 a 8) estão implementadas: fundação, auth & households,
shopping lists, sessões de compra com motor de descontos, captura de preço por foto (OCR
on-device), histórico/dashboards, relatórios & notificações, offline/paginação/testes, e pontos de
extensão documentados para módulos futuros.

## Testar agora (versão web)

Sem precisar instalar nada: **https://nickmarket.web.app**

Basta criar uma conta (e-mail/senha ou Google) e criar/entrar numa casa com um código de convite.
Essa é a mesma base de código publicada no Firebase Hosting a partir de `flutter build web` — ótima
para testar convidados rapidamente, mas com uma limitação: a captura de preço por foto (OCR/ML Kit)
só funciona no app instalado num celular Android/iOS, não no navegador.

## Stack e decisões

- **Bundle/App ID**: `com.prologapp.nickmarket` (Android e iOS).
- **Firebase**: projeto `nickmarket-prologapp`, plano **Spark** (free) — sem Cloud Functions. A
  regra de bloqueio "sem preço não marca como comprado" é validada em
  [firebase/firestore.rules](firebase/firestore.rules), não só no client.
- **Plataformas**: Android primeiro; iOS entra quando houver Mac/CI disponível. Web foi habilitada
  à parte (`flutter create . --platforms web` + `flutterfire configure`) só para facilitar teste
  rápido via link — não é o alvo principal, e não tem OCR/captura de foto.
- **OCR/IA**: ML Kit on-device (Fase 4) — nenhum scanner de código de barras em lugar nenhum do app.
- **Notificações**: sem Cloud Functions — disparadas pelo client no momento do evento (ver
  [docs/firestore-schema.md](docs/firestore-schema.md) e a feature `notifications`).
- **Schema completo do Firestore**: [docs/firestore-schema.md](docs/firestore-schema.md).
- **Pontos de extensão futuros** (despensa, receitas, orçamento, exportação, multilíngue):
  [docs/future-modules.md](docs/future-modules.md).

## Rodando o projeto

```bash
flutter pub get
flutter run           # dispositivo/emulador Android conectado
flutter run -d chrome  # versão web (sem OCR)
flutter analyze
flutter test
```

Variáveis de ambiente já configuradas nesta máquina (`JAVA_HOME`, `ANDROID_HOME`, `PATH` com
`flutter/bin` e `Android/sdk/platform-tools`) — uma nova sessão de terminal já deve reconhecer
os comandos `flutter`, `dart`, `adb`.

## Firebase

- Console: https://console.firebase.google.com/project/nickmarket-prologapp/overview
- `lib/firebase_options.dart` foi gerado via `flutterfire configure` (Android, iOS e Web).
- Para reconfigurar ou adicionar uma plataforma: `flutterfire configure --project=nickmarket-prologapp`.
- Deploy de regras/índices: `firebase deploy --only firestore:rules,firestore:indexes,storage` (a
  partir da raiz do projeto, usando o `firebase.json` já presente).
- Deploy da versão web (Hosting): `flutter build web --release && firebase deploy --only hosting`
  — publica em https://nickmarket.web.app. O hosting usa um site adicional chamado `nickmarket`
  (em vez do site padrão `nickmarket-prologapp`, que teria esse nome na URL) — mapeamento em
  `.firebaserc` e `"target": "nickmarket"` em `firebase.json`.

## Estrutura de pastas

```
lib/
  core/            # tema, erros, DI (Firebase providers) — compartilhado entre features
    theme/
    error/
    firebase/
  features/        # uma pasta por feature, cada uma com data/domain/presentation
    auth/
    household/
    category/
    shopping_list/
    market/
    product/
    purchase_history/    # inclui o motor de descontos (domain/discount_engine.dart)
    shopping_session/
    photo_capture/       # OCR (ScanPage, TextRecognitionService, OcrLabelParser)
    reports/
    notifications/
    settings/
  app.dart         # widget raiz (MaterialApp + tema + roteamento)
  main.dart        # bootstrap (Firebase.initializeApp + cache offline + ProviderScope)
firebase/          # firestore.rules, firestore.indexes.json, storage.rules
docs/              # schema do Firestore, convenção de arquitetura, pontos de extensão futuros
```

Convenção de cada feature (Clean Architecture): ver [docs/architecture.md](docs/architecture.md).

## Testes

`flutter test` cobre motor de descontos, todos os repositórios (via `fake_cloud_firestore` /
`firebase_auth_mocks`), analytics de produto/mercado/relatórios, o parser de OCR, e alguns fluxos
de widget (login, criar/entrar em household, checklist da lista de compras). CI roda
`flutter analyze` + `flutter test` a cada push/PR (`.github/workflows/ci.yml`).
