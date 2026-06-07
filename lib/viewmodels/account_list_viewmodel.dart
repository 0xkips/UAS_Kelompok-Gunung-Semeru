import '../core/viewmodels/base_viewmodel.dart';
import '../models/user.dart';
import '../repositories/user_repository.dart';

class AccountListViewModel extends BaseViewModel {
  final UserRepository _userRepository;

  AccountListViewModel({required UserRepository userRepository})
      : _userRepository = userRepository;

  List<User> _users = [];
  List<User> get users => _users;

  Future<void> loadUsers() async {
    await executeAsync(
      () async {
        _users = await _userRepository.getAllUsers();
        notifyListeners();
      },
      errorMessage: 'Gagal memuat daftar akun',
    );
  }
}
