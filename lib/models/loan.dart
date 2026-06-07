class Loan {
  final String id;
  final String bookId;
  final String bookTitle;
  final String author;
  final String userId;
  final String userName;
  final String coverImage;
  final DateTime borrowDate;
  final DateTime returnDate;
  final DateTime? actualReturnDate;
  final String status;
  final bool notificationRead;

  Loan({
    required this.id,
    required this.bookId,
    required this.bookTitle,
    required this.author,
    required this.userId,
    required this.userName,
    required this.coverImage,
    required this.borrowDate,
    required this.returnDate,
    this.actualReturnDate,
    required this.status,
    required this.notificationRead,
  });

  bool get isOverdue => returnDate.isBefore(DateTime.now()) && actualReturnDate == null;

  int get lateDays {
    final actualReturn = actualReturnDate ?? DateTime.now();
    final daysLate = actualReturn.difference(returnDate).inDays;
    return daysLate > 0 ? daysLate : 0;
  }

  int get fineAmount => lateDays * 10000;

  factory Loan.fromJson(Map<String, dynamic> json) {
    return Loan(
      id: json['id'] ?? '',
      bookId: json['book_id']?.toString() ?? '',
      bookTitle: json['book_title'] ?? json['bookTitle'] ?? '',
      author: json['author'] ?? '',
      coverImage: json['book_cover_image'] ?? json['cover_image'] ?? '',
      userId: json['user_id']?.toString() ?? '',
      userName: json['user_name'] ?? json['userName'] ?? '',
      borrowDate: DateTime.parse(json['borrow_date'] ?? DateTime.now().toIso8601String()),
      returnDate: DateTime.parse(json['due_date'] ?? DateTime.now().toIso8601String()),
      actualReturnDate: json['return_date'] != null ? DateTime.parse(json['return_date']) : null,
      status: json['status'] ?? 'active',
      notificationRead: json['notification_read'] == 1 || json['notification_read'] == true,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'book_id': bookId,
        'bookTitle': bookTitle,
        'author': author,
        'book_cover_image': coverImage,
        'user_id': userId,
        'userName': userName,
        'borrowDate': borrowDate.toIso8601String(),
        'returnDate': returnDate.toIso8601String(),
        'actualReturnDate': actualReturnDate?.toIso8601String(),
        'status': status,
        'notification_read': notificationRead ? 1 : 0,
      };
}
