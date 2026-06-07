import '../core/viewmodels/base_viewmodel.dart';
import '../models/index.dart';
import '../services/index.dart';

class PeminjamanViewModel extends BaseViewModel {
  final LoanService _loanService;
  final AuthService _authService;

  PeminjamanViewModel({
    required LoanService loanService,
    required AuthService authService,
  })  : _loanService = loanService,
        _authService = authService;

  List<Loan> _loans = [];
  List<Loan> get loans => _loans;
  List<Loan> get currentLoans => _loans.where((loan) => loan.status != 'returned').toList();
  List<Loan> get historyLoans => _loans.where((loan) => loan.status == 'returned').toList();

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String _dueFilter = 'Semua';
  String get dueFilter => _dueFilter;

  Set<String> _extendedBorrowingIds = {};

  List<Loan> get filteredLoans {
    var results = currentLoans.where((loan) {
      final query = _searchQuery.toLowerCase();
      return query.isEmpty ||
          loan.bookTitle.toLowerCase().contains(query) ||
          loan.userName.toLowerCase().contains(query);
    }).toList();

    if (_dueFilter == 'Terlambat') {
      results = results.where((loan) => loan.isOverdue).toList();
    }

    if (_dueFilter == 'Paling Dekat') {
      results.sort((a, b) => a.returnDate.compareTo(b.returnDate));
    } else if (_dueFilter == 'Paling Lama') {
      results.sort((a, b) => b.returnDate.compareTo(a.returnDate));
    }

    return results;
  }

  String? _successMessage;
  String? get successMessage => _successMessage;
  String? _successLoanId;
  String? get successLoanId => _successLoanId;

  void initialize() {
    _loadLoans();
  }

  Future<void> _loadLoans() async {
    final user = _authService.currentUser;
    if (user == null) {
      _loans = [];
      _extendedBorrowingIds = {};
      notifyListeners();
      return;
    }

    try {
      await executeAsync(
        () async {
          _loans = await _loanService.getLoansByUserId(user.id);
          _extendedBorrowingIds = await _loanService.getExtendedBorrowingIdsByUserId(user.id);
          notifyListeners();
        },
      );
    } catch (e) {
      rethrow;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  void setDueFilter(String filter) {
    _dueFilter = filter;
    notifyListeners();
  }

  bool canExtendLoan(String loanId) {
    return !_extendedBorrowingIds.contains(loanId);
  }

  Future<void> renewLoan(String loanId, int daysToAdd, int paymentAmount, String paymentMethod) async {
    final user = _authService.currentUser;
    if (user == null) {
      throw Exception('User tidak ditemukan. Silakan login ulang.');
    }

    try {
      await executeAsync(() async {
        await _loanService.payExtensionFee(loanId, user.id, daysToAdd, paymentAmount, paymentMethod);
        await _loanService.renewLoan(loanId, daysToAdd);
      });
      _successMessage = 'Peminjaman berhasil diperpanjang dan pembayaran diverifikasi.';
      _successLoanId = loanId;
      _extendedBorrowingIds.add(loanId);
      await _loadLoans();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  Future<void> returnLoan(String loanId) async {
    try {
      await executeAsync(() => _loanService.returnLoan(loanId));
      _successMessage = 'Buku berhasil dikembalikan';
      await _loadLoans();
      notifyListeners();
    } catch (e) {
      rethrow;
    }
  }

  void clearMessages() {
    clearError();
    _successMessage = null;
    _successLoanId = null;
    notifyListeners();
  }
}

