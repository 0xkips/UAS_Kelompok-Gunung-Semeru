import 'dart:math';

import 'package:flutter/material.dart';
import '../repositories/user_repository.dart';
import '../services/book_service.dart';
import 'admin_loan_history_screen.dart';
import '../services/loan_service.dart';

class AdminStatisticsScreen extends StatefulWidget {
  const AdminStatisticsScreen({super.key});

  @override
  State<AdminStatisticsScreen> createState() => _AdminStatisticsScreenState();
}

class _AdminStatisticsScreenState extends State<AdminStatisticsScreen> {
  final BookService _bookService = BookService();
  final LoanService _loanService = LoanService();
  final UserRepository _userRepository = UserRepository();

  bool _isLoading = true;
  String? _error;
  int _totalBooks = 0;
  int _totalUsers = 0;
  int _activeLoans = 0;
  int _overdueLoans = 0;
  int _returnedLoans = 0;
  int _totalFineRevenue = 0;
  int _totalExtensionRevenue = 0;
  int _totalRevenue = 0;
  List<DateTime> _weekDays = [];
  List<int> _dailyBorrowCounts = [];

  @override
  void initState() {
    super.initState();
    _loadStatistics();
  }

  Future<void> _loadStatistics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final books = await _bookService.getBooks();
      final users = await _userRepository.getAllUsers();
      final allLoans = await _loanService.getAllLoans();
      final activeCount = await _loanService.getActiveLoanCount();
      final overdueCount = allLoans.where((loan) => loan.isOverdue).length;
      final returnedCount = allLoans
          .where((loan) => loan.status == 'returned')
          .length;
      final fineRevenue = await _loanService.getTotalFineRevenue();
      final extensionRevenue = await _loanService.getTotalExtensionRevenue();

      final today = DateTime.now();
      final weekDays = List<DateTime>.generate(
        7,
        (index) => DateTime(
          today.year,
          today.month,
          today.day,
        ).subtract(Duration(days: 6 - index)),
      );

      final dailyCounts = weekDays.map((day) {
        return allLoans
            .where((loan) => _isSameDay(loan.borrowDate, day))
            .length;
      }).toList();

      setState(() {
        _totalBooks = books.length;
        _totalUsers = users.length;
        _activeLoans = activeCount;
        _overdueLoans = overdueCount;
        _returnedLoans = returnedCount;
        _totalFineRevenue = fineRevenue;
        _totalExtensionRevenue = extensionRevenue;
        _totalRevenue = fineRevenue + extensionRevenue;
        _weekDays = weekDays;
        _dailyBorrowCounts = dailyCounts;
      });
    } catch (e) {
      setState(() {
        _error = 'Gagal memuat statistik: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Statistik Admin'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Mingguan',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildStatCard(
                        'Buku Tersedia',
                        _totalBooks.toString(),
                        Colors.indigo,
                      ),
                      _buildStatCard(
                        'Pengguna Terdaftar',
                        _totalUsers.toString(),
                        Colors.teal,
                      ),
                      _buildStatCard(
                        'Pinjaman Aktif',
                        _activeLoans.toString(),
                        Colors.orange,
                      ),
                      _buildStatCard(
                        'Peminjaman Terlambat',
                        _overdueLoans.toString(),
                        Colors.red,
                      ),
                      _buildStatCard(
                        'Pendapatan Denda',
                        'Rp $_totalFineRevenue',
                        Colors.purple,
                      ),
                      _buildStatCard(
                        'Pendapatan Perpanjangan',
                        'Rp $_totalExtensionRevenue',
                        Colors.teal,
                      ),
                      _buildStatCard(
                        'Total Pendapatan',
                        'Rp $_totalRevenue',
                        Colors.green,
                      ),
                      _buildHistoryCard(
                        context,
                        'Total Riwayat Peminjaman',
                        _returnedLoans.toString(),
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  const Text(
                    'Peminjaman 7 Hari Terakhir',
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 12),
                  AspectRatio(
                    aspectRatio: 1.7,
                    child: Card(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          children: [
                            Expanded(
                              child: _WeeklyBorrowChart(
                                weekDays: _weekDays,
                                dailyBorrowCounts: _dailyBorrowCounts,
                              ),
                            ),
                            const SizedBox(height: 12),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: _weekDays.map((day) {
                                const labels = [
                                  'Sen',
                                  'Sel',
                                  'Rab',
                                  'Kam',
                                  'Jum',
                                  'Sab',
                                  'Min',
                                ];
                                return Expanded(
                                  child: Center(
                                    child: Text(
                                      labels[day.weekday - 1],
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Keterangan',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Grafik menunjukkan jumlah pinjaman yang dimulai setiap hari selama satu minggu terakhir.',
                  ),
                ],
              ),
            ),
    );
  }

  Widget _buildStatCard(String title, String value, Color color) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 60) / 2,
      child: Card(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        elevation: 2,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: TextStyle(
                  color: color,
                  fontSize: 14,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHistoryCard(BuildContext context, String title, String value) {
    return SizedBox(
      width: (MediaQuery.of(context).size.width - 60) / 2,
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const AdminLoanHistoryScreen(),
            ),
          );
        },
        child: Card(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          elevation: 2,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    color: Colors.blue,
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Lihat detail riwayat',
                  style: TextStyle(fontSize: 12, color: Colors.grey),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _WeeklyBorrowChart extends StatelessWidget {
  final List<DateTime> weekDays;
  final List<int> dailyBorrowCounts;

  const _WeeklyBorrowChart({
    required this.weekDays,
    required this.dailyBorrowCounts,
  });

  @override
  Widget build(BuildContext context) {
    final maxCount = dailyBorrowCounts.isEmpty
        ? 1
        : max(1, dailyBorrowCounts.reduce(max));

    return LayoutBuilder(
      builder: (context, constraints) {
        return CustomPaint(
          size: Size(constraints.maxWidth, constraints.maxHeight),
          painter: _WeeklyBorrowChartPainter(
            dailyBorrowCounts: dailyBorrowCounts,
            maxCount: maxCount,
          ),
        );
      },
    );
  }
}

class _WeeklyBorrowChartPainter extends CustomPainter {
  final List<int> dailyBorrowCounts;
  final int maxCount;

  _WeeklyBorrowChartPainter({
    required this.dailyBorrowCounts,
    required this.maxCount,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = Colors.blue
      ..strokeWidth = 3
      ..style = PaintingStyle.stroke;
    final gridPaint = Paint()
      ..color = Colors.grey.shade300
      ..strokeWidth = 1;
    final dotPaint = Paint()
      ..color = Colors.blue
      ..style = PaintingStyle.fill;

    final marginTop = 12.0;
    final marginBottom = 12.0;
    final marginLeft = 24.0;
    final marginRight = 12.0;

    final chartHeight = size.height - marginTop - marginBottom;
    final chartWidth = size.width - marginLeft - marginRight;
    final pointCount = dailyBorrowCounts.length;
    if (pointCount == 0) {
      return;
    }

    final points = <Offset>[];
    for (var i = 0; i < pointCount; i++) {
      final x = marginLeft + chartWidth * (i / (pointCount - 1));
      final y =
          marginTop + chartHeight * (1 - (dailyBorrowCounts[i] / maxCount));
      points.add(Offset(x, y));
    }

    for (var i = 0; i <= 4; i++) {
      final y = marginTop + chartHeight * (i / 4);
      canvas.drawLine(
        Offset(marginLeft, y),
        Offset(size.width - marginRight, y),
        gridPaint,
      );
    }

    final path = Path();
    for (var i = 0; i < points.length; i++) {
      if (i == 0) {
        path.moveTo(points[i].dx, points[i].dy);
      } else {
        path.lineTo(points[i].dx, points[i].dy);
      }
    }
    canvas.drawPath(path, paint);

    for (final point in points) {
      canvas.drawCircle(point, 5, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _WeeklyBorrowChartPainter oldDelegate) {
    return oldDelegate.dailyBorrowCounts != dailyBorrowCounts ||
        oldDelegate.maxCount != maxCount;
  }
}
