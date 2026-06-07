-- ===================================
-- DATABASE: perpus_digital
-- ===================================

CREATE DATABASE IF NOT EXISTS perpus_digital;
USE perpus_digital;

-- ===================================
-- TABLE: users
-- ===================================
CREATE TABLE IF NOT EXISTS users (
  id VARCHAR(36) PRIMARY KEY,
  username VARCHAR(50) NOT NULL UNIQUE,
  email VARCHAR(100) NOT NULL UNIQUE,
  password VARCHAR(255) NOT NULL,
  name VARCHAR(100) NOT NULL,
  role VARCHAR(50) NOT NULL DEFAULT 'user',
  avatar LONGTEXT,
  is_active BOOLEAN DEFAULT TRUE,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_username (username),
  INDEX idx_email (email),
  INDEX idx_is_active (is_active)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===================================
-- TABLE: categories
-- ===================================
CREATE TABLE IF NOT EXISTS categories (
  id VARCHAR(36) PRIMARY KEY,
  name VARCHAR(100) NOT NULL UNIQUE,
  description TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  INDEX idx_name (name)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===================================
-- TABLE: books
-- ===================================
CREATE TABLE IF NOT EXISTS books (
  id VARCHAR(36) PRIMARY KEY,
  title VARCHAR(255) NOT NULL,
  author VARCHAR(150) NOT NULL,
  category_id VARCHAR(36) NOT NULL,
  isbn VARCHAR(20) UNIQUE,
  description LONGTEXT,
  image_url LONGTEXT,
  quantity INT NOT NULL DEFAULT 1,
  available_quantity INT NOT NULL DEFAULT 1,
  publisher VARCHAR(150),
  published_year INT,
  pages INT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT fk_books_category_id
    FOREIGN KEY (category_id) REFERENCES categories(id) ON DELETE RESTRICT,

  INDEX idx_title (title),
  INDEX idx_author (author),
  INDEX idx_category_id (category_id),
  INDEX idx_isbn (isbn)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===================================
-- TABLE: loans
-- ===================================
CREATE TABLE IF NOT EXISTS loans (
  id VARCHAR(36) PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL,
  book_id VARCHAR(36) NOT NULL,
  loan_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
  due_date DATETIME NOT NULL,
  return_date DATETIME,
  status ENUM('active', 'returned', 'overdue') DEFAULT 'active',
  notes TEXT,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,

  CONSTRAINT fk_loans_user_id
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_loans_book_id
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE RESTRICT,

  INDEX idx_user_id (user_id),
  INDEX idx_book_id (book_id),
  INDEX idx_status (status),
  INDEX idx_loan_date (loan_date),
  INDEX idx_due_date (due_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===================================
-- TABLE: loan_history (untuk tracking history)
-- ===================================
CREATE TABLE IF NOT EXISTS loan_history (
  id VARCHAR(36) PRIMARY KEY,
  user_id VARCHAR(36) NOT NULL,
  book_id VARCHAR(36) NOT NULL,
  loan_date DATETIME NOT NULL,
  due_date DATETIME NOT NULL,
  return_date DATETIME,
  status ENUM('returned', 'lost') DEFAULT 'returned',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

  CONSTRAINT fk_loan_history_user_id
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
  CONSTRAINT fk_loan_history_book_id
    FOREIGN KEY (book_id) REFERENCES books(id) ON DELETE RESTRICT,

  INDEX idx_user_id (user_id),
  INDEX idx_loan_date (loan_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- ===================================
-- SAMPLE DATA
-- ===================================

-- Insert Categories
INSERT INTO categories (id, name, description) VALUES
('cat_001', 'Fiksi', 'Buku-buku fiksi/novel'),
('cat_002', 'Non-Fiksi', 'Buku-buku non-fiksi/referensi'),
('cat_003', 'Edukasi', 'Buku-buku pendidikan'),
('cat_004', 'Teknologi', 'Buku-buku tentang teknologi');

-- Insert Sample User
INSERT INTO users (id, username, email, password, name, role, avatar) VALUES
('1', 'admin', 'admin', SHA2('12345678', 256), 'Admin', 'admin', 'https://i.pravatar.cc/150?u=admin'),
('user_001', 'john_doe', 'john@example.com', SHA2('password123', 256), 'John Doe', 'user', 'https://i.pravatar.cc/150?u=john_doe');

-- Insert Sample Books
INSERT INTO books (id, title, author, category_id, isbn, description, image_url, quantity, available_quantity, publisher, published_year, pages) VALUES
('book_001', 'The Great Gatsby', 'F. Scott Fitzgerald', 'cat_001', '978-0-7432-7356-5', 'A classic novel of the Jazz Age', 'https://images.unsplash.com/photo-1507842217343-583bb7270b66?w=300', 3, 3, 'Scribner', 1925, 180),
('book_002', 'To Kill a Mockingbird', 'Harper Lee', 'cat_001', '978-0-06-112008-4', 'A gripping tale of racial injustice', 'https://images.unsplash.com/photo-1507842217343-583bb7270b66?w=300', 2, 2, 'J.B. Lippincott', 1960, 281),
('book_003', 'Introduction to Algorithms', 'Thomas H. Cormen', 'cat_003', '978-0-262-03384-8', 'Comprehensive study of algorithms', 'https://images.unsplash.com/photo-1507842217343-583bb7270b66?w=300', 4, 4, 'MIT Press', 2009, 1313);

-- ===================================
-- VIEWS (untuk query yang sering digunakan)
-- ===================================

-- View untuk Active Loans dengan detail user dan book
CREATE OR REPLACE VIEW v_active_loans AS
SELECT
  l.id,
  l.user_id,
  u.name AS user_name,
  u.email AS user_email,
  l.book_id,
  b.title AS book_title,
  b.author AS book_author,
  l.loan_date,
  l.due_date,
  DATEDIFF(l.due_date, CURDATE()) AS days_remaining,
  l.status,
  CASE
    WHEN CURDATE() > l.due_date AND l.return_date IS NULL THEN 'OVERDUE'
    WHEN DATEDIFF(l.due_date, CURDATE()) <= 3 AND DATEDIFF(l.due_date, CURDATE()) > 0 THEN 'WARNING'
    ELSE 'OK'
  END AS alert_status
FROM loans l
JOIN users u ON l.user_id = u.id
JOIN books b ON l.book_id = b.id
WHERE l.status = 'active';

-- View untuk book availability
CREATE OR REPLACE VIEW v_book_stats AS
SELECT
  b.id,
  b.title,
  b.author,
  c.name AS category,
  b.quantity AS total_quantity,
  b.available_quantity,
  (b.quantity - b.available_quantity) AS loaned_quantity,
  ROUND((b.available_quantity / b.quantity * 100), 2) AS availability_percentage
FROM books b
LEFT JOIN categories c ON b.category_id = c.id;
