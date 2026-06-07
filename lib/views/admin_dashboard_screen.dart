import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../repositories/user_repository.dart';
import '../services/index.dart';
import '../viewmodels/admin_dashboard_viewmodel.dart';
import 'admin_book_screen.dart';
import 'admin_user_screen.dart';
import 'admin_loan_screen.dart';
import 'admin_fine_screen.dart';
import 'admin_create_loan_screen.dart';
import 'admin_statistics_screen.dart';

class AdminDashboardScreen extends StatefulWidget {
  const AdminDashboardScreen({super.key});

  @override
  State<AdminDashboardScreen> createState() => _AdminDashboardScreenState();
}

class _AdminDashboardScreenState extends State<AdminDashboardScreen> {
  late final AdminDashboardViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AdminDashboardViewModel(
      bookService: BookService(),
      loanService: LoanService(),
      userRepository: UserRepository(),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadStats();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AdminDashboardViewModel>.value(
      value: _viewModel,
      child: Consumer<AdminDashboardViewModel>(
        builder: (context, viewModel, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Admin Perpustakaan'),
              backgroundColor: Colors.blue,
            ),
            body: viewModel.isLoading
                ? const Center(child: CircularProgressIndicator())
                : viewModel.error != null
                    ? Center(
                        child: Text(
                          viewModel.error!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : SingleChildScrollView(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(20),
                              decoration: BoxDecoration(
                                color: Colors.blue,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: const [
                                  Text(
                                    'Admin Perpustakaan',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    'Selamat datang Admin',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 24),
                            const Text(
                              'Menu Admin',
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                            ),
                            const SizedBox(height: 12),
                            _buildMenuItem(
                              icon: Icons.book,
                              title: 'Kelola Buku',
                              subtitle: 'Tambah, edit, hapus buku',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminBookScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildMenuItem(
                              icon: Icons.group,
                              title: 'Kelola User',
                              subtitle: 'Lihat dan sunting akun',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminUserScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildMenuItem(
                              icon: Icons.list_alt,
                              title: 'Pinjaman Aktif',
                              subtitle: 'Kelola peminjaman aktif',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminLoanScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildMenuItem(
                              icon: Icons.bar_chart,
                              title: 'Statistik',
                              subtitle: 'Lihat statistik peminjaman per hari',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminStatisticsScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildMenuItem(
                              icon: Icons.monetization_on,
                              title: 'Daftar Denda',
                              subtitle: 'Lihat denda dan status',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminFineScreen(),
                                  ),
                                );
                              },
                            ),
                            _buildMenuItem(
                              icon: Icons.add_circle_outline,
                              title: 'Buat Peminjaman',
                              subtitle: 'Mulai transaksi peminjaman baru',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => const AdminCreateLoanScreen(),
                                  ),
                                );
                              },
                              isPrimary: true,
                            ),
                          ],
                        ),
                      ),
          );
        },
      ),
    );
  }

  Widget _buildMenuItem({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    bool isPrimary = false,
  }) {
    return Card(
      elevation: isPrimary ? 4 : 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      color: isPrimary ? Colors.blue : Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: ListTile(
        leading: Icon(icon, color: isPrimary ? Colors.white : Colors.blue),
        title: Text(
          title,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isPrimary ? Colors.white : Colors.black,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(
            color: isPrimary ? Colors.white70 : Colors.grey[700],
          ),
        ),
        trailing: Icon(
          Icons.chevron_right,
          color: isPrimary ? Colors.white : Colors.grey,
        ),
        onTap: onTap,
      ),
    );
  }
}
