class Book {
  final int id;
  final int categoryId;
  final String title;
  final String author;
  final int quantity;
  final double price;
  final String? description;
  final String? categoryName;

  Book({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.author,
    required this.quantity,
    required this.price,
    this.description,
    this.categoryName,
  });

  factory Book.fromJson(Map<String, dynamic> json) {
    return Book(
      id: json['id'] as int,
      categoryId: json['category_id'] as int,
      title: json['title'] as String,
      author: json['author'] as String,
      quantity: json['quantity'] as int,
      price: double.parse(json['price'].toString()),
      description: json['description']?.toString(),
      categoryName: json['category'] is Map
          ? json['category']['name']?.toString()
          : null,
    );
  }
}
