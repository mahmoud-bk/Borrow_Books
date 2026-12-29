import 'borrowing_item.dart';

class Borrowing {
  final int id;
  final int userId;
  final String userName;
  final String location;
  final String paymentInfo;
  final List<BorrowingItem> items;

  String status;
  String paymentStatus;

  Borrowing({
    required this.id,
    required this.userId,
    required this.userName,
    required this.location,
    required this.paymentInfo,
    required this.items,
    this.status = 'قيد التحضير',
    this.paymentStatus = 'غير مدفوع',
  });

  double get total {
    return items.fold<double>(0, (sum, item) => sum + item.subtotal);
  }
}
