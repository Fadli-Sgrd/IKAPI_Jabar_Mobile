class Ebook {
  final int id;
  final String title;
  final String slug;
  final String authorName;
  final String publisherName;
  final String categoryName;
  final int categoryId;
  final String description;
  final int price;
  final int discountPercent;
  final String isbn;
  final int pageCount;
  final int publishedYear;
  final String language;
  final String? coverUrl;
  final double rating;
  final int reviewCount;
  final String shelf; // rekomendasi, terlaris, terbaru
  final List<String> sampleChapters;
  final bool isOwned;
  final int readingProgress; // 0..100
  final int lastPage;
  final bool isBookmarked;

  const Ebook({
    required this.id,
    required this.title,
    required this.slug,
    required this.authorName,
    required this.publisherName,
    required this.categoryName,
    required this.categoryId,
    required this.description,
    required this.price,
    this.discountPercent = 0,
    required this.isbn,
    required this.pageCount,
    this.publishedYear = 2026,
    this.language = 'Bahasa Indonesia',
    this.coverUrl,
    this.rating = 4.8,
    this.reviewCount = 12,
    this.shelf = 'rekomendasi',
    this.sampleChapters = const [],
    this.isOwned = false,
    this.readingProgress = 0,
    this.lastPage = 1,
    this.isBookmarked = false,
  });

  int get finalPrice {
    if (discountPercent <= 0) return price;
    return (price * (100 - discountPercent) / 100).round();
  }

  bool get hasDiscount => discountPercent > 0;

  Ebook copyWith({
    bool? isOwned,
    int? readingProgress,
    int? lastPage,
    bool? isBookmarked,
  }) {
    return Ebook(
      id: id,
      title: title,
      slug: slug,
      authorName: authorName,
      publisherName: publisherName,
      categoryName: categoryName,
      categoryId: categoryId,
      description: description,
      price: price,
      discountPercent: discountPercent,
      isbn: isbn,
      pageCount: pageCount,
      coverUrl: coverUrl,
      rating: rating,
      reviewCount: reviewCount,
      shelf: shelf,
      sampleChapters: sampleChapters,
      isOwned: isOwned ?? this.isOwned,
      readingProgress: readingProgress ?? this.readingProgress,
      lastPage: lastPage ?? this.lastPage,
      isBookmarked: isBookmarked ?? this.isBookmarked,
    );
  }

  factory Ebook.fromJson(Map<String, dynamic> json) {
    final chapters = (json['sample_chapters'] as List<dynamic>?)
            ?.map((e) => e.toString())
            .toList() ??
        const <String>[];
    return Ebook(
      id: int.tryParse(json['id'].toString()) ?? 0,
      title: (json['title'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      authorName: (json['author_name'] ?? '').toString(),
      publisherName: (json['publisher_name'] ?? 'Penerbit IKAPI Jabar').toString(),
      categoryName: (json['category_name'] ?? 'Umum').toString(),
      categoryId: int.tryParse((json['category_id'] ?? 1).toString()) ?? 1,
      description: (json['description'] ?? '').toString(),
      price: int.tryParse((json['price'] ?? 0).toString()) ?? 0,
      discountPercent:
          int.tryParse((json['discount_percent'] ?? 0).toString()) ?? 0,
      isbn: (json['isbn'] ?? '-').toString(),
      pageCount: int.tryParse((json['page_count'] ?? 120).toString()) ?? 120,
      coverUrl: json['cover_url']?.toString(),
      rating: double.tryParse((json['rating'] ?? 4.8).toString()) ?? 4.8,
      reviewCount: int.tryParse((json['review_count'] ?? 0).toString()) ?? 0,
      shelf: (json['shelf'] ?? 'rekomendasi').toString(),
      sampleChapters: chapters,
    );
  }

  factory Ebook.fromMap(Map<String, dynamic> map) {
    final rawChapters = (map['chapters_joined'] ?? '').toString();
    return Ebook(
      id: int.parse(map['id'].toString()),
      title: (map['title'] ?? '').toString(),
      slug: (map['slug'] ?? '').toString(),
      authorName: (map['author_name'] ?? '').toString(),
      publisherName: (map['publisher_name'] ?? '').toString(),
      categoryName: (map['category_name'] ?? '').toString(),
      categoryId: int.tryParse(map['category_id'].toString()) ?? 1,
      description: (map['description'] ?? '').toString(),
      price: int.tryParse(map['price'].toString()) ?? 0,
      discountPercent: int.tryParse(map['discount_percent'].toString()) ?? 0,
      isbn: (map['isbn'] ?? '-').toString(),
      pageCount: int.tryParse(map['page_count'].toString()) ?? 120,
      coverUrl: map['cover_url'] as String?,
      rating: double.tryParse(map['rating'].toString()) ?? 4.8,
      reviewCount: int.tryParse(map['review_count'].toString()) ?? 0,
      shelf: (map['shelf'] ?? 'rekomendasi').toString(),
      sampleChapters: rawChapters.isEmpty ? const [] : rawChapters.split('|||'),
      isOwned: (map['is_owned'] ?? 0) == 1,
      readingProgress: int.tryParse((map['reading_progress'] ?? 0).toString()) ?? 0,
      lastPage: int.tryParse((map['last_page'] ?? 1).toString()) ?? 1,
      isBookmarked: (map['is_bookmarked'] ?? 0) == 1,
    );
  }

  Map<String, dynamic> toMap() => {
        'id': id,
        'title': title,
        'slug': slug,
        'author_name': authorName,
        'publisher_name': publisherName,
        'category_name': categoryName,
        'category_id': categoryId,
        'description': description,
        'price': price,
        'discount_percent': discountPercent,
        'isbn': isbn,
        'page_count': pageCount,
        'cover_url': coverUrl,
        'rating': rating,
        'review_count': reviewCount,
        'shelf': shelf,
        'chapters_joined': sampleChapters.join('|||'),
        'is_owned': isOwned ? 1 : 0,
        'reading_progress': readingProgress,
        'last_page': lastPage,
        'is_bookmarked': isBookmarked ? 1 : 0,
      };
}
