import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'borrowing.dart';

class BorrowingDetailsScreen extends StatelessWidget {
  final Borrowing borrowing;

  const BorrowingDetailsScreen({
    super.key,
    required this.borrowing,
  });

  String formatDate(DateTime? date) {
    if (date == null) return 'Not selected';

    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  String statusText(String status) {
    switch (status) {
      case 'قيد التحضير':
        return 'Preparing';
      case 'تم الإرسال':
        return 'Shipped';
      case 'مستلمة':
        return 'Received';
      default:
        return status;
    }
  }

  String paymentStatusText(String status) {
    switch (status) {
      case 'مدفوع':
        return 'Paid';
      case 'غير مدفوع':
        return 'Unpaid';
      default:
        return status;
    }
  }

  Widget infoRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 15,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.end,
              style: const TextStyle(
                color: AppColors.text,
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: Text('Order #${borrowing.id}'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text(
            'Order Information',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),
          const SizedBox(height: 12),

          Card(
            color: AppColors.card,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  infoRow(
                    'Borrower',
                    borrowing.userName,
                  ),
                  const Divider(),
                  infoRow(
                    'Location',
                    borrowing.location,
                  ),
                  const Divider(),
                  infoRow(
                    'Payment Method',
                    borrowing.paymentInfo,
                  ),
                  const Divider(),
                  infoRow(
                    'Order Status',
                    statusText(borrowing.status),
                  ),
                  const Divider(),
                  infoRow(
                    'Payment Status',
                    paymentStatusText(
                      borrowing.paymentStatus,
                    ),
                  ),
                ],
              ),
            ),
          ),

          const SizedBox(height: 24),

          const Text(
            'Borrowed Books',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
          ),

          const SizedBox(height: 12),

          ...borrowing.items.map((item) {
            return Card(
              color: AppColors.card,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 60,
                          height: 80,
                          decoration: BoxDecoration(
                            color: AppColors.primary.withValues(
                              alpha: 0.18,
                            ),
                            borderRadius:
                                BorderRadius.circular(10),
                          ),
                          child: const Icon(
                            Icons.menu_book_rounded,
                            color: AppColors.primary,
                            size: 35,
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                                CrossAxisAlignment.start,
                            children: [
                              Text(
                                item.book.title,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight:
                                      FontWeight.bold,
                                  color: AppColors.text,
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                item.book.author,
                                style: const TextStyle(
                                  color:
                                      AppColors.secondaryText,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),

                    const Divider(),

                    infoRow(
                      'Quantity',
                      item.quantity.toString(),
                    ),
                    infoRow(
                      'Price',
                      '${item.book.price.toStringAsFixed(2)} SYP',
                    ),
                    infoRow(
                      'Return Date',
                      formatDate(item.returnDate),
                    ),
                    infoRow(
                      'Subtotal',
                      '${item.subtotal.toStringAsFixed(2)} SYP',
                    ),
                  ],
                ),
              ),
            );
          }),

          const SizedBox(height: 12),

          Card(
            color: AppColors.card,
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                mainAxisAlignment:
                    MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Total',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                  Text(
                    '${borrowing.total.toStringAsFixed(2)} SYP',
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}