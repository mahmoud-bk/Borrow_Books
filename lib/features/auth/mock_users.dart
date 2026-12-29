class MockUsers {
  static List<Map<String, dynamic>> users = [
    {
      'id': 1,
      'name': 'Mahmoud',
      'phone': '0999000000',
      'email': 'mahmoud@test.com',
      'password': '12345678',
      'location': 'Damascus',
      'role': 'user',
    },
    {
      'id': 2,
      'name': 'Admin',
      'phone': '0999000001',
      'email': 'admin@test.com',
      'password': '12345678',
      'location': 'Damascus',
      'role': 'admin',
    },
  ];

  static Map<String, dynamic>? currentUser;
}