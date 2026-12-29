import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../books/book_details_screen.dart';

String categoryName(List<dynamic> categories, int id) {
  for (final c in categories) {
    if (c['id'] == id) return c['name'] as String;
  }
  return '';
}

// شبكة كتب: كتابين بالسطر. كبسة أولى تعرض الشريط، وكبسة ثانية تفتح التفاصيل
class BookGrid extends StatefulWidget {
  const BookGrid({super.key, required this.books, required this.categories, this.onReturn});

  final List<Map<String, dynamic>> books;
  final List<dynamic> categories;
  final VoidCallback? onReturn;

  @override
  State<BookGrid> createState() => _BookGridState();
}

class _BookGridState extends State<BookGrid> {
  int? _openedId;

  Future<void> _tap(Map<String, dynamic> book) async {
    if (_openedId != book['id']) {
      setState(() => _openedId = book['id'] as int);
      return;
    }
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BookDetailsScreen(
          book: book,
          category: categoryName(widget.categories, book['category_id'] as int),
        ),
      ),
    );
    if (!mounted) return;
    setState(() {});
    widget.onReturn?.call();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.books.isEmpty) {
      return const Center(
        child: Text('No books here', style: TextStyle(color: AppColors.secondaryText)),
      );
    }
    return GridView.builder(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 140,
        childAspectRatio: 0.52,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: widget.books.length,
      itemBuilder: (_, i) {
        final book = widget.books[i];
        final opened = _openedId == book['id'];
        return Card(
          color: AppColors.card,
          clipBehavior: Clip.antiAlias,
          margin: EdgeInsets.zero,
          child: InkWell(
            onTap: () => _tap(book),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                  child: Container(
                    color: AppColors.primary.withOpacity(0.18),
                    child: const Icon(Icons.menu_book_rounded, size: 36, color: AppColors.primary),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Text(
                    book['title'] as String,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold, color: AppColors.text),
                  ),
                ),
                AnimatedSize(
                  duration: const Duration(milliseconds: 200),
                  child: !opened
                      ? const SizedBox(width: double.infinity)
                      : Container(
                          color: AppColors.text,
                          padding: const EdgeInsets.all(6),
                          child: Text(
                            '${categoryName(widget.categories, book['category_id'] as int)}\n${book['price']} SYP',
                            textAlign: TextAlign.center,
                            style: const TextStyle(color: AppColors.card, fontSize: 11),
                          ),
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
