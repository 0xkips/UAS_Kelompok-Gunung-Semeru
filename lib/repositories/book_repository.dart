import '../core/database/database_helper.dart';
import '../models/book.dart';

class BookRepository {
  static final BookRepository _instance = BookRepository._internal();

  factory BookRepository() {
    return _instance;
  }

  BookRepository._internal();

  final _databaseHelper = DatabaseHelper.instance;

  Future<List<Book>> getAllBooks() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery('''
        SELECT b.*, c.name AS category_name,
               COALESCE(AVG(r.rating), 0) AS average_rating
        FROM books b
        LEFT JOIN categories c ON b.category_id = c.id
        LEFT JOIN reviews r ON r.book_id = b.id
        GROUP BY b.id
      ''');
      return results.map(_mapToBook).toList();
    } catch (e) {
      throw Exception('Error getting all books: $e');
    }
  }

  Future<Book?> getBookById(String id) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery(
        '''
        SELECT b.*, c.name AS category_name,
               COALESCE(AVG(r.rating), 0) AS average_rating
        FROM books b
        LEFT JOIN categories c ON b.category_id = c.id
        LEFT JOIN reviews r ON r.book_id = b.id
        WHERE b.id = ?
        GROUP BY b.id
      ''',
        [int.parse(id)],
      );

      if (results.isNotEmpty) {
        return _mapToBook(results.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting book: $e');
    }
  }

  Future<List<Book>> getBooksByCategory(String categoryName) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery(
        '''
        SELECT b.*, c.name AS category_name,
               COALESCE(AVG(r.rating), 0) AS average_rating
        FROM books b
        JOIN categories c ON b.category_id = c.id
        LEFT JOIN reviews r ON r.book_id = b.id
        WHERE c.name = ?
        GROUP BY b.id
      ''',
        [categoryName],
      );
      return results.map(_mapToBook).toList();
    } catch (e) {
      throw Exception('Error getting books by category: $e');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.query('categories');
      return results.map((row) => row['name'] as String).toList();
    } catch (e) {
      throw Exception('Error getting categories: $e');
    }
  }

  Future<int> getCategoryIdByName(String name) async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.query(
        'categories',
        where: 'name = ?',
        whereArgs: [name],
      );
      if (result.isNotEmpty) {
        return result.first['id'] as int;
      }
      throw Exception('Category not found');
    } catch (e) {
      throw Exception('Error getting category id: $e');
    }
  }

  Future<void> insertBook(Map<String, dynamic> bookData) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert('books', bookData);
    } catch (e) {
      throw Exception('Error inserting book: $e');
    }
  }

  Future<void> updateBook(String id, Map<String, dynamic> bookData) async {
    try {
      final db = await _databaseHelper.database;
      await db.update(
        'books',
        bookData,
        where: 'id = ?',
        whereArgs: [int.parse(id)],
      );
    } catch (e) {
      throw Exception('Error updating book: $e');
    }
  }

  Future<void> deleteBook(String id) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete('books', where: 'id = ?', whereArgs: [int.parse(id)]);
    } catch (e) {
      throw Exception('Error deleting book: $e');
    }
  }

  Future<void> insertFavorite(String userId, String bookId) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert('favorites', {
        'user_id': int.parse(userId),
        'book_id': int.parse(bookId),
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Error inserting favorite: $e');
    }
  }

  Future<void> deleteFavorite(String userId, String bookId) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete(
        'favorites',
        where: 'user_id = ? AND book_id = ?',
        whereArgs: [int.parse(userId), int.parse(bookId)],
      );
    } catch (e) {
      throw Exception('Error deleting favorite: $e');
    }
  }

  Future<bool> isFavorite(String userId, String bookId) async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.query(
        'favorites',
        where: 'user_id = ? AND book_id = ?',
        whereArgs: [int.parse(userId), int.parse(bookId)],
      );
      return result.isNotEmpty;
    } catch (e) {
      throw Exception('Error checking favorite: $e');
    }
  }

  Future<List<Book>> getFavoriteBooksByUserId(String userId) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery(
        '''
        SELECT b.*, c.name AS category_name,
               COALESCE(AVG(r.rating), 0) AS average_rating
        FROM favorites f
        JOIN books b ON f.book_id = b.id
        LEFT JOIN categories c ON b.category_id = c.id
        LEFT JOIN reviews r ON r.book_id = b.id
        WHERE f.user_id = ?
        GROUP BY b.id
        ''',
        [int.parse(userId)],
      );
      return results.map(_mapToBook).toList();
    } catch (e) {
      throw Exception('Error getting favorite books: $e');
    }
  }

  Book _mapToBook(Map<String, dynamic> map) {
    return Book(
      id: map['id'].toString(),
      title: map['title'] ?? '',
      author: map['author'] ?? '',
      category: map['category_name'] ?? map['category_id'].toString(),
      imageUrl: map['cover_image'] ?? 'assets/images/books/placeholder.png',
      description: map['description'] ?? '',
      stock: map['stock'] is int
          ? map['stock'] as int
          : int.tryParse(map['stock']?.toString() ?? '') ?? 0,
      averageRating: map['average_rating'] is num
          ? (map['average_rating'] as num).toDouble()
          : double.tryParse(map['average_rating']?.toString() ?? '') ?? 0.0,
      createdAt: map['created_at'] != null
          ? DateTime.parse(map['created_at'] as String)
          : DateTime.now(),
    );
  }
}
