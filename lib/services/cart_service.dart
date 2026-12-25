import '../models/product_item.dart';

class CartEntry {
  final ProductItem item;
  int quantity;

  CartEntry({required this.item, this.quantity = 1});

  double get subtotal => item.price * quantity;
}

class OrderRecord {
  final String id;
  final DateTime createdAt;
  final List<CartEntry> items;
  final double subtotal;
  final double shippingFee;
  final String paymentMethod;
  final String note;

  OrderRecord({
    required this.id,
    required this.createdAt,
    required this.items,
    required this.subtotal,
    required this.shippingFee,
    required this.paymentMethod,
    required this.note,
  });

  double get total => subtotal + shippingFee;
}

class CartService {
  static final List<CartEntry> _entries = [];
  static final List<OrderRecord> orders = [];

  static List<CartEntry> get items => List.unmodifiable(_entries);

  static int get totalQuantity =>
      _entries.fold(0, (sum, entry) => sum + entry.quantity);

  static double get subtotal =>
      _entries.fold(0, (sum, entry) => sum + entry.subtotal);

  static double get shippingFee => _entries.isEmpty ? 0 : 12000;

  static double get total => subtotal + shippingFee;

  static void addItem(ProductItem item, {int qty = 1}) {
    final idx = _entries.indexWhere((e) => e.item.id == item.id);
    if (idx >= 0) {
      _entries[idx].quantity += qty;
    } else {
      _entries.add(CartEntry(item: item, quantity: qty));
    }
  }

  static void updateQuantity(int productId, int qty) {
    final idx = _entries.indexWhere((e) => e.item.id == productId);
    if (idx < 0) return;
    if (qty <= 0) {
      _entries.removeAt(idx);
    } else {
      _entries[idx].quantity = qty;
    }
  }

  static void removeItem(int productId) {
    _entries.removeWhere((e) => e.item.id == productId);
  }

  static OrderRecord checkout({
    required String paymentMethod,
    String note = '',
  }) {
    final snapshot = _entries
        .map((e) => CartEntry(item: e.item, quantity: e.quantity))
        .toList();
    final sub = subtotal;
    final ship = shippingFee;
    final record = OrderRecord(
      id: 'INV-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      createdAt: DateTime.now(),
      items: snapshot,
      subtotal: sub,
      shippingFee: ship,
      paymentMethod: paymentMethod,
      note: note.trim(),
    );
    orders.insert(0, record);
    _entries.clear();
    return record;
  }
}
