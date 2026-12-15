import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:ikapi_jabar_mobile/cubits/theme_cubit.dart';
import 'package:ikapi_jabar_mobile/main.dart';
import 'package:ikapi_jabar_mobile/models/ebook.dart';
import 'package:ikapi_jabar_mobile/models/order.dart';
import 'package:ikapi_jabar_mobile/services/api_service.dart';
import 'package:ikapi_jabar_mobile/services/local_db.dart';
import 'package:ikapi_jabar_mobile/services/prefs_service.dart';
import 'package:ikapi_jabar_mobile/cubits/connectivity_cubit.dart';

class _FakeIkapiDb extends LocalDb {
  _FakeIkapiDb() : super.test();

  final Map<int, Ebook> _ebooks = {};
  final List<int> _cartIds = [];
  final List<OrderRecord> _orders = [];

  @override
  Future<void> upsertEbooksKeepingLocalState(List<Ebook> incoming) async {
    for (final item in incoming) {
      final prev = _ebooks[item.id];
      _ebooks[item.id] = prev == null
          ? item
          : item.copyWith(
              isOwned: prev.isOwned,
              readingProgress: prev.readingProgress,
              lastPage: prev.lastPage,
              isBookmarked: prev.isBookmarked,
            );
    }
  }

  @override
  Future<List<Ebook>> getEbooks() async =>
      _ebooks.values.toList()..sort((a, b) => a.id.compareTo(b.id));

  @override
  Future<void> markEbooksOwned(List<int> ids) async {
    for (final id in ids) {
      final b = _ebooks[id];
      if (b != null) _ebooks[id] = b.copyWith(isOwned: true);
    }
  }

  @override
  Future<void> saveReadingProgress(
    int ebookId, {
    required int progress,
    required int lastPage,
  }) async {
    final b = _ebooks[ebookId];
    if (b != null) {
      _ebooks[ebookId] = b.copyWith(
        readingProgress: progress,
        lastPage: lastPage,
      );
    }
  }

  @override
  Future<void> setBookmark(int ebookId, bool bookmarked) async {
    final b = _ebooks[ebookId];
    if (b != null) _ebooks[ebookId] = b.copyWith(isBookmarked: bookmarked);
  }

  @override
  Future<List<int>> getCartIds() async => List<int>.from(_cartIds);

  @override
  Future<void> addToCart(int ebookId) async {
    if (!_cartIds.contains(ebookId)) _cartIds.add(ebookId);
  }

  @override
  Future<void> removeFromCart(int ebookId) async => _cartIds.remove(ebookId);

  @override
  Future<void> clearCart() async => _cartIds.clear();

  @override
  Future<void> saveOrder(OrderRecord order) async => _orders.insert(0, order);

  @override
  Future<List<OrderRecord>> getOrders() async => List<OrderRecord>.from(_orders);
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('IKAPI Store renders Beranda, Katalog, Perpustakaan, and Dark Mode toggle', (
    WidgetTester tester,
  ) async {
    final db = _FakeIkapiDb();
    final prefs = PrefsService();
    final offlineFallbackClient = MockClient(
      (_) async => http.Response('{}', 503),
    );

    await tester.pumpWidget(
      IkapiJabarApp(
        prefs: prefs,
        db: db,
        api: ApiService(
          client: offlineFallbackClient,
          prefs: prefs,
          useDemoFallback: true,
        ),
        connectivityCubit: ConnectivityCubit(
          initialOnline: true,
          listenPlugin: false,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('IKAPI Store Jawa Barat'), findsOneWidget);
    expect(find.text('Arsitektur Aplikasi Flutter Modern'), findsWidgets);

    // Toggle Dark Mode dari SyncStatusBar
    await tester.tap(find.byIcon(Icons.dark_mode_rounded));
    await tester.pumpAndSettle();
    expect(await prefs.getThemeMode(), ThemeMode.dark);

    // Buka tab Katalog
    await tester.tap(find.text('Katalog'));
    await tester.pumpAndSettle();
    expect(find.text('Katalog E-Book'), findsOneWidget);
    expect(find.text('Senja di Jalan Braga'), findsWidgets);

    // Buka detail e-book pertama di Katalog dan tambah ke keranjang
    final firstBook = find.text('Arsitektur Aplikasi Flutter Modern').last;
    await tester.ensureVisible(firstBook);
    await tester.tap(firstBook);
    await tester.pumpAndSettle();

    final addCartBtn = find.text('Tambah Keranjang');
    await tester.scrollUntilVisible(addCartBtn, 200);
    await tester.tap(addCartBtn);
    await tester.pumpAndSettle();
    expect((await db.getCartIds()).length, 1);

    // Buka keranjang lewat ikon keranjang di AppBar dan checkout -> masuk Perpustakaan
    await tester.tap(find.byIcon(Icons.shopping_cart_outlined).last);
    await tester.pumpAndSettle();
    // Tunggu SnackBar menghilang agar tombol Checkout tidak tertutup
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Checkout'));
    await tester.pumpAndSettle();
    expect(find.text('Pembelian Berhasil'), findsOneWidget);
    await tester.tap(find.text('Selesai'));
    await tester.pumpAndSettle();

    expect((await db.getOrders()).length, 1);
    final owned = (await db.getEbooks()).where((e) => e.isOwned).toList();
    expect(owned.length, 1);
  });

  test('ThemeCubit persists light/dark preference in SharedPreferences', () async {
    final prefs = PrefsService();
    final cubit = ThemeCubit(prefs);
    expect(cubit.state, ThemeMode.light);

    await cubit.toggleTheme();
    expect(cubit.state, ThemeMode.dark);
    expect(await prefs.getThemeMode(), ThemeMode.dark);
  });
}
