import 'package:flutter/material.dart';

import '../models/product_item.dart';
import '../services/auth_service.dart';
import '../services/cart_service.dart';
import '../services/catalog_service.dart';
import '../widgets/product_card.dart';

class _PromoBanner {
  final String tag;
  final String title;
  final String subtitle;
  final IconData icon;
  final List<Color> gradient;

  const _PromoBanner({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.gradient,
  });
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  final _searchController = TextEditingController();
  final _bannerController = PageController();

  List<ProductItem> _allProducts = [];
  List<String> _categories = ['Semua'];
  bool _isLoading = true;
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
  String _sortBy = 'populer';
  int _activeBanner = 0;

  static const List<_PromoBanner> _banners = [
    _PromoBanner(
      tag: 'PILIHAN KATALOG',
      title: 'Jelajahi Produk Pilihan',
      subtitle: 'Kategori, harga, dan stok tersusun rapi dalam satu halaman.',
      icon: Icons.storefront_rounded,
      gradient: [Color(0xFF0F766E), Color(0xFF14B8A6)],
    ),
    _PromoBanner(
      tag: 'BELANJA PRAKTIS',
      title: 'Simpan Favorit & Atur Keranjang',
      subtitle: 'Pilih jumlah item, metode bayar, lalu simulasi checkout.',
      icon: Icons.shopping_cart_checkout_rounded,
      gradient: [Color(0xFFEA580C), Color(0xFFF59E0B)],
    ),
    _PromoBanner(
      tag: 'FILTER & URUTKAN',
      title: 'Cari Produk Lebih Cepat',
      subtitle: 'Saring berdasarkan kategori atau urutkan harga dan rating.',
      icon: Icons.tune_rounded,
      gradient: [Color(0xFF4338CA), Color(0xFF0D9488)],
    ),
  ];

  @override
  void initState() {
    super.initState();
    _loadProducts();
  }

  Future<void> _loadProducts({bool forceRefresh = false}) async {
    setState(() => _isLoading = true);
    final items = await CatalogService.fetchProducts(
      forceRefresh: forceRefresh,
    );
    if (!mounted) return;
    final cats = List<String>.from(CatalogService.availableCategories);
    setState(() {
      _allProducts = items;
      _categories = cats.isEmpty ? ['Semua'] : cats;
      if (!_categories.contains(_selectedCategory)) {
        _selectedCategory = 'Semua';
      }
      _isLoading = false;
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _bannerController.dispose();
    super.dispose();
  }

  IconData _categoryIcon(String label) {
    switch (label) {
      case 'Semua':
        return Icons.grid_view_rounded;
      case 'Pakaian Pria':
      case 'Pakaian Wanita':
        return Icons.checkroom_rounded;
      case 'Perhiasan':
        return Icons.diamond_outlined;
      case 'Elektronik':
        return Icons.devices_other_rounded;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  List<ProductItem> get _filteredItems {
    final result = _allProducts.where((item) {
      final matchesCategory =
          _selectedCategory == 'Semua' || item.category == _selectedCategory;
      final q = _searchQuery.trim().toLowerCase();
      final matchesQuery =
          q.isEmpty ||
          item.title.toLowerCase().contains(q) ||
          item.category.toLowerCase().contains(q) ||
          item.seller.toLowerCase().contains(q);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sortBy) {
      case 'termurah':
        result.sort((a, b) => a.price.compareTo(b.price));
        break;
      case 'termahal':
        result.sort((a, b) => b.price.compareTo(a.price));
        break;
      case 'rating':
        result.sort((a, b) => b.rating.compareTo(a.rating));
        break;
      case 'populer':
      default:
        result.sort((a, b) => b.sold.compareTo(a.sold));
        break;
    }
    return result;
  }

  String get _sortLabel {
    switch (_sortBy) {
      case 'termurah':
        return 'Termurah';
      case 'termahal':
        return 'Termahal';
      case 'rating':
        return 'Rating';
      default:
        return 'Terlaris';
    }
  }

  void _openAccountSheet(int totalProducts, int savedCount) {
    final email = AuthService.currentUserEmail ?? 'Pengguna Katalog';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const CircleAvatar(
                  radius: 24,
                  backgroundColor: Color(0xFFCCFBF1),
                  child: Icon(
                    Icons.person_rounded,
                    color: Color(0xFF0F766E),
                    size: 26,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Akun Aktif',
                        style: TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 16,
                        ),
                      ),
                      Text(
                        email,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            Row(
              children: [
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.inventory_2_rounded,
                    label: '$totalProducts Produk',
                    bg: const Color(0xFFF0FDFA),
                    fg: const Color(0xFF0F766E),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _MiniStatCard(
                    icon: Icons.bookmark_rounded,
                    label: '$savedCount Disimpan',
                    bg: const Color(0xFFFFF7ED),
                    fg: const Color(0xFFEA580C),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              height: 48,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFDC2626),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () {
                  Navigator.pop(ctx);
                  AuthService.logout();
                  Navigator.pushReplacementNamed(context, '/login');
                },
                icon: const Icon(Icons.logout_rounded),
                label: const Text('Keluar Akun'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBannerSlide(_PromoBanner banner) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 2),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          colors: banner.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    banner.tag,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  banner.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  banner.subtitle,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                    fontSize: 12.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 14),
          Container(
            width: 68,
            height: 68,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Icon(banner.icon, color: Colors.white, size: 36),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.sizeOf(context).width < 760;
    final items = _filteredItems;
    final savedCount = _allProducts.where((e) => e.isFavorite).length;
    final cartCount = CartService.totalQuantity;
    final email = AuthService.currentUserEmail;
    final categoryCount = _categories.length > 1
        ? _categories.length - 1
        : _categories.length;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F6),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF3F7F6),
        surfaceTintColor: Colors.transparent,
        automaticallyImplyLeading: false,
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF0F766E), Color(0xFFF59E0B)],
                ),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(
                Icons.storefront_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Katalog Produk',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  if (email != null)
                    Text(
                      email,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 11.5,
                        color: Color(0xFF64748B),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
        actions: isMobile
            ? [
                Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: IconButton(
                    tooltip: 'Keranjang',
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () async {
                      await Navigator.pushNamed(context, '/cart');
                      if (mounted) setState(() {});
                    },
                  ),
                ),
                Badge(
                  isLabelVisible: savedCount > 0,
                  label: Text('$savedCount'),
                  child: IconButton(
                    tooltip: 'Daftar Tersimpan',
                    icon: const Icon(Icons.bookmarks_outlined),
                    onPressed: () async {
                      await Navigator.pushNamed(context, '/favorites');
                      if (mounted) setState(() {});
                    },
                  ),
                ),
                IconButton(
                  tooltip: 'Akun',
                  onPressed: () =>
                      _openAccountSheet(_allProducts.length, savedCount),
                  icon: const Icon(Icons.account_circle_outlined),
                ),
                const SizedBox(width: 4),
              ]
            : [
                Badge(
                  isLabelVisible: cartCount > 0,
                  label: Text('$cartCount'),
                  child: IconButton(
                    tooltip: 'Keranjang',
                    icon: const Icon(Icons.shopping_cart_outlined),
                    onPressed: () async {
                      await Navigator.pushNamed(context, '/cart');
                      if (mounted) setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 4),
                Badge(
                  isLabelVisible: savedCount > 0,
                  label: Text('$savedCount'),
                  child: IconButton(
                    tooltip: 'Daftar Tersimpan',
                    icon: const Icon(Icons.bookmarks_outlined),
                    onPressed: () async {
                      await Navigator.pushNamed(context, '/favorites');
                      if (mounted) setState(() {});
                    },
                  ),
                ),
                const SizedBox(width: 4),
                IconButton(
                  tooltip: 'Keluar',
                  icon: const Icon(Icons.logout_rounded),
                  onPressed: () {
                    AuthService.logout();
                    Navigator.pushReplacementNamed(context, '/login');
                  },
                ),
                const SizedBox(width: 12),
              ],
      ),
      bottomNavigationBar: isMobile
          ? NavigationBar(
              backgroundColor: Colors.white,
              selectedIndex: 0,
              onDestinationSelected: (idx) async {
                if (idx == 1) {
                  await Navigator.pushNamed(context, '/favorites');
                  if (mounted) setState(() {});
                } else if (idx == 2) {
                  _openAccountSheet(_allProducts.length, savedCount);
                }
              },
              destinations: [
                const NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon: Icon(Icons.home_rounded),
                  label: 'Beranda',
                ),
                NavigationDestination(
                  icon: Badge(
                    isLabelVisible: savedCount > 0,
                    label: Text('$savedCount'),
                    child: const Icon(Icons.bookmarks_outlined),
                  ),
                  selectedIcon: const Icon(Icons.bookmarks_rounded),
                  label: 'Favorit',
                ),
                const NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(Icons.person_rounded),
                  label: 'Akun',
                ),
              ],
            )
          : null,
      body: _isLoading
          ? const Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  CircularProgressIndicator(color: Color(0xFF0F766E)),
                  SizedBox(height: 12),
                  Text('Memuat katalog produk...'),
                ],
              ),
            )
          : Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1180),
                child: CustomScrollView(
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 6, 16, 0),
                        child: Column(
                          children: [
                            SizedBox(
                              height: 170,
                              child: PageView.builder(
                                controller: _bannerController,
                                itemCount: _banners.length,
                                onPageChanged: (index) =>
                                    setState(() => _activeBanner = index),
                                itemBuilder: (context, index) =>
                                    _buildBannerSlide(_banners[index]),
                              ),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: List.generate(_banners.length, (i) {
                                final active = i == _activeBanner;
                                return GestureDetector(
                                  onTap: () => _bannerController.animateToPage(
                                    i,
                                    duration: const Duration(milliseconds: 280),
                                    curve: Curves.easeOut,
                                  ),
                                  child: AnimatedContainer(
                                    duration: const Duration(milliseconds: 220),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    height: 7,
                                    width: active ? 24 : 7,
                                    decoration: BoxDecoration(
                                      color: active
                                          ? const Color(0xFF0F766E)
                                          : const Color(0xFFCBD5E1),
                                      borderRadius: BorderRadius.circular(999),
                                    ),
                                  ),
                                );
                              }),
                            ),
                            const SizedBox(height: 14),
                            Row(
                              children: [
                                Expanded(
                                  child: _MiniStatCard(
                                    icon: Icons.inventory_2_rounded,
                                    label: '${_allProducts.length} Produk',
                                    bg: const Color(0xFFCCFBF1),
                                    fg: const Color(0xFF0F766E),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _MiniStatCard(
                                    icon: Icons.category_rounded,
                                    label: '$categoryCount Kategori',
                                    bg: const Color(0xFFE0E7FF),
                                    fg: const Color(0xFF3730A3),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: _MiniStatCard(
                                    icon: Icons.bookmark_rounded,
                                    label: '$savedCount Disimpan',
                                    bg: const Color(0xFFFFEDD5),
                                    fg: const Color(0xFFC2410C),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 14),
                            TextField(
                              controller: _searchController,
                              onChanged: (val) =>
                                  setState(() => _searchQuery = val),
                              decoration: InputDecoration(
                                hintText: 'Cari produk atau kategori...',
                                prefixIcon: const Icon(Icons.search_rounded),
                                suffixIcon: _searchQuery.isNotEmpty
                                    ? IconButton(
                                        onPressed: () {
                                          _searchController.clear();
                                          setState(() => _searchQuery = '');
                                        },
                                        icon: const Icon(Icons.close_rounded),
                                      )
                                    : null,
                                filled: true,
                                fillColor: Colors.white,
                                contentPadding: const EdgeInsets.symmetric(
                                  vertical: 14,
                                ),
                                border: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                                enabledBorder: OutlineInputBorder(
                                  borderRadius: BorderRadius.circular(16),
                                  borderSide: const BorderSide(
                                    color: Color(0xFFE2E8F0),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 12),
                            SizedBox(
                              height: 44,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemCount: _categories.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 8),
                                itemBuilder: (context, i) {
                                  final label = _categories[i];
                                  final selected = _selectedCategory == label;
                                  return ChoiceChip(
                                    avatar: Icon(
                                      _categoryIcon(label),
                                      size: 17,
                                      color: selected
                                          ? Colors.white
                                          : const Color(0xFF0F766E),
                                    ),
                                    label: Text(label),
                                    selected: selected,
                                    showCheckmark: false,
                                    selectedColor: const Color(0xFF0F766E),
                                    backgroundColor: Colors.white,
                                    labelStyle: TextStyle(
                                      color: selected
                                          ? Colors.white
                                          : const Color(0xFF0F172A),
                                      fontWeight: FontWeight.w600,
                                    ),
                                    side: BorderSide(
                                      color: selected
                                          ? const Color(0xFF0F766E)
                                          : const Color(0xFFE2E8F0),
                                    ),
                                    onSelected: (_) => setState(
                                      () => _selectedCategory = label,
                                    ),
                                  );
                                },
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    'Rekomendasi Pilihan (${items.length})',
                                    style: const TextStyle(
                                      color: Color(0xFF0F172A),
                                      fontSize: 16,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ),
                                PopupMenuButton<String>(
                                  tooltip: 'Urutkan produk',
                                  onSelected: (value) =>
                                      setState(() => _sortBy = value),
                                  itemBuilder: (context) => const [
                                    PopupMenuItem(
                                      value: 'populer',
                                      child: Text('Terlaris'),
                                    ),
                                    PopupMenuItem(
                                      value: 'termurah',
                                      child: Text('Harga Termurah'),
                                    ),
                                    PopupMenuItem(
                                      value: 'termahal',
                                      child: Text('Harga Termahal'),
                                    ),
                                    PopupMenuItem(
                                      value: 'rating',
                                      child: Text('Rating Tertinggi'),
                                    ),
                                  ],
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 7,
                                    ),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: const Color(0xFFE2E8F0),
                                      ),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.sort_rounded,
                                          size: 17,
                                          color: Color(0xFF0F766E),
                                        ),
                                        const SizedBox(width: 5),
                                        Text(
                                          _sortLabel,
                                          style: const TextStyle(
                                            color: Color(0xFF0F172A),
                                            fontSize: 12.5,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                          ],
                        ),
                      ),
                    ),
                    if (items.isEmpty)
                      SliverFillRemaining(
                        hasScrollBody: false,
                        child: Center(
                          child: Padding(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                const Icon(
                                  Icons.search_off_rounded,
                                  size: 48,
                                  color: Color(0xFF94A3B8),
                                ),
                                const SizedBox(height: 10),
                                const Text(
                                  'Produk tidak ditemukan.',
                                  style: TextStyle(
                                    fontWeight: FontWeight.w700,
                                    color: Color(0xFF334155),
                                  ),
                                ),
                                const SizedBox(height: 10),
                                OutlinedButton(
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                      _selectedCategory = 'Semua';
                                    });
                                  },
                                  child: const Text('Reset Filter'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      )
                    else
                      SliverPadding(
                        padding: const EdgeInsets.fromLTRB(16, 0, 16, 28),
                        sliver: SliverLayoutBuilder(
                          builder: (context, constraints) {
                            final width = constraints.crossAxisExtent;
                            final crossAxisCount = width >= 960
                                ? 4
                                : width >= 640
                                ? 3
                                : 2;

                            return SliverGrid(
                              gridDelegate:
                                  SliverGridDelegateWithFixedCrossAxisCount(
                                    crossAxisCount: crossAxisCount,
                                    mainAxisExtent: 300,
                                    crossAxisSpacing: 12,
                                    mainAxisSpacing: 12,
                                  ),
                              delegate: SliverChildBuilderDelegate(
                                (context, i) => ProductCard(
                                  item: items[i],
                                  onTap: () async {
                                    await Navigator.pushNamed(
                                      context,
                                      '/detail',
                                      arguments: items[i],
                                    );
                                    if (mounted) setState(() {});
                                  },
                                  onToggleFavorite: () {
                                    setState(() {
                                      items[i].isFavorite =
                                          !items[i].isFavorite;
                                    });
                                  },
                                ),
                                childCount: items.length,
                              ),
                            );
                          },
                        ),
                      ),
                  ],
                ),
              ),
            ),
    );
  }
}

class _MiniStatCard extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color bg;
  final Color fg;

  const _MiniStatCard({
    required this.icon,
    required this.label,
    required this.bg,
    required this.fg,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(icon, size: 16, color: fg),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: fg,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
