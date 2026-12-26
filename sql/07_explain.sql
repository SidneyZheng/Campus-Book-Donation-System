USE campus_book_demo;
SHOW INDEX FROM donated_book;

-- 同一组筛选条件，仅改变返回的列。比较 key、rows 和 Extra。
EXPLAIN SELECT book_id, donor_id, status
FROM donated_book
WHERE donor_id = '2023005' AND status = 'Matched';

EXPLAIN SELECT book_id, donor_id, status, title
FROM donated_book
WHERE donor_id = '2023005' AND status = 'Matched';

-- 对照组。只在这条查询中忽略索引，不修改表结构。
EXPLAIN SELECT book_id, donor_id, status
FROM donated_book IGNORE INDEX (idx_student_stats)
WHERE donor_id = '2023005' AND status = 'Matched';
