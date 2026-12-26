USE campus_book_demo;

-- 核对演示库初始行数。新增业务记录后预期值会变化。
SELECT 'student' AS table_name, 14 AS expected_rows, COUNT(*) AS actual_rows FROM `student`
UNION ALL
SELECT 'donated_book' AS table_name, 43 AS expected_rows, COUNT(*) AS actual_rows FROM `donated_book`
UNION ALL
SELECT 'demand' AS table_name, 56 AS expected_rows, COUNT(*) AS actual_rows FROM `demand`
UNION ALL
SELECT 'matching' AS table_name, 30 AS expected_rows, COUNT(*) AS actual_rows FROM `matching`
UNION ALL
SELECT 'exchange' AS table_name, 5 AS expected_rows, COUNT(*) AS actual_rows FROM `exchange`
UNION ALL
SELECT 'admin' AS table_name, 5 AS expected_rows, COUNT(*) AS actual_rows FROM `admin`
UNION ALL
SELECT 'approval' AS table_name, 81 AS expected_rows, COUNT(*) AS actual_rows FROM `approval`
UNION ALL
SELECT 'statistics' AS table_name, 9 AS expected_rows, COUNT(*) AS actual_rows FROM `statistics`
UNION ALL
SELECT 'system_admin' AS table_name, 2 AS expected_rows, COUNT(*) AS actual_rows FROM `system_admin`;

-- 以下检查针对初始样本，正常时每项均为 0。
SELECT 'book_state' AS check_name, COUNT(*) AS violations
FROM donated_book b LEFT JOIN matching m ON b.book_id = m.book_id
WHERE (m.matching_id IS NULL) <> (COALESCE(b.status,'') NOT IN ('Matched','Exchanged'))
UNION ALL
SELECT 'demand_quantity', COUNT(*) FROM (
    SELECT d.demand_id, d.quantity, d.status, COUNT(m.matching_id) AS n
    FROM demand d LEFT JOIN matching m ON d.demand_id = m.demand_id
    GROUP BY d.demand_id, d.quantity, d.status
) x
WHERE n > quantity OR (status = 'Matched') <> (n = quantity)
   OR (status = 'PartiallyMatched') <> (n > 0 AND n < quantity)
UNION ALL
SELECT 'matching_details', COUNT(*) FROM matching m
JOIN donated_book b ON b.book_id = m.book_id JOIN demand d ON d.demand_id = m.demand_id
WHERE b.title <> d.title OR m.matched_at < d.created_at OR m.matched_at < b.donation_date
UNION ALL
SELECT 'missing_approval', COUNT(*) FROM matching m
WHERE NOT EXISTS (SELECT 1 FROM approval p WHERE p.book_id = m.book_id
                  AND p.result = 'Approved' AND p.created_at <= m.matched_at)
   OR NOT EXISTS (SELECT 1 FROM approval p WHERE p.demand_id = m.demand_id
                  AND p.result = 'Approved' AND p.created_at <= m.matched_at)
UNION ALL
SELECT 'handover', COUNT(*) FROM matching m
JOIN donated_book b ON b.book_id = m.book_id
LEFT JOIN `exchange` e ON e.matching_id = m.matching_id
WHERE e.created_at < m.matched_at OR e.completed_at < e.created_at
   OR (COALESCE(e.status,'') = 'Completed') <> (e.completed_at IS NOT NULL)
   OR (COALESCE(e.status,'') = 'Completed') <> (b.status = 'Exchanged')
UNION ALL
SELECT 'daily_reports', COUNT(*) FROM `statistics` r
WHERE r.statistics_result <> CASE r.statistics_type
    WHEN 'Donation' THEN (SELECT COUNT(*) FROM donated_book WHERE donation_date = r.statistics_date)
    WHEN 'Demand' THEN (SELECT COUNT(*) FROM demand WHERE DATE(created_at) = r.statistics_date)
    WHEN 'Exchange' THEN (SELECT COUNT(*) FROM `exchange`
                          WHERE status = 'Completed' AND DATE(completed_at) = r.statistics_date)
END;
