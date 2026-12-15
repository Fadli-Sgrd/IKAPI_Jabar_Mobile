import 'ebook.dart';

class CartItem {
  final int ebookId;
  final Ebook ebook;
  final DateTime addedAt;

  const CartItem({
    required this.ebookId,
    required this.ebook,
    required this.addedAt,
  });
}
