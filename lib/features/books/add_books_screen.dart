import 'package:flutter/material.dart';
import 'books_service.dart';
import '../../core/api_client.dart';
import 'package:dio/dio.dart';
import '../../core/app_colors.dart';
class AddBookScreen extends StatefulWidget {
  const AddBookScreen({super.key});

  @override
  State<AddBookScreen> createState() => _AddBookScreenState();
}

class _AddBookScreenState extends State<AddBookScreen> {
  @override
  final _formKey = GlobalKey<FormState>();

  final TextEditingController _titleController =
  TextEditingController();
  final TextEditingController _authorController=
  TextEditingController();
  int? _selectedCategoryId;
  final BookService _bookService = BookService(ApiClient());

  final TextEditingController _quantityController =
  TextEditingController();

  final TextEditingController _priceController =
  TextEditingController();

  final TextEditingController _descriptionController =
  TextEditingController();

  List<dynamic> _categories = [];

  Future<void> _loadCategories() async {
    try {
     /* final categories = await _bookService.getCategories();
      print(categories);*/
      final categories = await _bookService.getMockCategories();
      setState(() {
        _categories = categories;
      });
    } catch (e) {
      print('Error loading categories: $e');
    }
  }

  @override
  void initState() {
    super.initState();
    _loadCategories();
  }
  @override
  void dispose() {
    _titleController.dispose();
    _authorController.dispose();
    _quantityController.dispose();
    _priceController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.text,
        foregroundColor: AppColors.card,
        title: const Text('Add book'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: ListView(
          children: [
            const SizedBox(height: 20),

            const Icon(
              Icons.menu_book_rounded,
              size: 60,
              color: AppColors.primary,
            ),

            const SizedBox(height: 10),

            const Center(
              child: Text(
                'Add a new book',
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.text,
                ),
              ),
            ),

            const SizedBox(height: 25),

            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: AppColors.card,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.08),
                    blurRadius: 15,
                    spreadRadius: 2,
                    offset: const Offset(0, 5),
                  ),
                ],
              ),
              child:Form(
                key:_formKey,
              child: Column(
                children: [
                  const Text('Book information'),
                  const SizedBox(height: 20,),
                  TextFormField(
                    controller: _titleController,
                    decoration: InputDecoration(
                     labelText: 'Book title' ,
                      prefixIcon: const Icon(Icons.menu_book_outlined,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      )
                    ),
                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter the book title';
                      }
                      return null;
                    },

                  ),
                  const SizedBox(height: 15,),
                  TextFormField(
                    controller: _authorController,
                    decoration: InputDecoration(
                      labelText:'Author',
                      prefixIcon: const Icon(Icons.person_outline,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(12))

                    ),

                    validator: (value) {
                      if (value == null || value.trim().isEmpty) {
                        return 'Enter the author name';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 15),

                  DropdownButtonFormField<int>(
                    value: _selectedCategoryId,
                    decoration: InputDecoration(
                      labelText: 'Book category',
                      prefixIcon: const Icon(
                        Icons.category_outlined,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    hint: const Text('Choose a category'),
                    items: _categories.map((category) {
                      return DropdownMenuItem<int>(
                        value: category['id'] as int,
                        child: Text(category['name'].toString()),


                      );
                    }).toList(),
                    validator: (value) {
                      if (value == null) {
                        return 'Choose a category for the book';
                      }
                      return null;
                    },
                    onChanged: (value) {
                      setState(() {
                        _selectedCategoryId = value;
                      });
                    },


                  ),


                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _quantityController,
                    validator: (value) {
                      final quantity = int.tryParse(value?.trim() ?? '');

                      if (quantity == null || quantity <= 0) {
                        return 'Enter a whole number above zero';
                      }

                      return null;
                    },
                    keyboardType: TextInputType.number,
                    decoration: InputDecoration(
                      labelText: 'Quantity',
                      hintText: 'Enter the number of copies',
                      prefixIcon: const Icon(
                        Icons.numbers,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _priceController,
                    validator: (value) {
                      final price = double.tryParse(value?.trim() ?? '');

                      if (price == null || price < 0) {
                        return 'Enter a valid price';
                      }

                      return null;
                    },
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: InputDecoration(
                      labelText: 'Price',
                      hintText: 'Enter the book price',
                      prefixIcon: const Icon(
                        Icons.attach_money,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 15),

                  TextFormField(
                    controller: _descriptionController,

                    maxLines: 4,
                    decoration: InputDecoration(
                      labelText: 'Description',
                      hintText: 'Write a short description',
                      alignLabelWithHint: true,
                      prefixIcon: const Icon(
                        Icons.description_outlined,
                        color: AppColors.primary,
                      ),
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),

                  const SizedBox(height: 25),

                  SizedBox(
                    width: double.infinity,
                    height: 50,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!_formKey.currentState!.validate()) {
                          return;
                        }
                        try {

                         // await _bookService.addBook(
                          await _bookService.addMockBook(
                            categoryId: _selectedCategoryId!,
                            title: _titleController.text.trim(),
                            author: _authorController.text.trim(),
                            quantity: int.parse(_quantityController.text),
                            price: double.parse(_priceController.text),
                            description: _descriptionController.text.trim(),
                          );
                          if (!mounted) return;

                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Book added successfully'),
                              backgroundColor: Colors.green,
                            ),
                          );
                        }
                        catch(e){
                          if (!mounted) return;

                          String errorMessage = 'Could not add the book';

                          if (e is DioException) {
                            if (e.response?.statusCode == 403) {
                              errorMessage = 'You don’t have permission to add books';
                            } else if (e.response?.statusCode == 422) {
                              errorMessage = 'The entered data is invalid';
                            } else if (e.response == null) {
                              errorMessage = 'Could not connect to the server';
                            }
                          }

                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(
                              content: Text(errorMessage),
                              backgroundColor: Colors.red,
                            ),
                          );
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primary,
                        foregroundColor: Colors.white,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'Add book',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            ),
          ],
        ),
      ),
    );
  }
}