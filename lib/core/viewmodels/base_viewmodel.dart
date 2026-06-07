import 'package:flutter/foundation.dart';
import '../exceptions/index.dart';

abstract class BaseViewModel extends ChangeNotifier {
  bool _isLoading = false;
  bool get isLoading => _isLoading;

  String? _error;
  String? get error => _error;

  void setLoading(bool loading) {
    _isLoading = loading;
    notifyListeners();
  }

  void setError(String? error) {
    _error = error;
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }

  Future<T> executeAsync<T>(
    Future<T> Function() action, {
    String? errorMessage,
  }) async {
    try {
      setLoading(true);
      clearError();
      final result = await action();
      setLoading(false);
      return result;
    } on AppException catch (e) {
      setError(e.message);
      setLoading(false);
      rethrow;
    } catch (e) {
      final message = errorMessage ?? 'Terjadi kesalahan: $e';
      setError(message);
      setLoading(false);
      rethrow;
    }
  }
}
