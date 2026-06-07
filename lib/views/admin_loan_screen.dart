import 'package:flutter/material.dart';
import '../models/loan.dart';
import '../services/loan_service.dart';

class AdminLoanScreen extends StatefulWidget {
  const AdminLoanScreen({super.key});

  @override
  State<AdminLoanScreen> createState() => _AdminLoanScreenState();
}

class _AdminLoanScreenState extends State<AdminLoanScreen> {
  static const int extensionFeePerDay = 2000;

  final LoanService _loanService = LoanService();
  List<Loan> _loans = [];
  bool _isLoading = false;
  String? _error;
  String _searchQuery = '';
  String _statusFilter = 'Semua';

  List<Loan> get _filteredLoans {
    var results = _loans.where((loan) => loan.status != 'returned').where((
      loan,
    ) {
      final query = _searchQuery.toLowerCase();
      return query.isEmpty ||
          loan.bookTitle.toLowerCase().contains(query) ||
          loan.userName.toLowerCase().contains(query);
    }).toList();

    if (_statusFilter == 'Menunggu Verifikasi') {
      results = results.where((loan) => loan.status == 'pending').toList();
    } else if (_statusFilter == 'Pengembalian / Perpanjang') {
      results = results.where((loan) => loan.status == 'active').toList();
    } else if (_statusFilter == 'Terlambat') {
      results = results.where((loan) => loan.isOverdue).toList();
    }

    return results;
  }

  @override
  void initState() {
    super.initState();
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _loans = await _loanService.getAllLoans();
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _approveLoan(Loan loan) async {
    try {
      await _loanService.updateLoanStatus(loan.id, 'active');
      await _loadLoans();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menyetujui pinjaman: $e')),
        );
      }
    }
  }

  Future<void> _rejectLoan(Loan loan) async {
    try {
      await _loanService.updateLoanStatus(loan.id, 'rejected');
      await _loadLoans();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menolak pinjaman: $e')));
      }
    }
  }

  Future<void> _renewLoan(Loan loan, int daysToAdd) async {
    try {
      final amount = daysToAdd * extensionFeePerDay;
      await _loanService.payExtensionFee(
        loan.id,
        loan.userId,
        daysToAdd,
        amount,
        'offline',
      );
      await _loanService.renewLoan(loan.id, daysToAdd);
      await _loadLoans();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Perpanjangan berhasil. Pendapatan Rp $amount tercatat.')),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal memperpanjang: $e')));
      }
    }
  }

  Future<void> _returnLoan(Loan loan) async {
    try {
      await _loanService.returnLoan(loan.id);
      await _loadLoans();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal mengembalikan: $e')));
      }
    }
  }

  Future<void> _showRenewDaysDialog(Loan loan) async {
    int selectedDays = 1;

    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Pilih hari perpanjangan'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Pilih tambahan 1-3 hari untuk memperpanjang peminjaman.',
                  ),
                  const SizedBox(height: 16),
                  for (var days = 1; days <= 3; days++)
                    RadioListTile<int>(
                      value: days,
                      groupValue: selectedDays,
                      title: Text('$days hari'),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedDays = value;
                          });
                        }
                      },
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(selectedDays),
                  child: const Text('Perpanjang'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      await _renewLoan(loan, result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Peminjaman'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Column(
                    children: [
                      TextField(
                        onChanged: (value) =>
                            setState(() => _searchQuery = value),
                        decoration: const InputDecoration(
                          labelText: 'Filter nama / judul buku',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        initialValue: _statusFilter,
                        decoration: const InputDecoration(
                          labelText: 'Filter status peminjaman',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Semua',
                            child: Text('Semua'),
                          ),
                          DropdownMenuItem(
                            value: 'Menunggu Verifikasi',
                            child: Text('Menunggu Verifikasi'),
                          ),
                          DropdownMenuItem(
                            value: 'Pengembalian / Perpanjang',
                            child: Text('Pengembalian / Perpanjang'),
                          ),
                          DropdownMenuItem(
                            value: 'Terlambat',
                            child: Text('Terlambat'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null)
                            setState(() => _statusFilter = value);
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: _filteredLoans.isEmpty
                      ? const Center(
                          child: Text('Tidak ada pinjaman sesuai filter'),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 16),
                          itemCount: _filteredLoans.length,
                          separatorBuilder: (_, __) =>
                              const SizedBox(height: 12),
                          itemBuilder: (context, index) {
                            final loan = _filteredLoans[index];
                            final borrowDate =
                                '${loan.borrowDate.day.toString().padLeft(2, '0')}/${loan.borrowDate.month.toString().padLeft(2, '0')}/${loan.borrowDate.year}';
                            final dueDate =
                                '${loan.returnDate.day.toString().padLeft(2, '0')}/${loan.returnDate.month.toString().padLeft(2, '0')}/${loan.returnDate.year}';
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
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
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
                                        Text(
                                          '#${index + 1}',
                                          style: TextStyle(
                                            color: Colors.grey.shade600,
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 8),
                                    Text('Peminjam: ${loan.userName}'),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Buku: ${loan.bookTitle}${loan.author.isNotEmpty ? ' • ${loan.author}' : ''}',
                                    ),
                                    const SizedBox(height: 4),
                                    Text('Tgl Pinjam: $borrowDate'),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Tgl Kembali Rencana: $dueDate',
                                      style: TextStyle(
                                        color: loan.isOverdue ? Colors.red : null,
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    if (loan.isOverdue)
                                      Text(
                                        'Telat: ${loan.lateDays} hari',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: Colors.red,
                                        ),
                                      ),
                                    if (loan.isOverdue) const SizedBox(height: 8),
                                    Text(
                                      'Status: ${loan.status == 'active' && loan.isOverdue ? 'ACTIVE • TERLAMBAT' : loan.status.toUpperCase()}',
                                      style: TextStyle(
                                        color: loan.status == 'pending'
                                            ? Colors.orange
                                            : loan.status == 'active'
                                                ? loan.isOverdue
                                                    ? Colors.red
                                                    : Colors.green
                                                : loan.status == 'rejected'
                                                    ? Colors.red
                                                    : Colors.grey,
                                      ),
                                    ),
                                    const SizedBox(height: 12),
                                    Row(
                                      children: [
                                        if (loan.status == 'pending') ...[
                                          ElevatedButton.icon(
                                            onPressed: () => _approveLoan(loan),
                                            icon: const Icon(
                                              Icons.check,
                                              size: 18,
                                            ),
                                            label: const Text('Setujui'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton.icon(
                                            onPressed: () => _rejectLoan(loan),
                                            icon: const Icon(
                                              Icons.close,
                                              size: 18,
                                            ),
                                            label: const Text('Tolak'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.red,
                                            ),
                                          ),
                                        ] else if (loan.status == 'active') ...[
                                          ElevatedButton.icon(
                                            onPressed: () =>
                                                _showRenewDaysDialog(loan),
                                            icon: const Icon(
                                              Icons.refresh,
                                              size: 18,
                                            ),
                                            label: const Text('Perpanjang'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.orange,
                                            ),
                                          ),
                                          const SizedBox(width: 10),
                                          ElevatedButton.icon(
                                            onPressed: () => _returnLoan(loan),
                                            icon: const Icon(
                                              Icons.check_circle,
                                              size: 18,
                                            ),
                                            label: const Text('Kembalikan'),
                                            style: ElevatedButton.styleFrom(
                                              backgroundColor: Colors.green,
                                            ),
                                          ),
                                        ] else ...[
                                          Text(
                                            loan.status == 'rejected'
                                                ? 'Peminjaman ditolak'
                                                : 'Peminjaman selesai',
                                            style: TextStyle(
                                              color: loan.status == 'rejected'
                                                  ? Colors.red
                                                  : Colors.grey.shade700,
                                              fontWeight: FontWeight.bold,
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
    );
  }
}
