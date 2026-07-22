import 'package:fake_cloud_firestore/fake_cloud_firestore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nickmarket/features/notifications/data/repositories/notification_repository_impl.dart';
import 'package:nickmarket/features/product/data/repositories/product_repository_impl.dart';
import 'package:nickmarket/features/purchase_history/data/repositories/purchase_history_repository_impl.dart';
import 'package:nickmarket/features/purchase_history/domain/discount.dart';
import 'package:nickmarket/features/shopping_list/data/repositories/shopping_list_repository_impl.dart';
import 'package:nickmarket/features/shopping_list/domain/entities/shopping_item.dart';
import 'package:nickmarket/features/shopping_session/data/repositories/shopping_session_repository_impl.dart';
import 'package:nickmarket/features/shopping_session/domain/usecases/register_purchase_usecase.dart';

void main() {
  group('RegisterPurchaseUseCase', () {
    late FakeFirebaseFirestore firestore;
    late ProductRepositoryImpl productRepository;
    late PurchaseHistoryRepositoryImpl purchaseHistoryRepository;
    late ShoppingSessionRepositoryImpl sessionRepository;
    late ShoppingListRepositoryImpl shoppingListRepository;
    late NotificationRepositoryImpl notificationRepository;
    late RegisterPurchaseUseCase useCase;
    const householdId = 'casa-almeida';

    setUp(() {
      firestore = FakeFirebaseFirestore();
      productRepository = ProductRepositoryImpl(firestore);
      purchaseHistoryRepository = PurchaseHistoryRepositoryImpl(firestore);
      sessionRepository = ShoppingSessionRepositoryImpl(firestore);
      shoppingListRepository = ShoppingListRepositoryImpl(firestore);
      notificationRepository = NotificationRepositoryImpl(firestore);
      useCase = RegisterPurchaseUseCase(
        productRepository: productRepository,
        purchaseHistoryRepository: purchaseHistoryRepository,
        sessionRepository: sessionRepository,
        shoppingListRepository: shoppingListRepository,
        notificationRepository: notificationRepository,
      );
    });

    test('registra a compra, atualiza produto/sessão e marca o item da lista como comprado', () async {
      final sessionResult = await sessionRepository.startSession(
        householdId,
        marketId: 'extra-id',
        marketName: 'Extra',
      );
      final session = sessionResult.when(ok: (s) => s, err: (_) => throw StateError('esperava Ok'));

      final listResult = await shoppingListRepository.createList(
        householdId,
        name: 'Compra da semana',
        createdBy: 'nick-uid',
      );
      final list = listResult.when(ok: (l) => l, err: (_) => throw StateError('esperava Ok'));
      await shoppingListRepository.addItem(
        householdId,
        list.id,
        name: 'Leite Integral',
        quantity: 4,
        unit: 'un',
        priority: ItemPriority.normal,
        addedBy: 'nick-uid',
      );
      final item = (await shoppingListRepository.watchItems(householdId, list.id).first).single;

      final result = await useCase.call(
        householdId,
        sessionId: session.id,
        productName: 'Leite Integral',
        marketId: 'extra-id',
        marketName: 'Extra',
        originalPrice: 5.49,
        quantity: 4,
        unit: 'un',
        purchasedBy: 'nick-uid',
        discounts: const [Discount.percentage(value: 15)],
        shoppingListId: list.id,
        listItemId: item.id,
      );

      expect(result.isOk, isTrue);
      final record = result.when(ok: (r) => r, err: (_) => throw StateError('esperava Ok'));
      expect(record.effectivePricePerUnit, closeTo(4.67, 0.01));

      // Regra crítica #3, agora pelo caminho da sessão: o item só está
      // marcado como comprado porque veio com um registeredPrice junto.
      final updatedItem = (await shoppingListRepository.watchItems(householdId, list.id).first).single;
      expect(updatedItem.purchased, isTrue);
      expect(updatedItem.registeredPrice, closeTo(4.67, 0.01));

      final product = (await productRepository.watchProduct(householdId, record.productId).first)!;
      expect(product.stats.purchaseCount, 1);
      expect(product.stats.lastPrice, closeTo(4.67, 0.01));

      final updatedSession = await sessionRepository.watchActiveSession(householdId).first;
      expect(updatedSession!.itemCount, 1);
      expect(updatedSession.totalSpent, closeTo(record.finalPrice, 0.01));
    });

    test('notifica os membros do household quando o preço bate um novo mínimo histórico', () async {
      final sessionResult = await sessionRepository.startSession(
        householdId,
        marketId: 'extra-id',
        marketName: 'Extra',
      );
      final session = sessionResult.when(ok: (s) => s, err: (_) => throw StateError('esperava Ok'));

      // Primeira compra estabelece um preço-base de R$ 12.
      await useCase.call(
        householdId,
        sessionId: session.id,
        productName: 'Café Melitta 500g',
        marketId: 'extra-id',
        marketName: 'Extra',
        originalPrice: 12,
        quantity: 1,
        unit: 'un',
        purchasedBy: 'nick-uid',
        householdMemberIds: ['nick-uid', 'marina-uid'],
      );

      // Segunda compra, bem mais barata: deve gerar notificação de mínimo.
      await useCase.call(
        householdId,
        sessionId: session.id,
        productName: 'Café Melitta 500g',
        marketId: 'extra-id',
        marketName: 'Extra',
        originalPrice: 8,
        quantity: 1,
        unit: 'un',
        purchasedBy: 'nick-uid',
        householdMemberIds: ['nick-uid', 'marina-uid'],
      );

      final marinaNotifications = await notificationRepository.watchNotifications('marina-uid').first;
      expect(marinaNotifications, hasLength(1));
      expect(marinaNotifications.single.title, 'Novo preço mínimo!');
    });
  });
}
