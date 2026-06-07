import '../core/database/database_helper.dart';
import '../models/user.dart';

class UserRepository {
  static final UserRepository _instance = UserRepository._internal();

  factory UserRepository() {
    return _instance;
  }

  UserRepository._internal();

  final _databaseHelper = DatabaseHelper.instance;

  Future<User?> getUserById(String id) async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.query(
        'users',
        where: 'id = ?',
        whereArgs: [int.parse(id)],
      );

      if (result.isNotEmpty) {
        return _mapToUser(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting user: $e');
    }
  }

  Future<User?> getUserByEmail(String email) async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.query(
        'users',
        where: 'email = ?',
        whereArgs: [email],
      );

      if (result.isNotEmpty) {
        return _mapToUser(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting user by email: $e');
    }
  }

  Future<User?> getUserByUsername(String username) async {
    try {
      final db = await _databaseHelper.database;
      final result = await db.query(
        'users',
        where: 'username = ?',
        whereArgs: [username],
      );

      if (result.isNotEmpty) {
        return _mapToUser(result.first);
      }
      return null;
    } catch (e) {
      throw Exception('Error getting user by username: $e');
    }
  }

  Future<List<User>> getAllUsers() async {
    try {
      final db = await _databaseHelper.database;
      final results = await db.query('users');
      return results.map(_mapToUser).toList();
    } catch (e) {
      throw Exception('Error getting all users: $e');
    }
  }

  Future<void> insertUser(User user, String password, String phone, String address, String? ktpPhotoPath) async {
    try {
      final db = await _databaseHelper.database;
      await db.insert('users', {
        'username': user.username,
        'name': user.name,
        'email': user.email,
        'password': password,
        'phone': phone,
        'address': address,
        'ktp_photo': ktpPhotoPath ?? '',
        'avatar': user.avatar,
        'role': user.role,
        'created_at': DateTime.now().toIso8601String(),
      });
    } catch (e) {
      throw Exception('Error inserting user: $e');
    }
  }

  Future<void> updateUser(User user, {String? password}) async {
    try {
      final db = await _databaseHelper.database;
      final Map<String, dynamic> values = {
        'username': user.username,
        'name': user.name,
        'email': user.email,
        'avatar': user.avatar,
        'role': user.role,
      };
      if (password != null && password.isNotEmpty) {
        values['password'] = password;
      }
      await db.update(
        'users',
        values,
        where: 'id = ?',
        whereArgs: [int.parse(user.id)],
      );
    } catch (e) {
      throw Exception('Error updating user: $e');
    }
  }

  Future<void> deleteUser(String id) async {
    try {
      final db = await _databaseHelper.database;
      await db.delete('users', where: 'id = ?', whereArgs: [int.parse(id)]);
    } catch (e) {
      throw Exception('Error deleting user: $e');
    }
  }

  User _mapToUser(Map<String, dynamic> map) {
    return User(
      id: map['id'].toString(),
      username: map['username'] ?? map['email'],
      email: map['email'],
      name: map['name'],
      avatar: map['avatar']?.toString().isNotEmpty == true
          ? map['avatar']
          : 'https://i.pravatar.cc/150?u=${map['email']}',
      role: map['role']?.toString() ?? 'user',
    );
  }
}
