import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../config/app_theme.dart';
import '../cubits/cart_cubit.dart';
import '../cubits/catalog_cubit.dart';
import '../models/ebook.dart';
import '../utils/helpers.dart';
import '../widgets/ebook_cover.dart';
import 'cart_page.dart';
import 'reader_page.dart';

class _BookReview {
  final String id;
  final String author;
  final String date;
  final int rating;
  final String body;
  final bool liked;

  const _BookReview({
    required this.id,
    required this.author,
    required this.date,
    required this.rating,
    required this.body,
    this.liked = false,
  });

  _BookReview copyWith({bool? liked}) => _BookReview(
        id: id,
        author: author,
        date: date,
        rating: rating,
        body: body,
        liked: liked ?? this.liked,
      );
}

class EbookDetailPage extends StatefulWidget {
  final Ebook ebook;

  const EbookDetailPage({super.key, required this.ebook});

  @override
  State<EbookDetailPage> createState() => _EbookDetailPageState();
}

class _EbookDetailPageState extends State<EbookDetailPage> {
  int _selectedRating = 0;
  final _reviewController = TextEditingController();
  late List<_BookReview> _reviews;
  bool _hasSubmittedReview = false;

  @override
  void initState() {
    super.initState();
    _reviews = [
      const _BookReview(
        id: 'REV-1',
        author: 'Siti Nurhaliza',
        date: '12 Des 2026',
        rating: 5,
        body:
            'Materinya sangat terstruktur dan mudah diikuti. Sangat membantu untuk referensi bacaan digital.',
      ),
      const _BookReview(
        id: 'REV-2',
        author: 'Bagus Pratama',
        date: '08 Des 2026',
        rating: 5,
        body:
            'Kualitas e-book terbitan anggota IKAPI Jabar rapi dan nyaman dibaca di HP.',
      ),
      const _BookReview(
        id: 'REV-3',
        author: 'Dina Marlina',
        date: '02 Des 2026',
        rating: 4,
        body:
            'Isinya padat dan aplikatif, fitur baca cuplikan juga memudahkan sebelum membeli.',
      ),
    ];
  }

  @override
  void dispose() {
    _reviewController.dispose();
    super.dispose();
  }

  String _ratingLabel(int rating) {
    return switch (rating) {
      1 => 'Rating kamu: 1/5 (Kurang)',
      2 => 'Rating kamu: 2/5 (Cukup)',
      3 => 'Rating kamu: 3/5 (Baik)',
      4 => 'Rating kamu: 4/5 (Bagus)',
      5 => 'Rating kamu: 5/5 (Sangat Bagus)',
      _ => 'Rating kamu: Belum dipilih',
    };
  }

  void _submitReview() {
    if (_selectedRating == 0) {
      showAppSnack('Pilih jumlah bintang terlebih dahulu', isError: true);
      return;
    }
    final text = _reviewController.text.trim();
    setState(() {
      _reviews.removeWhere((r) => r.id == 'REV-ME');
      _reviews.insert(
        0,
        _BookReview(
          id: 'REV-ME',
          author: 'Anda',
          date: 'Baru saja',
          rating: _selectedRating,
          body: text.isEmpty
              ? 'Memberikan penilaian $_selectedRating bintang.'
              : text,
        ),
      );
      _hasSubmittedReview = true;
    });
    showAppSnack('Penilaian berhasil dikirim');
  }

  void _removeMyReview() {
    setState(() {
      _reviews.removeWhere((r) => r.id == 'REV-ME');
      _selectedRating = 0;
      _reviewController.clear();
      _hasSubmittedReview = false;
    });
    showAppSnack('Penilaian dihapus');
  }

  Future<void> _showReportDialog(String targetLabel) async {
    String selectedReason = 'Konten tidak sesuai / menyesatkan';
    const reasons = [
      'Konten tidak sesuai / menyesatkan',
      'Pelanggaran hak cipta',
      'Spam atau bahasa tidak pantas',
      'Masalah format / file rusak',
    ];

    final submitted = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          title: Text('Laporkan $targetLabel'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Pilih alasan pelaporan untuk $targetLabel ini:',
                style: const TextStyle(fontSize: 13, color: AppColors.textMuted),
              ),
              const SizedBox(height: 8),
              ...reasons.map(
                (r) => RadioListTile<String>(
                  contentPadding: EdgeInsets.zero,
                  dense: true,
                  title: Text(r, style: const TextStyle(fontSize: 13.5)),
                  value: r,
                  groupValue: selectedReason,
                  onChanged: (val) {
                    if (val != null) setDialogState(() => selectedReason = val);
                  },
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Batal'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
              child: const Text('Kirim Laporan'),
            ),
          ],
        ),
      ),
    );

    if (submitted == true) {
      showAppSnack('Laporan $targetLabel berhasil dikirim ke tim moderasi');
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final textColor = isDark ? AppColors.darkText : AppColors.textDark;
    final surfaceNeutral =
        isDark ? AppColors.darkInput : AppColors.surfaceNeutral;
    final borderColor = isDark ? AppColors.darkBorder : AppColors.border;

    return BlocBuilder<CatalogCubit, CatalogState>(
      builder: (context, catalogState) {
        final current = catalogState.ebooks.firstWhere(
          (b) => b.id == widget.ebook.id,
          orElse: () => widget.ebook,
        );
        final inCart = context.watch<CartCubit>().state.contains(current.id);
        final related = catalogState.ebooks
            .where((b) => b.id != current.id)
            .toList()
          ..sort((a, b) {
            final aSame = a.categoryId == current.categoryId ? 0 : 1;
            final bSame = b.categoryId == current.categoryId ? 0 : 1;
            return aSame.compareTo(bSame);
          });
        final relatedBooks = related.take(4).toList();

        return Scaffold(
          appBar: AppBar(
            title: const Text('Detail E-Book'),
            actions: [
              IconButton(
                tooltip: 'Keranjang',
                onPressed: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const CartPage()),
                ),
                icon: const Icon(Icons.shopping_cart_outlined),
              ),
            ],
          ),
          body: ListView(
            padding: EdgeInsets.zero,
            children: [
              // ============================================================
              // SECTION 1: COVER + INFORMASI PRODUK & PURCHASE PANEL
              // ============================================================
              Container(
                color: Theme.of(context).cardColor,
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Container(
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(18),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withValues(alpha: 0.14),
                              blurRadius: 18,
                              offset: const Offset(0, 8),
                            ),
                          ],
                        ),
                        child: EbookCover(
                          ebook: current,
                          width: 196,
                          height: 284,
                          radius: 16,
                        ),
                      ),
                    ),
                    const SizedBox(height: 22),
                    Text(
                      current.title,
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        height: 1.25,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 8),
                    RichText(
                      text: TextSpan(
                        style: const TextStyle(
                          fontSize: 15,
                          color: AppColors.textMuted,
                        ),
                        children: [
                          const TextSpan(text: 'Karya '),
                          TextSpan(
                            text: current.authorName,
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 12,
                      runSpacing: 4,
                      children: [
                        Text(
                          'Penerbit ${current.publisherName}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.primary,
                          ),
                        ),
                        Text(
                          'Tahun Terbit ${current.publishedYear}',
                          style: const TextStyle(
                            fontSize: 13.5,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _MetaPill(
                          label: current.language,
                          bgColor: surfaceNeutral,
                          borderColor: borderColor,
                          textColor: textColor,
                        ),
                        _MetaPill(
                          label: '${current.pageCount} halaman',
                          bgColor: surfaceNeutral,
                          borderColor: borderColor,
                          textColor: textColor,
                        ),
                        _MetaPill(
                          label: current.categoryName,
                          bgColor: surfaceNeutral,
                          borderColor: borderColor,
                          textColor: textColor,
                        ),
                      ],
                    ),
                    const SizedBox(height: 20),
                    const Text(
                      'HARGA LISENSI BACA',
                      style: TextStyle(
                        fontSize: 11.5,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 0.8,
                        color: AppColors.textMuted,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text(
                          current.isOwned
                              ? 'Sudah Dimiliki'
                              : formatRupiah(current.finalPrice),
                          style: TextStyle(
                            fontSize: 30,
                            fontWeight: FontWeight.bold,
                            color:
                                current.isOwned ? AppColors.success : textColor,
                          ),
                        ),
                        if (!current.isOwned && current.hasDiscount) ...[
                          const SizedBox(width: 10),
                          Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Text(
                              formatRupiah(current.price),
                              style: const TextStyle(
                                fontSize: 15,
                                decoration: TextDecoration.lineThrough,
                                color: AppColors.textMuted,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 18),

                    // Primary CTA
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: FilledButton.icon(
                        onPressed: current.isOwned
                            ? () => Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => ReaderPage(ebook: current),
                                  ),
                                )
                            : (inCart
                                ? () => Navigator.push(
                                      context,
                                      MaterialPageRoute(
                                        builder: (_) => const CartPage(),
                                      ),
                                    )
                                : () async {
                                    await context
                                        .read<CartCubit>()
                                        .addToCart(current.id);
                                    showAppSnack(
                                      'E-book ditambahkan ke keranjang',
                                    );
                                  }),
                        icon: Icon(
                          current.isOwned
                              ? Icons.menu_book_rounded
                              : (inCart
                                  ? Icons.shopping_cart_checkout_rounded
                                  : Icons.shopping_bag_outlined),
                        ),
                        label: Text(
                          current.isOwned
                              ? 'Baca E-Book Sekarang'
                              : (inCart
                                  ? 'Lihat di Keranjang'
                                  : 'Tambah ke Keranjang'),
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),

                    // Secondary CTAs: Baca Cuplikan & Wishlist/Favorit
                    Row(
                      children: [
                        Expanded(
                          child: SizedBox(
                            height: 44,
                            child: OutlinedButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReaderPage(
                                    ebook: current,
                                    isPreview: !current.isOwned,
                                  ),
                                ),
                              ),
                              icon: const Icon(
                                Icons.auto_stories_outlined,
                                color: AppColors.primary,
                                size: 19,
                              ),
                              label: const Text(
                                'Baca Cuplikan',
                                style: TextStyle(fontWeight: FontWeight.w600),
                              ),
                              style: OutlinedButton.styleFrom(
                                foregroundColor: textColor,
                                side: BorderSide(color: borderColor),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        SizedBox(
                          width: 44,
                          height: 44,
                          child: OutlinedButton(
                            onPressed: () {
                              context
                                  .read<CatalogCubit>()
                                  .toggleBookmark(current.id);
                              showAppSnack(
                                current.isBookmarked
                                    ? 'Dihapus dari favorit'
                                    : 'Ditambahkan ke favorit',
                              );
                            },
                            style: OutlinedButton.styleFrom(
                              padding: EdgeInsets.zero,
                              side: BorderSide(color: borderColor),
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Icon(
                              current.isBookmarked
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: current.isBookmarked
                                  ? AppColors.danger
                                  : AppColors.textMuted,
                              size: 20,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),

                    // Laporkan Buku
                    TextButton.icon(
                      onPressed: () => _showReportDialog('Buku'),
                      icon: const Icon(Icons.flag_outlined, size: 18),
                      label: const Text('Laporkan'),
                      style: TextButton.styleFrom(
                        foregroundColor: AppColors.textMuted,
                        padding: const EdgeInsets.symmetric(horizontal: 6),
                      ),
                    ),
                  ],
                ),
              ),

              Divider(height: 1, color: borderColor),

              // ============================================================
              // SECTION 2: SINOPSIS & DETAIL BUKU
              // ============================================================
              Container(
                color: Theme.of(context).cardColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Sinopsis',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      current.description,
                      style: TextStyle(
                        fontSize: 14.5,
                        height: 1.65,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Detail Buku',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: textColor,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: surfaceNeutral,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: [
                          _DetailRow(
                            label: 'Penulis',
                            value: current.authorName,
                            borderColor: borderColor,
                          ),
                          _DetailRow(
                            label: 'Penerbit',
                            value: current.publisherName,
                            isPrimary: true,
                            borderColor: borderColor,
                          ),
                          _DetailRow(
                            label: 'Tahun Terbit',
                            value: '${current.publishedYear}',
                            borderColor: borderColor,
                          ),
                          _DetailRow(
                            label: 'Bahasa',
                            value: current.language,
                            borderColor: borderColor,
                          ),
                          _DetailRow(
                            label: 'ISBN',
                            value: current.isbn,
                            borderColor: borderColor,
                          ),
                          _DetailRow(
                            label: 'Jumlah Halaman',
                            value: '${current.pageCount} halaman',
                            borderColor: borderColor,
                          ),
                          _DetailRow(
                            label: 'Kategori',
                            value: current.categoryName,
                            showDivider: false,
                            borderColor: borderColor,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              Divider(height: 1, color: borderColor),

              // ============================================================
              // SECTION 3: ULASAN PEMBACA (RATING INTERAKTIF + LIST)
              // ============================================================
              Container(
                color: Theme.of(context).cardColor,
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          'Ulasan Pembaca',
                          style: TextStyle(
                            fontSize: 20,
                            fontWeight: FontWeight.bold,
                            color: textColor,
                          ),
                        ),
                        Text(
                          '${_reviews.length} ulasan',
                          style: const TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w500,
                            color: AppColors.textMuted,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),

                    // Interactive Rating & Review Card
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Beri Penilaian',
                            style: TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 4),
                          const Text(
                            'Bagaimana pendapatmu tentang buku ini?',
                            style: TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Row(
                            children: List.generate(5, (i) {
                              final star = i + 1;
                              final active = star <= _selectedRating;
                              return InkWell(
                                borderRadius: BorderRadius.circular(20),
                                onTap: () =>
                                    setState(() => _selectedRating = star),
                                child: Padding(
                                  padding: const EdgeInsets.all(4),
                                  child: Icon(
                                    active
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 32,
                                    color: active
                                        ? AppColors.warning
                                        : AppColors.textMuted,
                                  ),
                                ),
                              );
                            }),
                          ),
                          const SizedBox(height: 6),
                          Text(
                            _ratingLabel(_selectedRating),
                            style: const TextStyle(
                              fontSize: 12.5,
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Text(
                            'Tulis Ulasan (Opsional)',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.bold,
                              color: textColor,
                            ),
                          ),
                          const SizedBox(height: 6),
                          TextField(
                            controller: _reviewController,
                            maxLines: 3,
                            decoration: const InputDecoration(
                              hintText:
                                  'Tuliskan pengalaman atau kesan membaca buku ini...',
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              FilledButton(
                                onPressed: _submitReview,
                                style: FilledButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                child: const Text('Kirim Penilaian'),
                              ),
                              if (_hasSubmittedReview) ...[
                                const SizedBox(width: 10),
                                OutlinedButton(
                                  onPressed: _removeMyReview,
                                  child: const Text('Hapus Penilaian'),
                                ),
                              ],
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Reviews List
                    Container(
                      padding: const EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: Theme.of(context).cardColor,
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(color: borderColor),
                      ),
                      child: Column(
                        children: List.generate(_reviews.length, (idx) {
                          final rev = _reviews[idx];
                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (idx > 0) Divider(height: 24, color: borderColor),
                              Row(
                                children: [
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          rev.author,
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: textColor,
                                          ),
                                        ),
                                        Text(
                                          rev.date,
                                          style: const TextStyle(
                                            fontSize: 12,
                                            color: AppColors.textMuted,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  PopupMenuButton<String>(
                                    icon: const Icon(
                                      Icons.more_horiz_rounded,
                                      color: AppColors.textMuted,
                                    ),
                                    onSelected: (action) {
                                      if (action == 'like') {
                                        setState(() {
                                          _reviews[idx] =
                                              rev.copyWith(liked: !rev.liked);
                                        });
                                      } else if (action == 'report') {
                                        _showReportDialog('Komentar');
                                      }
                                    },
                                    itemBuilder: (_) => [
                                      PopupMenuItem(
                                        value: 'like',
                                        child: Text(
                                          rev.liked ? 'Batal Suka' : 'Suka',
                                        ),
                                      ),
                                      const PopupMenuItem(
                                        value: 'report',
                                        child: Text('Laporkan Komentar'),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: List.generate(
                                  5,
                                  (s) => Icon(
                                    s < rev.rating
                                        ? Icons.star_rounded
                                        : Icons.star_outline_rounded,
                                    size: 16,
                                    color: AppColors.warning,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 6),
                              Text(
                                rev.body,
                                style: TextStyle(
                                  fontSize: 13.5,
                                  height: 1.5,
                                  color: textColor,
                                ),
                              ),
                              if (rev.liked) ...[
                                const SizedBox(height: 6),
                                const Row(
                                  children: [
                                    Icon(
                                      Icons.thumb_up_alt_rounded,
                                      size: 14,
                                      color: AppColors.primary,
                                    ),
                                    SizedBox(width: 4),
                                    Text(
                                      'Disukai',
                                      style: TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.w600,
                                        color: AppColors.primary,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ],
                          );
                        }),
                      ),
                    ),
                  ],
                ),
              ),

              Divider(height: 1, color: borderColor),

              // ============================================================
              // SECTION 4: BUKU TERKAIT
              // ============================================================
              if (relatedBooks.isNotEmpty)
                Container(
                  color: Theme.of(context).cardColor,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Buku Terkait',
                              style: TextStyle(
                                fontSize: 20,
                                fontWeight: FontWeight.bold,
                                color: textColor,
                              ),
                            ),
                            TextButton.icon(
                              onPressed: () => Navigator.pop(context),
                              icon: const Icon(Icons.arrow_forward_rounded, size: 17),
                              label: const Text('Lihat Semua'),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        height: 224,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 20),
                          itemCount: relatedBooks.length,
                          itemBuilder: (context, index) {
                            final item = relatedBooks[index];
                            return GestureDetector(
                              onTap: () => Navigator.pushReplacement(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => EbookDetailPage(ebook: item),
                                ),
                              ),
                              child: Container(
                                width: 130,
                                margin: const EdgeInsets.only(right: 12),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    EbookCover(
                                      ebook: item,
                                      width: 130,
                                      height: 158,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      item.title,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      formatRupiah(item.finalPrice),
                                      style: const TextStyle(
                                        fontSize: 12,
                                        fontWeight: FontWeight.bold,
                                        color: AppColors.primary,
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
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

class _MetaPill extends StatelessWidget {
  final String label;
  final Color bgColor;
  final Color borderColor;
  final Color textColor;

  const _MetaPill({
    required this.label,
    required this.bgColor,
    required this.borderColor,
    required this.textColor,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: bgColor,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: borderColor),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 12.5,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _DetailRow extends StatelessWidget {
  final String label;
  final String value;
  final bool isPrimary;
  final bool showDivider;
  final Color borderColor;

  const _DetailRow({
    required this.label,
    required this.value,
    this.isPrimary = false,
    this.showDivider = true,
    required this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 130,
                child: Text(
                  label,
                  style: const TextStyle(
                    fontSize: 13.5,
                    color: AppColors.textMuted,
                  ),
                ),
              ),
              Expanded(
                child: Text(
                  value,
                  textAlign: TextAlign.right,
                  style: TextStyle(
                    fontSize: 13.5,
                    fontWeight: FontWeight.bold,
                    color: isPrimary ? AppColors.primary : null,
                  ),
                ),
              ),
            ],
          ),
        ),
        if (showDivider) Divider(height: 1, color: borderColor),
      ],
    );
  }
}
