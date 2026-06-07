import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../models/book.dart';
import '../models/review.dart';
import '../services/book_service.dart';
import '../services/loan_service.dart';
import '../services/review_service.dart';
import '../viewmodels/index.dart';
import 'login_screen.dart';

class BookDetailScreen extends StatefulWidget {
  final String bookId;

  const BookDetailScreen({super.key, required this.bookId});

  @override
  State<BookDetailScreen> createState() => _BookDetailScreenState();
}

class _BookDetailScreenState extends State<BookDetailScreen> {
  final BookService _bookService = BookService();
  final LoanService _loanService = LoanService();
  final ReviewService _reviewService = ReviewService();
  final TextEditingController _commentController = TextEditingController();

  Book? _book;
  List<Review> _reviews = [];
  bool _isLoading = true;
  bool _isSubmittingReview = false;
  bool _isSubmittingRequest = false;
  bool _isFavorite = false;
  int _rating = 5;
  int _selectedBorrowDays = 1;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadBook();
  }

  Future<void> _loadBook() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final book = await _bookService.getBookById(widget.bookId);
      final reviews = await _reviewService.getReviewsByBookId(widget.bookId);
      setState(() {
        _book = book;
        _reviews = reviews;
      });
      await _loadFavoriteStatus();
    } catch (e) {
      _error = e.toString();
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _loadFavoriteStatus() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final user = authViewModel.currentUser;
    if (user == null || _book == null) {
      setState(() {
        _isFavorite = false;
      });
      return;
    }

    try {
      final isFavorite = await _bookService.isFavorite(user.id, widget.bookId);
      setState(() {
        _isFavorite = isFavorite;
      });
    } catch (_) {
      setState(() {
        _isFavorite = false;
      });
    }
  }

  Future<void> _toggleFavorite() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final user = authViewModel.currentUser;
    if (user == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
      return;
    }

    if (_book == null) return;

    try {
      if (_isFavorite) {
        await _bookService.removeFavorite(user.id, widget.bookId);
      } else {
        await _bookService.addFavorite(user.id, widget.bookId);
      }
      if (!mounted) return;
      setState(() {
        _isFavorite = !_isFavorite;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _isFavorite ? 'Buku ditambahkan ke favorit' : 'Buku dihapus dari favorit',
          ),
        ),
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal memperbarui favorit: $e')),
        );
      }
    }
  }

  Future<void> _borrowBook() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final currentUser = authViewModel.currentUser;

    if (currentUser == null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => const LoginScreen()),
      );
      return;
    }

    if (_book == null) return;

    setState(() {
      _isSubmittingRequest = true;
    });

    try {
      await _loanService.createLoan({
        'user_id': int.parse(currentUser.id),
        'book_id': int.parse(widget.bookId),
        'borrow_date': DateTime.now().toIso8601String(),
        'due_date': DateTime.now().add(Duration(days: _selectedBorrowDays)).toIso8601String(),
        'return_date': null,
        'status': 'pending',
        'created_at': DateTime.now().toIso8601String(),
      });

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permintaan peminjaman berhasil diajukan. Tunggu persetujuan admin.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengajukan peminjaman: $e')),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isSubmittingRequest = false;
        });
      }
    }
  }

  Future<void> _showBorrowDaysDialog() async {
    int selectedDays = _selectedBorrowDays;

    final result = await showDialog<int>(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              title: const Text('Pilih hari peminjaman'),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Pilih durasi peminjaman hingga maksimal 3 hari.'),
                  const SizedBox(height: 16),
                  for (var days = 1; days <= 3; days++)
                    RadioListTile<int>(
                      value: days,
                      groupValue: selectedDays,
                      title: Text('$days hari'),
                      onChanged: (value) {
                        if (value != null) {
                          setState(() {
                            selectedDays = value;
                          });
                        }
                      },
                    ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(context).pop(),
                  child: const Text('Batal'),
                ),
                ElevatedButton(
                  onPressed: () => Navigator.of(context).pop(selectedDays),
                  child: const Text('Ajukan Peminjaman'),
                ),
              ],
            );
          },
        );
      },
    );

    if (result != null) {
      setState(() {
        _selectedBorrowDays = result;
      });
      await _borrowBook();
    }
  }

  Future<void> _submitReview() async {
    final authViewModel = Provider.of<AuthViewModel>(context, listen: false);
    final currentUser = authViewModel.currentUser;

    if (currentUser == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Silakan login terlebih dahulu untuk memberikan komentar.')),
      );
      return;
    }

    final comment = _commentController.text.trim();
    if (comment.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tulis komentar terlebih dahulu.')),
      );
      return;
    }

    setState(() {
      _isSubmittingReview = true;
    });

    try {
      await _reviewService.addReview({
        'user_id': int.parse(currentUser.id),
        'book_id': int.parse(widget.bookId),
        'rating': _rating,
        'comment': comment,
        'created_at': DateTime.now().toIso8601String(),
      });
      _commentController.clear();
      await _loadBook();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Komentar berhasil dikirim.')),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal mengirim komentar: $e')),
        );
      }
    } finally {
      setState(() {
        _isSubmittingReview = false;
      });
    }
  }

  double get _averageRating {
    if (_reviews.isEmpty) return 0;
    return _reviews.map((r) => r.rating).reduce((a, b) => a + b) / _reviews.length;
  }

  @override
  void dispose() {
    _commentController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Detail Buku'),
        backgroundColor: Colors.blue,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(child: Text(_error!))
              : _book == null
                  ? const Center(child: Text('Buku tidak ditemukan.'))
                  : SingleChildScrollView(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Center(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(12),
                              child: _book!.imageUrl.isNotEmpty
                                  ? Image.network(
                                      _book!.imageUrl,
                                      height: 250,
                                      width: double.infinity,
                                      fit: BoxFit.cover,
                                    )
                                  : Container(
                                      height: 250,
                                      width: double.infinity,
                                      color: Colors.grey.shade200,
                                      child: const Icon(Icons.book, size: 100, color: Colors.grey),
                                    ),
                            ),
                          ),
                          const SizedBox(height: 16),
                          Text(
                            _book!.title,
                            style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Penulis: ${_book!.author}',
                            style: const TextStyle(fontSize: 16, color: Colors.black87),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            'Kategori: ${_book!.category}',
                            style: const TextStyle(fontSize: 14, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),
                          if (_book!.stock > 0)
                            Text('Stok tersedia: ${_book!.stock}', style: const TextStyle(color: Colors.green))
                          else
                            const Text('Stok habis', style: TextStyle(color: Colors.red)),
                          const SizedBox(height: 16),
                          const Text('Deskripsi', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Text(
                            _book!.description.isNotEmpty ? _book!.description : 'Belum ada deskripsi untuk buku ini.',
                            style: const TextStyle(fontSize: 14, height: 1.5),
                          ),
                          const SizedBox(height: 20),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  icon: const Icon(Icons.shopping_bag_outlined),
                                  label: const Text('Pinjam Buku'),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Colors.blue,
                                    padding: const EdgeInsets.symmetric(vertical: 14),
                                  ),
                                  onPressed: _book!.stock > 0 ? _showBorrowDaysDialog : null,
                                ),
                              ),
                              const SizedBox(width: 12),
                              IconButton(
                                onPressed: _toggleFavorite,
                                icon: Icon(
                                  _isFavorite ? Icons.favorite : Icons.favorite_border,
                                  color: _isFavorite ? Colors.red : Colors.blue,
                                ),
                                iconSize: 28,
                                tooltip: _isFavorite ? 'Hapus favorit' : 'Tambahkan favorit',
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          if (_isSubmittingRequest)
                            const Center(child: CircularProgressIndicator()),
                          const SizedBox(height: 24),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              const Text('Ulasan Pembaca', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                              if (_reviews.isNotEmpty)
                                Row(
                                  children: [
                                    Icon(Icons.star, color: Colors.amber.shade700, size: 18),
                                    const SizedBox(width: 4),
                                    Text(_averageRating.toStringAsFixed(1)),
                                  ],
                                ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: List.generate(5, (index) {
                              final value = index + 1;
                              return IconButton(
                                onPressed: () {
                                  setState(() {
                                    _rating = value;
                                  });
                                },
                                icon: Icon(
                                  value <= _rating ? Icons.star : Icons.star_border,
                                  color: Colors.amber,
                                ),
                              );
                            }),
                          ),
                          TextField(
                            controller: _commentController,
                            minLines: 3,
                            maxLines: 5,
                            decoration: const InputDecoration(
                              border: OutlineInputBorder(),
                              hintText: 'Tulis komentar dan beri rating',
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: ElevatedButton(
                              onPressed: _isSubmittingReview ? null : _submitReview,
                              child: _isSubmittingReview
                                  ? const SizedBox(
                                      height: 20,
                                      width: 20,
                                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                                    )
                                  : const Text('Kirim Komentar'),
                            ),
                          ),
                          const SizedBox(height: 24),
                          _reviews.isEmpty
                              ? const Text('Belum ada komentar untuk buku ini.', style: TextStyle(color: Colors.grey))
                              : Column(
                                  children: _reviews.map((review) {
                                    return Card(
                                      margin: const EdgeInsets.symmetric(vertical: 8),
                                      child: ListTile(
                                        title: Text(review.username),
                                        subtitle: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Row(
                                              children: List.generate(
                                                5,
                                                (index) => Icon(
                                                  index < review.rating ? Icons.star : Icons.star_border,
                                                  color: Colors.amber,
                                                  size: 16,
                                                ),
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(review.comment),
                                          ],
                                        ),
                                      ),
                                    );
                                  }).toList(),
                                ),
                        ],
                      ),
                    ),
    );
  }
}
