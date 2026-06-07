import '../models/review.dart';
import '../repositories/review_repository.dart';

class ReviewService {
  static final ReviewService _instance = ReviewService._internal();

  factory ReviewService() {
    return _instance;
  }

  ReviewService._internal();

  final _reviewRepository = ReviewRepository();

  Future<List<Review>> getReviewsByBookId(String bookId) async {
    try {
      return await _reviewRepository.getReviewsByBookId(bookId);
    } catch (e) {
      throw Exception('Gagal memuat ulasan: $e');
    }
  }

  Future<void> addReview(Map<String, dynamic> reviewData) async {
    try {
      await _reviewRepository.insertReview(reviewData);
    } catch (e) {
      throw Exception('Gagal menambahkan ulasan: $e');
    }
  }
}
