import 'package:flutter/foundation.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../models/ebook.dart';
import '../models/order.dart';

// ============================================================
// DATABASE LOKAL SQLITE (IKAPI_JABAR)
// ============================================================
// Menyimpan secara permanen di perangkat:
// 1. ebooks     -> cache katalog e-book + status kepemilikan + progress baca + bookmark
// 2. cart_items -> daftar keranjang belanja e-book
// 3. orders     -> riwayat transaksi pembelian e-book

class LocalDb {
  LocalDb._();

  @visibleForTesting
  LocalDb.test();

  static final LocalDb instance = LocalDb._();

  Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, 'ikapi_jabar.db');

    _database = await openDatabase(
      fullPath,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE ebooks (
            id INTEGER PRIMARY KEY,
            title TEXT NOT NULL,
            slug TEXT NOT NULL,
            author_name TEXT NOT NULL,
            publisher_name TEXT NOT NULL,
            category_name TEXT NOT NULL,
            category_id INTEGER NOT NULL,
            description TEXT NOT NULL,
            price INTEGER NOT NULL,
            discount_percent INTEGER NOT NULL,
            isbn TEXT NOT NULL,
            page_count INTEGER NOT NULL,
            cover_url TEXT,
            rating REAL NOT NULL,
            review_count INTEGER NOT NULL,
            shelf TEXT NOT NULL,
            chapters_joined TEXT NOT NULL,
            is_owned INTEGER NOT NULL DEFAULT 0,
            reading_progress INTEGER NOT NULL DEFAULT 0,
            last_page INTEGER NOT NULL DEFAULT 1,
            is_bookmarked INTEGER NOT NULL DEFAULT 0
          )
        ''');

        await db.execute('''
          CREATE TABLE cart_items (
            ebook_id INTEGER PRIMARY KEY,
            added_at TEXT NOT NULL
          )
        ''');

        await db.execute('''
          CREATE TABLE orders (
            invoice_number TEXT PRIMARY KEY,
            total_amount INTEGER NOT NULL,
            item_count INTEGER NOT NULL,
            status TEXT NOT NULL,
            book_titles TEXT NOT NULL,
            created_at TEXT NOT NULL
          )
        ''');
      },
    );
    return _database!;
  }

  Future<void> upsertEbooksKeepingLocalState(List<Ebook> incoming) async {
    final db = await database;
    final existing = await getEbooks();
    final stateById = {for (final e in existing) e.id: e};

    await db.transaction((txn) async {
      for (final item in incoming) {
        final prev = stateById[item.id];
        final merged = prev == null
            ? item
            : item.copyWith(
                isOwned: prev.isOwned,
                readingProgress: prev.readingProgress,
                lastPage: prev.lastPage,
                isBookmarked: prev.isBookmarked,
              );
        await txn.insert(
          'ebooks',
          merged.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<List<Ebook>> getEbooks() async {
    final db = await database;
    final rows = await db.query('ebooks', orderBy: 'id ASC');
    return rows.map(Ebook.fromMap).toList();
  }

  Future<void> updateEbook(Ebook ebook) async {
    final db = await database;
    await db.insert(
      'ebooks',
      ebook.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> markEbooksOwned(List<int> ids) async {
    final db = await database;
    await db.transaction((txn) async {
      for (final id in ids) {
        await txn.update(
          'ebooks',
          {'is_owned': 1},
          where: 'id = ?',
          whereArgs: [id],
        );
      }
    });
  }

  Future<void> saveReadingProgress(
    int ebookId, {
    required int progress,
    required int lastPage,
  }) async {
    final db = await database;
    await db.update(
      'ebooks',
      {'reading_progress': progress, 'last_page': lastPage},
      where: 'id = ?',
      whereArgs: [ebookId],
    );
  }

  Future<void> setBookmark(int ebookId, bool bookmarked) async {
    final db = await database;
    await db.update(
      'ebooks',
      {'is_bookmarked': bookmarked ? 1 : 0},
      where: 'id = ?',
      whereArgs: [ebookId],
    );
  }

  Future<List<int>> getCartIds() async {
    final db = await database;
    final rows = await db.query('cart_items', orderBy: 'added_at DESC');
    return rows.map((r) => int.parse(r['ebook_id'].toString())).toList();
  }

  Future<void> addToCart(int ebookId) async {
    final db = await database;
    await db.insert(
      'cart_items',
      {
        'ebook_id': ebookId,
        'added_at': DateTime.now().toUtc().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.ignore,
    );
  }

  Future<void> removeFromCart(int ebookId) async {
    final db = await database;
    await db.delete('cart_items', where: 'ebook_id = ?', whereArgs: [ebookId]);
  }

  Future<void> clearCart() async {
    final db = await database;
    await db.delete('cart_items');
  }

  Future<void> saveOrder(OrderRecord order) async {
    final db = await database;
    await db.insert(
      'orders',
      order.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<OrderRecord>> getOrders() async {
    final db = await database;
    final rows = await db.query('orders', orderBy: 'created_at DESC');
    return rows.map(OrderRecord.fromMap).toList();
  }
}
