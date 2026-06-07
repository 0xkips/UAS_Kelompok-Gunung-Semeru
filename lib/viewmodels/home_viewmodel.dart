import '../core/viewmodels/base_viewmodel.dart';
import '../models/index.dart';
import '../services/index.dart';

class HomeViewModel extends BaseViewModel {
  final BookService _bookService;
  final LoanService _loanService;
  final AuthService _authService;

  HomeViewModel({
    required BookService bookService,
    required LoanService loanService,
    required AuthService authService,
  }) : _bookService = bookService,
       _loanService = loanService,
       _authService = authService;

  List<Book> _books = [];
  List<Book> _allBooks = [];
  List<Book> get books => _books;
  List<Book> get allBooks => _allBooks;

  List<String> _categories = [];
  List<String> get categories => _categories;

  String _selectedCategory = '';
  String get selectedCategory => _selectedCategory;

  String _searchQuery = '';
  String get searchQuery => _searchQuery;

  String? _notificationUserId;
  int _notificationCount = 0;
  List<Loan> _notifications = [];

  int get notificationCount => _notificationCount;
  List<Loan> get notifications => _notifications;

  void initialize() {
    _loadData();
    _loadNotifications();
  }

  Future<void> _loadData() async {
    try {
      await executeAsync(() async {
        _categories = await _bookService.getCategories();
        _allBooks = await _bookService.getBooks();
        _books = List<Book>.from(_allBooks);
        notifyListeners();
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> _loadNotifications() async {
    final user = _authService.currentUser;
    if (user == null) return;
    await loadNotificationsForUser(user.id);
  }

  Future<void> ensureNotificationsLoadedForUser(String userId) async {
    if (_notificationUserId == userId) return;
    await loadNotificationsForUser(userId);
  }

  Future<void> loadNotificationsForUser(String userId) async {
    _notificationUserId = userId;
    try {
      _notifications = await _loanService.getUnreadNotificationsByUserId(
        userId,
      );
      _notificationCount = _notifications.length;
      notifyListeners();
    } catch (_) {
      _notificationCount = 0;
      _notifications = [];
      notifyListeners();
    }
  }

  Future<void> markNotificationsAsRead(String userId) async {
    try {
      await _loanService.markNotificationsAsRead(userId);
      _notificationCount = 0;
      _notifications = [];
      notifyListeners();
    } catch (_) {
      // ignore errors for marking read; UI still works
    }
  }

  Future<void> selectCategory(String category) async {
    _selectedCategory = category;
    notifyListeners();

    try {
      await executeAsync(() async {
        _books = await _bookService.getBooksByCategory(category);
        notifyListeners();
      });
    } catch (e) {
      rethrow;
    }
  }

  Future<void> clearCategory() async {
    _selectedCategory = '';
    notifyListeners();

    try {
      await executeAsync(() async {
        _books = await _bookService.getBooks();
        notifyListeners();
      });
    } catch (e) {
      rethrow;
    }
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    notifyListeners();
  }

  List<Book> get filteredBooks {
    if (_searchQuery.isEmpty) return _books;
    return _books
        .where(
          (book) =>
              book.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
              book.author.toLowerCase().contains(_searchQuery.toLowerCase()),
        )
        .toList();
  }

  List<Book> get recommendedBooks {
    final all = List<Book>.from(_allBooks);
    all.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    return all.take(4).toList();
  }
}
