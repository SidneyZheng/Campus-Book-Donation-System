USE campus_book_demo;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW donation_details AS
SELECT b.book_id, b.title, b.subject, s.name AS donor_name, b.donation_date, b.status
FROM donated_book b
LEFT JOIN student s ON s.student_id = b.donor_id;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW matching_details AS
SELECT m.matching_id, b.title AS donated_title, d.title AS requested_title,
       COALESCE(b.donor_name, 'Anonymous') AS donor_name,
       s.name AS recipient_name, m.matched_at
FROM matching m
JOIN donation_details b ON b.book_id = m.book_id
JOIN demand d ON d.demand_id = m.demand_id
JOIN student s ON s.student_id = d.student_id;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW student_donation_stats AS
SELECT s.student_id, s.name, COUNT(b.book_id) AS donated, COUNT(m.matching_id) AS matched,
       COUNT(b.book_id) - COUNT(m.matching_id) AS unmatched
FROM student s
LEFT JOIN donated_book b ON b.donor_id = s.student_id
LEFT JOIN matching m ON m.book_id = b.book_id
GROUP BY s.student_id, s.name;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW student_book_stats AS
SELECT s.student_id, s.name, b.title, COUNT(b.book_id) AS donated
FROM student s
JOIN donated_book b ON b.donor_id = s.student_id
GROUP BY s.student_id, s.name, b.title;

CREATE OR REPLACE SQL SECURITY INVOKER VIEW demand_progress AS
SELECT d.demand_id, s.name, d.title, d.quantity, d.status,
       COUNT(m.matching_id) AS allocated, d.quantity - COUNT(m.matching_id) AS remaining
FROM demand d
JOIN student s ON s.student_id = d.student_id
LEFT JOIN matching m ON m.demand_id = d.demand_id
GROUP BY d.demand_id, s.name, d.title, d.quantity, d.status;

-- 实际缺书清单需排除已拒绝、取消和仍待审核的申请。
SELECT demand_id, name, title, quantity, allocated, remaining
FROM demand_progress
WHERE status IN ('Approved', 'PartiallyMatched') AND remaining > 0
ORDER BY remaining DESC, demand_id;
