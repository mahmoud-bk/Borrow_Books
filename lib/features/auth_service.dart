import 'package:dio/dio.dart';
import '../core/api_client.dart';
import 'auth/mock_users.dart';
import 'borrowings/cart_service.dart';

class AuthService {
  final ApiClient apiClient;

  AuthService(this.apiClient);

  Future register({
    required String name,
    required String phone,
    required String password,
    required String passwordConfirmation,
    String? email,
    String? location,
  }) async {
    final Response response = await apiClient.dio.post(
      '/register',
      data: {
        'name': name.trim(),
        'phone': phone.trim(),
        if (email != null && email.trim().isNotEmpty)
          'email': email.trim(),
        if (location != null && location.trim().isNotEmpty)
          'location': location.trim(),
        'password': password,
        'password_confirmation': passwordConfirmation,
      },
    );

    final data = Map<String, dynamic>.from(response.data as Map);
    final token = data['token']?.toString();

    if (token != null && token.isNotEmpty) {
      await apiClient.saveToken(token);
    }

    return data;
  }

  Future login({
    required String login,
    required String password,
  }) async {
    final Response response = await apiClient.dio.post(
      '/login',
      data: {
        'login': login.trim(),
        'password': password,
      },
    );

    final data = Map<String, dynamic>.from(response.data as Map);
    final token = data['token']?.toString();

    if (token != null && token.isNotEmpty) {
      await apiClient.saveToken(token);
    }

    return data;
  }

  Future<void> logout() async {
    try {
      await apiClient.dio.post('/logout');
    } finally {
      await apiClient.clearToken();
    }
  }

  // بيانات تجريبية

  Future<Map<String, dynamic>> registerMock({
    required String name,
    required String phone,
    required String password,
    String? email,
    String? location,
  }) async {
    final newUser = {
      'id': MockUsers.users.length + 1,
      'name': name.trim(),
      'phone': phone.trim(),
      'password': password,
      'email': email,
      'location': location,
      'role': 'user',
    };

    MockUsers.users.add(newUser);

    return newUser;
  }

  Future<Map<String, dynamic>> loginMock({
    required String login,
    required String password,
  }) async {
    final user = MockUsers.users.firstWhere(
      (user) =>
          (user['phone'] == login.trim() ||
              user['email'] == login.trim()) &&
          user['password'] == password,
      orElse: () => {},
    );

    if (user.isEmpty) {
      throw Exception('Incorrect phone number or password');
    }

    MockUsers.currentUser = user;

    return user;
  }

  Future<void> logoutMock() async {
    MockUsers.currentUser = null;
    CartService.clear();
  }
}