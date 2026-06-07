import 'package:get_it/get_it.dart';
import '../services/index.dart';
import '../viewmodels/index.dart';

final getIt = GetIt.instance;

void setupServiceLocator() {
  _setupServices();
  _setupViewModels();
}

void _setupServices() {
  getIt.registerSingleton<AuthService>(AuthService());
  getIt.registerSingleton<BookService>(BookService());
  getIt.registerSingleton<LoanService>(LoanService());
}

void _setupViewModels() {
  getIt.registerSingleton<AuthViewModel>(
    AuthViewModel(authService: getIt<AuthService>()),
  );

  getIt.registerSingleton<HomeViewModel>(
    HomeViewModel(
      bookService: getIt<BookService>(),
      loanService: getIt<LoanService>(),
      authService: getIt<AuthService>(),
    ),
  );

  getIt.registerSingleton<PeminjamanViewModel>(
    PeminjamanViewModel(
      loanService: getIt<LoanService>(),
      authService: getIt<AuthService>(),
    ),
  );

  getIt.registerSingleton<ProfileViewModel>(
    ProfileViewModel(
      authService: getIt<AuthService>(),
      loanService: getIt<LoanService>(),
    ),
  );
}
