import 'package:flutter/material.dart';

import '../models/product_item.dart';
import '../services/catalog_service.dart';
import '../widgets/product_card.dart';

class FavoritesPage extends StatefulWidget {
  const FavoritesPage({super.key});

  @override
  State<FavoritesPage> createState() => _FavoritesPageState();
}

class _FavoritesPageState extends State<FavoritesPage> {
  List<ProductItem> get _sourceItems {
    if (CatalogService.cachedProducts.isNotEmpty) {
      return CatalogService.cachedProducts;
    }
    return CatalogService.fallbackProducts;
  }

  @override
  Widget build(BuildContext context) {
    final saved = _sourceItems.where((e) => e.isFavorite).toList();

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F6),
      appBar: AppBar(
        title: const Text('Daftar Tersimpan'),
        backgroundColor: const Color(0xFFF3F7F6),
        surfaceTintColor: Colors.transparent,
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 980),
          child: saved.isEmpty
              ? const Center(child: Text('Belum ada item tersimpan.'))
              : ListView.separated(
                  padding: const EdgeInsets.all(16),
                  itemCount: saved.length,
                  separatorBuilder: (_, __) => const SizedBox(height: 10),
                  itemBuilder: (context, i) {
                    final item = saved[i];
                    return ProductCard(
                      item: item,
                      onTap: () async {
                        await Navigator.pushNamed(
                          context,
                          '/detail',
                          arguments: item,
                        );
                        if (mounted) setState(() {});
                      },
                      onToggleFavorite: () {
                        setState(() {
                          item.isFavorite = !item.isFavorite;
                        });
                      },
                    );
                  },
                ),
        ),
      ),
    );
  }
}
