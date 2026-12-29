import 'package:flutter/material.dart';

import '../core/app_colors.dart';
import '../core/api_client.dart';

import 'books/add_books_screen.dart';
import 'auth_service.dart';
import 'login_screen.dart';
import 'books/books_service.dart';
import 'books/mock_books.dart';
import 'books/search_screen.dart';
import 'widgets/book_grid.dart';
import 'widgets/category_chips.dart';

import 'auth/mock_users.dart';
import 'borrowings/cart_service.dart';
import 'borrowings/borrow_cart_screen.dart';
import 'borrowings/my_borrowings_screen.dart';
import 'borrowings/manage_borrowings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final AuthService _authService = AuthService(ApiClient());

  List<dynamic> _categories = [];
  int? _categoryId;

  bool get isAdmin => MockUsers.currentUser?['role'] == 'admin';

  bool get isBorrower => MockUsers.currentUser?['role'] == 'user';

  @override
  void initState() {
    super.initState();

    BookService(ApiClient()).getMockCategories().then((value) {
      if (mounted) {
        setState(() {
          _categories = value;
        });
      }
    });
  }

  Future<void> _logout(BuildContext context) async {
    await _authService.logoutMock();

    if (!context.mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(builder: (_) => const LoginScreen()),
      (route) => false,
    );
  }

  Future<void> _open(Widget screen) async {
    await Navigator.push(context, MaterialPageRoute(builder: (_) => screen));

    if (mounted) {
      setState(() {});
    }
  }

  Widget buildLibrary() {
    final library = MockBooks.books
        .where(
          (book) => _categoryId == null || book['category_id'] == _categoryId,
        )
        .toList();

    return Column(
      children: [
        CategoryChips(
          categories: _categories,
          selected: _categoryId,
          onSelected: (id) {
            setState(() {
              _categoryId = id;
            });
          },
        ),

        Expanded(
          child: BookGrid(
            books: library,
            categories: _categories,
            onReturn: () {
              setState(() {});
            },
          ),
        ),
      ],
    );
  }

  Widget buildOrdersTab() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              isAdmin
                  ? Icons.admin_panel_settings_outlined
                  : Icons.receipt_long_outlined,
              size: 85,
              color: AppColors.primary,
            ),

            const SizedBox(height: 20),

            Text(
              isAdmin ? 'Manage Borrowings' : 'My Borrowings',
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: AppColors.text,
              ),
            ),

            const SizedBox(height: 12),

            Text(
              isAdmin
                  ? 'View and manage all borrowing orders'
                  : 'View and track your borrowing orders',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontSize: 16,
                color: AppColors.secondaryText,
              ),
            ),

            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () {
                  if (isAdmin) {
                    _open(const ManageBorrowingsScreen());
                  } else if (isBorrower) {
                    _open(const MyBorrowingsScreen());
                  }
                },
                style: FilledButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.all(16),
                ),
                icon: const Icon(Icons.receipt_long),
                label: Text(isAdmin ? 'Manage Orders' : 'View My Orders'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (!isAdmin && !isBorrower) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: ElevatedButton(
            onPressed: () => _logout(context),
            child: const Text('Return to Login'),
          ),
        ),
      );
    }

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        backgroundColor: AppColors.background,

        appBar: AppBar(
          title: const Text(
            'BookNest',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),

          backgroundColor: AppColors.text,
          foregroundColor: AppColors.card,

          actions: [
            IconButton(
              onPressed: () {
                _open(SearchScreen(categories: _categories));
              },
              icon: const Icon(Icons.search),
              tooltip: 'Search',
            ),

            if (isBorrower)
              IconButton(
                onPressed: () {
                  _open(const BorrowCartScreen());
                },
                tooltip: 'Borrowing Cart',
                icon: Badge(
                  label: Text('${CartService.itemCount}'),
                  isLabelVisible: CartService.itemCount > 0,
                  child: const Icon(Icons.shopping_cart_outlined),
                ),
              ),

            IconButton(
              onPressed: () => _logout(context),
              icon: const Icon(Icons.logout),
              tooltip: 'Log out',
            ),
          ],

          bottom: TabBar(
            labelColor: AppColors.card,
            unselectedLabelColor: AppColors.primary,
            indicatorColor: AppColors.card,
            tabs: [
              const Tab(text: 'Library'),
              Tab(text: isAdmin ? 'Manage Orders' : 'My Borrowings'),
            ],
          ),
        ),

        body: TabBarView(children: [buildLibrary(), buildOrdersTab()]),

        floatingActionButton: isAdmin
            ? FloatingActionButton.extended(
                onPressed: () {
                  _open(const AddBookScreen());
                },
                backgroundColor: AppColors.primary,
                foregroundColor: AppColors.card,
                icon: const Icon(Icons.add),
                label: const Text('Add book'),
              )
            : null,
      ),
    );
  }
}
