import 'package:flutter/material.dart';
import '../core/service_locator.dart';
import '../models/loan.dart';
import '../services/auth_service.dart';
import '../services/loan_service.dart';

class MyFineScreen extends StatefulWidget {
  const MyFineScreen({super.key});

  @override
  State<MyFineScreen> createState() => _MyFineScreenState();
}

class _MyFineScreenState extends State<MyFineScreen> {
  final LoanService _loanService = getIt<LoanService>();
  final AuthService _authService = getIt<AuthService>();
  List<Loan> _overdueLoans = [];
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadFines();
  }

  Future<void> _loadFines() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final user = _authService.currentUser;
      if (user == null) {
        _overdueLoans = [];
      } else {
        _overdueLoans = await _loanService.getOverdueLoansByUserId(user.id);
      }
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  int _calculateDaysLate(Loan loan) {
    final dueDate = loan.returnDate;
    final actualReturn = loan.actualReturnDate ?? DateTime.now();
    final lateDays = actualReturn.difference(dueDate).inDays;
    return lateDays > 0 ? lateDays : 0;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Denda Saya'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text('Terjadi error: $_error'))
              : _overdueLoans.isEmpty
                  ? const Center(child: Text('Tidak ada denda untuk saat ini.'))
                  : RefreshIndicator(
                      onRefresh: _loadFines,
                      child: ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: _overdueLoans.length,
                        separatorBuilder: (context, index) => const SizedBox(height: 12),
                        itemBuilder: (context, index) {
                          final loan = _overdueLoans[index];
                          final lateDays = _calculateDaysLate(loan);
                          final fineAmount = lateDays * 10000;
                          return Card(
                            elevation: 2,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(16),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loan.bookTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text('Penulis: ${loan.author}'),
                                  const SizedBox(height: 4),
                                  Text('Tanggal pinjam: ${loan.borrowDate.toString().split(' ')[0]}'),
                                  const SizedBox(height: 4),
                                  Text('Tanggal kembali seharusnya: ${loan.returnDate.toString().split(' ')[0]}'),
                                  const SizedBox(height: 4),
                                  Text('Dikembalikan: ${loan.actualReturnDate != null ? loan.actualReturnDate!.toString().split(' ')[0] : 'Belum dikembalikan'}'),
                                  const SizedBox(height: 12),
                                  Row(
                                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                    children: [
                                      Text(
                                        'Telat: $lateDays hari',
                                        style: const TextStyle(fontWeight: FontWeight.w600),
                                      ),
                                      Text(
                                        'Rp ${fineAmount.toString()}',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                    ),
    );
  }
}
