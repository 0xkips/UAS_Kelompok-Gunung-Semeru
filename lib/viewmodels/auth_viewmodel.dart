import '../core/viewmodels/base_viewmodel.dart';
import '../models/index.dart';
import '../services/auth_service.dart';

class AuthViewModel extends BaseViewModel {
  final AuthService _authService;

  AuthViewModel({required AuthService authService}) : _authService = authService;

  User? get currentUser => _authService.currentUser;
  bool get isLoggedIn => _authService.isLoggedIn;

  Future<bool> login(String email, String password) async {
    try {
      await executeAsync(
        () => _authService.login(email, password),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> register(String name, String username, String email, String password, String phone, String address, String? ktpPhotoPath) async {
    try {
      await executeAsync(
        () => _authService.register(name, username, email, password, phone, address, ktpPhotoPath),
      );
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<bool> updateProfile(User user, {String? password}) async {
    try {
      await executeAsync(() => _authService.updateProfile(user, password: password));
      notifyListeners();
      return true;
    } catch (e) {
      return false;
    }
  }

  Future<void> logout() async {
    await executeAsync(
      () => _authService.logout(),
      errorMessage: 'Logout gagal',
    );
  }
}

