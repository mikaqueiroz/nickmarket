import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/entities/product.dart';
import '../providers/product_providers.dart';
import 'product_detail_page.dart';

const _pageSize = 20;

/// Paginada (sem tempo real) — o catálogo de produtos de um household só
/// cresce, então uma tela que carrega tudo de uma vez não escala bem.
class ProductsPage extends ConsumerStatefulWidget {
  const ProductsPage({super.key, required this.householdId});

  final String householdId;

  @override
  ConsumerState<ProductsPage> createState() => _ProductsPageState();
}

class _ProductsPageState extends ConsumerState<ProductsPage> {
  final List<Product> _products = [];
  bool _isLoading = true;
  bool _isLoadingMore = false;
  bool _hasMore = true;

  @override
  void initState() {
    super.initState();
    _loadFirstPage();
  }

  Future<void> _loadFirstPage() async {
    final page = await ref
        .read(productRepositoryProvider)
        .fetchProductsPage(widget.householdId, limit: _pageSize);
    if (!mounted) return;
    setState(() {
      _products.addAll(page);
      _isLoading = false;
      _hasMore = page.length == _pageSize;
    });
  }

  Future<void> _loadMore() async {
    if (_isLoadingMore || !_hasMore) return;
    setState(() => _isLoadingMore = true);
    final page = await ref
        .read(productRepositoryProvider)
        .fetchProductsPage(widget.householdId, limit: _pageSize, startAfterName: _products.last.name);
    if (!mounted) return;
    setState(() {
      _products.addAll(page);
      _isLoadingMore = false;
      _hasMore = page.length == _pageSize;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Produtos')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _products.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Nenhum produto registrado ainda — registre uma compra numa sessão de mercado.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _products.length + (_hasMore ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _products.length) {
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    child: Center(
                      child: _isLoadingMore
                          ? const CircularProgressIndicator()
                          : TextButton(onPressed: _loadMore, child: const Text('Carregar mais')),
                    ),
                  );
                }
                final product = _products[index];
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
                        builder: (_) => ProductDetailPage(householdId: widget.householdId, product: product),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}
