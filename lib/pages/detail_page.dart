import 'package:flutter/material.dart';

import '../models/product_item.dart';
import '../services/cart_service.dart';

class DetailPage extends StatefulWidget {
  final ProductItem item;
  const DetailPage({super.key, required this.item});

  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  String _formatRupiah(double value) {
    final intVal = value.round().toString();
    final chars = intVal.split('').reversed.toList();
    final buf = StringBuffer();
    for (int i = 0; i < chars.length; i++) {
      if (i > 0 && i % 3 == 0) buf.write('.');
      buf.write(chars[i]);
    }
    return 'Rp ${buf.toString().split('').reversed.join()}';
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F6),
      appBar: AppBar(
        title: Text(item.title),
        backgroundColor: const Color(0xFFF3F7F6),
        actions: [
          Badge(
            isLabelVisible: CartService.totalQuantity > 0,
            label: Text('${CartService.totalQuantity}'),
            child: IconButton(
              tooltip: 'Keranjang',
              icon: const Icon(Icons.shopping_cart_outlined),
              onPressed: () async {
                await Navigator.pushNamed(context, '/cart');
                if (mounted) setState(() {});
              },
            ),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 720),
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: Container(
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    height: 240,
                    width: double.infinity,
                    child: item.image.trim().isNotEmpty
                        ? Image.network(
                            item.image,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: const Color(0xFFCCFBF1),
                              child: const Icon(
                                Icons.image_not_supported_outlined,
                                size: 48,
                                color: Color(0xFF0F766E),
                              ),
                            ),
                          )
                        : Container(
                            color: const Color(0xFFCCFBF1),
                            child: const Icon(
                              Icons.storefront_rounded,
                              size: 56,
                              color: Color(0xFF0F766E),
                            ),
                          ),
                  ),
                  Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Chip(
                              label: Text(item.category),
                              backgroundColor: const Color(0xFFCCFBF1),
                              side: BorderSide.none,
                            ),
                            const Spacer(),
                            const Icon(
                              Icons.star_rounded,
                              color: Color(0xFFF59E0B),
                              size: 20,
                            ),
                            const SizedBox(width: 4),
                            Text(
                              '${item.rating} (${item.sold} terjual)',
                              style: const TextStyle(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          item.title,
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Toko: ${item.seller}',
                          style: const TextStyle(color: Color(0xFF64748B)),
                        ),
                        const SizedBox(height: 10),
                        Text(
                          _formatRupiah(item.price),
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(
                                color: const Color(0xFF0F766E),
                                fontWeight: FontWeight.w800,
                              ),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          item.description,
                          style: const TextStyle(height: 1.5),
                        ),
                        const SizedBox(height: 20),
                        Wrap(
                          spacing: 10,
                          runSpacing: 10,
                          children: [
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFEA580C),
                              ),
                              onPressed: () {
                                CartService.addItem(item);
                                setState(() {});
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      '${item.title} masuk ke keranjang',
                                    ),
                                    action: SnackBarAction(
                                      label: 'Lihat',
                                      onPressed: () async {
                                        await Navigator.pushNamed(
                                          context,
                                          '/cart',
                                        );
                                        if (mounted) setState(() {});
                                      },
                                    ),
                                  ),
                                );
                              },
                              icon: const Icon(Icons.add_shopping_cart_rounded),
                              label: const Text('Tambah ke Keranjang'),
                            ),
                            FilledButton.icon(
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFF0F766E),
                              ),
                              onPressed: () {
                                setState(() {
                                  item.isFavorite = !item.isFavorite;
                                });
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                      item.isFavorite
                                          ? 'Tersimpan ke daftar favorit'
                                          : 'Dihapus dari daftar favorit',
                                    ),
                                  ),
                                );
                              },
                              icon: Icon(
                                item.isFavorite
                                    ? Icons.bookmark_remove_rounded
                                    : Icons.bookmark_add_rounded,
                              ),
                              label: Text(
                                item.isFavorite
                                    ? 'Hapus Favorit'
                                    : 'Simpan Favorit',
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
