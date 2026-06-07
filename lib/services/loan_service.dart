import '../models/fine.dart';
import '../models/index.dart';
import '../core/exceptions/index.dart';
import '../repositories/index.dart';

class LoanService {
  static final LoanService _instance = LoanService._internal();

  factory LoanService() {
    return _instance;
  }

  LoanService._internal();

  final _loanRepository = LoanRepository();

  Future<List<Loan>> getActiveLoans() async {
    try {
      return await _loanRepository.getActiveLoans();
    } catch (e) {
      throw DataException(message: 'Gagal memuat peminjaman aktif: $e');
    }
  }

  Future<List<Loan>> getAllLoans() async {
    try {
      return await _loanRepository.getAllLoans();
    } catch (e) {
      throw DataException(message: 'Gagal memuat semua peminjaman: $e');
    }
  }

  Future<void> createLoan(Map<String, dynamic> loanData) async {
    try {
      await _loanRepository.insertLoan(loanData);
    } catch (e) {
      throw DataException(message: 'Gagal membuat peminjaman: $e');
    }
  }

  Future<void> updateLoanStatus(String loanId, String status) async {
    try {
      await _loanRepository.updateLoanStatus(loanId, status);
    } catch (e) {
      throw DataException(message: 'Gagal memperbarui status peminjaman: $e');
    }
  }

  Future<List<Loan>> getUnreadNotificationsByUserId(String userId) async {
    try {
      return await _loanRepository.getUnreadNotificationsByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal memuat notifikasi: $e');
    }
  }

  Future<void> markNotificationsAsRead(String userId) async {
    try {
      await _loanRepository.markNotificationsAsRead(userId);
    } catch (e) {
      throw DataException(message: 'Gagal menandai notifikasi sebagai dibaca: $e');
    }
  }

  Future<void> renewLoan(String loanId, [int daysToAdd = 7]) async {
    try {
      await _loanRepository.renewLoan(loanId, daysToAdd);
    } catch (e) {
      throw DataException(message: 'Gagal perpanjang peminjaman: $e');
    }
  }

  Future<void> payExtensionFee(
    String borrowingId,
    String userId,
    int extensionDays,
    int amount,
    String paymentMethod,
  ) async {
    try {
      final fine = Fine(
        id: '',
        borrowingId: borrowingId,
        userId: userId,
        amount: amount,
        lateDays: extensionDays,
        status: 'paid',
        paymentMethod: paymentMethod,
        paymentType: 'extension',
        paidAt: DateTime.now(),
      );
      await _loanRepository.createFine(fine);
    } catch (e) {
      throw DataException(message: 'Gagal memproses pembayaran perpanjangan: $e');
    }
  }

  Future<void> returnLoan(String loanId) async {
    try {
      await _loanRepository.returnLoan(loanId);
    } catch (e) {
      throw DataException(message: 'Gagal mengembalikan peminjaman: $e');
    }
  }

  Future<void> payFine(String borrowingId, String userId, int amount, int lateDays, {String paymentMethod = 'offline'}) async {
    try {
      final fine = Fine(
        id: '',
        borrowingId: borrowingId,
        userId: userId,
        amount: amount,
        lateDays: lateDays,
        status: 'paid',
        paymentMethod: paymentMethod,
        paymentType: 'fine',
        paidAt: DateTime.now(),
      );
      await _loanRepository.createFine(fine);
    } catch (e) {
      throw DataException(message: 'Gagal membayar denda: $e');
    }
  }

  Future<bool> isFinePaid(String borrowingId) async {
    try {
      return await _loanRepository.hasPaidFineForBorrowing(borrowingId);
    } catch (e) {
      throw DataException(message: 'Gagal memeriksa status denda: $e');
    }
  }

  Future<Set<String>> getPaidFineBorrowingIds() async {
    try {
      return await _loanRepository.getPaidFineBorrowingIds();
    } catch (e) {
      throw DataException(message: 'Gagal memuat denda terbayar: $e');
    }
  }

  Future<int> getTotalFineRevenue() async {
    try {
      return await _loanRepository.getTotalFineRevenue();
    } catch (e) {
      throw DataException(message: 'Gagal memuat pendapatan denda: $e');
    }
  }

  Future<int> getTotalExtensionRevenue() async {
    try {
      return await _loanRepository.getTotalExtensionRevenue();
    } catch (e) {
      throw DataException(message: 'Gagal memuat pendapatan perpanjangan: $e');
    }
  }

  Future<Set<String>> getExtendedBorrowingIdsByUserId(String userId) async {
    try {
      return await _loanRepository.getExtensionBorrowingIdsByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal memuat riwayat perpanjangan: $e');
    }
  }

  Future<int> getActiveLoanCount() async {
    try {
      final loans = await _loanRepository.getActiveLoans();
      return loans.length;
    } catch (e) {
      throw DataException(message: 'Gagal mendapatkan jumlah peminjaman aktif: $e');
    }
  }

  Future<int> getCompletedLoanCount() async {
    try {
      final loans = await _loanRepository.getAllLoans();
      return loans.where((loan) => loan.status == 'returned').length;
    } catch (e) {
      throw DataException(message: 'Gagal mendapatkan jumlah peminjaman selesai: $e');
    }
  }

  Future<int> getTotalPenalty() async {
    try {
      final loans = await _loanRepository.getActiveLoans();
      int penalty = 0;
      for (var loan in loans) {
        if (loan.isOverdue) {
          penalty += 10000;
        }
      }
      return penalty;
    } catch (e) {
      throw DataException(message: 'Gagal mendapatkan total denda: $e');
    }
  }

  Future<int> getTotalPenaltyByUserId(String userId) async {
    try {
      return await _loanRepository.getTotalPenaltyByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal mendapatkan total denda pengguna: $e');
    }
  }

  Future<List<Loan>> getOverdueLoansByUserId(String userId) async {
    try {
      return await _loanRepository.getOverdueLoansByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal memuat denda pengguna: $e');
    }
  }

  Future<int> getActiveLoanCountByUserId(String userId) async {
    try {
      return await _loanRepository.getActiveLoanCountByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal mendapatkan jumlah peminjaman aktif pengguna: $e');
    }
  }

  Future<int> getCompletedLoanCountByUserId(String userId) async {
    try {
      return await _loanRepository.getCompletedLoanCountByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal mendapatkan jumlah peminjaman selesai pengguna: $e');
    }
  }

  Future<List<Loan>> getLoansByUserId(String userId) async {
    try {
      return await _loanRepository.getLoansByUserId(userId);
    } catch (e) {
      throw DataException(message: 'Gagal memuat peminjaman pengguna: $e');
    }
  }
}
