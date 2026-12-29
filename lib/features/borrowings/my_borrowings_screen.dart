import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../auth/mock_users.dart';
import 'borrowing.dart';
import 'mock_borrowings.dart';
import 'borrowing_details_screen.dart';

class MyBorrowingsScreen extends StatefulWidget {
  const MyBorrowingsScreen({super.key});

  @override
  State<MyBorrowingsScreen> createState() =>
      _MyBorrowingsScreenState();
}

class _MyBorrowingsScreenState
    extends State<MyBorrowingsScreen> {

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

  Color statusColor(String status) {
    switch (status) {
      case 'قيد التحضير':
        return Colors.orange;
      case 'تم الإرسال':
        return Colors.blue;
      case 'مستلمة':
        return Colors.green;
      default:
        return Colors.grey;
    }
  }

  String paymentStatusText(String status) {
    return status == 'مدفوع' ? 'Paid' : 'Unpaid';
  }

  Future<void> confirmReceipt(Borrowing borrowing) async {
    final user = MockUsers.currentUser;

    if (user == null ||
        user['role'] != 'user' ||
        borrowing.userId != user['id'] ||
        borrowing.status != 'تم الإرسال') {
      return;
    }

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Confirm Receipt'),
          content: Text(
            'Have you received order #${borrowing.id}?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: AppColors.primary,
              ),
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      borrowing.status = 'مستلمة';
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order received successfully'),
      ),
    );
  }

  Widget buildOrderCard(Borrowing borrowing) {
    final color = statusColor(borrowing.status);

    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Order #${borrowing.id}',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 6,
                  ),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    statusText(borrowing.status),
                    style: TextStyle(
                      color: color,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const Divider(height: 24),

            const Text(
              'Books',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),

            const SizedBox(height: 8),

            ...borrowing.items.map((item) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: Row(
                  children: [
                    const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.primary,
                      size: 22,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        item.book.title,
                        style: const TextStyle(
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    Text(
                      'x${item.quantity}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              );
            }),

            const Divider(height: 24),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Total',
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
                Text(
                  '${borrowing.total.toStringAsFixed(2)} SYP',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.text,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            Row(
              mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Payment Status',
                  style: TextStyle(
                    color: AppColors.secondaryText,
                  ),
                ),
                Text(
                  paymentStatusText(
                    borrowing.paymentStatus,
                  ),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: borrowing.paymentStatus == 'مدفوع'
                        ? Colors.green
                        : Colors.red,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => BorrowingDetailsScreen(
                        borrowing: borrowing,
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.receipt_long),
                label: const Text('View Details'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.text,
                ),
              ),
            ),

            if (borrowing.status == 'تم الإرسال') ...[
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  onPressed: () {
                    confirmReceipt(borrowing);
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Confirm Receipt'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: Colors.white,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = MockUsers.currentUser;

    final List<Borrowing> myBorrowings =
        user == null || user['role'] != 'user'
            ? <Borrowing>[]
            : MockBorrowings.borrowings
                .where(
                  (borrowing) =>
                      borrowing.userId == user['id'],
                )
                .toList();

    myBorrowings.sort(
      (a, b) => b.id.compareTo(a.id),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('My Borrowings'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
      ),
      body: myBorrowings.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.receipt_long_outlined,
                    size: 80,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'No borrowing orders yet',
                    style: TextStyle(
                      fontSize: 20,
                      color: AppColors.text,
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: myBorrowings.length,
              itemBuilder: (context, index) {
                return buildOrderCard(
                  myBorrowings[index],
                );
              },
            ),
    );
  }
}