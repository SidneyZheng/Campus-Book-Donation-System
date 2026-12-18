SET NAMES utf8mb4;
USE campus_book_demo;
START TRANSACTION;

INSERT INTO `student` (student_id, name, gender) VALUES
    ('2023001', 'Sam', 'M'),
    ('2023005', 'Lucyna Kushinada', 'F'),
    ('2023006', 'David Martinez', 'M'),
    ('2023008', 'Rebecca', 'F'),
    ('2023009', 'Johnny Silverhand', 'M'),
    ('2023010', 'Jackie Welles', 'M'),
    ('2023011', 'Valerie', 'F'),
    ('2023012', 'Judy Alvarez', 'F'),
    ('2023013', 'Panam Palmer', 'F'),
    ('2023014', 'Goro Takemura', 'M'),
    ('2023015', 'Evelyn Parker', 'F'),
    ('2023016', 'Kerry Eurodyne', 'M'),
    ('2023017', 'Adam Smasher', 'M'),
    ('2023018', 'Viktor Vektor', 'M');

INSERT INTO `book` (book_id, title, author, subject, donor_id, donation_date, status) VALUES
    ('B001', '数据库原理', '王老师', '计算机', '2023001', '2026-12-14', 'Pending'),
    ('B002', 'Java程序设计', NULL, '计算机', '2023001', '2026-12-14', 'Approved'),
    ('B003', '计算机网络', NULL, '计算机', '2023005', '2026-12-14', 'Pending'),
    ('B004', '操作系统', NULL, '计算机', '2023006', '2026-12-14', 'Approved'),
    ('B005', '高等数学', NULL, '数学', '2023005', '2026-12-14', 'Matched'),
    ('B006', 'C语言程序设计', NULL, '计算机', NULL, '2026-12-14', 'Approved'),
    ('B007', '数据结构', '张老师', '计算机', '2023011', '2026-12-15', 'Approved'),
    ('B008', '操作系统', '李老师', '计算机', '2023011', '2026-12-15', 'Approved'),
    ('B009', '线性代数', '王老师', '数学', '2023012', '2026-12-15', 'Approved'),
    ('B010', '大学英语', '陈老师', '英语', '2023013', '2026-12-15', 'Approved'),
    ('B011', '数据库原理', '王老师', '计算机', '2023014', '2026-12-15', 'Approved'),
    ('B012', '高等数学', '刘老师', '数学', '2023016', '2026-12-15', 'Approved'),
    ('B013', 'C++程序设计', '赵老师', '计算机', '2023016', '2026-12-15', 'Pending'),
    ('B014', '计算机网络', '李老师', '计算机', NULL, '2026-12-15', 'Approved'),
    ('B015', 'Java程序设计', NULL, '计算机', '2023005', '2026-12-17', 'Matched'),
    ('B016', 'Java程序设计', NULL, '计算机', '2023006', '2026-12-17', 'Matched'),
    ('B017', '数据库原理', NULL, '计算机', '2023005', '2026-12-17', 'Matched'),
    ('B018', '操作系统', NULL, '计算机', '2023005', '2026-12-17', 'Matched'),
    ('B019', '操作系统', NULL, '计算机', '2023008', '2026-12-17', 'Matched');

INSERT INTO `demand` (demand_id, student_id, title, author, subject, quantity, created_at, status) VALUES
    ('D001', '2023001', '数据库原理', '王老师', '计算机', 1, '2026-12-16 10:00:00', 'Approved'),
    ('D002', '2023001', 'Python程序设计', NULL, '计算机', 2, '2026-12-16 10:00:00', 'Pending'),
    ('D003', '2023005', '操作系统', NULL, '计算机', 1, '2026-12-16 10:00:00', 'Pending'),
    ('D004', '2023006', '高等数学', NULL, '数学', 1, '2026-12-16 10:00:00', 'Matched'),
    ('D005', '2023008', 'Java程序设计', NULL, '计算机', 1, '2026-12-16 10:00:00', 'Pending'),
    ('D006', '2023009', '计算机网络', NULL, '计算机', 1, '2026-12-16 10:00:00', 'Rejected'),
    ('D007', '2023010', '数据结构', NULL, '计算机', 3, '2026-12-16 10:00:00', 'Pending'),
    ('D008', '2023011', '线性代数', NULL, '数学', 1, '2026-12-16 10:00:00', 'Cancelled'),
    ('D009', '2023012', '数据库原理', NULL, '计算机', 1, '2026-12-16 10:00:00', 'Pending'),
    ('D010', '2023001', 'Java程序设计', NULL, '计算机', 2, '2026-12-17 10:00:00', 'Matched'),
    ('D011', '2023008', '数据库原理', NULL, '计算机', 1, '2026-12-17 10:00:00', 'Matched'),
    ('D012', '2023006', '操作系统', NULL, '计算机', 2, '2026-12-17 10:00:00', 'Matched');

INSERT INTO `matching` (matching_id, book_id, demand_id, matched_at) VALUES
    ('M001', 'B005', 'D004', '2026-12-17 14:00:00'),
    ('M002', 'B015', 'D010', '2026-12-17 14:00:00'),
    ('M003', 'B016', 'D010', '2026-12-17 14:00:00'),
    ('M004', 'B017', 'D011', '2026-12-17 14:00:00'),
    ('M005', 'B018', 'D012', '2026-12-17 14:00:00'),
    ('M006', 'B019', 'D012', '2026-12-17 14:00:00');

INSERT INTO `exchange` (exchange_id, matching_id, created_at) VALUES
    ('E001', 'M001', '2026-12-18 10:00:00'),
    ('E002', 'M002', '2026-12-18 10:00:00'),
    ('E003', 'M003', '2026-12-18 10:00:00'),
    ('E004', 'M004', '2026-12-18 10:00:00'),
    ('E005', 'M005', '2026-12-18 10:00:00');

INSERT INTO `admin` (admin_id, name, phone_number, password_hash, status, created_at) VALUES
    ('A001', 'Rogue', '10000000001', 'DEMO_ONLY', 'Active', '2026-12-01 09:00:00'),
    ('A002', 'Dexter', '10000000002', 'DEMO_ONLY', 'Disabled', '2026-12-01 09:00:00'),
    ('A003', 'Wakako', '10000000003', 'DEMO_ONLY', 'Active', '2026-12-01 09:00:00'),
    ('A004', 'Mr. Hands', '10000000004', 'DEMO_ONLY', 'Active', '2026-12-01 09:00:00'),
    ('A005', 'Regina', '10000000005', 'DEMO_ONLY', 'Active', '2026-12-01 09:00:00');

INSERT INTO `system_admin` (admin_id, granted_at) VALUES
    ('A001', '2026-12-02 09:00:00'),
    ('A003', '2026-12-02 09:00:00');

INSERT INTO `approval` (approval_id, admin_id, book_id, demand_id, result, remarks, created_at) VALUES
    ('AP001', 'A001', 'B005', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP002', 'A003', NULL, 'D004', 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP003', 'A004', NULL, 'D006', 'Rejected', '请补充版本信息', '2026-12-17 12:00:00'),
    ('AP004', 'A005', 'B007', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP005', 'A001', 'B008', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP006', 'A003', 'B015', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP007', 'A004', 'B016', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP008', 'A005', 'B017', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP009', 'A001', 'B018', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP010', 'A003', 'B019', NULL, 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP011', 'A001', NULL, 'D010', 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP012', 'A004', NULL, 'D011', 'Approved', NULL, '2026-12-17 12:00:00'),
    ('AP013', 'A005', NULL, 'D012', 'Approved', NULL, '2026-12-17 12:00:00');

-- Daily totals computed from this demo's dates.
INSERT INTO `statistics` (statistics_id, admin_id, statistics_date, statistics_type, statistics_result, report_created_at) VALUES
    ('S001', 'A001', '2026-12-14', 'Donation', 6, '2026-12-18 11:00:00'),
    ('S002', 'A001', '2026-12-14', 'Demand', 0, '2026-12-18 11:00:00'),
    ('S003', 'A001', '2026-12-14', 'Exchange', 0, '2026-12-18 11:00:00'),
    ('S004', 'A003', '2026-12-16', 'Donation', 0, '2026-12-18 11:00:00'),
    ('S005', 'A003', '2026-12-16', 'Demand', 9, '2026-12-18 11:00:00'),
    ('S006', 'A003', '2026-12-16', 'Exchange', 0, '2026-12-18 11:00:00'),
    ('S007', 'A004', '2026-12-17', 'Donation', 5, '2026-12-18 11:00:00'),
    ('S008', 'A004', '2026-12-17', 'Demand', 3, '2026-12-18 11:00:00'),
    ('S009', 'A004', '2026-12-17', 'Exchange', 0, '2026-12-18 11:00:00');

COMMIT;
