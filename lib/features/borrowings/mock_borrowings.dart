import '../books/mock_books.dart';
import 'book.dart';
import 'borrowing.dart';
import 'borrowing_item.dart';

class MockBorrowings {
  static final List<Borrowing> borrowings = [
    Borrowing(
      id: 1,
      userId: 1,
      userName: 'Mahmoud',
      location: 'Damascus',
      paymentInfo: 'Cash on delivery',
      status: 'قيد التحضير',
      items: [
        BorrowingItem(
          book: Book.fromJson(MockBooks.books[0]),
          quantity: 1,
          returnDate: DateTime.now().add(const Duration(days: 10)),
        ),
      ],
    ),
    Borrowing(
      id: 2,
      userId: 1,
      userName: 'Mahmoud',
      location: 'Damascus',
      paymentInfo: 'Cash on delivery',
      status: 'تم الإرسال',
      items: [
        BorrowingItem(
          book: Book.fromJson(MockBooks.books[1]),
          quantity: 1,
          returnDate: DateTime.now().add(const Duration(days: 15)),
        ),
      ],
    ),
    Borrowing(
      id: 3,
      userId: 1,
      userName: 'Mahmoud',
      location: 'Damascus',
      paymentInfo: 'Cash on delivery',
      status: 'مستلمة',
      paymentStatus: 'مدفوع',
      items: [
        BorrowingItem(
          book: Book.fromJson(MockBooks.books[4]),
          quantity: 1,
          returnDate: DateTime.now().add(const Duration(days: 20)),
        ),
      ],
    ),
  ];

  static int nextBorrowingId() {
    int maxId = 0;

    for (final borrowing in borrowings) {
      if (borrowing.id > maxId) {
        maxId = borrowing.id;
      }
    }

    return maxId + 1;
  }
}
