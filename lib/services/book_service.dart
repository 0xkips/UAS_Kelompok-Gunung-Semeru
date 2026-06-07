import '../models/index.dart';
import '../core/exceptions/index.dart';
import '../repositories/index.dart';

class BookService {
  static final BookService _instance = BookService._internal();

  factory BookService() {
    return _instance;
  }

  BookService._internal();

  final _bookRepository = BookRepository();

  Future<List<Book>> getBooks() async {
    try {
      return await _bookRepository.getAllBooks();
    } catch (e) {
      throw DataException(message: 'Gagal memuat buku: $e');
    }
  }

  Future<List<Book>> getBooksByCategory(String category) async {
    try {
      return await _bookRepository.getBooksByCategory(category);
    } catch (e) {
      throw DataException(message: 'Gagal memuat buku berdasarkan kategori: $e');
    }
  }

  Future<Book?> getBookById(String id) async {
    try {
      return await _bookRepository.getBookById(id);
    } catch (e) {
      throw DataException(message: 'Buku tidak ditemukan: $e');
    }
  }

  Future<List<Review>> getReviewsByBookId(String bookId) async {
    try {
      return await ReviewRepository().getReviewsByBookId(bookId);
    } catch (e) {
      throw DataException(message: 'Gagal memuat ulasan: $e');
    }
  }

  Future<void> addReview(Map<String, dynamic> reviewData) async {
    try {
      await ReviewRepository().insertReview(reviewData);
    } catch (e) {
      throw DataException(message: 'Gagal menambahkan ulasan: $e');
    }
  }

  Future<void> createBook(Map<String, dynamic> bookData) async {
    try {
      await _bookRepository.insertBook(bookData);
    } catch (e) {
      throw DataException(message: 'Gagal menambahkan buku: $e');
    }
  }

  Future<void> editBook(String id, Map<String, dynamic> bookData) async {
    try {
      await _bookRepository.updateBook(id, bookData);
    } catch (e) {
      throw DataException(message: 'Gagal mengubah buku: $e');
    }
  }

  Future<void> deleteBook(String id) async {
    try {
      await _bookRepository.deleteBook(id);
    } catch (e) {
      throw DataException(message: 'Gagal menghapus buku: $e');
    }
  }

  Future<void> addFavorite(String userId, String bookId) async {
    try {
      await _bookRepository.insertFavorite(userId, bookId);
    } catch (e) {
      throw DataException(message: 'Gagal menambahkan favorit: $e');
    }
  }

  Future<void> removeFavorite(String userId, String bookId) async {
    try {
      await _bookRepository.deleteFavorite(userId, bookId);
    } catch (e) {
      throw DataException(message: 'Gagal menghapus favorit: $e');
    }
  }

  Future<bool> isFavorite(String userId, String bookId) async {
    try {
      return await _bookRepository.isFavorite(userId, bookId);
    } catch (e) {
      throw DataException(message: 'Gagal memeriksa favorit: $e');
    }
  }

  Future<List<Book>> getFavoriteBooksByUserId(String userId) async {
    try {
      return await _bookRepository.getFavoriteBooksByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal memuat buku favorit: $e');
    }
  }

  Future<List<String>> getCategories() async {
    try {
      return await _bookRepository.getCategories();
    } catch (e) {
      throw DataException(message: 'Gagal memuat kategori: $e');
    }
  }

  Future<int> getCategoryIdByName(String name) async {
    try {
      return await _bookRepository.getCategoryIdByName(name);
    } catch (e) {
      throw DataException(message: 'Gagal mendapatkan kategori: $e');
    }
  }
}
