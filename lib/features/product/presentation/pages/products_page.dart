import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/product_providers.dart';
import 'product_detail_page.dart';

class ProductsPage extends ConsumerWidget {
  const ProductsPage({super.key, required this.householdId});

  final String householdId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final productsAsync = ref.watch(householdProductsProvider(householdId));

    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      body: productsAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) => Center(child: Text('Erro ao carregar produtos: $error')),
        data: (products) {
          if (products.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Nenhum produto registrado ainda — registre uma compra numa sessão de mercado.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            );
          }
          return ListView.builder(
            padding: const EdgeInsets.all(16),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];
              return Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(product.name),
                  subtitle: product.stats.lastPrice == null
                      ? const Text('Sem histórico de preço ainda')
                      : Text('Última compra: R\$ ${product.stats.lastPrice!.toStringAsFixed(2)}'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(householdId: householdId, product: product),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
