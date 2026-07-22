# NickMarket — Schema do Firestore

Convenção geral: quase tudo vive **dentro de um household** (`households/{householdId}/...`),
porque o produto inteiro gira em torno de "a família X e o histórico de preços dela". Isso também
torna o isolamento por household trivial nas Security Rules (basta checar o membership do household
pai — nenhuma coleção top-level de dados sensíveis precisa de regra própria).

Tipos usados: `string`, `number`, `boolean`, `timestamp`, `array<T>`, `map<K,V>`, `ref` (DocumentReference
ou apenas o id como string — optamos por **string** em todo lugar para simplificar client code e regras).

---

## `users/{uid}`
Perfil da pessoa, dados que **não** dependem de household (uma pessoa pode pertencer a mais de um).

| campo | tipo | notas |
|---|---|---|
| displayName | string | |
| email | string | |
| photoUrl | string? | |
| householdIds | array\<string> | households dos quais é membro |
| activeHouseholdId | string | último household selecionado no app |
| fcmTokens | array\<string> | para push notifications |
| createdAt / updatedAt | timestamp | |

### `users/{uid}/settings/preferences` (doc único)
| campo | tipo | notas |
|---|---|---|
| themeMode | string | `light` \| `dark` \| `system` |
| language | string | `pt-BR` (preparado para multilíngue futuro) |
| priceAlertsEnabled | boolean | notificação de novo mínimo/alta de preço |
| offlineSyncEnabled | boolean | |

### `users/{uid}/notifications/{notificationId}`
| campo | tipo | notas |
|---|---|---|
| type | string | `price_min` \| `price_spike` \| `list_updated` \| `member_joined` \| `session_completed` |
| title / body | string | |
| householdId | string | |
| relatedProductId / relatedListId | string? | conforme o `type` |
| read | boolean | |
| createdAt | timestamp | |

Índice: `read ASC, createdAt DESC`.

---

## `households/{householdId}`
| campo | tipo | notas |
|---|---|---|
| name | string | ex. "Casa Almeida" |
| ownerId | string | uid do criador/admin principal |
| memberIds | array\<string> | **fonte de verdade** para as Security Rules |
| members | map\<uid, {displayName, photoUrl, role, joinedAt}> | denormalizado, evita ler `users/*` de outros membros (que são privados) |
| inviteCode | string | código curto, único, para entrar via convite |
| createdAt / updatedAt | timestamp | |

Regra de negócio: toda subcoleção abaixo só é acessível por quem está em `memberIds`.

### `households/{householdId}/markets/{marketId}`
Mercados são **cadastrados pelo próprio household** (nunca uma base externa).

| campo | tipo | notas |
|---|---|---|
| name | string | |
| address | string? | |
| createdAt | timestamp | |
| createdBy | string (uid) | |

Estatísticas (visitas, ticket médio, economia média, produtos cadastrados) **não são armazenadas**
aqui — são calculadas sob demanda com Firestore aggregation queries (`count()`, `average()`, `sum()`)
sobre `purchaseHistory`/`shoppingSessions` filtradas por `marketId`. Isso evita precisar de Cloud
Functions para manter contadores consistentes enquanto o projeto está no plano Spark.

### `households/{householdId}/categories/{categoryId}`
Seed de categorias-padrão é criado no client ao criar o household (não é dado global do app).

| campo | tipo | notas |
|---|---|---|
| name | string | |
| icon | string | nome do ícone Material Symbols |
| color | string | hex, para os chips |
| order | number | ordenação na UI |

### `households/{householdId}/products/{productId}`
O catálogo de produtos **do household** (nunca compartilhado entre households, nunca de base externa).

| campo | tipo | notas |
|---|---|---|
| name | string | nome de exibição |
| normalizedName | string | lowercase, sem acento — busca/dedup |
| category | string (categoryId) | |
| unit | string | `kg` \| `L` \| `un` |
| photoUrl | string? | |
| favorite | boolean | |
| createdAt / createdBy | timestamp / string | |
| **stats.minPrice** | number? | menor preço já pago (qualquer mercado) |
| **stats.maxPrice** | number? | maior preço já pago |
| **stats.avgPrice** | number? | média simples de `purchaseHistory.effectivePricePerUnit` |
| **stats.lastPrice** | number? | |
| **stats.lastPurchaseAt** | timestamp? | |
| **stats.lastMarketId** | string? | |
| **stats.cheapestMarketId** | string? | |
| **stats.mostExpensiveMarketId** | string? | |
| **stats.purchaseCount** | number | |
| **stats.trend30d** | number? | % de variação nos últimos 30 dias |

Os campos `stats.*` são **denormalizados e escritos pelo client** (em batch, junto com a criação do
doc em `purchaseHistory`), já que não há Cloud Function fazendo isso no servidor no plano Spark.
É uma dívida técnica aceita nesta fase — ver nota de arquitetura abaixo.

Índice: `favorite ASC, name ASC` (lista de favoritos ordenada).

### `households/{householdId}/favorites/{productId}`
Coleção dedicada (em vez de só o campo `favorite` acima) para casar com o modelo de dados pedido
no briefing e permitir metadados próprios do favorito.

| campo | tipo | notas |
|---|---|---|
| productId | string | redundante com o id do doc, mantido por conveniência de query |
| addedBy | string (uid) | |
| addedAt | timestamp | |

### `households/{householdId}/shoppingLists/{listId}`
| campo | tipo | notas |
|---|---|---|
| name | string | |
| createdBy | string (uid) | |
| archived | boolean | |
| completedAt | timestamp? | |
| createdAt / updatedAt | timestamp | |

#### `households/{householdId}/shoppingLists/{listId}/items/{itemId}`  — **regra crítica #3**
| campo | tipo | notas |
|---|---|---|
| productId | string? | link para `products/{productId}`, se já existir |
| name | string | nome livre (permite item novo sem produto cadastrado ainda) |
| quantity | number | |
| unit | string | `kg` \| `L` \| `un` |
| category | string (categoryId) | |
| priority | string | `high` \| `normal` |
| note | string? | |
| order | number | índice fracionário para drag-and-drop |
| addedBy | string (uid) | |
| **purchased** | boolean | default `false` |
| **registeredPrice** | number? | **obrigatório e > 0 quando `purchased == true`** — validado em Security Rules, não só no client |
| purchasedAt | timestamp? | |
| purchasedBy | string (uid)? | |
| sessionId | string? | sessão de compra em que foi registrado |
| purchaseHistoryId | string? | ponteiro pro doc criado em `purchaseHistory` |
| createdAt / updatedAt | timestamp | |

**Comportamento de desmarcar (decisão de produto, documentada por pedido do briefing):**
ao desmarcar um item, o client limpa `purchased`, `registeredPrice`, `purchasedAt`, `purchasedBy` e
`purchaseHistoryId` — o item volta a ser "pendente" na lista, exatamente como no protótipo (o campo
`registeredPrice` é apagado do *item da lista*). O documento em `purchaseHistory` **não é apagado**:
ele já é um registro histórico permanente e é a fonte dos relatórios/preço médio — desfazer um check
na lista é sobre a lista, não sobre reescrever o histórico de preços da família.

Índice: `purchased ASC, priority DESC, order ASC`.

### `households/{householdId}/shoppingSessions/{sessionId}`
Uma "ida ao mercado".

| campo | tipo | notas |
|---|---|---|
| marketId | string | |
| listId | string? | lista sendo executada, se houver |
| participantIds | array\<string> | uids presentes |
| status | string | `active` \| `completed` |
| startedAt | timestamp | |
| endedAt | timestamp? | |
| **totalSpent** | number | soma denormalizada de `purchaseHistory.finalPrice` da sessão |
| **totalSaved** | number | soma denormalizada de `purchaseHistory.savingsAmount` |
| itemCount | number | |

Índice: `status ASC, startedAt DESC`.

### `households/{householdId}/purchaseHistory/{purchaseId}`
**A fonte de verdade de todo o histórico de preços.** Nunca é editada após criada (append-only) —
correções viram um novo registro, não um `update`.

| campo | tipo | notas |
|---|---|---|
| productId | string | |
| productName | string | snapshot do nome no momento da compra |
| marketId | string | |
| marketName | string | snapshot |
| sessionId | string? | |
| listItemId | string? | |
| originalPrice | number | preço de tabela, sem desconto |
| quantity | number | |
| unit | string | `kg` \| `L` \| `un` |
| discountType | string | `none` \| `percentage` \| `fixed` \| `club` \| `coupon` \| `cashback` \| `buyXgetY` \| `multiple` |
| discounts | array\<map> | `{type, value, description}` — suporta múltiplos descontos simultâneos |
| finalPrice | number | preço já com todos os descontos aplicados |
| effectivePricePerUnit | number | `finalPrice / quantity`, normalizado por kg/L/un — base de toda comparação |
| savingsAmount | number | `originalPrice*quantity - finalPrice` |
| source | string | `manual` \| `photo_capture` |
| purchasedAt | timestamp | |
| purchasedBy | string (uid) | |
| createdAt | timestamp | |

Índices: `productId ASC, purchasedAt DESC` (timeline do produto) · `marketId ASC, purchasedAt DESC`
(dashboard do mercado).

---

## Nota de arquitetura: agregados sem Cloud Functions

Como o projeto começa no plano **Spark** (sem Cloud Functions), duas estratégias cobrem os
agregados que o app precisa, sem servidor:

1. **Firestore aggregation queries** (`count()`, `sum()`, `average()`) — rodam no servidor do
   Firestore mesmo sem Functions, cobrem a maioria dos dashboards (visitas por mercado, ticket
   médio, gasto mensal) calculados sob demanda.
2. **Denormalização escrita pelo client em batch/transação** (`products.stats.*`,
   `shoppingSessions.totalSpent/totalSaved`) para os poucos casos onde precisamos do valor já
   pronto sem uma query agregada a cada tela (ex.: badge de "mínimo histórico" na home).

Se/quando o projeto migrar para o plano Blaze, o plano é mover a denormalização do client para
Cloud Functions (`onCreate` em `purchaseHistory`), sem mudar o formato dos documentos — só troca
*quem* escreve `stats.*`. O Repository Pattern já isola essa lógica numa camada (`PurchaseRepository`)
para essa migração ser só uma troca de implementação, não um refactor de features.

## Lições aprendidas: Security Rules só aparecem com Firestore de verdade

Os testes automatizados usam `fake_cloud_firestore`, que **não aplica Security Rules** — por isso
dois bugs só apareceram ao testar contra o projeto Firebase real (nunca em CI):

1. **Criar household com `WriteBatch`**: a escrita do household e do documento de
   `invites/{code}` estavam no mesmo `batch()`. A regra de `invites` exige que o household já
   exista e tenha o usuário como membro (`isHouseholdMember`) — mas, dentro de um mesmo batch, cada
   escrita é avaliada contra o estado do banco *antes* do commit, então o household "ainda não
   existia" na hora de validar o invite. Corrigido em
   [`HouseholdRepositoryImpl.createHousehold`](../lib/features/household/data/repositories/household_repository_impl.dart):
   duas escritas sequenciais (`await`, não `batch()`) em vez de uma atômica.
2. **Listar households do usuário (`allow read` em `households/{householdId}`)**: a regra usava a
   função `isHouseholdMember(householdId)`, que faz um `get()` no próprio documento. Isso funciona
   para ler um documento específico, mas o Firestore nega permissão quando a mesma regra é avaliada
   para uma **query/list** (ex.: `.where('memberIds', arrayContains: uid)`). A correção foi trocar
   para `resource.data.memberIds` direto (sem `get()`) nessa regra específica — funciona igual para
   `get` e `list`. Ver [firebase/firestore.rules](../firebase/firestore.rules).

Ao escrever uma regra nova que dependa de `get()`/`exists()`, sempre testar o caminho de **lista**
(não só leitura de um doc por id) contra o Firestore real antes de considerar pronto.
