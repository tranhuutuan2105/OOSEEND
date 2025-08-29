-- Tạo cơ sở dữ liệu
CREATE DATABASE IF NOT EXISTS qr_attendance CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE qr_attendance;

-- Bảng phiên điểm danh
CREATE TABLE attendance_sessions (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    session_name VARCHAR(255) NOT NULL,
    instructor_id VARCHAR(100) NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    total_duration INT NOT NULL COMMENT 'Tổng thời lượng phiên (phút)',
    slot_duration INT NOT NULL COMMENT 'Thời lượng mỗi slot (phút)',
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE, INACTIVE, COMPLETED',
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    INDEX idx_instructor (instructor_id),
    INDEX idx_status (status),
    INDEX idx_start_time (start_time)
);

-- Bảng QR code slots
CREATE TABLE qr_code_slots (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    session_id BIGINT NOT NULL,
    token VARCHAR(255) NOT NULL UNIQUE,
    slot_number INT NOT NULL,
    start_time DATETIME NOT NULL,
    end_time DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE, EXPIRED, FULL',
    max_students INT NOT NULL DEFAULT 100 COMMENT 'Số lượng sinh viên tối đa có thể quét mã QR này',
    qr_code_url TEXT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    FOREIGN KEY (session_id) REFERENCES attendance_sessions(id) ON DELETE CASCADE,
    INDEX idx_session_id (session_id),
    INDEX idx_token (token),
    INDEX idx_status (status),
    INDEX idx_start_time (start_time),
    INDEX idx_end_time (end_time)
);

-- Bảng sinh viên
CREATE TABLE students (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    student_id VARCHAR(50) NOT NULL UNIQUE,
    full_name VARCHAR(255),
    email VARCHAR(255),
    phone VARCHAR(20),
    class_name VARCHAR(100),
    major VARCHAR(100),
    status VARCHAR(20) NOT NULL DEFAULT 'ACTIVE' COMMENT 'ACTIVE, INACTIVE',
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    INDEX idx_student_id (student_id),
    INDEX idx_email (email),
    INDEX idx_class_name (class_name),
    INDEX idx_major (major),
    INDEX idx_status (status)
);

-- Bảng bản ghi điểm danh
CREATE TABLE attendance_records (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    session_id BIGINT NOT NULL,
    slot_id BIGINT NOT NULL,
    student_id BIGINT NOT NULL,
    student_name VARCHAR(255) NOT NULL,
    student_id_number VARCHAR(50) NOT NULL,
    attendance_time DATETIME NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PRESENT' COMMENT 'PRESENT, ABSENT, LATE',
    photo_url TEXT,
    device_info TEXT,
    ip_address VARCHAR(45),
    location VARCHAR(255),
    notes TEXT,
    created_at DATETIME NOT NULL,
    updated_at DATETIME NOT NULL,
    FOREIGN KEY (session_id) REFERENCES attendance_sessions(id) ON DELETE CASCADE,
    FOREIGN KEY (slot_id) REFERENCES qr_code_slots(id) ON DELETE CASCADE,
    FOREIGN KEY (student_id) REFERENCES students(id) ON DELETE CASCADE,
    INDEX idx_session_id (session_id),
    INDEX idx_slot_id (slot_id),
    INDEX idx_student_id (student_id),
    INDEX idx_attendance_time (attendance_time),
    INDEX idx_status (status),
    UNIQUE KEY unique_student_slot (student_id, slot_id)
);

-- Thêm dữ liệu mẫu cho sinh viên
