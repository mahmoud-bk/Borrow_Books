import 'book.dart';

class BorrowingItem {
  final Book book;
  int quantity;
  DateTime? returnDate;

  BorrowingItem({required this.book, this.quantity = 1, this.returnDate});

  double get subtotal {
    return book.price * quantity;
  }
}
