# Pontos de extensão para módulos futuros

Este documento existe pra Fase 8 do roteiro: **preparar**, não implementar. Para cada módulo
futuro listado no briefing original, descrevo onde ele se encaixaria na arquitetura atual (Clean
Architecture feature-based, ver [architecture.md](architecture.md)) e o que ele tocaria — sem
escrever o código da feature em si.

A estrutura feature-based em si já é o principal ponto de extensão: qualquer módulo novo vira uma
pasta `lib/features/<nome>/` com `domain/data/presentation`, sem precisar mexer nas features
existentes. Os pontos abaixo são específicos de cada módulo, além dessa regra geral.

## Despensa (pantry)

- Nova feature `lib/features/pantry/` com sua própria coleção `households/{id}/pantryItems`.
- Referencia `Product` (por `productId`) em vez de duplicar nome/categoria — o catálogo de produtos
  da Fase 3 já é a fonte de verdade do "o que é" um item; a despensa só adiciona "quanto tem em casa
  agora" e "onde guarda".
- Gancho natural: ao concluir uma sessão de compras (`ShoppingSessionPage`), oferecer "adicionar à
  despensa" pros itens registrados — não implementado agora, mas o dado (`PurchaseRecord.productId`
  + `quantity`) já existe pra isso.

## Planejamento de refeições / receitas

- Duas features novas (`meal_planning`, `recipes`), cada uma com sua coleção.
- Receita referencia produtos por `productId` (mesma lógica da despensa) pra permitir, no futuro,
  "gerar lista de compras a partir de uma receita" — que viraria só mais um jeito de popular
  `ShoppingListRepository.addItem` em lote, sem mudar o repositório de listas em nada.

## Validade (expiry)

- Campo natural em `pantryItems` (não em `Product` — validade é por unidade física comprada, não
  do produto em geral). `PurchaseRecord` já tem `purchasedAt`; a despensa calcularia
  `purchasedAt + shelfLifeDays` quando existir essa informação.
- Notificação de validade próxima seguiria o mesmo padrão client-side sem Cloud Functions da Fase 6
  (`NotificationRepository.notifyUsers`), dessa vez disparada por uma checagem periódica no client
  (ex.: ao abrir o app) em vez de reagir a uma ação do usuário.

## Metas de orçamento (budget goals)

- Encaixa em `lib/features/reports/` — é literalmente "`ReportsAnalytics.totalSpentThisMonth`
  comparado a um limite guardado nas configurações do household". Não precisa de coleção nova:
  um campo `monthlyBudget` no doc do household (ou em `users/{uid}/settings/preferences`, se a meta
  for por pessoa) resolveria.
- A tela de relatórios (`ReportsPage`) já tem o valor gasto no mês pronto — só falta o "vs meta"
  quando essa configuração existir.

## Exportação CSV / Excel / PDF

- `SettingsPage` já tem os botões "Exportar CSV" / "Exportar PDF" como placeholder (mostram um
  snackbar "chega numa fase futura"). Quando for implementar: uma `ExportRepository` em
  `lib/features/settings/` (ou um `export` próprio) que recebe `List<PurchaseRecord>` +
  `List<ShoppingSession>` já carregados pelos providers de `reports`/`purchase_history` e serializa
  — nenhuma mudança no schema é necessária, é só uma camada de apresentação dos dados que já
  existem.

## Multilíngue

- `SettingsPage` já mostra "Idioma: Português (BR)" como texto estático — é o lugar onde entraria
  um seletor de verdade.
- Preparar de verdade significa adotar `flutter_localizations` + arquivos `.arb`
  (`lib/l10n/intl_pt.arb`, `intl_en.arb`) e trocar os textos hardcoded do app pelas chaves geradas.
  Isso é um trabalho transversal (toca toda tela existente) — decidimos não começar agora pra não
  fazer uma tradução parcial/inconsistente; melhor migrar tela por tela quando o idioma adicional
  for realmente necessário.
- O único ponto que já é "seguro" preparar sem tocar em todas as telas: os valores monetários e de
  data já passam por `toStringAsFixed`/formatação centralizada o suficiente (não há `NumberFormat`
  de locale ainda) para que trocar pra `intl`'s `NumberFormat.currency(locale: ...)` no futuro seja
  uma troca localizada, não uma reescrita.

## O que NÃO fazer ao adicionar esses módulos

- Não adicionar campos "só por via das dúvidas" nas entidades existentes (`Product`, `PurchaseRecord`
  etc.) antes de uma feature realmente precisar deles — é exatamente o oposto do que este documento
  pede: preparar o *caminho*, não os *dados* antes da hora.
- Não quebrar o isolamento por household das Security Rules — qualquer coleção nova precisa da
  mesma função `isHouseholdMember(householdId)` já usada por todas as outras.
