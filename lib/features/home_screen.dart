import 'package:flutter/material.dart';

import '../../core/app_colors.dart';
import 'books/add_books_screen.dart';
import 'auth_service.dart';
import '../../core/api_client.dart';
import 'login_screen.dart';
import 'books/books_service.dart';
import 'books/mock_books.dart';
import 'books/search_screen.dart';
import 'widgets/book_grid.dart';
import 'widgets/category_chips.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService(ApiClient());

  Future<void> _logout(BuildContext context) async {
   // اساسي
    //await _authService.logout();

    //تجريبي
    await _authService.logoutMock();
    if (!context.mounted) return;

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginScreen(),
      ),
    );

  }

  List<dynamic> _categories = [];
  int? _categoryId;

  @override
  void initState() {
    super.initState();
    BookService(ApiClient()).getMockCategories().then((value) {
      if (mounted) setState(() => _categories = value);
    });
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
    if (mounted) setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final library = MockBooks.books
        .where((b) => _categoryId == null || b['category_id'] == _categoryId)
        .toList();
    final borrowed = MockBooks.books
        .where((b) => MockBooks.borrowedIds.contains(b['id']))
        .toList();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          title: const Text('BookNest', style: TextStyle(fontWeight: FontWeight.bold)),
          backgroundColor: AppColors.text,
          foregroundColor: AppColors.card,
          actions: [
            IconButton(
              onPressed: () => _open(SearchScreen(categories: _categories)),
              icon: const Icon(Icons.search),
              tooltip: 'Search',
            ),
            IconButton(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              tooltip: 'Log out',
            ),
          ],
          bottom: const TabBar(
            labelColor: AppColors.card,
            unselectedLabelColor: AppColors.primary,
            indicatorColor: AppColors.card,
            tabs: [Tab(text: 'Library'), Tab(text: 'Borrowed')],
          ),
        ),
        body: TabBarView(
          children: [
            Column(
              children: [
                CategoryChips(
                  categories: _categories,
                  selected: _categoryId,
                  onSelected: (id) => setState(() => _categoryId = id),
                ),
                Expanded(
                  child: BookGrid(
                    books: library,
                    categories: _categories,
                    onReturn: () => setState(() {}),
                  ),
                ),
              ],
            ),
            BookGrid(
              books: borrowed,
              categories: _categories,
              onReturn: () => setState(() {}),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _open(const AddBookScreen()),
          backgroundColor: AppColors.primary,
          foregroundColor: AppColors.card,
          icon: const Icon(Icons.add),
          label: const Text('Add book'),
        ),
      ),
    );
  }
}
