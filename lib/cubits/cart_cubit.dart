import 'package:flutter_bloc/flutter_bloc.dart';

import '../models/ebook.dart';
import '../models/order.dart';
import '../services/local_db.dart';

class CartState {
  final List<int> ebookIds;
  final List<OrderRecord> orders;
  final bool isCheckingOut;

  const CartState({
    this.ebookIds = const [],
    this.orders = const [],
    this.isCheckingOut = false,
  });

  int get count => ebookIds.length;

  bool contains(int ebookId) => ebookIds.contains(ebookId);

  List<Ebook> resolveItems(List<Ebook> catalog) {
    return catalog.where((b) => ebookIds.contains(b.id)).toList();
  }

  int totalAmount(List<Ebook> catalog) {
    return resolveItems(catalog).fold(0, (sum, item) => sum + item.finalPrice);
  }
}

class CartCubit extends Cubit<CartState> {
  final LocalDb db;

  CartCubit(this.db) : super(const CartState());

  Future<void> loadLocalCartAndOrders() async {
    final ids = await db.getCartIds();
    final orders = await db.getOrders();
    emit(CartState(ebookIds: ids, orders: orders));
  }

  Future<bool> addToCart(int ebookId) async {
    if (state.contains(ebookId)) return false;
    await db.addToCart(ebookId);
    final ids = await db.getCartIds();
    emit(CartState(ebookIds: ids, orders: state.orders));
    return true;
  }

  Future<void> removeFromCart(int ebookId) async {
    await db.removeFromCart(ebookId);
    final ids = await db.getCartIds();
    emit(CartState(ebookIds: ids, orders: state.orders));
  }

  Future<OrderRecord?> checkout(List<Ebook> catalog) async {
    final items = state.resolveItems(catalog);
    if (items.isEmpty) return null;

    emit(CartState(
      ebookIds: state.ebookIds,
      orders: state.orders,
      isCheckingOut: true,
    ));

    final now = DateTime.now();
    final invoice =
        'INV-IKAPI-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${now.millisecondsSinceEpoch.toString().substring(8)}';
    final total = items.fold<int>(0, (sum, e) => sum + e.finalPrice);
    final titles = items.map((e) => e.title).join(', ');

    final order = OrderRecord(
      invoiceNumber: invoice,
      totalAmount: total,
      itemCount: items.length,
      status: 'Lunas',
      bookTitles: titles,
      createdAt: now,
    );

    await db.saveOrder(order);
    await db.clearCart();
    final orders = await db.getOrders();

    emit(CartState(ebookIds: const [], orders: orders, isCheckingOut: false));
    return order;
  }
}
