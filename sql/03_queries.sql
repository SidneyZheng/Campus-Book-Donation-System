USE campus_book_demo;

-- 01 待审核捐赠。匿名记录也应显示。
SELECT b.book_id, b.title, b.donation_date, COALESCE(s.name, '匿名') AS donor
FROM book b
LEFT JOIN student s ON s.student_id = b.donor_id
WHERE b.status = 'Pending'
ORDER BY b.donation_date, b.book_id;

-- 02 按学生统计捐赠，保留零捐赠学生。
SELECT s.student_id, s.name, COUNT(b.book_id) AS donated
FROM student s
LEFT JOIN book b ON b.donor_id = s.student_id
GROUP BY s.student_id, s.name
ORDER BY donated DESC, s.student_id;

-- 03 需求进度。每行对应一条需求，申请两本且已匹配两本时仍只有一行。
SELECT s.name, d.demand_id, d.title, d.quantity,
       COUNT(m.matching_id) AS allocated, d.quantity - COUNT(m.matching_id) AS remaining
FROM student s
JOIN demand d ON d.student_id = s.student_id
LEFT JOIN matching m ON m.demand_id = d.demand_id
WHERE d.status IN ('Approved', 'PartiallyMatched', 'Matched')
GROUP BY s.student_id, s.name, d.demand_id, d.title, d.quantity
ORDER BY d.demand_id;

-- 04 逐本列出分配结果。D010 的两本书对应两行。
SELECT m.matching_id, d.demand_id, s.name AS recipient, b.book_id, b.title
FROM student s
JOIN demand d ON d.student_id = s.student_id
JOIN matching m ON m.demand_id = d.demand_id
JOIN book b ON b.book_id = m.book_id
ORDER BY m.matching_id;

-- 05 已匹配但尚未创建交接单。
SELECT m.matching_id, m.book_id, m.demand_id, m.matched_at
FROM matching m
WHERE NOT EXISTS (
    SELECT 1 FROM `exchange` e WHERE e.matching_id = m.matching_id
)
ORDER BY m.matched_at, m.matching_id;

-- 06 交接名单。同一张学生表分别代表捐书人和求书人。
SELECT e.exchange_id, b.title, COALESCE(donor.name, '匿名') AS donor,
       recipient.name AS recipient, e.created_at
FROM `exchange` e
JOIN matching m ON m.matching_id = e.matching_id
JOIN book b ON b.book_id = m.book_id
JOIN demand d ON d.demand_id = m.demand_id
JOIN student recipient ON recipient.student_id = d.student_id
LEFT JOIN student donor ON donor.student_id = b.donor_id
WHERE e.status = 'Pending'
ORDER BY e.created_at, e.exchange_id;

-- 07 管理员审核量，包含尚无审核记录的账号。
SELECT a.admin_id, a.name, COUNT(p.approval_id) AS reviews,
       SUM(CASE WHEN p.result = 'Rejected' THEN 1 ELSE 0 END) AS rejected
FROM admin a
LEFT JOIN approval p ON p.admin_id = a.admin_id
GROUP BY a.admin_id, a.name
ORDER BY reviews DESC, a.admin_id;
