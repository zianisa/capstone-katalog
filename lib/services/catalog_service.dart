import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/product_item.dart';

class CatalogService {
  static List<ProductItem> cachedProducts = [];
  static List<String> availableCategories = ['Semua'];
  static bool isFromApi = false;

  static Future<List<ProductItem>> fetchProducts({
    bool forceRefresh = false,
  }) async {
    if (cachedProducts.isNotEmpty && !forceRefresh) {
      return cachedProducts;
    }

    try {
      final res = await http
          .get(Uri.parse('https://fakestoreapi.com/products'))
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final list = jsonDecode(res.body) as List<dynamic>;
        final items = list
            .map((e) => ProductItem.fromApiJson(e as Map<String, dynamic>))
            .toList();

        if (items.isNotEmpty) {
          cachedProducts = items;
          isFromApi = true;
          _rebuildCategories(items);
          return cachedProducts;
        }
      }
    } catch (_) {
      // Fallback ke data cadangan bila offline / timeout
    }

    cachedProducts = List<ProductItem>.from(fallbackProducts);
    isFromApi = false;
    _rebuildCategories(cachedProducts);
    return cachedProducts;
  }

  static void _rebuildCategories(List<ProductItem> items) {
    final set = <String>{'Semua'};
    for (final item in items) {
      if (item.category.trim().isNotEmpty) {
        set.add(item.category);
      }
    }
    availableCategories = set.toList();
  }

  static final List<ProductItem> fallbackProducts = [
    ProductItem(
      id: 1,
      title: 'Fjallraven - Foldsack No. 1 Backpack',
      price: 1642500,
      category: 'Pakaian Pria',
      image: 'https://fakestoreapi.com/img/81fPKd-2AYL._AC_SL1500_.jpg',
      description:
          'Tas ransel harian untuk laptop 15 inci dan aktivitas luar ruang.',
      seller: 'Fallback Lokal',
      rating: 3.9,
      sold: 120,
      badge: 'Lokal',
    ),
    ProductItem(
      id: 2,
      title: 'Mens Casual Premium Slim Fit T-Shirts',
      price: 334500,
      category: 'Pakaian Pria',
      image: 'https://fakestoreapi.com/img/71-3HjGNDUL._AC_SY879._SX._UX._SY._UY_.jpg',
      description: 'Kaos lengan panjang bahan katun nyaman dipakai harian.',
      seller: 'Fallback Lokal',
      rating: 4.1,
      sold: 259,
      badge: 'Lokal',
    ),
    ProductItem(
      id: 3,
      title: 'John Hardy Women Legends Naga Bracelet',
      price: 10425000,
      category: 'Perhiasan',
      image: 'https://fakestoreapi.com/img/71pWzhdJNwL._AC_UL640_QL65_ML3_.jpg',
      description: 'Gelang koleksi edisi khusus dengan detail ukiran.',
      seller: 'Fallback Lokal',
      rating: 4.6,
      sold: 400,
      badge: 'Lokal',
    ),
    ProductItem(
      id: 4,
      title: 'WD 2TB Elements Portable External Hard Drive',
      price: 960000,
      category: 'Elektronik',
      image: 'https://fakestoreapi.com/img/61IBBVJvSDL._AC_SY879_.jpg',
      description: 'Penyimpanan eksternal USB 3.0 untuk backup data.',
      seller: 'Fallback Lokal',
      rating: 4.8,
      sold: 203,
      badge: 'Lokal',
    ),
  ];
}
