import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../viewmodels/index.dart';

class LoanHistoryScreen extends StatelessWidget {
  const LoanHistoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Riwayat Peminjaman'),
        backgroundColor: Colors.blue,
      ),
      body: Consumer<PeminjamanViewModel>(
        builder: (context, viewModel, _) {
          final loans = viewModel.historyLoans;

          if (viewModel.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (viewModel.error != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text('Error: ${viewModel.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: viewModel.initialize,
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          if (loans.isEmpty) {
            return const Center(
              child: Text('Belum ada riwayat peminjaman.'),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
            itemCount: loans.length,
            separatorBuilder: (context, index) => const SizedBox(height: 12),
            itemBuilder: (context, index) {
              final loan = loans[index];
              return Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        loan.bookTitle,
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                      ),
                      const SizedBox(height: 8),
                      Text('Penulis: ${loan.author}'),
                      const SizedBox(height: 4),
                      Text('Tanggal Pinjam: ${loan.borrowDate.toString().split(' ')[0]}'),
                      const SizedBox(height: 4),
                      Text('Tanggal Kembali: ${loan.returnDate.toString().split(' ')[0]}'),
                      const SizedBox(height: 4),
                      Text(
                        'Status: ${loan.status.toUpperCase()}',
                        style: TextStyle(
                          color: loan.status == 'returned' ? Colors.green : Colors.grey,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
