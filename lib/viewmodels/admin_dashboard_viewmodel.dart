import '../core/viewmodels/base_viewmodel.dart';
import '../repositories/index.dart';
import '../services/index.dart';

class AdminDashboardViewModel extends BaseViewModel {
  final BookService _bookService;
  final LoanService _loanService;
  final UserRepository _userRepository;

  int totalBooks = 0;
  int totalUsers = 0;
  int activeLoans = 0;
  int overdueLoans = 0;

  AdminDashboardViewModel({
    required BookService bookService,
    required LoanService loanService,
    required UserRepository userRepository,
  })  : _bookService = bookService,
        _loanService = loanService,
        _userRepository = userRepository;

  Future<void> loadStats() async {
    await executeAsync(
      () async {
        final books = await _bookService.getBooks();
        final users = await _userRepository.getAllUsers();
        final allLoans = await _loanService.getAllLoans();

        totalBooks = books.length;
        totalUsers = users.length;
        activeLoans = await _loanService.getActiveLoanCount();
        overdueLoans = allLoans.where((loan) => loan.isOverdue).length;

        notifyListeners();
      },
      errorMessage: 'Gagal memuat statistik admin',
    );
  }
}
