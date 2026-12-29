import 'package:flutter/material.dart';
import '../../core/app_colors.dart';
import '../widgets/book_grid.dart';
import 'mock_books.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key, required this.categories});

  final List<dynamic> categories;

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  String _query = '';
  int _categoryId = 0; // 0 تعني كل التصنيفات

  @override
  Widget build(BuildContext context) {
    final q = _query.trim().toLowerCase();
    final started = q.isNotEmpty || _categoryId != 0;
    final results = MockBooks.books.where((b) {
      final inCategory = _categoryId == 0 || b['category_id'] == _categoryId;
      final matches = (b['title'] as String).toLowerCase().contains(q);
      return inCategory && matches;
    }).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text('Search'),
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    autofocus: true,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: const InputDecoration(
                      hintText: 'Book title',
                      prefixIcon: Icon(Icons.search),
                      filled: true,
                      fillColor: AppColors.card,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                DropdownButton<int>(
                  value: _categoryId,
                  onChanged: (v) => setState(() => _categoryId = v!),
                  items: [
                    const DropdownMenuItem(value: 0, child: Text('All')),
                    for (final c in widget.categories)
                      DropdownMenuItem(value: c['id'] as int, child: Text(c['name'] as String)),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: started
                ? BookGrid(books: results, categories: widget.categories)
                : const Center(child: Text('Type a title or choose a category')),
          ),
        ],
      ),
    );
  }
}
