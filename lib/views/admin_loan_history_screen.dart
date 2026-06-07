import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../services/loan_service.dart';

class AdminLoanHistoryScreen extends StatefulWidget {
  const AdminLoanHistoryScreen({super.key});

  @override
  State<AdminLoanHistoryScreen> createState() => _AdminLoanHistoryScreenState();
}

class _AdminLoanHistoryScreenState extends State<AdminLoanHistoryScreen> {
  final LoanService _loanService = LoanService();
  bool _isLoading = true;
  String? _error;
  List<Loan> _historyLoans = [];

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final loans = await _loanService.getAllLoans();
      setState(() {
        _historyLoans = loans
            .where((loan) => loan.status == 'returned')
            .toList();
      });
    } catch (e) {
      setState(() {
        _error = 'Gagal memuat riwayat peminjaman: $e';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  String _formatDate(DateTime date) {
    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  bool _isLate(Loan loan) {
    final actualReturn = loan.actualReturnDate ?? loan.returnDate;
    return actualReturn.isAfter(loan.returnDate);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(_error!),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _loadHistory,
                    child: const Text('Coba lagi'),
                  ),
                ],
              ),
            )
          : _historyLoans.isEmpty
          ? const Center(child: Text('Belum ada riwayat peminjaman.'))
          : ListView.separated(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
              itemCount: _historyLoans.length,
              separatorBuilder: (_, __) => const SizedBox(height: 12),
              itemBuilder: (context, index) {
                final loan = _historyLoans[index];
                final borrowDate = _formatDate(loan.borrowDate);
                final dueDate = _formatDate(loan.returnDate);
                final actualReturn = loan.actualReturnDate ?? loan.returnDate;
                final actualReturnDate = _formatDate(actualReturn);
                final actualReturnTime = _formatTime(actualReturn);
                return Card(
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                  elevation: 2,
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                loan.bookTitle,
                                style: const TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            if (_isLate(loan))
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 4,
                                ),
                                decoration: BoxDecoration(
                                  color: Colors.red.shade100,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Text(
                                  'Terlambat',
                                  style: TextStyle(
                                    color: Colors.red,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text('Peminjam: ${loan.userName}'),
                        const SizedBox(height: 4),
                        Text('Penulis: ${loan.author}'),
                        const SizedBox(height: 12),
                        Text('Tanggal Pinjam: $borrowDate'),
                        const SizedBox(height: 4),
                        Text('Tanggal Kembali Rencana: $dueDate'),
                        const SizedBox(height: 4),
                        Text('Tanggal Pengembalian: $actualReturnDate'),
                        const SizedBox(height: 4),
                        Text('Jam Pengembalian: $actualReturnTime'),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
