import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import 'mock_books.dart';

class BookDetailsScreen extends StatefulWidget {
  const BookDetailsScreen({super.key, required this.book, required this.category});

  final Map<String, dynamic> book;
  final String category;

  @override
  State<BookDetailsScreen> createState() => _BookDetailsScreenState();
}

class _BookDetailsScreenState extends State<BookDetailsScreen> {
  @override
  Widget build(BuildContext context) {
    final book = widget.book;
    final borrowed = MockBooks.borrowedIds.contains(book['id']);
    final available = (book['quantity'] as int) > 0;
    const muted = TextStyle(color: AppColors.secondaryText);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Book details'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // مكان صورة الكتاب
              Container(
                width: 130,
                height: 190,
                decoration: BoxDecoration(
                  color: AppColors.primary.withOpacity(0.18),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.menu_book_rounded, size: 64, color: AppColors.primary),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(book['title'] as String,
                        style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: AppColors.text)),
                    const SizedBox(height: 4),
                    Text(book['author'] as String, style: muted),
                    const SizedBox(height: 12),
                    Text('Category: ${widget.category}', style: muted),
                    Text('Price: ${book['price']} SYP', style: muted),
                    Text('Available: ${book['quantity']}', style: muted),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Icon(Icons.star_rounded, color: Colors.amber),
                        const SizedBox(width: 4),
                        // الكتب المضافة حديثاً ليس لها تقييم
                        Text('${book['rating'] ?? '-'} (${book['ratings_count'] ?? 0} ratings)', style: muted),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Text(book['description'] as String,
              style: const TextStyle(fontSize: 15, height: 1.6, color: AppColors.text)),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: borrowed || !available
                ? null
                : () async {
                    final confirmed = await showDialog<bool>(
                      context: context,
                      builder: (dialog) => AlertDialog(
                        title: const Text('Confirm borrowing'),
                        content: Text('Do you want to borrow “${book['title']}”?'),
                        actions: [
                          TextButton(onPressed: () => Navigator.pop(dialog, false), child: const Text('Cancel')),
                          FilledButton(onPressed: () => Navigator.pop(dialog, true), child: const Text('Confirm')),
                        ],
                      ),
                    );
                    if (confirmed != true || !context.mounted) return;
                    setState(() => MockBooks.borrowedIds.add(book['id'] as int));
                    ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Book borrowed')),
                    );
                  },
            child: Text(borrowed ? 'Borrowed' : available ? 'Borrow book' : 'Not available'),
          ),
        ),
      ),
    );
  }
}
