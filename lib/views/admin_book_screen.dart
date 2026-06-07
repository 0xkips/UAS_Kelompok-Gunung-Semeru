import 'package:flutter/material.dart';
import '../models/book.dart';
import '../services/book_service.dart';

class AdminBookScreen extends StatefulWidget {
  const AdminBookScreen({super.key});

  @override
  State<AdminBookScreen> createState() => _AdminBookScreenState();
}

class _AdminBookScreenState extends State<AdminBookScreen> {
  final BookService _bookService = BookService();
  List<Book> _books = [];
  List<String> _categories = [];
  String _searchQuery = '';
  String _selectedCategory = 'Semua';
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
      final books = await _bookService.getBooks();
      final categories = await _bookService.getCategories();
      setState(() {
        _books = books;
        _categories = categories;
        _selectedCategory = 'Semua';
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _showBookDialog([Book? book]) async {
    final titleController = TextEditingController(text: book?.title ?? '');
    final authorController = TextEditingController(text: book?.author ?? '');
    final descriptionController = TextEditingController(
      text: book?.description ?? '',
    );
    final coverController = TextEditingController(text: book?.imageUrl ?? '');
    String selectedCategory =
        book?.category ?? (_categories.isNotEmpty ? _categories.first : '');
    final formKey = GlobalKey<FormState>();

    final stockController = TextEditingController(
      text: book?.stock.toString() ?? '1',
    );
    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(book == null ? 'Tambah Buku' : 'Edit Buku'),
        content: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (book != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Text(
                      'Dibuat: ${book.createdAt.toLocal().toString().split('.').first}',
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ),
                TextFormField(
                  controller: titleController,
                  decoration: const InputDecoration(labelText: 'Judul'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Judul harus diisi'
                      : null,
                ),
                TextFormField(
                  controller: authorController,
                  decoration: const InputDecoration(labelText: 'Penulis'),
                  validator: (value) => value == null || value.isEmpty
                      ? 'Penulis harus diisi'
                      : null,
                ),
                DropdownButtonFormField<String>(
                  value: selectedCategory,
                  items: _categories
                      .map(
                        (category) => DropdownMenuItem(
                          value: category,
                          child: Text(category),
                        ),
                      )
                      .toList(),
                  onChanged: (value) {
                    if (value != null) selectedCategory = value;
                  },
                  decoration: const InputDecoration(labelText: 'Kategori'),
                ),
                TextFormField(
                  controller: descriptionController,
                  decoration: const InputDecoration(labelText: 'Deskripsi'),
                  maxLines: 3,
                ),
                TextFormField(
                  controller: coverController,
                  decoration: const InputDecoration(
                    labelText: 'Cover Image URL',
                  ),
                ),
                TextFormField(
                  controller: stockController,
                  decoration: const InputDecoration(labelText: 'Stok'),
                  keyboardType: TextInputType.number,
                  validator: (value) {
                    if (value == null || value.isEmpty) {
                      return 'Stok harus diisi';
                    }
                    final stock = int.tryParse(value);
                    if (stock == null || stock < 0) {
                      return 'Stok harus berupa angka 0 atau lebih';
                    }
                    return null;
                  },
                ),
              ],
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () async {
              if (!formKey.currentState!.validate()) return;
              final categoryId = await _bookService.getCategoryIdByName(
                selectedCategory,
              );
              final stockValue = int.tryParse(stockController.text.trim()) ?? 1;
              final bookData = {
                'title': titleController.text.trim(),
                'author': authorController.text.trim(),
                'publisher': '',
                'year': 0,
                'category_id': categoryId,
                'description': descriptionController.text.trim(),
                'cover_image': coverController.text.trim(),
                'stock': stockValue,
                'created_at':
                    book?.createdAt.toIso8601String() ??
                    DateTime.now().toIso8601String(),
              };

              try {
                if (book == null) {
                  await _bookService.createBook(bookData);
                } else {
                  await _bookService.editBook(book.id, bookData);
                }
                await _loadData();
                Navigator.of(context).pop();
              } catch (e) {
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('Gagal menyimpan buku: $e')),
                  );
                }
              }
            },
            child: const Text('Simpan'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteBook(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Hapus Buku'),
        content: const Text('Apakah Anda yakin ingin menghapus buku ini?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Batal'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Hapus'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    try {
      await _bookService.deleteBook(id);
      await _loadData();
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Gagal menghapus buku: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Kelola Buku'),
        backgroundColor: Colors.blue,
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showBookDialog(),
        child: const Icon(Icons.add),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
          ? Center(child: Text(_error!))
          : Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Column(
                    children: [
                      TextField(
                        onChanged: (value) => setState(() => _searchQuery = value),
                        decoration: const InputDecoration(
                          labelText: 'Cari judul, penulis, kategori',
                          prefixIcon: Icon(Icons.search),
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 12),
                      DropdownButtonFormField<String>(
                        value: _selectedCategory,
                        decoration: const InputDecoration(
                          labelText: 'Filter Kategori',
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          const DropdownMenuItem(value: 'Semua', child: Text('Semua')),
                          ..._categories.map(
                            (category) => DropdownMenuItem(
                              value: category,
                              child: Text(category),
                            ),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setState(() => _selectedCategory = value);
                          }
                        },
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      final filteredBooks = _books.where((book) {
                        final query = _searchQuery.toLowerCase();
                        final matchQuery = query.isEmpty ||
                            book.title.toLowerCase().contains(query) ||
                            book.author.toLowerCase().contains(query) ||
                            book.category.toLowerCase().contains(query);
                        final matchCategory = _selectedCategory == 'Semua' ||
                            book.category == _selectedCategory;
                        return matchQuery && matchCategory;
                      }).toList();

                      if (filteredBooks.isEmpty) {
                        return const Center(child: Text('Tidak ada buku sesuai filter'));
                      }

                      return ListView.separated(
                        padding: const EdgeInsets.all(16),
                        itemCount: filteredBooks.length,
                        separatorBuilder: (_, __) => const Divider(),
                        itemBuilder: (context, index) {
                          final book = filteredBooks[index];
                          return ListTile(
                            leading: SizedBox(
                              width: 50,
                              child: book.imageUrl.isNotEmpty
                                  ? Image.network(
                                      book.imageUrl,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => const Icon(Icons.book),
                                    )
                                  : const Icon(Icons.book),
                            ),
                            title: Text(book.title),
                            subtitle: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${book.author} • ${book.category}'),
                                const SizedBox(height: 4),
                                Text('Stok: ${book.stock}'),
                              ],
                            ),
                            trailing: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                IconButton(
                                  icon: const Icon(Icons.edit, color: Colors.blue),
                                  onPressed: () => _showBookDialog(book),
                                ),
                                IconButton(
                                  icon: const Icon(Icons.delete, color: Colors.red),
                                  onPressed: () => _deleteBook(book.id),
                                ),
                              ],
                            ),
                          );
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
    );
  }
}
