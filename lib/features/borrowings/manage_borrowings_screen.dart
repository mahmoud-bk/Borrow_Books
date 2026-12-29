import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../auth/mock_users.dart';
import 'borrowing.dart';
import 'mock_borrowings.dart';
import 'borrowing_details_screen.dart';

class ManageBorrowingsScreen extends StatefulWidget {
  const ManageBorrowingsScreen({super.key});

  @override
  State<ManageBorrowingsScreen> createState() =>
      _ManageBorrowingsScreenState();
}

class _ManageBorrowingsScreenState
    extends State<ManageBorrowingsScreen> {
  String selectedFilter = 'All';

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

  Future<void> updateOrder(Borrowing borrowing) async {
    if (MockUsers.currentUser?['role'] != 'admin') {
      return;
    }

    String newStatus = borrowing.status;
    String newPaymentStatus = borrowing.paymentStatus;

    List<String> allowedStatuses;

    switch (borrowing.status) {
      case 'قيد التحضير':
        allowedStatuses = [
          'قيد التحضير',
          'تم الإرسال',
        ];
        break;

      case 'تم الإرسال':
        allowedStatuses = [
          'تم الإرسال',
          'مستلمة',
        ];
        break;

      case 'مستلمة':
        allowedStatuses = ['مستلمة'];
        break;

      default:
        allowedStatuses = [borrowing.status];
    }

    final allowedPaymentStatuses =
        borrowing.paymentStatus == 'مدفوع'
            ? ['مدفوع']
            : ['غير مدفوع', 'مدفوع'];

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: AppColors.card,
              title: Text(
                'Update Order #${borrowing.id}',
              ),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    DropdownButtonFormField<String>(
                      initialValue: newStatus,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Order Status',
                        border: OutlineInputBorder(),
                      ),
                      items: allowedStatuses.map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(statusText(status)),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            newStatus = value;
                          });
                        }
                      },
                    ),

                    const SizedBox(height: 20),

                    DropdownButtonFormField<String>(
                      initialValue: newPaymentStatus,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Payment Status',
                        border: OutlineInputBorder(),
                      ),
                      items: allowedPaymentStatuses
                          .map((status) {
                        return DropdownMenuItem(
                          value: status,
                          child: Text(
                            paymentStatusText(status),
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        if (value != null) {
                          setDialogState(() {
                            newPaymentStatus = value;
                          });
                        }
                      },
                    ),
                  ],
                ),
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
                  child: const Text('Save'),
                ),
              ],
            );
          },
        );
      },
    );

    if (confirmed != true || !mounted) return;

    if (MockUsers.currentUser?['role'] != 'admin') {
      return;
    }

    setState(() {
      borrowing.status = newStatus;
      borrowing.paymentStatus = newPaymentStatus;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Order updated successfully'),
      ),
    );
  }

  Widget buildInfoRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Row(
        children: [
          Icon(
            icon,
            size: 20,
            color: AppColors.primary,
          ),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: AppColors.secondaryText,
              ),
            ),
          ),
        ],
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

            buildInfoRow(
              Icons.person_outline,
              borrowing.userName,
            ),

            buildInfoRow(
              Icons.location_on_outlined,
              borrowing.location,
            ),

            buildInfoRow(
              Icons.payment,
              borrowing.paymentInfo,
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

            const SizedBox(height: 8),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  updateOrder(borrowing);
                },
                icon: const Icon(Icons.edit_outlined),
                label: const Text('Update Order'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin =
        MockUsers.currentUser?['role'] == 'admin';

    if (!isAdmin) {
      return Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('Manage Borrowings'),
          backgroundColor: AppColors.text,
          foregroundColor: AppColors.card,
        ),
        body: const Center(
          child: Text('Access denied'),
        ),
      );
    }

    final borrowings = MockBorrowings.borrowings
        .where(
          (borrowing) =>
              selectedFilter == 'All' ||
              borrowing.status == selectedFilter,
        )
        .toList();

    borrowings.sort(
      (a, b) => b.id.compareTo(a.id),
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Manage Borrowings'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: DropdownButtonFormField<String>(
              initialValue: selectedFilter,
              isExpanded: true,
              decoration: const InputDecoration(
                labelText: 'Filter by status',
                prefixIcon: Icon(Icons.filter_list),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: AppColors.card,
              ),
              items: const [
                DropdownMenuItem(
                  value: 'All',
                  child: Text('All Orders'),
                ),
                DropdownMenuItem(
                  value: 'قيد التحضير',
                  child: Text('Preparing'),
                ),
                DropdownMenuItem(
                  value: 'تم الإرسال',
                  child: Text('Shipped'),
                ),
                DropdownMenuItem(
                  value: 'مستلمة',
                  child: Text('Received'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    selectedFilter = value;
                  });
                }
              },
            ),
          ),

          Expanded(
            child: borrowings.isEmpty
                ? const Center(
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.receipt_long_outlined,
                          size: 80,
                          color: AppColors.primary,
                        ),
                        SizedBox(height: 16),
                        Text(
                          'No orders found',
                          style: TextStyle(
                            fontSize: 20,
                            color: AppColors.text,
                          ),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                    ),
                    itemCount: borrowings.length,
                    itemBuilder: (context, index) {
                      return buildOrderCard(
                        borrowings[index],
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}