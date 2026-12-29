class MockBooks {
  static List<Map<String, dynamic>> books = [
    _book(1, 'Clean Code', 'Robert C. Martin', 1, 5, 10000, 'A book about writing clean, organized code', 4.7, 320),
    _book(2, 'Introduction to Algorithms', 'Thomas H. Cormen', 1, 3, 15000, 'A book on algorithms', 4.5, 210),
    _book(3, 'Engineering Basics', 'Ahmad Hasan', 2, 4, 8000, 'A book on the basics of engineering', 4.0, 45),
    _book(4, 'The Muqaddimah', 'Ibn Khaldun', 3, 2, 12000, 'A book on history and sociology', 4.8, 540),
    _book(5, 'The Days', 'Taha Hussein', 4, 6, 7000, 'A literary autobiography', 4.4, 180),
    _book(6, 'Men in the Sun', 'Ghassan Kanafani', 4, 0, 6000, 'A short novel', 4.6, 260),
  ];

  // أرقام الكتب المستعارة (تجريبي)
  static Set<int> borrowedIds = {5};

  static Map<String, dynamic> _book(int id, String title, String author, int categoryId,
      int quantity, int price, String description, double rating, int ratingsCount) {
    return {
      'id': id,
      'title': title,
      'author': author,
      'category_id': categoryId,
      'quantity': quantity,
      'price': price,
      'description': description,
      'rating': rating,
      'ratings_count': ratingsCount,
    };
  }
}
