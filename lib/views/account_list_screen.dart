import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../core/utils/avatar_image_helper.dart';
import '../repositories/user_repository.dart';
import '../viewmodels/account_list_viewmodel.dart';

class AccountListScreen extends StatefulWidget {
  const AccountListScreen({super.key});

  @override
  State<AccountListScreen> createState() => _AccountListScreenState();
}

class _AccountListScreenState extends State<AccountListScreen> {
  late final AccountListViewModel _viewModel;

  @override
  void initState() {
    super.initState();
    _viewModel = AccountListViewModel(userRepository: UserRepository());
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _viewModel.loadUsers();
    });
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AccountListViewModel>.value(
      value: _viewModel,
      child: Consumer<AccountListViewModel>(
        builder: (context, viewModel, _) {
          return Scaffold(
            appBar: AppBar(
              title: const Text('Daftar Akun'),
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
                    : viewModel.users.isEmpty
                        ? const Center(
                            child: Text('Belum ada akun tersedia.'),
                          )
                        : ListView.separated(
                            padding: const EdgeInsets.all(16),
                            itemCount: viewModel.users.length,
                            separatorBuilder: (_, __) => const Divider(),
                            itemBuilder: (context, index) {
                              final user = viewModel.users[index];
                              return ListTile(
                                leading: CircleAvatar(
                                  backgroundImage: buildAvatarImageProvider(user.avatar),
                                ),
                                title: Text(user.username),
                                subtitle: Text(user.email),
                                trailing: Text(
                                  user.role,
                                  style: TextStyle(
                                    color: user.role == 'admin'
                                        ? Colors.green
                                        : Colors.grey.shade700,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              );
                            },
                          ),
          );
        },
      ),
    );
  }
}
