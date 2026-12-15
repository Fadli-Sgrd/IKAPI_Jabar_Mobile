import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/demo_catalog.dart';
import '../models/category.dart';
import '../models/ebook.dart';
import '../services/api_service.dart';
import '../services/local_db.dart';
import '../services/prefs_service.dart';

class CatalogState {
  final List<Ebook> ebooks;
  final List<Category> categories;
  final int? selectedCategoryId;
  final String searchQuery;
  final String sortBy; // terbaru, termurah, termahal, diskon
  final bool isLoading;
  final bool isSyncing;
  final bool isDemoMode;
  final DateTime? lastSync;
  final String? errorText;

  const CatalogState({
    this.ebooks = const [],
    this.categories = const [],
    this.selectedCategoryId,
    this.searchQuery = '',
    this.sortBy = 'terbaru',
    this.isLoading = false,
    this.isSyncing = false,
    this.isDemoMode = true,
    this.lastSync,
    this.errorText,
  });

  List<Ebook> get filteredEbooks {
    var list = ebooks.where((book) {
      final matchCat =
          selectedCategoryId == null || book.categoryId == selectedCategoryId;
      final q = searchQuery.trim().toLowerCase();
      final matchQuery =
          q.isEmpty ||
          book.title.toLowerCase().contains(q) ||
          book.authorName.toLowerCase().contains(q) ||
          book.publisherName.toLowerCase().contains(q) ||
          book.categoryName.toLowerCase().contains(q);
      return matchCat && matchQuery;
    }).toList();

    switch (sortBy) {
      case 'termurah':
        list.sort((a, b) => a.finalPrice.compareTo(b.finalPrice));
        break;
      case 'termahal':
        list.sort((a, b) => b.finalPrice.compareTo(a.finalPrice));
        break;
      case 'diskon':
        list.sort((a, b) => b.discountPercent.compareTo(a.discountPercent));
        break;
      default:
        list.sort((a, b) => a.id.compareTo(b.id));
    }
    return list;
  }

  List<Ebook> get ownedEbooks => ebooks.where((e) => e.isOwned).toList();

  CatalogState copyWith({
    List<Ebook>? ebooks,
    List<Category>? categories,
    int? selectedCategoryId,
    bool clearCategory = false,
    String? searchQuery,
    String? sortBy,
    bool? isLoading,
    bool? isSyncing,
    bool? isDemoMode,
    DateTime? lastSync,
    String? errorText,
    bool clearError = false,
  }) {
    return CatalogState(
      ebooks: ebooks ?? this.ebooks,
      categories: categories ?? this.categories,
      selectedCategoryId:
          clearCategory ? null : (selectedCategoryId ?? this.selectedCategoryId),
      searchQuery: searchQuery ?? this.searchQuery,
      sortBy: sortBy ?? this.sortBy,
      isLoading: isLoading ?? this.isLoading,
      isSyncing: isSyncing ?? this.isSyncing,
      isDemoMode: isDemoMode ?? this.isDemoMode,
      lastSync: lastSync ?? this.lastSync,
      errorText: clearError ? null : (errorText ?? this.errorText),
    );
  }
}

class CatalogCubit extends Cubit<CatalogState> {
  final ApiService api;
  final LocalDb db;
  final PrefsService prefs;

  CatalogCubit(this.api, this.db, this.prefs) : super(const CatalogState());

  Future<void> loadCatalog() async {
    final cached = await db.getEbooks();
    final lastSync = await prefs.getLastSync();

    if (cached.isNotEmpty) {
      emit(state.copyWith(
        ebooks: cached,
        categories: DemoCatalog.categories,
        lastSync: lastSync,
        isSyncing: true,
        clearError: true,
      ));
    } else {
      emit(state.copyWith(
        categories: DemoCatalog.categories,
        lastSync: lastSync,
        isLoading: true,
        clearError: true,
      ));
    }

    await syncCatalog();
  }

  Future<void> syncCatalog() async {
    emit(state.copyWith(isSyncing: true, clearError: true));
    try {
      final result = await api.fetchCatalog();
      await db.upsertEbooksKeepingLocalState(result.ebooks);
      final updatedList = await db.getEbooks();
      final now = DateTime.now();
      await prefs.saveLastSync(now);

      emit(state.copyWith(
        ebooks: updatedList,
        categories: result.categories,
        isDemoMode: result.isDemo,
        lastSync: now,
        isLoading: false,
        isSyncing: false,
      ));
    } catch (e) {
      emit(state.copyWith(
        isLoading: false,
        isSyncing: false,
        errorText: state.ebooks.isEmpty ? e.toString() : null,
      ));
    }
  }

  void setCategory(int? categoryId) {
    if (categoryId == null) {
      emit(state.copyWith(clearCategory: true));
    } else {
      emit(state.copyWith(selectedCategoryId: categoryId));
    }
  }

  void setSearchQuery(String query) {
    emit(state.copyWith(searchQuery: query));
  }

  void setSortBy(String sortBy) {
    emit(state.copyWith(sortBy: sortBy));
  }

  Future<void> markPurchased(List<int> ebookIds) async {
    await db.markEbooksOwned(ebookIds);
    final updated = await db.getEbooks();
    emit(state.copyWith(ebooks: updated));
  }

  Future<void> saveProgress(
    int ebookId, {
    required int progress,
    required int lastPage,
  }) async {
    await db.saveReadingProgress(
      ebookId,
      progress: progress,
      lastPage: lastPage,
    );
    final updated = state.ebooks
        .map(
          (b) => b.id == ebookId
              ? b.copyWith(readingProgress: progress, lastPage: lastPage)
              : b,
        )
        .toList();
    emit(state.copyWith(ebooks: updated));
  }

  Future<void> toggleBookmark(int ebookId) async {
    final target = state.ebooks.firstWhere(
      (b) => b.id == ebookId,
      orElse: () => DemoCatalog.ebooks.first,
    );
    final nextVal = !target.isBookmarked;
    await db.setBookmark(ebookId, nextVal);
    final updated = state.ebooks
        .map((b) => b.id == ebookId ? b.copyWith(isBookmarked: nextVal) : b)
        .toList();
    emit(state.copyWith(ebooks: updated));
  }
}
