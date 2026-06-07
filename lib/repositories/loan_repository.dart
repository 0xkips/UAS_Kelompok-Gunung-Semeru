import '../core/database/database_helper.dart';
import '../models/fine.dart';
import '../models/loan.dart';

class LoanRepository {
  static final LoanRepository _instance = LoanRepository._internal();

  factory LoanRepository() {
    return _instance;
  }

  LoanRepository._internal();

  final _databaseHelper = DatabaseHelper.instance;

  Future<List<Loan>> getAllLoans() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery('''
        SELECT b.*, bk.title AS book_title, bk.author AS book_author, bk.cover_image AS book_cover_image, u.name AS user_name
        FROM borrowings b
        LEFT JOIN books bk ON b.book_id = bk.id
        LEFT JOIN users u ON b.user_id = u.id
      ''');
      return results.map(_mapToLoan).toList();
    } catch (e) {
      throw Exception('Error getting all loans: $e');
    }
  }

  Future<List<Loan>> getActiveLoans() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery('''
        SELECT b.*, bk.title AS book_title, bk.author AS book_author, bk.cover_image AS book_cover_image, u.name AS user_name
        FROM borrowings b
        LEFT JOIN books bk ON b.book_id = bk.id
        LEFT JOIN users u ON b.user_id = u.id
        WHERE b.status = ?
      ''', ['active']);
      return results.map(_mapToLoan).toList();
    } catch (e) {
      throw Exception('Error getting active loans: $e');
    }
  }

  Future<List<Loan>> getLoansByUserId(String userId) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery('''
        SELECT b.*, bk.title AS book_title, bk.author AS book_author, bk.cover_image AS book_cover_image, u.name AS user_name
        FROM borrowings b
        LEFT JOIN books bk ON b.book_id = bk.id
        LEFT JOIN users u ON b.user_id = u.id
        WHERE b.user_id = ?
      ''', [int.parse(userId)]);
      return results.map(_mapToLoan).toList();
    } catch (e) {
      throw Exception('Error getting loans by user: $e');
    }
  }

  Future<int> getActiveLoanCountByUserId(String userId) async {
    try {
      final loans = await getLoansByUserId(userId);
      return loans.where((loan) => loan.status == 'active').length;
    } catch (e) {
      throw Exception('Error counting active loans by user: $e');
    }
  }

  Future<int> getCompletedLoanCountByUserId(String userId) async {
    try {
      final loans = await getLoansByUserId(userId);
      return loans.where((loan) => loan.status == 'returned').length;
    } catch (e) {
      throw Exception('Error counting completed loans by user: $e');
    }
  }

  Future<int> getTotalPenaltyByUserId(String userId) async {
    try {
      final loans = await getLoansByUserId(userId);
      int penalty = 0;
      for (var loan in loans) {
        final daysLate = _calculateDaysLate(loan);
        penalty += daysLate * 10000;
      }
      return penalty;
    } catch (e) {
      throw Exception('Error calculating total penalty by user: $e');
    }
  }

  Future<List<Loan>> getOverdueLoansByUserId(String userId) async {
    try {
      final loans = await getLoansByUserId(userId);
      return loans.where((loan) => loan.lateDays > 0).toList();
    } catch (e) {
      throw Exception('Error getting overdue loans by user: $e');
    }
  }

  Future<bool> hasPaidFineForBorrowing(String borrowingId) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery(
        'SELECT COUNT(*) as count FROM fines WHERE borrowing_id = ? AND status = ?',
        [int.parse(borrowingId), 'paid'],
      );
      return results.isNotEmpty && (results.first['count'] as int) > 0;
    } catch (e) {
      throw Exception('Error checking paid fine: $e');
    }
  }

  Future<void> createFine(Fine fine) async {
    try {
      final db = await _databaseHelper.database;
      final data = fine.toJson();
      data.remove('id');
      await db.insert('fines', data);
    } catch (e) {
      throw Exception('Error creating fine: $e');
    }
  }

  Future<Set<String>> getPaidFineBorrowingIds() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery(
        'SELECT borrowing_id FROM fines WHERE status = ?',
        ['paid'],
      );
      return results.map((row) => row['borrowing_id'].toString()).toSet();
    } catch (e) {
      throw Exception('Error loading paid fine borrowing IDs: $e');
    }
  }

  Future<Set<String>> getExtensionBorrowingIdsByUserId(String userId) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery(
        'SELECT borrowing_id FROM fines WHERE user_id = ? AND payment_type = ? AND status = ?',
        [int.parse(userId), 'extension', 'paid'],
      );
      return results.map((row) => row['borrowing_id'].toString()).toSet();
    } catch (e) {
      throw Exception('Error loading extension borrowing IDs: $e');
    }
  }

  Future<int> getTotalFineRevenue() async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.rawQuery(
        'SELECT SUM(amount) as total FROM fines WHERE status = ? AND payment_type = ?',
        ['paid', 'fine'],
      );
      final total = result.first['total'];
      return total is int ? total : 0;
    } catch (e) {
      throw Exception('Error calculating total fine revenue: $e');
    }
  }

  Future<int> getTotalExtensionRevenue() async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.rawQuery(
        'SELECT SUM(amount) as total FROM fines WHERE status = ? AND payment_type = ?',
        ['paid', 'extension'],
      );
      final total = result.first['total'];
      return total is int ? total : 0;
    } catch (e) {
      throw Exception('Error calculating total extension revenue: $e');
    }
  }

  int _calculateDaysLate(Loan loan) {
    final dueDate = loan.returnDate;
    final actualReturn = loan.actualReturnDate ?? DateTime.now();
    final lateDays = actualReturn.difference(dueDate).inDays;
    return lateDays > 0 ? lateDays : 0;
  }

  Future<Loan?> getLoanById(String id) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery('''
        SELECT b.*, bk.title AS book_title, bk.author AS book_author, bk.cover_image AS book_cover_image, u.name AS user_name
        FROM borrowings b
        LEFT JOIN books bk ON b.book_id = bk.id
        LEFT JOIN users u ON b.user_id = u.id
        WHERE b.id = ?
      ''', [int.parse(id)]);

      if (results.isNotEmpty) {
        return _mapToLoan(results.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting loan: $e');
    }
  }

  Future<void> insertLoan(Map<String, dynamic> loanData) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert('borrowings', loanData);
    } catch (e) {
      throw Exception('Error inserting loan: $e');
    }
  }

  Future<void> updateLoan(String id, Map<String, dynamic> loanData) async {
    try {
      final db = await _databaseHelper.database;
      await db.update(
        'borrowings',
        loanData,
        where: 'id = ?',
        whereArgs: [int.parse(id)],
      );
    } catch (e) {
      throw Exception('Error updating loan: $e');
    }
  }

  Future<void> updateLoanStatus(String loanId, String status) async {
    try {
      final db = await _databaseHelper.database;
      await db.update(
        'borrowings',
        {
          'status': status,
          'notification_read': 0,
        },
        where: 'id = ?',
        whereArgs: [int.parse(loanId)],
      );
    } catch (e) {
      throw Exception('Error updating loan status: $e');
    }
  }

  Future<List<Loan>> getUnreadNotificationsByUserId(String userId) async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.rawQuery('''
        SELECT b.*, bk.title AS book_title, bk.author AS book_author, bk.cover_image AS book_cover_image, u.name AS user_name
        FROM borrowings b
        LEFT JOIN books bk ON b.book_id = bk.id
        LEFT JOIN users u ON b.user_id = u.id
        WHERE b.user_id = ?
          AND b.notification_read = 0
          AND b.status IN ('active', 'rejected')
      ''', [int.parse(userId)]);
      return results.map(_mapToLoan).toList();
    } catch (e) {
      throw Exception('Error getting unread notifications: $e');
    }
  }

  Future<void> markNotificationsAsRead(String userId) async {
    try {
      final db = await _databaseHelper.database;
      await db.update(
        'borrowings',
        {'notification_read': 1},
        where: 'user_id = ? AND notification_read = 0 AND status IN (?, ?)',
        whereArgs: [int.parse(userId), 'active', 'rejected'],
      );
    } catch (e) {
      throw Exception('Error marking notifications as read: $e');
    }
  }

  Future<void> returnLoan(String loanId) async {
    try {
      final db = await _databaseHelper.database;
      await db.update(
        'borrowings',
        {
          'return_date': DateTime.now().toIso8601String(),
          'status': 'returned',
        },
        where: 'id = ?',
        whereArgs: [int.parse(loanId)],
      );
    } catch (e) {
      throw Exception('Error returning loan: $e');
    }
  }

  Future<void> renewLoan(String loanId, int daysToAdd) async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.query(
        'borrowings',
        where: 'id = ?',
        whereArgs: [int.parse(loanId)],
      );

      if (result.isNotEmpty) {
        final currentDueDate = DateTime.parse(result.first['due_date'] as String);
        final newDueDate = currentDueDate.add(Duration(days: daysToAdd));

        await db.update(
          'borrowings',
          {'due_date': newDueDate.toIso8601String()},
          where: 'id = ?',
          whereArgs: [int.parse(loanId)],
        );
      }
    } catch (e) {
      throw Exception('Error renewing loan: $e');
    }
  }

  Loan _mapToLoan(Map<String, dynamic> map) {
    return Loan(
      id: map['id'].toString(),
      bookId: map['book_id'].toString(),
      bookTitle: map['book_title'] ?? 'Unknown Book',
      author: map['book_author'] ?? 'Unknown Author',
      coverImage: map['book_cover_image'] ?? map['cover_image'] ?? '',
      userId: map['user_id'].toString(),
      userName: map['user_name'] ?? 'Unknown User',
      borrowDate: DateTime.parse(map['borrow_date'] as String),
      returnDate: DateTime.parse(map['due_date'] as String),
      actualReturnDate: map['return_date'] != null ? DateTime.parse(map['return_date'] as String) : null,
      status: map['status'] ?? 'active',
      notificationRead: map['notification_read'] == 1 || map['notification_read'] == true,
    );
  }
}
