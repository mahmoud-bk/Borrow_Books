import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../auth/mock_users.dart';
import '../borrowings/book.dart';
import '../borrowings/cart_service.dart';
import '../borrowings/borrow_cart_screen.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({
    super.key,
    required this.book,
    required this.category,
  });

  final Map<String, dynamic> book;
  final String category;

  @override
  State<BookDetailsScreen> createState() =>
      _BookDetailsScreenState();
}

class _BookDetailsScreenState
    extends State<BookDetailsScreen> {

  void addToCart() {
    final book = Book.fromJson(widget.book);

    final added = CartService.addBook(book);

    if (!added) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Maximum available quantity reached'),
        ),
      );
      return;
    }

    setState(() {});

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Book added to cart'),
      ),
    );
  }

  Future<void> openCart() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const BorrowCartScreen(),
      ),
    );

    if (mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final book = widget.book;

    final available = (book['quantity'] as int) > 0;

    final isBorrower =
        MockUsers.currentUser?['role'] == 'user';

    final cartQuantity = CartService.items
        .where((item) => item.book.id == book['id'])
        .fold<int>(
          0,
          (sum, item) => sum + item.quantity,
        );

    final canAdd =
        available && cartQuantity < (book['quantity'] as int);

    const muted = TextStyle(
      color: AppColors.secondaryText,
    );

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book details'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
        actions: [
          if (isBorrower)
            IconButton(
              onPressed: openCart,
              tooltip: 'Borrowing Cart',
              icon: Badge(
                label: Text('${CartService.itemCount}'),
                isLabelVisible: CartService.itemCount > 0,
                child: const Icon(
                  Icons.shopping_cart_outlined,
                ),
              ),
            ),
        ],
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 130,
                height: 190,
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(
                    alpha: 0.18,
                  ),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(
                  Icons.menu_book_rounded,
                  size: 64,
                  color: AppColors.primary,
                ),
              ),

              const SizedBox(width: 16),

              Expanded(
                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,
                  children: [
                    Text(
                      book['title'] as String,
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),

                    const SizedBox(height: 4),

                    Text(
                      book['author'] as String,
                      style: muted,
                    ),

                    const SizedBox(height: 12),

                    Text(
                      'Category: ${widget.category}',
                      style: muted,
                    ),

                    Text(
                      'Price: ${book['price']} SYP',
                      style: muted,
                    ),

                    Text(
                      'Available: ${book['quantity']}',
                      style: muted,
                    ),

                    const SizedBox(height: 12),

                    Row(
                      children: [
                        const Icon(
                          Icons.star_rounded,
                          color: Colors.amber,
                        ),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            '${book['rating'] ?? '-'} '
                            '(${book['ratings_count'] ?? 0} ratings)',
                            style: muted,
                          ),
                        ),
                      ],
                    ),

                    if (isBorrower && cartQuantity > 0) ...[
                      const SizedBox(height: 12),

                      Text(
                        'In your cart: $cartQuantity',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          Text(
            book['description']?.toString() ??
                'No description available',
            style: const TextStyle(
              fontSize: 15,
              height: 1.6,
              color: AppColors.text,
            ),
          ),
        ],
      ),

      bottomNavigationBar: isBorrower
          ? SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          padding: const EdgeInsets.symmetric(
                            vertical: 14,
                          ),
                        ),
                        onPressed: canAdd ? addToCart : null,
                        icon: const Icon(
                          Icons.add_shopping_cart,
                        ),
                        label: Text(
                          !available
                              ? 'Not available'
                              : !canAdd
                                  ? 'Maximum quantity reached'
                                  : 'Add to Cart',
                        ),
                      ),
                    ),

                    if (CartService.items.isNotEmpty) ...[
                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton.icon(
                          onPressed: openCart,
                          icon: const Icon(
                            Icons.shopping_cart_outlined,
                          ),
                          label: Text(
                            'View Cart (${CartService.itemCount})',
                          ),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.text,
                            padding:
                                const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            )
          : null,
    );
  }
}