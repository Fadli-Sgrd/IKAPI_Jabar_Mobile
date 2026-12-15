class Category {
  final int id;
  final String name;
  final String slug;
  final int booksCount;

  const Category({
    required this.id,
    required this.name,
    required this.slug,
    this.booksCount = 0,
  });

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: int.tryParse(json['id'].toString()) ?? 0,
      name: (json['name'] ?? '').toString(),
      slug: (json['slug'] ?? '').toString(),
      booksCount: int.tryParse((json['books_count'] ?? 0).toString()) ?? 0,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'slug': slug,
        'books_count': booksCount,
      };
}
