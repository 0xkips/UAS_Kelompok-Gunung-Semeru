import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../services/loan_service.dart';

class AdminFineScreen extends StatefulWidget {
  const AdminFineScreen({super.key});

  @override
  State<AdminFineScreen> createState() => _AdminFineScreenState();
}

class _AdminFineScreenState extends State<AdminFineScreen> {
  final LoanService _loanService = LoanService();
  List<Loan> _overdueLoans = [];
  Set<String> _paidFineBorrowingIds = {};
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadOverdue();
  }

  Future<void> _loadOverdue() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final allLoans = await _loanService.getAllLoans();
      _overdueLoans = allLoans.where((loan) => loan.isOverdue).toList();
      _paidFineBorrowingIds = await _loanService.getPaidFineBorrowingIds();
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Daftar Denda'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _overdueLoans.isEmpty
                  ? const Center(child: Text('Tidak ada denda saat ini.'))
                  : ListView.separated(
                      padding: const EdgeInsets.all(16),
                      itemCount: _overdueLoans.length,
                      separatorBuilder: (context, index) => const Divider(),
                      itemBuilder: (context, index) {
                        final loan = _overdueLoans[index];
                        final daysLate = loan.lateDays;
                        final fine = loan.fineAmount;
                        final isPaid = _paidFineBorrowingIds.contains(loan.id);
                        return ListTile(
                          title: Text(loan.bookTitle),
                          subtitle: Text('User: ${loan.userName}\nTelat: $daysLate hari'),
                          trailing: isPaid
                              ? const Text(
                                  'Sudah dibayar',
                                  style: TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Colors.green,
                                  ),
                                )
                              : ElevatedButton(
                                  onPressed: () async {
                                    final confirmed = await showDialog<bool>(
                                      context: context,
                                      builder: (context) {
                                        return AlertDialog(
                                          title: const Text('Konfirmasi Pembayaran'),
                                          content: Text(
                                            'Bayar denda Rp $fine untuk ${loan.userName} - ${loan.bookTitle}?',
                                          ),
                                          actions: [
                                            TextButton(
                                              onPressed: () => Navigator.of(context).pop(false),
                                              child: const Text('Batal'),
                                            ),
                                            ElevatedButton(
                                              onPressed: () => Navigator.of(context).pop(true),
                                              child: const Text('Bayar'),
                                            ),
                                          ],
                                        );
                                      },
                                    );

                                    if (confirmed != true) return;

                                    setState(() {
                                      _isLoading = true;
                                      _error = null;
                                    });

                                    try {
                                      await _loanService.payFine(
                                        loan.id,
                                        loan.userId,
                                        fine,
                                        daysLate,
                                      );
                                      if (!mounted) return;
                                      _showMessage('Denda berhasil dibayar secara offline.');
                                      await _loadOverdue();
                                    } catch (e) {
                                      if (!mounted) return;
                                      setState(() {
                                        _isLoading = false;
                                        _error = e.toString();
                                      });
                                    }
                                  },
                                  child: const Text('Bayar'),
                                ),
                          isThreeLine: true,
                        );
                      },
                    ),
    );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
      ),
    );
  }
}
