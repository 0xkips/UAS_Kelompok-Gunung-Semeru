class Fine {
  final String id;
  final String borrowingId;
  final String userId;
  final int amount;
  final int lateDays;
  final String status;
  final String? paymentMethod;
  final String paymentType;
  final DateTime? paidAt;

  Fine({
    required this.id,
    required this.borrowingId,
    required this.userId,
    required this.amount,
    required this.lateDays,
    required this.status,
    this.paymentMethod,
    this.paymentType = 'fine',
    this.paidAt,
  });

  factory Fine.fromJson(Map<String, dynamic> json) {
    return Fine(
      id: json['id'].toString(),
      borrowingId: json['borrowing_id'].toString(),
      userId: json['user_id'].toString(),
      amount: json['amount'] as int,
      lateDays: json['late_days'] as int,
      status: json['status'] ?? 'unpaid',
      paymentMethod: json['payment_method']?.toString(),
      paymentType: json['payment_type']?.toString() ?? 'fine',
      paidAt: json['paid_at'] != null ? DateTime.parse(json['paid_at'] as String) : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id.isNotEmpty ? int.parse(id) : null,
      'borrowing_id': int.parse(borrowingId),
      'user_id': int.parse(userId),
      'amount': amount,
      'late_days': lateDays,
      'status': status,
      'payment_method': paymentMethod,
      'payment_type': paymentType,
      'paid_at': paidAt?.toIso8601String(),
    };
  }
}
