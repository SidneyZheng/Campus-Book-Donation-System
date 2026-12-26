CREATE DATABASE campus_book_demo CHARACTER SET utf8mb4;
USE campus_book_demo;

CREATE TABLE student (
    student_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(50) NOT NULL,
    gender CHAR(1) CHECK (gender IN ('M','F'))
) ENGINE=InnoDB;

CREATE TABLE donated_book (
    book_id VARCHAR(20) PRIMARY KEY,
    title VARCHAR(100) NOT NULL,
    author VARCHAR(100),
    subject VARCHAR(50),
    donor_id VARCHAR(20),
    donation_date DATE,
    status VARCHAR(20) CHECK (status IN ('Pending','Approved','Matched','Exchanged')),
    INDEX idx_student_stats (donor_id, status),
    FOREIGN KEY (donor_id) REFERENCES student(student_id)
) ENGINE=InnoDB;

CREATE TABLE demand (
    demand_id VARCHAR(20) PRIMARY KEY,
    student_id VARCHAR(20) NOT NULL,
    title VARCHAR(100) NOT NULL,
    author VARCHAR(100),
    subject VARCHAR(50),
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending','Approved','Rejected','PartiallyMatched','Matched','Cancelled')),
    INDEX idx_sidandstatus (student_id, status),
    INDEX idx_subject_status (subject, status),
    FOREIGN KEY (student_id) REFERENCES student(student_id)
) ENGINE=InnoDB;

CREATE TABLE matching (
    matching_id VARCHAR(20) PRIMARY KEY,
    book_id VARCHAR(20) NOT NULL UNIQUE,
    demand_id VARCHAR(20) NOT NULL,
    matched_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (book_id) REFERENCES donated_book(book_id),
    FOREIGN KEY (demand_id) REFERENCES demand(demand_id)
) ENGINE=InnoDB;

CREATE TABLE `exchange` (
    exchange_id VARCHAR(20) PRIMARY KEY,
    matching_id VARCHAR(20) NOT NULL UNIQUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    completed_at DATETIME,
    status VARCHAR(20) NOT NULL DEFAULT 'Pending'
        CHECK (status IN ('Pending','Completed','Cancelled')),
    FOREIGN KEY (matching_id) REFERENCES matching(matching_id)
) ENGINE=InnoDB;

CREATE TABLE admin (
    admin_id VARCHAR(20) PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    phone_number VARCHAR(20) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    status VARCHAR(20) NOT NULL DEFAULT 'Active' CHECK (status IN ('Disabled','Active'))
) ENGINE=InnoDB;

CREATE TABLE approval (
    approval_id VARCHAR(20) PRIMARY KEY,
    admin_id VARCHAR(20) NOT NULL,
    book_id VARCHAR(20),
    demand_id VARCHAR(20),
    result VARCHAR(20) NOT NULL CHECK (result IN ('Approved','Rejected')),
    remarks VARCHAR(200),
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CHECK ((book_id IS NOT NULL AND demand_id IS NULL)
        OR (book_id IS NULL AND demand_id IS NOT NULL)),
    FOREIGN KEY (admin_id) REFERENCES admin(admin_id),
    FOREIGN KEY (book_id) REFERENCES donated_book(book_id),
    FOREIGN KEY (demand_id) REFERENCES demand(demand_id)
) ENGINE=InnoDB;

CREATE TABLE `statistics` (
    statistics_id VARCHAR(20) PRIMARY KEY,
    admin_id VARCHAR(20) NOT NULL,
    report_created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    statistics_date DATE NOT NULL,
    statistics_type VARCHAR(20) NOT NULL CHECK (statistics_type IN ('Donation','Demand','Exchange')),
    statistics_result INT NOT NULL CHECK (statistics_result >= 0),
    FOREIGN KEY (admin_id) REFERENCES admin(admin_id)
) ENGINE=InnoDB;

CREATE TABLE system_admin (
    admin_id VARCHAR(20) PRIMARY KEY,
    granted_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (admin_id) REFERENCES admin(admin_id)
) ENGINE=InnoDB;
