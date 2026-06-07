import '../core/database/database_helper.dart';
import '../models/review.dart';

class ReviewRepository {
  static final ReviewRepository _instance = ReviewRepository._internal();

  factory ReviewRepository() {
    return _instance;
  }

  ReviewRepository._internal();

  final _databaseHelper = DatabaseHelper.instance;

  Future<List<Review>> getReviewsByBookId(String bookId) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery('''
        SELECT r.*, u.name AS user_name
        FROM reviews r
        LEFT JOIN users u ON r.user_id = u.id
        WHERE r.book_id = ?
        ORDER BY r.created_at DESC
      ''', [int.parse(bookId)]);
      return results.map((row) => Review.fromJson(row)).toList();
    } catch (e) {
      throw Exception('Error loading reviews: $e');
    }
  }

  Future<void> insertReview(Map<String, dynamic> reviewData) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert('reviews', reviewData);
    } catch (e) {
      throw Exception('Error inserting review: $e');
    }
  }
}
