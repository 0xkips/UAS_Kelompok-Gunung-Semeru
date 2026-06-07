import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();

  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;

    _database = await _initDB('perpusdigital.db');
    return _database!;
  }

  Future<Database> _initDB(String fileName) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, fileName);

    return await openDatabase(
      path,
      version: 6,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future<void> _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users ADD COLUMN username TEXT');
      await db.execute("UPDATE users SET username = email WHERE username IS NULL OR username = ''");
      await db.execute("UPDATE users SET username = 'admin' WHERE email = 'admin@gmail.com'");
      oldVersion = 2;
    }

    if (oldVersion < 3) {
      await db.execute('ALTER TABLE users ADD COLUMN ktp_photo TEXT');
      await db.execute("UPDATE users SET ktp_photo = '' WHERE ktp_photo IS NULL");
      oldVersion = 3;
    }

    if (oldVersion < 4) {
      await db.execute('ALTER TABLE borrowings ADD COLUMN notification_read INTEGER NOT NULL DEFAULT 0');
      oldVersion = 4;
    }

    if (oldVersion < 5) {
      await db.execute('''CREATE TABLE IF NOT EXISTS fines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        borrowing_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        late_days INTEGER NOT NULL,
        status TEXT NOT NULL,
        payment_method TEXT,
        payment_type TEXT NOT NULL DEFAULT 'fine',
        paid_at TEXT,
        FOREIGN KEY (borrowing_id) REFERENCES borrowings (id),
        FOREIGN KEY (user_id) REFERENCES users (id)
      )''');
      await db.execute('ALTER TABLE users ADD COLUMN avatar TEXT');
      await db.execute("UPDATE users SET avatar = '' WHERE avatar IS NULL");
      oldVersion = 5;
    }

    if (oldVersion < 6) {
      await db.execute('ALTER TABLE fines ADD COLUMN payment_type TEXT NOT NULL DEFAULT \'fine\'');
      oldVersion = 6;
    }
  }

  Future<void> _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        username TEXT NOT NULL UNIQUE,
        name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        password TEXT NOT NULL,
        phone TEXT,
        address TEXT,
        ktp_photo TEXT,
        avatar TEXT,
        role TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE categories (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE books (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        author TEXT NOT NULL,
        publisher TEXT,
        year INTEGER,
        category_id INTEGER,
        description TEXT,
        cover_image TEXT,
        stock INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (category_id) REFERENCES categories (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE borrowings (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        borrow_date TEXT NOT NULL,
        due_date TEXT NOT NULL,
        return_date TEXT,
        status TEXT NOT NULL,
        notification_read INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (book_id) REFERENCES books (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE fines (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        borrowing_id INTEGER NOT NULL,
        user_id INTEGER NOT NULL,
        amount INTEGER NOT NULL,
        late_days INTEGER NOT NULL,
        status TEXT NOT NULL,
        payment_method TEXT,
        payment_type TEXT NOT NULL DEFAULT 'fine',
        paid_at TEXT,
        FOREIGN KEY (borrowing_id) REFERENCES borrowings (id),
        FOREIGN KEY (user_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE favorites (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (book_id) REFERENCES books (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE reviews (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        user_id INTEGER NOT NULL,
        book_id INTEGER NOT NULL,
        rating INTEGER NOT NULL,
        comment TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (user_id) REFERENCES users (id),
        FOREIGN KEY (book_id) REFERENCES books (id)
      )
    ''');

    await _insertInitialData(db);
  }

  Future<void> _insertInitialData(Database db) async {
    final now = DateTime.now().toIso8601String();

    await db.insert('users', {
      'username': 'admin',
      'name': 'Admin Perpus',
      'email': 'admin@gmail.com',
      'password': '12345678',
      'phone': '08123456789',
      'address': 'Surabaya',
      'ktp_photo': '',
      'role': 'admin',
      'created_at': now,
    });

    await db.insert('users', {
      'username': 'zrill',
      'name': 'Zrill',
      'email': 'user@gmail.com',
      'password': 'user123',
      'phone': '08111111111',
      'address': 'Surabaya',
      'ktp_photo': '',
      'role': 'user',
      'created_at': now,
    });

    await db.insert('categories', {'name': 'Novel'});
    await db.insert('categories', {'name': 'Motivasi'});
    await db.insert('categories', {'name': 'Sains'});
    await db.insert('categories', {'name': 'Komik'});
    await db.insert('categories', {'name': 'Sejarah'});

    await db.insert('books', {
      'title': 'Laut Bercerita',
      'author': 'Leila S. Chudori',
      'publisher': 'KPG',
      'year': 2017,
      'category_id': 1,
      'description': 'Novel tentang perjuangan, kehilangan, dan ingatan.',
      'cover_image': '',
      'stock': 5,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Madilog',
      'author': 'Tan Malaka',
      'publisher': 'Narasi',
      'year': 1943,
      'category_id': 5,
      'description': 'Buku pemikiran tentang materialisme, dialektika, dan logika.',
      'cover_image': '',
      'stock': 3,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Atomic Habits',
      'author': 'James Clear',
      'publisher': 'Gramedia',
      'year': 2018,
      'category_id': 2,
      'description': 'Buku tentang membangun kebiasaan kecil yang berdampak besar.',
      'cover_image': '',
      'stock': 4,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Bumi Manusia',
      'author': 'Pramoedya Ananta Toer',
      'publisher': 'Lentera Dipantara',
      'year': 1980,
      'category_id': 1,
      'description': 'Novel klasik Indonesia tentang keluarga, kolonialisme, dan identitas.',
      'cover_image': 'https://covers.openlibrary.org/b/isbn/9786020240315-L.jpg',
      'stock': 5,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Karl Marx',
      'author': 'Francis Wheen',
      'publisher': 'Penguin Books',
      'year': 2000,
      'category_id': 5,
      'description': 'Biografi dan pemikiran Karl Marx yang memengaruhi sejarah politik dunia.',
      'cover_image': 'https://covers.openlibrary.org/b/isbn/9780679758906-L.jpg',
      'stock': 4,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Ayat-Ayat Kiri',
      'author': 'Ayu Utami',
      'publisher': 'Gramedia',
      'year': 1998,
      'category_id': 1,
      'description': 'Novel yang menerobos batasan sosial dan politik Indonesia dengan gaya puitis.',
      'cover_image': 'https://covers.openlibrary.org/b/isbn/9789794227817-L.jpg',
      'stock': 3,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'White Nights',
      'author': 'Fyodor Dostoevsky',
      'publisher': 'Penguin Classics',
      'year': 1848,
      'category_id': 1,
      'description': 'Cerita pendek romantis klasik tentang kesepian dan harapan di malam musim panas.',
      'cover_image': 'https://covers.openlibrary.org/b/isbn/9780140444606-L.jpg',
      'stock': 4,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Crime and Punishment',
      'author': 'Fyodor Dostoevsky',
      'publisher': 'Penguin Classics',
      'year': 1866,
      'category_id': 1,
      'description': 'Novel psikologis tentang moralitas, penebusan, dan konsekuensi kejahatan.',
      'cover_image': 'https://covers.openlibrary.org/b/isbn/9780140449136-L.jpg',
      'stock': 4,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Jokowi si Tukang Kayu',
      'author': 'N/A',
      'publisher': 'N/A',
      'year': 2020,
      'category_id': 5,
      'description': 'Kisah inspirasional tentang perjalanan Jokowi dari tukang kayu menjadi presiden.',
      'cover_image': 'https://via.placeholder.com/150x220.png?text=Jokowi+si+Tukang+Kayu',
      'stock': 3,
      'created_at': now,
    });

    await db.insert('books', {
      'title': 'Don Quixote',
      'author': 'Miguel de Cervantes',
      'publisher': 'Penguin Classics',
      'year': 1605,
      'category_id': 1,
      'description': 'Klasik sastra tentang petualangan ksatria gila dan sahabatnya yang setia.',
      'cover_image': 'https://covers.openlibrary.org/b/isbn/9780142437230-L.jpg',
      'stock': 5,
      'created_at': now,
    });

    await db.insert('reviews', {
      'user_id': 2,
      'book_id': 4,
      'rating': 5,
      'comment': 'Buku ini sangat kuat dan menyentuh. Sebuah karya klasik Indonesia.',
      'created_at': now,
    });
    await db.insert('reviews', {
      'user_id': 2,
      'book_id': 8,
      'rating': 5,
      'comment': 'Alur psikologisnya sangat dalam, wajib baca.',
      'created_at': now,
    });
    await db.insert('reviews', {
      'user_id': 1,
      'book_id': 10,
      'rating': 4,
      'comment': 'Klasik yang penuh humor dan filosofi.',
      'created_at': now,
    });
    await db.insert('reviews', {
      'user_id': 2,
      'book_id': 7,
      'rating': 4,
      'comment': 'Pendek tapi memukau. Sangat direkomendasikan.',
      'created_at': now,
    });
    await db.insert('reviews', {
      'user_id': 1,
      'book_id': 5,
      'rating': 5,
      'comment': 'Referensi memahami sosio-politik yang relevan.',
      'created_at': now,
    });
  }

  Future<void> resetDatabase() async {
    final dbPath = join(await getDatabasesPath(), 'perpusdigital.db');
    _database = null;
    await deleteDatabase(dbPath);
  }

  Future<void> close() async {
    final db = await instance.database;
    db.close();
  }
}