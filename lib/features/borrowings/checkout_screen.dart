import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import '../auth/mock_users.dart';
import 'borrowing.dart';
import 'borrowing_item.dart';
import 'cart_service.dart';
import 'mock_borrowings.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final formKey = GlobalKey<FormState>();
  final locationController = TextEditingController();

  String paymentInfo = 'Cash on delivery';
  bool isSubmitting = false;

  List<BorrowingItem> get items => CartService.items;

  @override
  void initState() {
    super.initState();

    locationController.text =
        MockUsers.currentUser?['location']?.toString() ?? '';
  }

  String formatDate(DateTime? date) {
    if (date == null) return 'Not selected';

    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> confirmOrder() async {
    if (isSubmitting) return;

    if (!formKey.currentState!.validate()) return;

    final user = MockUsers.currentUser;

    if (user == null || user['role'] != 'user') {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please log in as a borrower')),
      );
      return;
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Your cart is empty')));
      return;
    }

    final now = DateTime.now();

    final tomorrow = DateTime(now.year, now.month, now.day + 1);

    for (final item in items) {
      if (item.returnDate == null || item.returnDate!.isBefore(tomorrow)) {
        ScaffoldMessenger.of(context)
            .showSnackBar(const SnackBar(content: Text('Invalid return date')));
        return;
      }
    }

    setState(() {
      isSubmitting = true;
    });

    final borrowing = Borrowing(
      id: MockBorrowings.nextBorrowingId(),
      userId: user['id'] as int,
      userName: user['name'].toString(),
      location: locationController.text.trim(),
      paymentInfo: paymentInfo,
      items: items.map((item) {
        return BorrowingItem(
          book: item.book,
          quantity: item.quantity,
          returnDate: item.returnDate,
        );
      }).toList(),
    );

    MockBorrowings.borrowings.insert(0, borrowing);

    CartService.clear();

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return AlertDialog(
          icon: const Icon(Icons.check_circle, color: Colors.green, size: 60),
          title: const Text('Order Successful'),
          content: Text(
            'Your order #${borrowing.id} has been created successfully.',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext);
              },
              child: const Text('OK'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    Navigator.pop(context, true);
  }

  @override
  void dispose() {
    locationController.dispose();
    super.dispose();
  }

  Widget buildOrderItem(BorrowingItem item) {
    return Card(
      color: AppColors.card,
      child: ListTile(
        leading: const Icon(
          Icons.menu_book_rounded,
          color: AppColors.primary,
          size: 35,
        ),
        title: Text(
          item.book.title,
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
        subtitle: Text(
          'Quantity: ${item.quantity}\n'
          'Return: ${formatDate(item.returnDate)}',
        ),
        trailing: Text(
          '${item.subtotal.toStringAsFixed(2)} SYP',
          style: const TextStyle(
            fontWeight: FontWeight.bold,
            color: AppColors.text,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Checkout'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
      ),
      body: Form(
        key: formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const Text(
              'Order Summary',
              style: TextStyle(
                fontSize: 22,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),

            ...items.map(buildOrderItem),

            const SizedBox(height: 24),
            const Text(
              'Delivery Location',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),
            TextFormField(
              controller: locationController,
              decoration: const InputDecoration(
                labelText: 'Location',
                prefixIcon: Icon(Icons.location_on_outlined),
                border: OutlineInputBorder(),
                filled: true,
                fillColor: AppColors.card,
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter your location';
                }
                return null;
              },
            ),

            const SizedBox(height: 24),
            const Text(
              'Payment Method',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 12),

            DropdownButtonFormField<String>(
              initialValue: paymentInfo,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                filled: true,
                fillColor: AppColors.card,
                prefixIcon: Icon(Icons.payment),
              ),
              items: const [
                DropdownMenuItem(
                  value: 'Cash on delivery',
                  child: Text('Cash on delivery'),
                ),
                DropdownMenuItem(
                  value: 'Bank transfer',
                  child: Text('Bank transfer'),
                ),
              ],
              onChanged: (value) {
                if (value != null) {
                  setState(() {
                    paymentInfo = value;
                  });
                }
              },
            ),

            const SizedBox(height: 24),

            Card(
              color: AppColors.card,
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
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
                      '${CartService.totalPrice.toStringAsFixed(2)} SYP',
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

            const SizedBox(height: 20),

            ElevatedButton(
              onPressed: isSubmitting ? null : confirmOrder,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                foregroundColor: Colors.white,
                padding: const EdgeInsets.all(16),
              ),
              child: const Text('Confirm Order'),
            ),
          ],
        ),
      ),
    );
  }
}
