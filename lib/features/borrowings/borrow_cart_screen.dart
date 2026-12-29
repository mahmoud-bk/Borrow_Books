import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import 'borrowing_item.dart';
import 'cart_service.dart';
import 'checkout_screen.dart';

class BorrowCartScreen extends StatefulWidget {
  const BorrowCartScreen({super.key});

  @override
  State<BorrowCartScreen> createState() => _BorrowCartScreenState();
}

class _BorrowCartScreenState extends State<BorrowCartScreen> {
  List<BorrowingItem> get cartItems => CartService.items;

  DateTime get tomorrow {
    final now = DateTime.now();
    return DateTime(now.year, now.month, now.day + 1);
  }

  String formatDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')}';
  }

  Future<void> selectReturnDate(BorrowingItem item) async {
    final firstDate = tomorrow;
    final lastDate = firstDate.add(const Duration(days: 365));

    final oldDate = item.returnDate;

    final initialDate =
        oldDate != null &&
            !oldDate.isBefore(firstDate) &&
            !oldDate.isAfter(lastDate)
        ? oldDate
        : firstDate;

    final selectedDate = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: firstDate,
      lastDate: lastDate,
    );

    if (selectedDate != null && mounted) {
      setState(() {
        item.returnDate = selectedDate;
      });
    }
  }

  Future<void> proceedToCheckout() async {
    for (final item in cartItems) {
      if (item.returnDate == null || item.returnDate!.isBefore(tomorrow)) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Select a valid return date for ${item.book.title}'),
          ),
        );
        return;
      }
    }

    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => const CheckoutScreen()),
    );

    if (mounted) {
      setState(() {});
    }
  }

  Widget buildBookCard(BorrowingItem item) {
    return Card(
      color: AppColors.card,
      margin: const EdgeInsets.only(bottom: 16),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 65,
                  height: 85,
                  decoration: BoxDecoration(
                    color: AppColors.primary.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(10),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item.book.title,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: AppColors.text,
                        ),
                      ),
                      Text(
                        item.book.author,
                        style: const TextStyle(color: AppColors.secondaryText),
                      ),
                      const SizedBox(height: 8),
                      Text('${item.book.price.toStringAsFixed(2)} SYP'),
                      Text(
                        'Available: ${item.book.quantity}',
                        style: const TextStyle(color: AppColors.secondaryText),
                      ),
                      Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          IconButton(
                            onPressed: item.quantity > 1
                                ? () {
                                    setState(() {
                                      CartService.decreaseQuantity(item);
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.remove_circle_outline),
                          ),
                          Text('${item.quantity}'),
                          IconButton(
                            onPressed: item.quantity < item.book.quantity
                                ? () {
                                    setState(() {
                                      CartService.increaseQuantity(item);
                                    });
                                  }
                                : null,
                            icon: const Icon(Icons.add_circle_outline),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                IconButton(
                  onPressed: () {
                    setState(() {
                      CartService.removeItem(item);
                    });
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                ),
              ],
            ),
            const Divider(),
            const Text(
              'Return Date',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => selectReturnDate(item),
                icon: const Icon(Icons.calendar_today),
                label: Text(
                  item.returnDate == null
                      ? 'Select return date'
                      : formatDate(item.returnDate!),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                'Subtotal: ${item.subtotal.toStringAsFixed(2)} SYP',
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBottomBar() {
    return SafeArea(
      child: Container(
        color: AppColors.card,
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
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
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: proceedToCheckout,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                child: const Text('Proceed to Checkout'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Borrowing Cart'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
      ),
      body: cartItems.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.shopping_cart_outlined,
                    size: 80,
                    color: AppColors.primary,
                  ),
                  SizedBox(height: 16),
                  Text(
                    'Your cart is empty',
                    style: TextStyle(fontSize: 20, color: AppColors.text),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: cartItems.length,
              itemBuilder: (context, index) {
                return buildBookCard(cartItems[index]);
              },
            ),
      bottomNavigationBar: cartItems.isEmpty ? null : buildBottomBar(),
    );
  }
}
