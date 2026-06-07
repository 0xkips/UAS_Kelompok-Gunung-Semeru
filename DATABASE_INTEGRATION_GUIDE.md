# Dokumentasi Integrasi Database SQLite

## Ringkasan Perubahan

Proyek Anda telah diintegrasikan dengan SQLite database yang sebelumnya sudah dibuat di `lib/core/database/database_helper.dart`. Berikut adalah perubahan-perubahan yang telah dilakukan:

### 1. **Penambahan Dependency**
- Ditambahkan `http: ^1.1.0` ke `pubspec.yaml` untuk mendukung HTTP requests (jika diperlukan di masa depan)

### 2. **Struktur Repository**
Dibuat layer repository untuk menangani operasi database:
- `lib/repositories/user_repository.dart` - Menangani operasi user
- `lib/repositories/book_repository.dart` - Menangani operasi buku
- `lib/repositories/loan_repository.dart` - Menangani operasi peminjaman
- `lib/repositories/index.dart` - Export semua repositories

### 3. **Update Services**
Services telah diupdate untuk menggunakan repository alih-alih HTTP API:
- **AuthService**: Login dan register menggunakan UserRepository
- **BookService**: Mengambil data buku dari BookRepository
- **LoanService**: Mengelola peminjaman menggunakan LoanRepository

### 4. **Update ViewModels**
- **AuthViewModel**: Ditambahkan method `register()`
- **HomeViewModel**: Fixed `getCategories()` untuk await hasil async
- **ProfileViewModel**: Ditambahkan `loadStatistics()` untuk load data async
- **PeminjamanViewModel**: Sudah compatible dengan async methods

### 5. **Database Initialization**
- `lib/main.dart`: Database diinisialisasi saat aplikasi pertama kali startup

## Struktur Database

Database memiliki tabel-tabel berikut:
- **users**: Data pengguna (admin dan user biasa)
- **categories**: Kategori buku
- **books**: Data buku
- **borrowings**: Data peminjaman
- **fines**: Data denda
- **favorites**: Buku favorit pengguna
- **reviews**: Review buku dari pengguna

## Cara Menggunakan

### 1. Login
```dart
// Di LoginScreen atau saat memanggil login
final success = await authViewModel.login('user@gmail.com', 'user123');
if (success) {
  // Login berhasil
}
```

Default users yang tersedia:
- Email: `admin@gmail.com`, Password: `admin123` (Admin)
- Email: `user@gmail.com`, Password: `user123` (User Biasa)

### 2. Register Pengguna Baru
```dart
final success = await authViewModel.register('Nama Pengguna', 'email@gmail.com', 'password123');
if (success) {
  // Registrasi berhasil
}
```

### 3. Memuat Data Buku
```dart
// HomeViewModel akan otomatis memuat data saat di-initialize
// Di dalam build method atau saat HomeViewModel dibuat:
// ChangeNotifierProvider<HomeViewModel>(
//   create: (_) => getIt<HomeViewModel>()..initialize(),
// ),
```

### 4. Memuat Statistik Profil
```dart
// Panggil ini ketika ProfileScreen dibuka atau saat pertama kali
await profileViewModel.loadStatistics();
```

### 5. Operasi Peminjaman
```dart
// Perpanjang peminjaman
await peminjamanViewModel.renewLoan(loanId);

// Kembalikan buku
await peminjamanViewModel.returnLoan(loanId);
```

## File yang Perlu Diupdate di Views

### 1. **LoginScreen** atau **AuthScreen**
Ubah parameter login dari `username` menjadi `email`:
```dart
// Sebelum:
authViewModel.login(usernameController.text, passwordController.text);

// Sesudah:
authViewModel.login(emailController.text, passwordController.text);
```

### 2. **ProfileScreen**
Pastikan memanggil `loadStatistics()` saat screen dimuat:
```dart
@override
void initState() {
  super.initState();
  Future.microtask(() {
    context.read<ProfileViewModel>().loadStatistics();
  });
}
```

## Testing Database

Untuk memastikan database berfungsi dengan baik:

1. **Jalankan aplikasi di emulator atau device**
2. **Lakukan login dengan data default**
3. **Periksa apakah data buku dimuat di HomeScreen**
4. **Test operasi peminjaman di PeminjamanScreen**
5. **Periksa statistik di ProfileScreen**

## Catatan Penting

1. **Password Security**: Saat ini password disimpan sebagai plain text di database. Untuk production, gunakan bcrypt atau hashing mechanism yang proper.

2. **Data Relationships**: Repository sudah menangani relationships dasar antara tables. Jika ada relasi kompleks, enhance query di repository.

3. **Error Handling**: Semua exceptions sudah di-handle di service layer. Jika perlu custom error handling, lihat `lib/core/exceptions/`.

4. **Performance**: Untuk aplikasi dengan data besar, pertimbangkan untuk implement pagination di repository layer.

## Troubleshooting

### Database tidak terinisialisasi
- Pastikan `main.dart` sudah di-update dengan `WidgetsFlutterBinding.ensureInitialized()`
- Periksa log untuk error saat database initialization

### Login gagal
- Periksa apakah email user ada di database (gunakan test data: `user@gmail.com` / `user123`)
- Pastikan tidak ada error di UserRepository

### Data tidak muncul
- Periksa apakah `initialize()` dipanggil di ViewModel
- Pastikan tidak ada exception di `executeAsync()`
- Check Logcat untuk error message

## Langkah Selanjutnya

1. Update LoginScreen parameter dari `username` ke `email`
2. Implement `loadStatistics()` call di ProfileScreen
3. Test seluruh flow aplikasi
4. Implement proper password hashing sebelum production

---

Jika ada pertanyaan atau masalah, silakan check file repository yang sesuai untuk melihat implementasi detail.
