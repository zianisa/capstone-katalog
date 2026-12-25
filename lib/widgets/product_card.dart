import 'package:flutter/material.dart';

import '../models/product_item.dart';

class _CardVisualStyle {
  final List<Color> gradient;
  final Color iconColor;
  final Color chipBg;
  final Color chipText;
  final IconData icon;

  const _CardVisualStyle({
    required this.gradient,
    required this.iconColor,
    required this.chipBg,
    required this.chipText,
    required this.icon,
  });
}

class ProductCard extends StatelessWidget {
  final ProductItem item;
  final VoidCallback onTap;
  final VoidCallback? onToggleFavorite;

  const ProductCard({
    super.key,
    required this.item,
    required this.onTap,
    this.onToggleFavorite,
  });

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

  _CardVisualStyle _visualForCategory(String category) {
    switch (category.toLowerCase()) {
      case 'minuman':
        return const _CardVisualStyle(
          gradient: [Color(0xFF0F766E), Color(0xFF2DD4BF)],
          iconColor: Colors.white,
          chipBg: Color(0xFFCCFBF1),
          chipText: Color(0xFF0F766E),
          icon: Icons.coffee_rounded,
        );
      case 'makanan':
        return const _CardVisualStyle(
          gradient: [Color(0xFFEA580C), Color(0xFFFBBF24)],
          iconColor: Colors.white,
          chipBg: Color(0xFFFFEDD5),
          chipText: Color(0xFFC2410C),
          icon: Icons.ramen_dining_rounded,
        );
      case 'aksesori':
        return const _CardVisualStyle(
          gradient: [Color(0xFF4338CA), Color(0xFF60A5FA)],
          iconColor: Colors.white,
          chipBg: Color(0xFFE0E7FF),
          chipText: Color(0xFF3730A3),
          icon: Icons.shopping_bag_rounded,
        );
      case 'kerajinan':
        return const _CardVisualStyle(
          gradient: [Color(0xFFBE185D), Color(0xFFF472B6)],
          iconColor: Colors.white,
          chipBg: Color(0xFFFCE7F3),
          chipText: Color(0xFF9D174D),
          icon: Icons.palette_rounded,
        );
      case 'perlengkapan':
      default:
        return const _CardVisualStyle(
          gradient: [Color(0xFF0369A1), Color(0xFF38BDF8)],
          iconColor: Colors.white,
          chipBg: Color(0xFFE0F2FE),
          chipText: Color(0xFF075985),
          icon: Icons.local_drink_rounded,
        );
    }
  }

  Color _badgeColor(String badge) {
    switch (badge.toLowerCase()) {
      case 'terlaris':
        return const Color(0xFFEA580C);
      case 'promo':
        return const Color(0xFFE11D48);
      case 'baru':
        return const Color(0xFF059669);
      default:
        return const Color(0xFF2563EB);
    }
  }

  Widget _buildIllustration(_CardVisualStyle style) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: style.gradient,
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned(
            right: -18,
            top: -18,
            child: Container(
              width: 78,
              height: 78,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
          ),
          Positioned(
            left: -24,
            bottom: -24,
            child: Container(
              width: 86,
              height: 86,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: Colors.white.withValues(alpha: 0.12),
              ),
            ),
          ),
          Center(
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: Colors.white.withValues(alpha: 0.22),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Icon(style.icon, size: 40, color: style.iconColor),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final style = _visualForCategory(item.category);

    return Material(
      color: Colors.white,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: const BorderSide(color: Color(0xFFE2E8F0)),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              height: 132,
              width: double.infinity,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  item.image.trim().isNotEmpty
                      ? Image.network(
                          item.image,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) =>
                              _buildIllustration(style),
                        )
                      : _buildIllustration(style),
                  if (item.badge.trim().isNotEmpty)
                    Positioned(
                      top: 10,
                      left: 10,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: _badgeColor(item.badge),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          item.badge,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: Material(
                      color: Colors.white.withValues(alpha: 0.92),
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: onToggleFavorite ?? onTap,
                        child: Padding(
                          padding: const EdgeInsets.all(6),
                          child: Icon(
                            item.isFavorite
                                ? Icons.bookmark_rounded
                                : Icons.bookmark_border_rounded,
                            size: 18,
                            color: item.isFavorite
                                ? const Color(0xFF0F766E)
                                : const Color(0xFF475569),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(11),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2.5,
                    ),
                    decoration: BoxDecoration(
                      color: style.chipBg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      item.category,
                      style: TextStyle(
                        color: style.chipText,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  SizedBox(
                    height: 36,
                    child: Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Color(0xFF0F172A),
                        fontSize: 13.5,
                        height: 1.25,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(
                        Icons.storefront_outlined,
                        size: 13,
                        color: Color(0xFF64748B),
                      ),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(
                          item.seller,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(
                        Icons.star_rounded,
                        size: 15,
                        color: Color(0xFFF59E0B),
                      ),
                      const SizedBox(width: 2),
                      Text(
                        item.rating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: Color(0xFF0F172A),
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          '• ${item.sold} terjual',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          _formatRupiah(item.price),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF0F766E),
                            fontSize: 15,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      if (item.note.trim().isNotEmpty)
                        const Tooltip(
                          message: 'Ada catatan tersimpan',
                          child: Icon(
                            Icons.sticky_note_2_rounded,
                            size: 16,
                            color: Color(0xFFEA580C),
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
    );
  }
}
