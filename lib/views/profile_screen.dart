import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/avatar_image_helper.dart';
import '../viewmodels/index.dart';
import 'account_list_screen.dart';
import 'edit_profile_screen.dart';
import 'favorite_books_screen.dart';
import 'loan_history_screen.dart';
import 'login_screen.dart';
import 'my_fine_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _statisticsLoaded = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Consumer<ProfileViewModel>(
        builder: (context, profileViewModel, _) {
          final user = profileViewModel.currentUser;
          if (user != null && !_statisticsLoaded) {
            _statisticsLoaded = true;
            Future.microtask(() => profileViewModel.loadStatistics());
          }
          return Column(
            children: [
              Container(
                padding: const EdgeInsets.only(top: 60, bottom: 30),
                width: double.infinity,
                color: Colors.blue,
                child: Column(
                  children: [
                    CircleAvatar(
                      radius: 50,
                      backgroundImage: buildAvatarImageProvider(
                        user?.avatar ?? 'https://i.pravatar.cc/150?u=default',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      user?.name ?? 'User',
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                    Text(
                      user?.email ?? '',
                      style: const TextStyle(color: Colors.white70),
                    ),
                  ],
                ),
              ),
              if (user == null) ...[
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      const Text(
                        'Silakan login untuk melihat profil dan meminjam buku.',
                        textAlign: TextAlign.center,
                        style: TextStyle(color: Colors.white70),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(builder: (context) => const LoginScreen()),
                          );
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: Colors.blue,
                        ),
                        child: const Text('Login Sekarang'),
                      ),
                    ],
                  ),
                ),
              ] else ...[
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 20),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildStat(
                        '${profileViewModel.activeLoanCount}',
                        'Dipinjam',
                      ),
                      _buildStat(
                        '${profileViewModel.completedLoanCount}',
                        'Selesai',
                      ),
                      _buildStat(
                        profileViewModel.penaltyDisplay,
                        'Denda',
                      ),
                    ],
                  ),
                ),
                const Divider(),
                Expanded(
                  child: ListView(
                    children: [
                      _buildMenuItem(
                        Icons.history,
                        'Riwayat Peminjaman',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const LoanHistoryScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuItem(
                        Icons.account_balance_wallet_outlined,
                        'Denda Saya',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const MyFineScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuItem(
                        Icons.favorite_border,
                        'Buku Favorit',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const FavoriteBooksScreen(),
                            ),
                          );
                        },
                      ),
                      _buildMenuItem(
                        Icons.settings_outlined,
                        'Pengaturan',
                        () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const EditProfileScreen(),
                            ),
                          );
                        },
                      ),
                      if (user.role == 'admin')
                        _buildMenuItem(
                          Icons.group,
                          'Daftar Akun',
                          () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => const AccountListScreen(),
                              ),
                            );
                          },
                        ),
                    ],
                  ),
                ),
              ],
              if (user != null)
                Padding(
                  padding: const EdgeInsets.all(20),
                  child: SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: profileViewModel.isLoading
                          ? null
                          : () async {
                              try {
                                await profileViewModel.logout();
                                if (context.mounted) {
                                  Navigator.pushAndRemoveUntil(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => const LoginScreen(),
                                    ),
                                    (route) => false,
                                  );
                                }
                              } catch (e) {
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text('Logout gagal: $e')),
                                  );
                                }
                              }
                            },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                      ),
                      child: profileViewModel.isLoading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                valueColor: AlwaysStoppedAnimation(Colors.white),
                              ),
                            )
                          : const Text('Logout'),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildStat(String value, String label) {
    return Column(
      children: [
        Text(
          value,
          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        Text(label, style: const TextStyle(color: Colors.grey)),
      ],
    );
  }

  Widget _buildMenuItem(IconData icon, String title, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: Colors.blue),
      title: Text(title),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
