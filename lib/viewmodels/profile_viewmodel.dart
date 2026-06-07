import '../core/viewmodels/base_viewmodel.dart';
import '../models/index.dart';
import '../services/auth_service.dart';
import '../services/loan_service.dart';

class ProfileViewModel extends BaseViewModel {
  final AuthService _authService;
  final LoanService _loanService;

  ProfileViewModel({
    required AuthService authService,
    required LoanService loanService,
  })  : _authService = authService,
        _loanService = loanService;

  int _activeLoanCount = 0;
  int _completedLoanCount = 0;
  int _totalPenalty = 0;

  User? get currentUser => _authService.currentUser;

  int get activeLoanCount => _activeLoanCount;
  int get completedLoanCount => _completedLoanCount;
  int get totalPenalty => _totalPenalty;

  String get penaltyDisplay {
    if (_totalPenalty == 0) return 'Rp 0';
    return 'Rp ${(_totalPenalty / 1000).toStringAsFixed(0)}k';
  }

  Future<void> loadStatistics() async {
    final user = currentUser;
    if (user == null) {
      _activeLoanCount = 0;
      _completedLoanCount = 0;
      _totalPenalty = 0;
      notifyListeners();
      return;
    }

    try {
      await executeAsync(
        () async {
          _activeLoanCount = await _loanService.getActiveLoanCountByUserId(user.id);
          _completedLoanCount = await _loanService.getCompletedLoanCountByUserId(user.id);
          _totalPenalty = await _loanService.getTotalPenaltyByUserId(user.id);
          notifyListeners();
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  Future<void> logout() async {
    await executeAsync(() => _authService.logout());
  }
}

