-- Mission 2 - Edu Course MySQL schema
-- Converted from Mission Intermediate Backend 1A PostgreSQL deliverable.

CREATE DATABASE IF NOT EXISTS educourse_db
  CHARACTER SET utf8mb4
  COLLATE utf8mb4_unicode_ci;

USE educourse_db;

SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS reviews;
DROP TABLE IF EXISTS material_progress;
DROP TABLE IF EXISTS my_classes;
DROP TABLE IF EXISTS payments;
DROP TABLE IF EXISTS payment_methods;
DROP TABLE IF EXISTS order_items;
DROP TABLE IF EXISTS orders;
DROP TABLE IF EXISTS pretest_attempts;
DROP TABLE IF EXISTS pretests;
DROP TABLE IF EXISTS quiz_options;
DROP TABLE IF EXISTS quiz_questions;
DROP TABLE IF EXISTS materials;
DROP TABLE IF EXISTS class_modules;
DROP TABLE IF EXISTS courses;
DROP TABLE IF EXISTS categories;
DROP TABLE IF EXISTS tutors;
DROP TABLE IF EXISTS users;

SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE users (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  full_name VARCHAR(100) NOT NULL,
  email VARCHAR(150) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  phone VARCHAR(30),
  role ENUM('student', 'tutor', 'admin') NOT NULL DEFAULT 'student',
  avatar_url TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE tutors (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED UNIQUE,
  full_name VARCHAR(100) NOT NULL,
  profession VARCHAR(100),
  bio TEXT,
  photo_url TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_tutors_user_id
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE SET NULL
) ENGINE=InnoDB;

CREATE TABLE categories (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  slug VARCHAR(120) NOT NULL UNIQUE,
  description TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE courses (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  category_id BIGINT UNSIGNED NOT NULL,
  tutor_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(180) NOT NULL,
  slug VARCHAR(200) NOT NULL UNIQUE,
  description TEXT,
  price DECIMAL(12,2) NOT NULL DEFAULT 0,
  level ENUM('beginner', 'intermediate', 'advanced'),
  thumbnail_url TEXT,
  status ENUM('draft', 'published', 'archived') NOT NULL DEFAULT 'draft',
  published_at TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_courses_category_id
    FOREIGN KEY (category_id) REFERENCES categories(id)
    ON DELETE RESTRICT,
  CONSTRAINT fk_courses_tutor_id
    FOREIGN KEY (tutor_id) REFERENCES tutors(id)
    ON DELETE RESTRICT,
  CONSTRAINT chk_courses_price CHECK (price >= 0)
) ENGINE=InnoDB;

CREATE TABLE class_modules (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(160) NOT NULL,
  description TEXT,
  order_number INT NOT NULL,
  duration_minutes INT DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_modules_course_order (course_id, order_number),
  CONSTRAINT fk_modules_course_id
    FOREIGN KEY (course_id) REFERENCES courses(id)
    ON DELETE CASCADE,
  CONSTRAINT chk_modules_duration CHECK (duration_minutes >= 0)
) ENGINE=InnoDB;

CREATE TABLE materials (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  module_id BIGINT UNSIGNED NOT NULL,
  material_type ENUM('video', 'rangkuman', 'quiz') NOT NULL,
  title VARCHAR(160) NOT NULL,
  content_url TEXT,
  content_text TEXT,
  order_number INT NOT NULL,
  duration_minutes INT DEFAULT 0,
  is_preview BOOLEAN NOT NULL DEFAULT FALSE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE KEY uq_materials_module_order (module_id, order_number),
  CONSTRAINT fk_materials_module_id
    FOREIGN KEY (module_id) REFERENCES class_modules(id)
    ON DELETE CASCADE,
  CONSTRAINT chk_materials_duration CHECK (duration_minutes >= 0)
) ENGINE=InnoDB;

CREATE TABLE quiz_questions (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  material_id BIGINT UNSIGNED NOT NULL,
  question_text TEXT NOT NULL,
  question_type VARCHAR(30) NOT NULL DEFAULT 'multiple_choice',
  order_number INT NOT NULL,
  score_weight DECIMAL(5,2) NOT NULL DEFAULT 1,
  UNIQUE KEY uq_questions_material_order (material_id, order_number),
  CONSTRAINT fk_questions_material_id
    FOREIGN KEY (material_id) REFERENCES materials(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE quiz_options (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  question_id BIGINT UNSIGNED NOT NULL,
  option_text TEXT NOT NULL,
  is_correct BOOLEAN NOT NULL DEFAULT FALSE,
  CONSTRAINT fk_options_question_id
    FOREIGN KEY (question_id) REFERENCES quiz_questions(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pretests (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  course_id BIGINT UNSIGNED NOT NULL,
  title VARCHAR(160) NOT NULL,
  description TEXT,
  minimum_score DECIMAL(5,2) DEFAULT 0,
  time_limit_minutes INT DEFAULT 0,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_pretests_course_id
    FOREIGN KEY (course_id) REFERENCES courses(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE pretest_attempts (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  pretest_id BIGINT UNSIGNED NOT NULL,
  user_id BIGINT UNSIGNED NOT NULL,
  score DECIMAL(5,2) NOT NULL DEFAULT 0,
  status ENUM('started', 'submitted', 'passed', 'failed') NOT NULL DEFAULT 'submitted',
  started_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  submitted_at TIMESTAMP NULL DEFAULT NULL,
  CONSTRAINT fk_attempts_pretest_id
    FOREIGN KEY (pretest_id) REFERENCES pretests(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_attempts_user_id
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE orders (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  order_code VARCHAR(40) NOT NULL UNIQUE,
  total_amount DECIMAL(12,2) NOT NULL,
  status ENUM('pending', 'paid', 'cancelled', 'expired', 'refunded') NOT NULL DEFAULT 'pending',
  ordered_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  expired_at TIMESTAMP NULL DEFAULT NULL,
  CONSTRAINT fk_orders_user_id
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE RESTRICT,
  CONSTRAINT chk_orders_total CHECK (total_amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE order_items (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT UNSIGNED NOT NULL,
  course_id BIGINT UNSIGNED NOT NULL,
  price DECIMAL(12,2) NOT NULL,
  quantity INT NOT NULL DEFAULT 1,
  subtotal DECIMAL(12,2) NOT NULL,
  UNIQUE KEY uq_order_items_order_course (order_id, course_id),
  CONSTRAINT fk_order_items_order_id
    FOREIGN KEY (order_id) REFERENCES orders(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_order_items_course_id
    FOREIGN KEY (course_id) REFERENCES courses(id)
    ON DELETE RESTRICT,
  CONSTRAINT chk_order_items_price CHECK (price >= 0),
  CONSTRAINT chk_order_items_quantity CHECK (quantity > 0),
  CONSTRAINT chk_order_items_subtotal CHECK (subtotal >= 0)
) ENGINE=InnoDB;

CREATE TABLE payment_methods (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  name VARCHAR(100) NOT NULL,
  provider VARCHAR(100),
  method_type ENUM('bank_transfer', 'e_wallet', 'card') NOT NULL,
  logo_url TEXT,
  is_active BOOLEAN NOT NULL DEFAULT TRUE,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;

CREATE TABLE payments (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  order_id BIGINT UNSIGNED NOT NULL,
  payment_method_id BIGINT UNSIGNED NOT NULL,
  amount DECIMAL(12,2) NOT NULL,
  status ENUM('pending', 'success', 'failed', 'expired', 'refunded') NOT NULL DEFAULT 'pending',
  transaction_ref VARCHAR(100),
  paid_at TIMESTAMP NULL DEFAULT NULL,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  CONSTRAINT fk_payments_order_id
    FOREIGN KEY (order_id) REFERENCES orders(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_payments_payment_method_id
    FOREIGN KEY (payment_method_id) REFERENCES payment_methods(id)
    ON DELETE RESTRICT,
  CONSTRAINT chk_payments_amount CHECK (amount >= 0)
) ENGINE=InnoDB;

CREATE TABLE my_classes (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  course_id BIGINT UNSIGNED NOT NULL,
  order_item_id BIGINT UNSIGNED,
  progress_percent DECIMAL(5,2) NOT NULL DEFAULT 0,
  status ENUM('active', 'completed', 'expired') NOT NULL DEFAULT 'active',
  enrolled_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  completed_at TIMESTAMP NULL DEFAULT NULL,
  certificate_url TEXT,
  UNIQUE KEY uq_my_classes_user_course (user_id, course_id),
  CONSTRAINT fk_my_classes_user_id
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_my_classes_course_id
    FOREIGN KEY (course_id) REFERENCES courses(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_my_classes_order_item_id
    FOREIGN KEY (order_item_id) REFERENCES order_items(id)
    ON DELETE SET NULL,
  CONSTRAINT chk_my_classes_progress CHECK (progress_percent BETWEEN 0 AND 100)
) ENGINE=InnoDB;

CREATE TABLE material_progress (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  my_class_id BIGINT UNSIGNED NOT NULL,
  material_id BIGINT UNSIGNED NOT NULL,
  is_completed BOOLEAN NOT NULL DEFAULT FALSE,
  completed_at TIMESTAMP NULL DEFAULT NULL,
  last_accessed_at TIMESTAMP NULL DEFAULT NULL,
  UNIQUE KEY uq_progress_class_material (my_class_id, material_id),
  CONSTRAINT fk_progress_my_class_id
    FOREIGN KEY (my_class_id) REFERENCES my_classes(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_progress_material_id
    FOREIGN KEY (material_id) REFERENCES materials(id)
    ON DELETE CASCADE
) ENGINE=InnoDB;

CREATE TABLE reviews (
  id BIGINT UNSIGNED NOT NULL AUTO_INCREMENT PRIMARY KEY,
  user_id BIGINT UNSIGNED NOT NULL,
  course_id BIGINT UNSIGNED NOT NULL,
  rating INT NOT NULL,
  comment TEXT,
  created_at TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP NULL DEFAULT NULL,
  UNIQUE KEY uq_reviews_user_course (user_id, course_id),
  CONSTRAINT fk_reviews_user_id
    FOREIGN KEY (user_id) REFERENCES users(id)
    ON DELETE CASCADE,
  CONSTRAINT fk_reviews_course_id
    FOREIGN KEY (course_id) REFERENCES courses(id)
    ON DELETE CASCADE,
  CONSTRAINT chk_reviews_rating CHECK (rating BETWEEN 1 AND 5)
) ENGINE=InnoDB;

CREATE INDEX idx_courses_category_id ON courses(category_id);
CREATE INDEX idx_courses_tutor_id ON courses(tutor_id);
CREATE INDEX idx_modules_course_id ON class_modules(course_id);
CREATE INDEX idx_materials_module_id ON materials(module_id);
CREATE INDEX idx_orders_user_id ON orders(user_id);
CREATE INDEX idx_payments_order_id ON payments(order_id);
CREATE INDEX idx_my_classes_user_id ON my_classes(user_id);
CREATE INDEX idx_reviews_course_id ON reviews(course_id);

INSERT INTO users (full_name, email, password_hash, phone, role) VALUES
  ('Admin EduCourse', 'admin@educourse.test', 'dummy-password-hash', '081234567890', 'admin'),
  ('Budi Santoso', 'budi.tutor@educourse.test', 'dummy-password-hash', '081234567891', 'tutor'),
  ('Siti Aminah', 'siti.tutor@educourse.test', 'dummy-password-hash', '081234567892', 'tutor'),
  ('Andi Student', 'andi@student.test', 'dummy-password-hash', '081234567893', 'student');

INSERT INTO tutors (user_id, full_name, profession, bio) VALUES
  (2, 'Budi Santoso', 'Backend Developer', 'Mengajar Node.js, Express, dan database relasional.'),
  (3, 'Siti Aminah', 'Data Analyst', 'Mengajar analisis data dan visualisasi bisnis.');

INSERT INTO categories (name, slug, description) VALUES
  ('Backend Development', 'backend-development', 'Kelas untuk membangun server, API, dan database.'),
  ('Data Science', 'data-science', 'Kelas untuk analisis data, statistik, dan machine learning.'),
  ('Digital Marketing', 'digital-marketing', 'Kelas untuk strategi pemasaran digital.');

INSERT INTO courses
  (category_id, tutor_id, title, slug, description, price, level, thumbnail_url, status, published_at)
VALUES
  (
    1,
    1,
    'Node.js REST API untuk Pemula',
    'nodejs-rest-api-pemula',
    'Belajar membuat REST API sederhana menggunakan Node.js, Express, dan MySQL.',
    199000,
    'beginner',
    'https://example.com/images/nodejs-rest-api.jpg',
    'published',
    CURRENT_TIMESTAMP
  ),
  (
    1,
    1,
    'Express.js dan MySQL Intermediate',
    'express-mysql-intermediate',
    'Membangun backend yang lebih rapi dengan service, route, dan query SQL.',
    249000,
    'intermediate',
    'https://example.com/images/express-mysql.jpg',
    'published',
    CURRENT_TIMESTAMP
  ),
  (
    2,
    2,
    'Dasar Analisis Data',
    'dasar-analisis-data',
    'Memahami data, cleaning, dan insight bisnis untuk pemula.',
    149000,
    'beginner',
    'https://example.com/images/data-analysis.jpg',
    'draft',
    NULL
  );

INSERT INTO payment_methods (name, provider, method_type) VALUES
  ('BCA Virtual Account', 'BCA', 'bank_transfer'),
  ('BRI Virtual Account', 'BRI', 'bank_transfer'),
  ('Mandiri Virtual Account', 'Mandiri', 'bank_transfer'),
  ('BNI Virtual Account', 'BNI', 'bank_transfer'),
  ('DANA', 'DANA', 'e_wallet'),
  ('OVO', 'OVO', 'e_wallet'),
  ('LinkAja', 'LinkAja', 'e_wallet'),
  ('ShopeePay', 'ShopeePay', 'e_wallet'),
  ('Visa', 'Visa', 'card'),
  ('Mastercard', 'Mastercard', 'card'),
  ('JCB', 'JCB', 'card');
