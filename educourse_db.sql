SET NAMES utf8mb4;
SET FOREIGN_KEY_CHECKS = 0;

DROP TABLE IF EXISTS `review`;
DROP TABLE IF EXISTS `pembayaran`;
DROP TABLE IF EXISTS `order_kelas`;
DROP TABLE IF EXISTS `pretest`;
DROP TABLE IF EXISTS `material`;
DROP TABLE IF EXISTS `modul_kelas`;
DROP TABLE IF EXISTS `kelas_saya`;
DROP TABLE IF EXISTS `produk_kelas`;
DROP TABLE IF EXISTS `tutor`;
DROP TABLE IF EXISTS `kategori_kelas`;
DROP TABLE IF EXISTS `users`;

CREATE TABLE `users` (
    `user_id` INT PRIMARY KEY AUTO_INCREMENT,
    `nama` VARCHAR(100) NOT NULL,
    `email` VARCHAR(100) NOT NULL UNIQUE,
    `password` VARCHAR(255) NOT NULL,
    `no_hp` VARCHAR(20),
    `alamat` TEXT,
    `foto_profil` VARCHAR(255),
    `tanggal_registrasi` DATE DEFAULT (CURRENT_DATE),
    `role` VARCHAR(10) DEFAULT 'student',
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    CONSTRAINT `ck_user_role` CHECK (`role` IN ('student', 'tutor', 'admin')),
    INDEX `idx_user_email` (`email`),
    INDEX `idx_user_role` (`role`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `kategori_kelas` (
    `kategori_id` INT PRIMARY KEY AUTO_INCREMENT,
    `nama_kategori` VARCHAR(100) NOT NULL UNIQUE,
    `deskripsi` TEXT,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_kategori_nama` (`nama_kategori`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `tutor` (
    `tutor_id` INT PRIMARY KEY AUTO_INCREMENT,
    `nama` VARCHAR(100) NOT NULL,
    `email` VARCHAR(100) NOT NULL UNIQUE,
    `no_hp` VARCHAR(20),
    `bio` TEXT,
    `foto` VARCHAR(255),
    `is_active` BOOLEAN DEFAULT TRUE,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX `idx_tutor_email` (`email`),
    INDEX `idx_tutor_active` (`is_active`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `produk_kelas` (
    `produk_id` INT PRIMARY KEY AUTO_INCREMENT,
    `nama_kelas` VARCHAR(100) NOT NULL,
    `deskripsi` TEXT,
    `kategori_id` INT,
    `tutor_id` INT,
    `harga` DECIMAL(12,2) NOT NULL DEFAULT 0.00,
    `jadwal_mulai` DATE,
    `jadwal_selesai` DATE,
    `status` VARCHAR(20) DEFAULT 'active',
    `rating_avg` DECIMAL(3,2) DEFAULT 0.00,
    `total_students` INT DEFAULT 0,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`kategori_id`) REFERENCES `kategori_kelas`(`kategori_id`) ON DELETE SET NULL,
    FOREIGN KEY (`tutor_id`) REFERENCES `tutor`(`tutor_id`) ON DELETE SET NULL,
    CONSTRAINT `ck_produk_status` CHECK (`status` IN ('active', 'inactive', 'draft', 'completed')),
    CONSTRAINT `ck_produk_harga` CHECK (`harga` >= 0),
    CONSTRAINT `ck_produk_rating` CHECK (`rating_avg` BETWEEN 0 AND 5),
    INDEX `idx_produk_kategori` (`kategori_id`),
    INDEX `idx_produk_tutor` (`tutor_id`),
    INDEX `idx_produk_status` (`status`),
    INDEX `idx_produk_harga` (`harga`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `kelas_saya` (
    `kelas_saya_id` INT PRIMARY KEY AUTO_INCREMENT,
    `user_id` INT NOT NULL,
    `produk_id` INT NOT NULL,
    `status` VARCHAR(20) DEFAULT 'active',
    `progress` INT DEFAULT 0,
    `tanggal_bergabung` DATE DEFAULT (CURRENT_DATE),
    `last_accessed` TIMESTAMP NULL,
    `completed_at` TIMESTAMP NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`user_id`) ON DELETE CASCADE,
    FOREIGN KEY (`produk_id`) REFERENCES `produk_kelas`(`produk_id`) ON DELETE CASCADE,
    UNIQUE KEY `uk_user_produk` (`user_id`, `produk_id`),
    CONSTRAINT `ck_kelas_progress` CHECK (`progress` BETWEEN 0 AND 100),
    CONSTRAINT `ck_kelas_status` CHECK (`status` IN ('active', 'completed', 'suspended', 'cancelled')),
    INDEX `idx_kelas_user` (`user_id`),
    INDEX `idx_kelas_produk` (`produk_id`),
    INDEX `idx_kelas_status` (`status`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `modul_kelas` (
    `modul_id` INT PRIMARY KEY AUTO_INCREMENT,
    `produk_id` INT NOT NULL,
    `nama_modul` VARCHAR(100) NOT NULL,
    `deskripsi` TEXT,
    `urutan` INT DEFAULT 0,
    `is_active` BOOLEAN DEFAULT TRUE,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`produk_id`) REFERENCES `produk_kelas`(`produk_id`) ON DELETE CASCADE,
    INDEX `idx_modul_produk` (`produk_id`),
    INDEX `idx_modul_urutan` (`urutan`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `material` (
    `material_id` INT PRIMARY KEY AUTO_INCREMENT,
    `modul_id` INT NOT NULL,
    `tipe_material` VARCHAR(20) NOT NULL,
    `judul` VARCHAR(100) NOT NULL,
    `konten` TEXT,
    `url_video` VARCHAR(255),
    `duration_minutes` INT DEFAULT 0,
    `urutan` INT DEFAULT 0,
    `is_active` BOOLEAN DEFAULT TRUE,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`modul_id`) REFERENCES `modul_kelas`(`modul_id`) ON DELETE CASCADE,
    CONSTRAINT `ck_material_tipe` CHECK (`tipe_material` IN ('video', 'text', 'document', 'quiz', 'assignment')),
    INDEX `idx_material_modul` (`modul_id`),
    INDEX `idx_material_tipe` (`tipe_material`),
    INDEX `idx_material_urutan` (`urutan`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `pretest` (
    `pretest_id` INT PRIMARY KEY AUTO_INCREMENT,
    `modul_id` INT NOT NULL,
    `soal` TEXT NOT NULL,
    `pilihan_jawaban` TEXT NOT NULL,
    `jawaban_benar` VARCHAR(100) NOT NULL,
    `penjelasan` TEXT,
    `urutan` INT DEFAULT 0,
    `is_active` BOOLEAN DEFAULT TRUE,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`modul_id`) REFERENCES `modul_kelas`(`modul_id`) ON DELETE CASCADE,
    INDEX `idx_pretest_modul` (`modul_id`),
    INDEX `idx_pretest_urutan` (`urutan`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `order_kelas` (
    `order_id` INT PRIMARY KEY AUTO_INCREMENT,
    `user_id` INT NOT NULL,
    `produk_id` INT NOT NULL,
    `tanggal_order` DATE DEFAULT (CURRENT_DATE),
    `status_order` VARCHAR(50) DEFAULT 'pending',
    `total_amount` DECIMAL(12,2) NOT NULL,
    `expired_at` TIMESTAMP NULL,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`user_id`) ON DELETE CASCADE,
    FOREIGN KEY (`produk_id`) REFERENCES `produk_kelas`(`produk_id`) ON DELETE CASCADE,
    CONSTRAINT `ck_order_status` CHECK (`status_order` IN ('pending', 'paid', 'expired', 'cancelled', 'refunded')),
    CONSTRAINT `ck_order_amount` CHECK (`total_amount` >= 0),
    INDEX `idx_order_user` (`user_id`),
    INDEX `idx_order_produk` (`produk_id`),
    INDEX `idx_order_status` (`status_order`),
    INDEX `idx_order_tanggal` (`tanggal_order`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `pembayaran` (
    `pembayaran_id` INT PRIMARY KEY AUTO_INCREMENT,
    `order_id` INT NOT NULL,
    `metode_pembayaran` VARCHAR(50) NOT NULL,
    `tanggal_bayar` TIMESTAMP NULL,
    `nominal` DECIMAL(12,2) NOT NULL,
    `status` VARCHAR(20) DEFAULT 'pending',
    `transaction_id` VARCHAR(100),
    `payment_gateway` VARCHAR(50),
    `bukti_pembayaran` VARCHAR(255),
    `keterangan` TEXT,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`order_id`) REFERENCES `order_kelas`(`order_id`) ON DELETE CASCADE,
    CONSTRAINT `ck_pembayaran_status` CHECK (`status` IN ('pending', 'success', 'failed', 'cancelled', 'refunded')),
    CONSTRAINT `ck_pembayaran_nominal` CHECK (`nominal` >= 0),
    INDEX `idx_pembayaran_order` (`order_id`),
    INDEX `idx_pembayaran_status` (`status`),
    INDEX `idx_pembayaran_tanggal` (`tanggal_bayar`),
    INDEX `idx_pembayaran_transaction` (`transaction_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

CREATE TABLE `review` (
    `review_id` INT PRIMARY KEY AUTO_INCREMENT,
    `user_id` INT NOT NULL,
    `produk_id` INT NOT NULL,
    `rating` INT NOT NULL,
    `komentar` TEXT,
    `tanggal_review` DATE DEFAULT (CURRENT_DATE),
    `is_verified` BOOLEAN DEFAULT FALSE,
    `created_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (`user_id`) REFERENCES `users`(`user_id`) ON DELETE CASCADE,
    FOREIGN KEY (`produk_id`) REFERENCES `produk_kelas`(`produk_id`) ON DELETE CASCADE,
    UNIQUE KEY `uk_user_review` (`user_id`, `produk_id`),
    CONSTRAINT `ck_review_rating` CHECK (`rating` BETWEEN 1 AND 5),
    INDEX `idx_review_user` (`user_id`),
    INDEX `idx_review_produk` (`produk_id`),
    INDEX `idx_review_rating` (`rating`),
    INDEX `idx_review_tanggal` (`tanggal_review`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `kategori_kelas` (`nama_kategori`, `deskripsi`) VALUES 
('Programming', 'Kelas pemrograman dan pengembangan software'),
('Design', 'Kelas desain grafis, UI/UX, dan multimedia'),
('Business', 'Kelas bisnis, entrepreneurship, dan manajemen'),
('Marketing', 'Kelas digital marketing dan strategi pemasaran'),
('Data Science', 'Kelas analisis data dan machine learning');

INSERT INTO `tutor` (`nama`, `email`, `no_hp`, `bio`, `foto`) VALUES 
('John Doe', 'john@tutor.com', '08123456789', 'Senior Full-Stack Developer dengan 10+ tahun pengalaman di industri teknologi. Ahli dalam JavaScript, React, Node.js, dan database management.', 'john_doe.jpg'),
('Jane Smith', 'jane@tutor.com', '08987654321', 'UI/UX Designer berpengalaman dengan portfolio client internasional. Spesialisasi dalam user research, prototyping, dan design systems.', 'jane_smith.jpg'),
('Ahmad Rahman', 'ahmad@tutor.com', '08555666777', 'Business consultant dan entrepreneur dengan track record membangun startup dari zero to IPO. Expert dalam business strategy dan digital transformation.', 'ahmad_rahman.jpg'),
('Sarah Wilson', 'sarah@tutor.com', '08444555666', 'Digital Marketing Specialist dengan pengalaman mengelola budget ads hingga $1M. Fokus pada SEO, SEM, social media marketing, dan analytics.', 'sarah_wilson.jpg'),
('David Chen', 'david@tutor.com', '08333444555', 'Data Scientist di tech unicorn dengan background Machine Learning dan AI. Berpengalaman dalam Python, R, TensorFlow, dan Big Data analytics.', 'david_chen.jpg');

INSERT INTO `users` (`nama`, `email`, `password`, `no_hp`, `alamat`, `role`) VALUES 
('Ahmad Siswa', 'ahmad@student.com', '$2b$10$X8qVqzH5mGS1FKGaYK7XBeF9R5DM2QW1Z4X5L8N7P3J9K1M6R8T4V', '08111111111', 'Jl. Sudirman No. 1, Jakarta Pusat, DKI Jakarta', 'student'),
('Siti Pelajar', 'siti@student.com', '$2b$10$X8qVqzH5mGS1FKGaYK7XBeF9R5DM2QW1Z4X5L8N7P3J9K1M6R8T4V', '08222222222', 'Jl. Dago No. 25, Bandung, Jawa Barat', 'student'),
('Budi Rahman', 'budi@student.com', '$2b$10$X8qVqzH5mGS1FKGaYK7XBeF9R5DM2QW1Z4X5L8N7P3J9K1M6R8T4V', '08333333333', 'Jl. Malioboro No. 15, Yogyakarta, DI Yogyakarta', 'student'),
('Admin System', 'admin@platform.com', '$2b$10$X8qVqzH5mGS1FKGaYK7XBeF9R5DM2QW1Z4X5L8N7P3J9K1M6R8T4V', '08999888777', 'Platform Headquarters', 'admin');

INSERT INTO `produk_kelas` (`nama_kelas`, `deskripsi`, `kategori_id`, `tutor_id`, `harga`, `jadwal_mulai`, `jadwal_selesai`, `status`) VALUES 
('JavaScript Fundamentals', 'Pelajari dasar-dasar JavaScript dari syntax hingga DOM manipulation. Course ini cocok untuk pemula yang ingin memulai karir sebagai web developer.', 1, 1, 299000.00, '2025-01-15', '2025-03-15', 'active'),
('React Development Bootcamp', 'Intensive bootcamp untuk menguasai React.js. Mulai dari component basics hingga advanced state management dengan Redux dan Context API.', 1, 1, 599000.00, '2025-02-01', '2025-05-01', 'active'),
('UI/UX Design Mastery', 'Complete course untuk menjadi UI/UX Designer profesional. Meliputi design thinking, wireframing, prototyping, dan user testing.', 2, 2, 799000.00, '2025-01-20', '2025-04-20', 'active'),
('Digital Marketing Strategy', 'Strategi marketing digital yang terbukti efektif. Pelajari SEO, Google Ads, Facebook Ads, content marketing, dan analytics.', 4, 4, 449000.00, '2025-02-10', '2025-04-10', 'active'),
('Data Science with Python', 'Comprehensive course untuk data science menggunakan Python. Meliputi pandas, numpy, matplotlib, scikit-learn, dan machine learning basics.', 5, 5, 899000.00, '2025-01-25', '2025-06-25', 'active'),
('Business Strategy for Startups', 'Framework lengkap untuk membangun startup yang sukses. Dari ideation, business model canvas, hingga fundraising strategy.', 3, 3, 699000.00, '2025-02-15', '2025-05-15', 'active');

INSERT INTO `kelas_saya` (`user_id`, `produk_id`, `status`, `progress`, `tanggal_bergabung`) VALUES 
(1, 1, 'active', 45, '2025-01-20'),
(1, 4, 'active', 20, '2025-02-15'),
(2, 2, 'active', 65, '2025-02-05'),
(2, 3, 'active', 30, '2025-01-25'),
(3, 1, 'completed', 100, '2025-01-16'),
(3, 5, 'active', 15, '2025-02-01');

INSERT INTO `modul_kelas` (`produk_id`, `nama_modul`, `deskripsi`, `urutan`) VALUES 
(1, 'Introduction to JavaScript', 'Pengenalan JavaScript, syntax dasar, dan environment setup', 1),
(1, 'Variables and Data Types', 'Memahami variables, data types, dan operators dalam JavaScript', 2),
(1, 'Functions and Scope', 'Function declaration, expression, arrow functions, dan scope concept', 3),
(1, 'DOM Manipulation', 'Interaksi dengan HTML elements menggunakan JavaScript', 4),
(1, 'Asynchronous JavaScript', 'Callbacks, Promises, dan Async/Await untuk handling asynchronous operations', 5);

INSERT INTO `material` (`modul_id`, `tipe_material`, `judul`, `konten`, `url_video`, `duration_minutes`, `urutan`) VALUES 
(1, 'video', 'Welcome to JavaScript', 'Video perkenalan course dan roadmap pembelajaran', 'https://example.com/js-intro.mp4', 15, 1),
(1, 'text', 'JavaScript History & Evolution', 'Sejarah JavaScript dari tahun 1995 hingga ES2023, dan perkembangan ecosystem JavaScript modern.', NULL, 0, 2),
(1, 'video', 'Setting Up Development Environment', 'Cara install Node.js, VS Code, dan extension yang dibutuhkan', 'https://example.com/js-setup.mp4', 20, 3),
(2, 'video', 'Understanding Variables', 'Penjelasan var, let, const dan best practices penggunaannya', 'https://example.com/js-variables.mp4', 25, 1),
(2, 'quiz', 'Variables Quiz', 'Quiz untuk menguji pemahaman tentang variables dan data types', NULL, 0, 2);

INSERT INTO `pretest` (`modul_id`, `soal`, `pilihan_jawaban`, `jawaban_benar`, `penjelasan`, `urutan`) VALUES 
(1, 'Apa kepanjangan dari JavaScript?', '{"A":"Just Another Simple Text","B":"JavaScript tidak memiliki kepanjangan","C":"Java Syntax Code Template","D":"Joint Application Script"}', 'B', 'JavaScript adalah nama yang diberikan oleh Netscape, bukan singkatan dari apapun. Meskipun namanya mirip Java, keduanya adalah bahasa yang berbeda.', 1),
(2, 'Manakah cara yang benar untuk mendeklarasikan variable di ES6?', '{"A":"var name = \'John\';","B":"let name = \'John\';","C":"const name = \'John\';","D":"Semua jawaban benar"}', 'D', 'Ketiga cara tersebut valid, namun let dan const lebih direkomendasikan dalam ES6+ karena block scoping.', 1);

INSERT INTO `order_kelas` (`user_id`, `produk_id`, `tanggal_order`, `status_order`, `total_amount`) VALUES 
(1, 1, '2025-01-18', 'paid', 299000.00),
(1, 4, '2025-02-12', 'paid', 449000.00),
(2, 2, '2025-02-03', 'paid', 599000.00),
(2, 3, '2025-01-23', 'paid', 799000.00),
(3, 1, '2025-01-14', 'paid', 299000.00),
(3, 5, '2025-01-30', 'paid', 899000.00);

INSERT INTO `pembayaran` (`order_id`, `metode_pembayaran`, `tanggal_bayar`, `nominal`, `status`, `transaction_id`) VALUES 
(1, 'Bank Transfer', '2025-01-19 10:30:00', 299000.00, 'success', 'TXN001234567890'),
(2, 'E-Wallet', '2025-02-13 14:15:00', 449000.00, 'success', 'TXN001234567891'),
(3, 'Credit Card', '2025-02-04 09:45:00', 599000.00, 'success', 'TXN001234567892'),
(4, 'Bank Transfer', '2025-01-24 16:20:00', 799000.00, 'success', 'TXN001234567893'),
(5, 'E-Wallet', '2025-01-15 11:00:00', 299000.00, 'success', 'TXN001234567894'),
(6, 'Credit Card', '2025-01-31 13:30:00', 899000.00, 'success', 'TXN001234567895');

INSERT INTO `review` (`user_id`, `produk_id`, `rating`, `komentar`, `tanggal_review`) VALUES 
(3, 1, 5, 'Course JavaScript Fundamentals sangat bagus untuk pemula. Penjelasan John sangat jelas dan mudah dipahami. Recommended!', '2025-03-10'),
(1, 1, 4, 'Materi lengkap dan terstruktur. Video berkualitas bagus. Hanya saja pace agak cepat untuk beberapa topik advanced.', '2025-02-20'),
(2, 2, 5, 'React bootcamp terbaik yang pernah saya ikuti. Project-based learning sangat membantu understanding. Worth every penny!', '2025-03-15');

DELIMITER //

CREATE TRIGGER `update_course_rating_after_review_insert`
    AFTER INSERT ON `review`
    FOR EACH ROW
BEGIN
    UPDATE `produk_kelas` 
    SET `rating_avg` = (
        SELECT AVG(`rating`) 
        FROM `review` 
        WHERE `produk_id` = NEW.`produk_id`
    )
    WHERE `produk_id` = NEW.`produk_id`;
END //

CREATE TRIGGER `update_course_rating_after_review_update`
    AFTER UPDATE ON `review`
    FOR EACH ROW
BEGIN
    UPDATE `produk_kelas` 
    SET `rating_avg` = (
        SELECT AVG(`rating`) 
        FROM `review` 
        WHERE `produk_id` = NEW.`produk_id`
    )
    WHERE `produk_id` = NEW.`produk_id`;
END //

CREATE TRIGGER `update_course_rating_after_review_delete`
    AFTER DELETE ON `review`
    FOR EACH ROW
BEGIN
    UPDATE `produk_kelas` 
    SET `rating_avg` = IFNULL((
        SELECT AVG(`rating`) 
        FROM `review` 
        WHERE `produk_id` = OLD.`produk_id`
    ), 0)
    WHERE `produk_id` = OLD.`produk_id`;
END //

CREATE TRIGGER `update_student_count_after_enrollment_insert`
    AFTER INSERT ON `kelas_saya`
    FOR EACH ROW
BEGIN
    UPDATE `produk_kelas` 
    SET `total_students` = (
        SELECT COUNT(*) 
        FROM `kelas_saya` 
        WHERE `produk_id` = NEW.`produk_id` AND `status` IN ('active', 'completed')
    )
    WHERE `produk_id` = NEW.`produk_id`;
END //

CREATE TRIGGER `update_student_count_after_enrollment_update`
    AFTER UPDATE ON `kelas_saya`
    FOR EACH ROW
BEGIN
    UPDATE `produk_kelas` 
    SET `total_students` = (
        SELECT COUNT(*) 
        FROM `kelas_saya` 
        WHERE `produk_id` = NEW.`produk_id` AND `status` IN ('active', 'completed')
    )
    WHERE `produk_id` = NEW.`produk_id`;
END //

DELIMITER ;

CREATE VIEW `course_details` AS
SELECT 
    pk.`produk_id`,
    pk.`nama_kelas`,
    pk.`deskripsi`,
    pk.`harga`,
    pk.`jadwal_mulai`,
    pk.`jadwal_selesai`,
    pk.`status`,
    pk.`rating_avg`,
    pk.`total_students`,
    kk.`nama_kategori` as `kategori`,
    t.`nama` as `tutor_nama`,
    t.`bio` as `tutor_bio`,
    t.`foto` as `tutor_foto`,
    (SELECT COUNT(*) FROM `modul_kelas` WHERE `produk_id` = pk.`produk_id`) as `total_modul`
FROM `produk_kelas` pk
LEFT JOIN `kategori_kelas` kk ON pk.`kategori_id` = kk.`kategori_id`
LEFT JOIN `tutor` t ON pk.`tutor_id` = t.`tutor_id`
WHERE pk.`status` = 'active';

CREATE VIEW `student_progress` AS
SELECT 
    ks.`kelas_saya_id`,
    u.`nama` as `student_nama`,
    u.`email` as `student_email`,
    pk.`nama_kelas`,
    ks.`progress`,
    ks.`status`,
    ks.`tanggal_bergabung`,
    ks.`last_accessed`,
    CASE 
        WHEN ks.`progress` = 100 THEN 'Completed'
        WHEN ks.`progress` >= 50 THEN 'In Progress'
        WHEN ks.`progress` > 0 THEN 'Started'
        ELSE 'Not Started'
    END as `progress_status`
FROM `kelas_saya` ks
JOIN `users` u ON ks.`user_id` = u.`user_id`
JOIN `produk_kelas` pk ON ks.`produk_id` = pk.`produk_id`;

SET FOREIGN_KEY_CHECKS = 1;
