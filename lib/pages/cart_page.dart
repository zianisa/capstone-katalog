import 'package:flutter/material.dart';

import '../services/cart_service.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  String _paymentMethod = 'QRIS / E-Wallet';
  String _shippingMethod = 'Reguler';
  String _voucherCode = '';
  final _noteController = TextEditingController();

  static const List<String> _methods = [
    'QRIS / E-Wallet',
    'Transfer Bank',
    'COD (Bayar di Tempat)',
  ];

  static const Map<String, double> _shippingRates = {
    'Reguler': 12000,
    'Instan': 20000,
    'Ambil di Toko': 0,
  };

  @override
  void dispose() {
    _noteController.dispose();
    super.dispose();
  }

  double get _shippingFee {
    if (CartService.items.isEmpty) return 0;
    final base = _shippingRates[_shippingMethod] ?? 12000;
    if (_voucherCode == 'ONGKIRUMKM' && base > 0) return 0;
    return base;
  }

  double get _discount {
    if (CartService.items.isEmpty) return 0;
    if (_voucherCode == 'HEMAT5K') {
      return CartService.subtotal >= 5000 ? 5000 : 0;
    }
    return 0;
  }

  double get _grandTotal {
    final total = CartService.subtotal + _shippingFee - _discount;
    return total < 0 ? 0 : total;
  }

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

  IconData _methodIcon(String method) {
    switch (method) {
      case 'Transfer Bank':
        return Icons.account_balance_rounded;
      case 'COD (Bayar di Tempat)':
        return Icons.local_shipping_rounded;
      default:
        return Icons.qr_code_2_rounded;
    }
  }

  String _paymentHint(String method) {
    switch (method) {
      case 'Transfer Bank':
        return 'Transfer ke VA UMKM setelah invoice terbit (verifikasi otomatis).';
      case 'COD (Bayar di Tempat)':
        return 'Siapkan uang pas saat kurir tiba di alamat tujuan.';
      default:
        return 'Scan QRIS instan lewat e-wallet atau m-banking favorit.';
    }
  }

  void _checkout() {
    if (CartService.items.isEmpty) return;
    final noteParts = <String>[
      'Pengiriman: $_shippingMethod',
      if (_voucherCode.isNotEmpty) 'Voucher: $_voucherCode',
      if (_noteController.text.trim().isNotEmpty) _noteController.text.trim(),
    ];

    final order = CartService.checkout(
      paymentMethod: _paymentMethod,
      note: noteParts.join(' | '),
    );
    _noteController.clear();
    _voucherCode = '';
    setState(() {});

    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
        title: const Row(
          children: [
            Icon(Icons.check_circle_rounded, color: Color(0xFF0F766E)),
            SizedBox(width: 8),
            Text('Pesanan Dibuat'),
          ],
        ),
        content: Text(
          'No. Invoice: ${order.id}\n'
          'Metode: ${order.paymentMethod}\n'
          'Total bayar: ${_formatRupiah(_grandTotal == 0 ? order.total : _grandTotal)}',
        ),
        actions: [
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF0F766E),
            ),
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pop(context);
            },
            child: const Text('Kembali ke Katalog'),
          ),
        ],
      ),
    );
  }

  Widget _buildThumb(String url) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(14),
      child: SizedBox(
        width: 72,
        height: 72,
        child: url.trim().isNotEmpty
            ? Image.network(
                url,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  color: const Color(0xFFCCFBF1),
                  child: const Icon(
                    Icons.storefront_rounded,
                    color: Color(0xFF0F766E),
                  ),
                ),
              )
            : Container(
                color: const Color(0xFFCCFBF1),
                child: const Icon(
                  Icons.storefront_rounded,
                  color: Color(0xFF0F766E),
                ),
              ),
      ),
    );
  }

  Widget _buildItemsList(List<CartEntry> entries) {
    return Column(
      children: entries.map((entry) {
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _buildThumb(entry.item.image),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFCCFBF1),
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        entry.item.category,
                        style: const TextStyle(
                          color: Color(0xFF0F766E),
                          fontSize: 10.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      entry.item.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                        color: Color(0xFF0F172A),
                      ),
                    ),
                    Text(
                      '${entry.item.seller} • ${_formatRupiah(entry.item.price)}',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        Text(
                          _formatRupiah(entry.subtotal),
                          style: const TextStyle(
                            color: Color(0xFF0F766E),
                            fontWeight: FontWeight.w800,
                            fontSize: 15,
                          ),
                        ),
                        const Spacer(),
                        Container(
                          decoration: BoxDecoration(
                            color: const Color(0xFFF1F5F9),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  CartService.updateQuantity(
                                    entry.item.id,
                                    entry.quantity - 1,
                                  );
                                  setState(() {});
                                },
                                icon: const Icon(Icons.remove, size: 18),
                              ),
                              Padding(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 6,
                                ),
                                child: Text(
                                  '${entry.quantity}',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () {
                                  CartService.updateQuantity(
                                    entry.item.id,
                                    entry.quantity + 1,
                                  );
                                  setState(() {});
                                },
                                icon: const Icon(Icons.add, size: 18),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 4),
                        IconButton(
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            CartService.removeItem(entry.item.id);
                            setState(() {});
                          },
                          icon: const Icon(
                            Icons.delete_outline_rounded,
                            color: Color(0xFFDC2626),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      }).toList(),
    );
  }

  Widget _buildShippingAndVoucherCard() {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Opsi Pengiriman',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _shippingRates.entries.map((entry) {
              final selected = _shippingMethod == entry.key;
              final label = entry.value == 0
                  ? '${entry.key} (Gratis)'
                  : '${entry.key} • ${_formatRupiah(entry.value)}';
              return ChoiceChip(
                label: Text(label),
                selected: selected,
                showCheckmark: false,
                selectedColor: const Color(0xFF0F766E),
                backgroundColor: const Color(0xFFF8FAFC),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF0F172A),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _shippingMethod = entry.key),
              );
            }).toList(),
          ),
          const SizedBox(height: 14),
          const Text(
            'Voucher UMKM',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 14,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              _voucherChip('HEMAT5K', 'Potongan Rp 5.000'),
              _voucherChip('ONGKIRUMKM', 'Gratis Ongkir'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _voucherChip(String code, String desc) {
    final active = _voucherCode == code;
    return FilterChip(
      selected: active,
      showCheckmark: false,
      selectedColor: const Color(0xFFFFEDD5),
      backgroundColor: const Color(0xFFF8FAFC),
      side: BorderSide(
        color: active ? const Color(0xFFEA580C) : const Color(0xFFE2E8F0),
      ),
      label: Text(
        '$code • $desc',
        style: TextStyle(
          color: active ? const Color(0xFFC2410C) : const Color(0xFF334155),
          fontWeight: FontWeight.w700,
          fontSize: 12,
        ),
      ),
      onSelected: (_) => setState(() {
        _voucherCode = active ? '' : code;
      }),
    );
  }

  Widget _buildSummaryCard({required bool showButton}) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: const Color(0xFFE2E8F0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(
            'Metode Pembayaran',
            style: TextStyle(
              fontWeight: FontWeight.w800,
              fontSize: 15,
              color: Color(0xFF0F172A),
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _methods.map((method) {
              final selected = _paymentMethod == method;
              return ChoiceChip(
                avatar: Icon(
                  _methodIcon(method),
                  size: 17,
                  color: selected ? Colors.white : const Color(0xFF0F766E),
                ),
                label: Text(method),
                selected: selected,
                showCheckmark: false,
                selectedColor: const Color(0xFF0F766E),
                backgroundColor: const Color(0xFFF8FAFC),
                labelStyle: TextStyle(
                  color: selected ? Colors.white : const Color(0xFF0F172A),
                  fontWeight: FontWeight.w600,
                  fontSize: 12,
                ),
                onSelected: (_) => setState(() => _paymentMethod = method),
              );
            }).toList(),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: const Color(0xFFF0FDFA),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Row(
              children: [
                const Icon(
                  Icons.info_outline_rounded,
                  size: 18,
                  color: Color(0xFF0F766E),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    _paymentHint(_paymentMethod),
                    style: const TextStyle(
                      color: Color(0xFF0F766E),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          TextField(
            controller: _noteController,
            decoration: InputDecoration(
              labelText: 'Catatan pengiriman (opsional)',
              prefixIcon: const Icon(Icons.edit_note_rounded),
              filled: true,
              fillColor: const Color(0xFFF8FAFC),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(14),
                borderSide: const BorderSide(color: Color(0xFFE2E8F0)),
              ),
            ),
          ),
          const Divider(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Subtotal',
                style: TextStyle(color: Color(0xFF64748B)),
              ),
              Text(
                _formatRupiah(CartService.subtotal),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Ongkir ($_shippingMethod)',
                style: const TextStyle(color: Color(0xFF64748B)),
              ),
              Text(
                _formatRupiah(_shippingFee),
                style: const TextStyle(fontWeight: FontWeight.w700),
              ),
            ],
          ),
          if (_discount > 0) ...[
            const SizedBox(height: 6),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Diskon ($_voucherCode)',
                  style: const TextStyle(color: Color(0xFF059669)),
                ),
                Text(
                  '- ${_formatRupiah(_discount)}',
                  style: const TextStyle(
                    color: Color(0xFF059669),
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Bayar',
                style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
              ),
              Text(
                _formatRupiah(_grandTotal),
                style: const TextStyle(
                  color: Color(0xFF0F766E),
                  fontWeight: FontWeight.w800,
                  fontSize: 19,
                ),
              ),
            ],
          ),
          if (showButton) ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 52,
              child: FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFFEA580C),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                onPressed: _checkout,
                icon: const Icon(Icons.shopping_bag_rounded),
                label: const Text(
                  'Checkout Sekarang',
                  style: TextStyle(fontWeight: FontWeight.w800, fontSize: 15),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildOrderHistory() {
    if (CartService.orders.isEmpty) return const SizedBox.shrink();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 20),
        const Text(
          'Riwayat Pesanan',
          style: TextStyle(
            fontWeight: FontWeight.w800,
            fontSize: 16,
            color: Color(0xFF0F172A),
          ),
        ),
        const SizedBox(height: 10),
        ...CartService.orders.map(
          (order) => Container(
            margin: const EdgeInsets.only(bottom: 10),
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: Row(
              children: [
                const CircleAvatar(
                  backgroundColor: Color(0xFFCCFBF1),
                  child: Icon(
                    Icons.receipt_long_rounded,
                    color: Color(0xFF0F766E),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        order.id,
                        style: const TextStyle(fontWeight: FontWeight.w800),
                      ),
                      Text(
                        '${order.paymentMethod} • ${order.items.length} jenis barang',
                        style: const TextStyle(
                          color: Color(0xFF64748B),
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                Text(
                  _formatRupiah(order.total),
                  style: const TextStyle(
                    color: Color(0xFF0F766E),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final entries = CartService.items;
    final isWide = MediaQuery.sizeOf(context).width >= 860;

    return Scaffold(
      backgroundColor: const Color(0xFFF3F7F6),
      appBar: AppBar(
        title: const Text('Keranjang Belanja'),
        backgroundColor: const Color(0xFFF3F7F6),
        surfaceTintColor: Colors.transparent,
      ),
      bottomNavigationBar: !isWide && entries.isNotEmpty
          ? SafeArea(
              child: Container(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Total Bayar',
                            style: TextStyle(
                              color: Color(0xFF64748B),
                              fontSize: 12,
                            ),
                          ),
                          Text(
                            _formatRupiah(_grandTotal),
                            style: const TextStyle(
                              color: Color(0xFF0F766E),
                              fontWeight: FontWeight.w800,
                              fontSize: 18,
                            ),
                          ),
                        ],
                      ),
                    ),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: const Color(0xFFEA580C),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 14,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(14),
                        ),
                      ),
                      onPressed: _checkout,
                      icon: const Icon(Icons.shopping_bag_rounded, size: 19),
                      label: const Text(
                        'Checkout',
                        style: TextStyle(fontWeight: FontWeight.w800),
                      ),
                    ),
                  ],
                ),
              ),
            )
          : null,
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: entries.isEmpty
              ? ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    const SizedBox(height: 48),
                    Container(
                      padding: const EdgeInsets.all(32),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(24),
                        border: Border.all(color: const Color(0xFFE2E8F0)),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.shopping_cart_outlined,
                            size: 56,
                            color: Color(0xFF0F766E),
                          ),
                          SizedBox(height: 12),
                          Text(
                            'Keranjang masih kosong.',
                            style: TextStyle(
                              fontWeight: FontWeight.w800,
                              fontSize: 17,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Tambahkan produk dari katalog atau halaman detail.',
                            style: TextStyle(color: Color(0xFF64748B)),
                          ),
                        ],
                      ),
                    ),
                    _buildOrderHistory(),
                  ],
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Container(
                      margin: const EdgeInsets.only(bottom: 14),
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(22),
                        gradient: const LinearGradient(
                          colors: [Color(0xFF0F766E), Color(0xFFF59E0B)],
                          begin: Alignment.centerLeft,
                          end: Alignment.centerRight,
                        ),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                const Text(
                                  'Ringkasan Pesanan UMKM',
                                  style: TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.w800,
                                    fontSize: 18,
                                  ),
                                ),
                                Text(
                                  '${CartService.totalQuantity} item siap diproses',
                                  style: TextStyle(
                                    color: Colors.white.withValues(alpha: 0.92),
                                    fontSize: 13,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const Icon(
                            Icons.local_mall_rounded,
                            color: Colors.white,
                            size: 34,
                          ),
                        ],
                      ),
                    ),
                    if (isWide)
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            flex: 6,
                            child: Column(
                              children: [
                                _buildItemsList(entries),
                                _buildShippingAndVoucherCard(),
                              ],
                            ),
                          ),
                          const SizedBox(width: 16),
                          Expanded(
                            flex: 4,
                            child: _buildSummaryCard(showButton: true),
                          ),
                        ],
                      )
                    else ...[
                      _buildItemsList(entries),
                      _buildShippingAndVoucherCard(),
                      _buildSummaryCard(showButton: false),
                    ],
                    _buildOrderHistory(),
                    const SizedBox(height: 18),
                    const Center(
                      child: Text(
                        'Capstone INF23531 • Katalog UMKM',
                        style: TextStyle(
                          color: Color(0xFF94A3B8),
                          fontSize: 12,
                        ),
                      ),
                    ),
                    const SizedBox(height: 8),
                  ],
                ),
        ),
      ),
    );
  }
}
