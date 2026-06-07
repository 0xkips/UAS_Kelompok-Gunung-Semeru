import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/index.dart';
import '../models/index.dart';
import 'renew_payment_screen.dart';

class PeminjamanScreen extends StatelessWidget {
  const PeminjamanScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pinjaman Saya')),
      body: Consumer<PeminjamanViewModel>(
        builder: (context, peminjamanViewModel, _) {
          if (peminjamanViewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (peminjamanViewModel.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${peminjamanViewModel.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () => peminjamanViewModel.initialize(),
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          final loans = peminjamanViewModel.filteredLoans;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                child: Column(
                  children: [
                    TextField(
                      onChanged: peminjamanViewModel.setSearchQuery,
                      decoration: const InputDecoration(
                        labelText: 'Filter nama / judul buku',
                        prefixIcon: Icon(Icons.search),
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: peminjamanViewModel.dueFilter,
                            decoration: const InputDecoration(
                              labelText: 'Tenggat waktu',
                              border: OutlineInputBorder(),
                            ),
                            items: const [
                              DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                              DropdownMenuItem(value: 'Terlambat', child: Text('Terlambat')),
                              DropdownMenuItem(value: 'Paling Dekat', child: Text('Paling Dekat')),
                              DropdownMenuItem(value: 'Paling Lama', child: Text('Paling Lama')),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                peminjamanViewModel.setDueFilter(value);
                              }
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: loans.isEmpty
                    ? const Center(child: Text('Tidak ada pinjaman sesuai filter'))
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16),
                        itemCount: loans.length,
                        itemBuilder: (context, index) {
                          final loan = loans[index];
                          return _buildLoanCard(context, loan, peminjamanViewModel);
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLoanCard(
    BuildContext context,
    Loan loan,
    PeminjamanViewModel viewModel,
  ) {
    return Card(
      margin: const EdgeInsets.only(bottom: 15),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 60,
                  height: 80,
                  color: Colors.grey.shade300,
                  child: loan.coverImage.isNotEmpty
                      ? Image.network(
                          loan.coverImage,
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) => const Icon(Icons.book),
                        )
                      : const Icon(Icons.book),
                ),
                const SizedBox(width: 15),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.bookTitle,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Pinjam: ${loan.borrowDate.toString().split(' ')[0]}',
                        style: const TextStyle(fontSize: 12),
                      ),
                      Text(
                        'Kembali: ${loan.returnDate.toString().split(' ')[0]}',
                        style: TextStyle(
                          fontSize: 12,
                          color: loan.isOverdue ? Colors.red : Colors.green,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Status: ${loan.status.toUpperCase()}',
                        style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          color: loan.isOverdue
                              ? Colors.red
                              : loan.status == 'active'
                                  ? Colors.green
                                  : loan.status == 'pending'
                                      ? Colors.orange
                                      : loan.status == 'rejected'
                                          ? Colors.red
                                          : Colors.grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                if (loan.status == 'active' && !loan.isOverdue && viewModel.canExtendLoan(loan.id))
                  ElevatedButton(
                    onPressed: () {
                      Navigator.push<bool>(
                        context,
                        MaterialPageRoute(
                          builder: (context) => RenewPaymentScreen(
                            loan: loan,
                            viewModel: viewModel,
                          ),
                        ),
                      );
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.blue,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    ),
                    child: const Text('Perpanjang'),
                  )
                else if (loan.status == 'active' && !loan.isOverdue && !viewModel.canExtendLoan(loan.id))
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.grey.shade100,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Sudah pernah memperpanjang',
                        style: TextStyle(fontSize: 12, color: Colors.grey),
                      ),
                    ),
                  )
                else if (loan.status == 'active' && loan.isOverdue)
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.red.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Terlambat! Segera kembalikan buku ini.',
                        style: TextStyle(fontSize: 12, color: Colors.red),
                      ),
                    ),
                  )
                else if (loan.status == 'pending')
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.orange.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Menunggu persetujuan admin',
                        style: TextStyle(fontSize: 12, color: Colors.orange),
                      ),
                    ),
                  )
                else
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
                      decoration: BoxDecoration(
                        color: Colors.green.shade50,
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: const Text(
                        'Sudah dikembalikan',
                        style: TextStyle(fontSize: 12, color: Colors.green),
                      ),
                    ),
                  ),
              ],
            ),
            if (loan.isOverdue && loan.status == 'active')
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(
                  '⚠️ Terlambat',
                  style: TextStyle(fontSize: 12, color: Colors.red.shade700),
                ),
              ),
            if (viewModel.successMessage != null && viewModel.successLoanId == loan.id)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.green.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    viewModel.successMessage!,
                    style: TextStyle(color: Colors.green.shade800),
                  ),
                ),
              ),
            if (viewModel.error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: Colors.red.shade100,
                    borderRadius: BorderRadius.circular(4),
                  ),
                  child: Text(
                    viewModel.error!,
                    style: TextStyle(color: Colors.red.shade800),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
