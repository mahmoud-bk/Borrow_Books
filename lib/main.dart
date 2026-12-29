import 'package:flutter/material.dart';
import 'package:borrow_books_app/features/login_screen.dart';

void main() {
  runApp(const BorrowBooksApp());
}

class BorrowBooksApp extends StatelessWidget {
  const BorrowBooksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return  MaterialApp(
      debugShowCheckedModeBanner: false,
      home: LoginScreen(),
    );
  }
}