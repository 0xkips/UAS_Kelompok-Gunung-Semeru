import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../models/book.dart';
import '../services/auth_service.dart';
import '../services/book_service.dart';
import 'book_detail_screen.dart';

class FavoriteBooksScreen extends StatefulWidget {
  const FavoriteBooksScreen({super.key});

  @override
  State<FavoriteBooksScreen> createState() => _FavoriteBooksScreenState();
}

class _FavoriteBooksScreenState extends State<FavoriteBooksScreen> {
  final AuthService _authService = getIt<AuthService>();
  final BookService _bookService = getIt<BookService>();
  bool _isLoading = true;
  String? _error;
  List<Book> _favorites = [];

  @override
  void initState() {
    super.initState();
    _loadFavorites();
  }

  Future<void> _loadFavorites() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });
    try {
      final user = _authService.currentUser;
      if (user == null) {
        _favorites = [];
      } else {
        _favorites = await _bookService.getFavoriteBooksByUserId(user.id);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buku Favorit'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Terjadi kesalahan: $_error'))
              : _favorites.isEmpty
                  ? const Center(child: Text('Belum ada buku favorit.'))
                  : RefreshIndicator(
                      onRefresh: _loadFavorites,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _favorites.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final book = _favorites[index];
                          return Card(
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                            child: ListTile(
                              contentPadding: const EdgeInsets.all(12),
                              leading: book.imageUrl.isNotEmpty
                                  ? Image.network(book.imageUrl, width: 60, fit: BoxFit.cover)
                                  : Container(
                                      width: 60,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.book, size: 32, color: Colors.grey),
                                    ),
                              title: Text(book.title),
                              subtitle: Text('${book.author} • ${book.category}'),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (context) => BookDetailScreen(bookId: book.id)),
                                ).then((_) => _loadFavorites());
                              },
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
