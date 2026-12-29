import 'package:dio/dio.dart';
import '../../core/api_client.dart';
import 'mock_books.dart';
class BookService {
  final ApiClient apiClient;

  BookService(this.apiClient);

  Future<List<dynamic>> getCategories() async {
    final Response response = await apiClient.dio.get(
      '/categories',
    );

    return response.data as List<dynamic>;
  }
  //بيانات تجريبية
  Future<List<dynamic>> getMockCategories() async {
    return [
      {
        'id': 1,
        'name': 'Programming',
        'available_books_count': 12,
      },
      {
        'id': 2,
        'name': 'Engineering',
        'available_books_count': 8,
      },
      {
        'id': 3,
        'name': 'History',
        'available_books_count': 5,
      },
      {
        'id': 4,
        'name': 'Literature',
        'available_books_count': 10,
      },
    ];
  }
  Future<void> addBook({
    required int categoryId,
    required String title,
    required String author,
    required int quantity,
    required double price,
    required String description,
  }) async {
    final Response response = await apiClient.dio.post(
      '/books',
      data: {
        'category_id': categoryId,
        'title': title,
        'author': author,
        'quantity': quantity,
        'price': price,
        'description': description,
      },
    );
    print('Book added successfully');
    print(response.data);
  }
  //بيانات تجريبية
  Future<void> addMockBook({
    required int categoryId,
    required String title,
    required String author,
    required int quantity,
    required double price,
    required String description,
  }

  ) async {
    MockBooks.books.add({
      'id': MockBooks.books.length + 1,
      'category_id': categoryId,
      'title': title,
      'author': author,
      'quantity': quantity,
      'price': price,
      'description': description,
    });
    print(MockBooks.books);
  }
}