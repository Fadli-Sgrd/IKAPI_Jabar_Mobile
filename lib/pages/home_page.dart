import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/api_config.dart';
import '../config/app_theme.dart';
import '../cubits/auth_cubit.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/catalog_cubit.dart';
import '../cubits/theme_cubit.dart';
import '../data/demo_catalog.dart';
import '../models/ebook.dart';
import '../utils/helpers.dart';
import '../widgets/ebook_card.dart';
import '../widgets/ebook_cover.dart';
import '../widgets/sync_status_bar.dart';
import 'cart_page.dart';
import 'ebook_detail_page.dart';
import 'login_page.dart';
import 'order_history_page.dart';
import 'reader_page.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _tabIndex = 0;
  final _searchController = TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _openDetail(Ebook book) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => EbookDetailPage(ebook: book)),
    );
  }

  void _openCart() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const CartPage()),
    );
  }

  void _openLogin() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const LoginPage()),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cartCount = context.watch<CartCubit>().state.count;

    return Scaffold(
      body: IndexedStack(
        index: _tabIndex,
        children: [
          _buildBerandaTab(cartCount),
          _buildKatalogTab(cartCount),
          _buildPerpustakaanTab(cartCount),
          _buildAkunTab(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _tabIndex,
        onDestinationSelected: (idx) => setState(() => _tabIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Beranda',
          ),
          NavigationDestination(
            icon: Icon(Icons.menu_book_outlined),
            selectedIcon: Icon(Icons.menu_book_rounded),
            label: 'Katalog',
          ),
          NavigationDestination(
            icon: Icon(Icons.local_library_outlined),
            selectedIcon: Icon(Icons.local_library_rounded),
            label: 'Perpustakaan',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline_rounded),
            selectedIcon: Icon(Icons.person_rounded),
            label: 'Akun',
          ),
        ],
      ),
    );
  }

  Widget _cartButton(int cartCount) {
    return Stack(
      alignment: Alignment.center,
      children: [
        IconButton(
          tooltip: 'Keranjang E-Book',
          onPressed: _openCart,
          icon: const Icon(Icons.shopping_cart_outlined, color: Colors.white),
        ),
        if (cartCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
              decoration: BoxDecoration(
                color: AppColors.danger,
                borderRadius: BorderRadius.circular(10),
              ),
              child: Text(
                '$cartCount',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildBerandaTab(int cartCount) {
    final authState = context.watch<AuthCubit>().state;
    final catalogState = context.watch<CatalogCubit>().state;
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final titleColor = isDark ? AppColors.darkText : AppColors.textDark;
    final topPad = MediaQuery.of(context).padding.top;

    final rekomendasi = catalogState.ebooks
        .where((b) => b.shelf == 'rekomendasi')
        .toList();
    final terlaris =
        catalogState.ebooks.where((b) => b.shelf == 'terlaris').toList();

    return RefreshIndicator(
      onRefresh: () => context.read<CatalogCubit>().syncCatalog(),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          Container(
            padding: EdgeInsets.fromLTRB(20, topPad + 16, 16, 24),
            decoration: const BoxDecoration(
              gradient: AppColors.heroGradient,
              borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            authState.isLoggedIn
                                ? 'Halo, ${authState.user!.name} 👋'
                                : 'IKAPI Store Jawa Barat',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 20,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 2),
                          const Text(
                            'Toko E-Book Resmi Penerbit Daerah',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 12.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    _cartButton(cartCount),
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Row(
                    children: [
                      const Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Diskon Literasi Jawa Barat s.d. 25%',
                              style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 15,
                              ),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Koleksi e-book resmi anggota IKAPI Jabar langsung di genggaman Anda.',
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton(
                        onPressed: () => setState(() => _tabIndex = 1),
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: AppColors.primary,
                        ),
                        child: const Text('Jelajahi'),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          SyncStatusBar(
            lastSync: catalogState.lastSync,
            isSyncing: catalogState.isSyncing,
            isDemoMode: catalogState.isDemoMode,
            onSyncTap: () => context.read<CatalogCubit>().syncCatalog(),
          ),
          const SizedBox(height: 18),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Kategori E-Book',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 40,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              itemCount: catalogState.categories.length,
              itemBuilder: (context, index) {
                final cat = catalogState.categories[index];
                return Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ActionChip(
                    label: Text(cat.name),
                    onPressed: () {
                      context.read<CatalogCubit>().setCategory(cat.id);
                      setState(() => _tabIndex = 1);
                    },
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          _buildShelfSection(
            title: 'Rekomendasi Pilihan',
            books: rekomendasi.isEmpty ? catalogState.ebooks : rekomendasi,
            titleColor: titleColor,
          ),
          const SizedBox(height: 18),
          _buildShelfSection(
            title: 'E-Book Terlaris',
            books: terlaris.isEmpty ? catalogState.ebooks : terlaris,
            titleColor: titleColor,
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Agenda Literasi IKAPI Jabar',
              style: TextStyle(
                fontSize: 16.5,
                fontWeight: FontWeight.bold,
                color: titleColor,
              ),
            ),
          ),
          const SizedBox(height: 10),
          ...DemoCatalog.agenda.map(
            (item) => Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 10),
              child: Card(
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.14),
                    child: const Icon(
                      Icons.event_available_rounded,
                      color: AppColors.primary,
                    ),
                  ),
                  title: Text(
                    item.title,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text('${item.dateLabel} • ${item.location}'),
                ),
              ),
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }

  Widget _buildShelfSection({
    required String title,
    required List<Ebook> books,
    required Color titleColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: TextStyle(
                    fontSize: 16.5,
                    fontWeight: FontWeight.bold,
                    color: titleColor,
                  ),
                ),
              ),
              TextButton(
                onPressed: () => setState(() => _tabIndex = 1),
                child: const Text('Semua'),
              ),
            ],
          ),
        ),
        SizedBox(
          height: 222,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: books.length,
            itemBuilder: (context, index) {
              final book = books[index];
              return GestureDetector(
                onTap: () => _openDetail(book),
                child: Container(
                  width: 132,
                  margin: const EdgeInsets.only(right: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EbookCover(ebook: book, width: 132, height: 158),
                      const SizedBox(height: 8),
                      Text(
                        book.title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 13,
                          color: titleColor,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        book.isOwned
                            ? 'Di Perpustakaan'
                            : formatRupiah(book.finalPrice),
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: book.isOwned
                              ? AppColors.success
                              : AppColors.primary,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildKatalogTab(int cartCount) {
    final catalogState = context.watch<CatalogCubit>().state;
    final filtered = catalogState.filteredEbooks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Katalog E-Book'),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'Urutkan',
            icon: const Icon(Icons.sort_rounded),
            onSelected: (v) => context.read<CatalogCubit>().setSortBy(v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'terbaru', child: Text('Terbaru')),
              PopupMenuItem(value: 'termurah', child: Text('Harga Termurah')),
              PopupMenuItem(value: 'termahal', child: Text('Harga Termahal')),
              PopupMenuItem(value: 'diskon', child: Text('Diskon Terbesar')),
            ],
          ),
          IconButton(
            onPressed: _openCart,
            icon: Badge.count(
              count: cartCount,
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
            child: TextField(
              controller: _searchController,
              onChanged: (q) => context.read<CatalogCubit>().setSearchQuery(q),
              decoration: InputDecoration(
                hintText: 'Cari judul e-book, penulis, atau penerbit...',
                prefixIcon: const Icon(Icons.search_rounded),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          context.read<CatalogCubit>().setSearchQuery('');
                        },
                      ),
              ),
            ),
          ),
          SizedBox(
            height: 42,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 16),
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: FilterChip(
                    label: const Text('Semua'),
                    selected: catalogState.selectedCategoryId == null,
                    onSelected: (_) =>
                        context.read<CatalogCubit>().setCategory(null),
                  ),
                ),
                ...catalogState.categories.map(
                  (cat) => Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: FilterChip(
                      label: Text(cat.name),
                      selected: catalogState.selectedCategoryId == cat.id,
                      onSelected: (_) =>
                          context.read<CatalogCubit>().setCategory(cat.id),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 8),
          Expanded(
            child: catalogState.isLoading && filtered.isEmpty
                ? const Center(child: CircularProgressIndicator())
                : filtered.isEmpty
                    ? const Center(
                        child: Text(
                          'E-book tidak ditemukan',
                          style: TextStyle(color: AppColors.textMuted),
                        ),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 20),
                        itemCount: filtered.length,
                        itemBuilder: (context, index) => EbookCard(
                          ebook: filtered[index],
                          onTap: () => _openDetail(filtered[index]),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildPerpustakaanTab(int cartCount) {
    final owned = context.watch<CatalogCubit>().state.ownedEbooks;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Perpustakaan Saya'),
        actions: [
          IconButton(
            onPressed: _openCart,
            icon: Badge.count(
              count: cartCount,
              isLabelVisible: cartCount > 0,
              child: const Icon(Icons.shopping_cart_outlined),
            ),
          ),
        ],
      ),
      body: owned.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.local_library_outlined,
                      size: 64,
                      color: AppColors.textMuted,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Perpustakaan Anda masih kosong',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'E-book yang sudah dibeli akan tersimpan secara lokal dan dapat dibaca kapan saja.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textMuted),
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => setState(() => _tabIndex = 1),
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: const Text('Cari E-Book'),
                    ),
                  ],
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: owned.length,
              itemBuilder: (context, index) {
                final book = owned[index];
                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        EbookCover(
                          ebook: book,
                          width: 72,
                          height: 104,
                          radius: 10,
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                book.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                book.authorName,
                                style: const TextStyle(
                                  fontSize: 12.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 10),
                              LinearProgressIndicator(
                                value: book.readingProgress / 100,
                                minHeight: 6,
                                borderRadius: BorderRadius.circular(6),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Progres baca: ${book.readingProgress}% • Hal ${book.lastPage}',
                                style: const TextStyle(
                                  fontSize: 11.5,
                                  color: AppColors.textMuted,
                                ),
                              ),
                              const SizedBox(height: 8),
                              FilledButton.tonalIcon(
                                onPressed: () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReaderPage(ebook: book),
                                  ),
                                ),
                                icon: const Icon(Icons.menu_book_rounded, size: 18),
                                label: const Text('Baca E-Book'),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget _buildAkunTab() {
    final authState = context.watch<AuthCubit>().state;
    final isDark = context.watch<ThemeCubit>().isDark;
    final catalogState = context.watch<CatalogCubit>().state;

    return Scaffold(
      appBar: AppBar(title: const Text('Akun & Pengaturan')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppColors.primary,
                    child: Text(
                      authState.isLoggedIn
                          ? authState.user!.name[0].toUpperCase()
                          : 'T',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          authState.isLoggedIn
                              ? authState.user!.name
                              : 'Pembaca Tamu',
                          style: const TextStyle(
                            fontSize: 16.5,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          authState.isLoggedIn
                              ? authState.user!.email
                              : 'Masuk untuk sinkronisasi akun VPS',
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (!authState.isLoggedIn)
                    FilledButton(
                      onPressed: _openLogin,
                      style: FilledButton.styleFrom(
                        backgroundColor: AppColors.primary,
                      ),
                      child: const Text('Masuk'),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_rounded : Icons.light_mode_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('Dark Mode / Bright Mode'),
                  subtitle: Text(
                    isDark ? 'Mode Gelap aktif' : 'Mode Terang aktif',
                  ),
                  value: isDark,
                  onChanged: (_) => context.read<ThemeCubit>().toggleTheme(),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.receipt_long_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('Riwayat Pesanan'),
                  subtitle: const Text('Lihat invoice pembelian e-book'),
                  trailing: const Icon(Icons.chevron_right_rounded),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const OrderHistoryPage(),
                    ),
                  ),
                ),
                const Divider(height: 1),
                ListTile(
                  leading: const Icon(
                    Icons.cloud_queue_rounded,
                    color: AppColors.primary,
                  ),
                  title: const Text('Endpoint REST API VPS'),
                  subtitle: Text(
                    '${ApiConfig.baseUrl}\nStatus: ${catalogState.isDemoMode ? "Mode Demo UI + SQLite Lokal" : "Terhubung ke VPS"}',
                  ),
                  isThreeLine: true,
                ),
              ],
            ),
          ),
          if (authState.isLoggedIn) ...[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: () => context.read<AuthCubit>().logout(),
              icon: const Icon(Icons.logout_rounded),
              label: const Text('Logout'),
              style: OutlinedButton.styleFrom(
                foregroundColor: AppColors.danger,
                side: const BorderSide(color: AppColors.danger),
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
