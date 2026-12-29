import 'book.dart';
import 'borrowing_item.dart';

class CartService {
  static final List<BorrowingItem> items = [];

  static bool addBook(Book book) {
    if (book.quantity <= 0) {
      return false;
    }

    final index = items.indexWhere((item) => item.book.id == book.id);

    if (index != -1) {
      if (items[index].quantity < book.quantity) {
        items[index].quantity++;
        return true;
      }

      return false;
    }

    items.add(BorrowingItem(book: book));
    return true;
  }

  static void increaseQuantity(BorrowingItem item) {
    if (item.quantity < item.book.quantity) {
      item.quantity++;
    }
  }

  static void decreaseQuantity(BorrowingItem item) {
    if (item.quantity > 1) {
      item.quantity--;
    }
  }

  static void removeItem(BorrowingItem item) {
    items.remove(item);
  }

  static double get totalPrice {
    return items.fold<double>(0, (sum, item) => sum + item.subtotal);
  }

  static int get itemCount {
    return items.fold<int>(0, (sum, item) => sum + item.quantity);
  }

  static void clear() {
    items.clear();
  }
}
