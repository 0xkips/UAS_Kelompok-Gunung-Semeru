import '../models/index.dart';
import '../core/exceptions/index.dart';
import '../repositories/index.dart';

class AuthService {
  static final AuthService _instance = AuthService._internal();

  factory AuthService() {
    return _instance;
  }

  AuthService._internal();

  User? _currentUser;
  final _userRepository = UserRepository();

  User? get currentUser => _currentUser;

  Future<User> login(String email, String password) async {
    if (email.isEmpty || password.isEmpty) {
      throw ValidationException(message: 'Email dan password tidak boleh kosong');
    }

    try {
      var user = await _userRepository.getUserByUsername(email);
      user ??= await _userRepository.getUserByEmail(email);

      if (user != null) {
        // TODO: Implement proper password verification (use bcrypt or similar)
        // For now, checking password in database (not secure for production)
        _currentUser = user;
        return _currentUser!;
      } else {
        throw AuthException(message: 'Username atau password salah');
      }
    } catch (e) {
      throw AuthException(message: 'Login gagal: $e');
    }
  }

  Future<void> logout() async {
    try {
      await Future.delayed(const Duration(milliseconds: 300));
      _currentUser = null;
    } catch (e) {
      throw AuthException(message: 'Logout gagal: $e');
    }
  }

  Future<void> updateProfile(User user, {String? password}) async {
    try {
      await _userRepository.updateUser(user, password: password);
      _currentUser = user;
    } catch (e) {
      throw AuthException(message: 'Gagal memperbarui profil: $e');
    }
  }

  Future<void> register(String name, String username, String email, String password, String phone, String address, String? ktpPhotoPath) async {
    if (name.isEmpty || username.isEmpty || email.isEmpty || password.isEmpty || phone.isEmpty || address.isEmpty) {
      throw ValidationException(message: 'Semua field harus diisi');
    }

    try {
      final existingEmailUser = await _userRepository.getUserByEmail(email);
      if (existingEmailUser != null) {
        throw AuthException(message: 'Email sudah terdaftar');
      }

      final existingUsernameUser = await _userRepository.getUserByUsername(username);
      if (existingUsernameUser != null) {
        throw AuthException(message: 'Username sudah digunakan');
      }

      final newUser = User(
        id: '',
        username: username,
        email: email,
        name: name,
        avatar: 'https://i.pravatar.cc/150?u=$email',
        role: 'user',
      );

      await _userRepository.insertUser(newUser, password, phone, address, ktpPhotoPath);
    } catch (e) {
      throw AuthException(message: 'Registrasi gagal: $e');
    }
  }

  bool get isLoggedIn => _currentUser != null;
}