import 'package:flutter/material.dart';
import '../core/utils/avatar_image_helper.dart';
import '../repositories/book_repository.dart';
import '../repositories/user_repository.dart';
import '../services/loan_service.dart';
import '../models/book.dart';
import '../models/user.dart';

class AdminCreateLoanScreen extends StatefulWidget {
  const AdminCreateLoanScreen({super.key});

  @override
  State<AdminCreateLoanScreen> createState() => _AdminCreateLoanScreenState();
}

class _AdminCreateLoanScreenState extends State<AdminCreateLoanScreen> {
  final BookRepository _bookRepository = BookRepository();
  final UserRepository _userRepository = UserRepository();
  final LoanService _loanService = LoanService();

  List<Book> _books = [];
  List<User> _users = [];
  String _userSearchQuery = '';
  String _bookSearchQuery = '';
  Book? _selectedBook;
  User? _selectedUser;
  DateTime _borrowDate = DateTime.now();
  DateTime _returnDate = DateTime.now().add(const Duration(days: 7));
  bool _isLoading = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      _books = await _bookRepository.getAllBooks();
      _users = await _userRepository.getAllUsers();
      if (_books.isNotEmpty) _selectedBook = _books.first;
      if (_users.isNotEmpty) _selectedUser = _users.first;
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _createLoan() async {
    if (_selectedBook == null || _selectedUser == null) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Pilih pengguna dan buku terlebih dahulu')),
        );
      }
      return;
    }

    final loanData = {
      'user_id': int.parse(_selectedUser!.id),
      'book_id': int.parse(_selectedBook!.id),
      'borrow_date': _borrowDate.toIso8601String(),
      'due_date': _returnDate.toIso8601String(),
      'return_date': null,
      'status': 'active',
      'created_at': DateTime.now().toIso8601String(),
    };

    try {
      await _loanService.createLoan(loanData);
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Peminjaman berhasil dibuat')),
        );
        Navigator.of(context).pop();
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal membuat peminjaman: $e')),
        );
      }
    }
  }

  Widget _buildUserList() {
    final filteredUsers = _users.where((user) {
      final query = _userSearchQuery.toLowerCase();
      return query.isEmpty ||
          user.name.toLowerCase().contains(query) ||
          user.username.toLowerCase().contains(query) ||
          user.email.toLowerCase().contains(query);
    }).toList();

    if (filteredUsers.isEmpty) {
      return const Center(child: Text('Tidak ada user sesuai pencarian'));
    }

    return ListView.separated(
      itemCount: filteredUsers.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final user = filteredUsers[index];
        return ListTile(
          selected: _selectedUser?.id == user.id,
          selectedTileColor: Colors.blue.shade50,
          leading: CircleAvatar(backgroundImage: buildAvatarImageProvider(user.avatar)),
          title: Text(user.name),
          subtitle: Text('${user.username} • ${user.email}'),
          onTap: () => setState(() => _selectedUser = user),
        );
      },
    );
  }

  Widget _buildBookList() {
    final filteredBooks = _books.where((book) {
      final query = _bookSearchQuery.toLowerCase();
      return query.isEmpty ||
          book.title.toLowerCase().contains(query) ||
          book.author.toLowerCase().contains(query) ||
          book.category.toLowerCase().contains(query);
    }).toList();

    if (filteredBooks.isEmpty) {
      return const Center(child: Text('Tidak ada buku sesuai pencarian'));
    }

    return ListView.separated(
      itemCount: filteredBooks.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) {
        final book = filteredBooks[index];
        return ListTile(
          selected: _selectedBook?.id == book.id,
          selectedTileColor: Colors.blue.shade50,
          leading: const Icon(Icons.book),
          title: Text(book.title),
          subtitle: Text('${book.author} • ${book.category}'),
          onTap: () => setState(() => _selectedBook = book),
        );
      },
    );
  }

  Widget _buildDatePicker({
    required String label,
    required DateTime date,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          border: const OutlineInputBorder(),
          suffixIcon: const Icon(Icons.calendar_month),
        ),
        child: Text(
          '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}/${date.year}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Buat Peminjaman'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text('Cari Pengguna', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        onChanged: (value) => setState(() => _userSearchQuery = value),
                        decoration: const InputDecoration(
                          labelText: 'Cari user',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 160),
                        child: _buildUserList(),
                      ),
                      const SizedBox(height: 16),
                      const Text('Cari Buku', style: TextStyle(fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      TextField(
                        onChanged: (value) => setState(() => _bookSearchQuery = value),
                        decoration: const InputDecoration(
                          labelText: 'Cari buku',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Container(
                        constraints: const BoxConstraints(maxHeight: 160),
                        child: _buildBookList(),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: _buildDatePicker(
                              label: 'Tanggal Pinjam',
                              date: _borrowDate,
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _borrowDate,
                                  firstDate: DateTime.now().subtract(const Duration(days: 365)),
                                  lastDate: DateTime.now().add(const Duration(days: 365)),
                                );
                                if (picked != null) {
                                  setState(() {
                                    _borrowDate = picked;
                                    if (_returnDate.isBefore(_borrowDate)) {
                                      _returnDate = _borrowDate.add(const Duration(days: 7));
                                    }
                                  });
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildDatePicker(
                              label: 'Tanggal Kembali',
                              date: _returnDate,
                              onTap: () async {
                                final picked = await showDatePicker(
                                  context: context,
                                  initialDate: _returnDate,
                                  firstDate: _borrowDate,
                                  lastDate: DateTime.now().add(const Duration(days: 365)),
                                );
                                if (picked != null) {
                                  setState(() => _returnDate = picked);
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                      const Spacer(),
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: _createLoan,
                          style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
                          child: const Text('Buat Peminjaman'),
                        ),
                      ),
                    ],
                  ),
                ),
    );
  }
}
