-- 仅在演示库的新连接中完整执行。两种场景都回滚，便于反复验证。
USE campus_book_demo;
SET @book_id = 'B011', @demand_id = 'D001', @matching_id = 'M101';

-- A. 两条记录均已通过审核，D001 需要一本《数据库原理》。
START TRANSACTION;
INSERT INTO matching (matching_id, book_id, demand_id)
VALUES (@matching_id, @book_id, @demand_id);
SELECT ROW_COUNT() AS inserted;

UPDATE donated_book SET status = 'Matched'
WHERE book_id = @book_id AND status = 'Approved';
SELECT ROW_COUNT() AS book_changed;

UPDATE demand SET status = 'Matched'
WHERE demand_id = @demand_id AND status = 'Approved' AND quantity = 1;
SELECT ROW_COUNT() AS demand_changed;

SELECT m.matching_id, b.status AS book_status, d.status AS demand_status
FROM matching m
JOIN donated_book b ON b.book_id = m.book_id
JOIN demand d ON d.demand_id = m.demand_id
WHERE m.matching_id = @matching_id;
-- 主动撤销本轮演示，恢复现场后再模拟失败。
ROLLBACK;

-- B. 模拟请求中的预期状态已过时。最后一次 UPDATE 影响 0 行，SQL 本身仍合法。
START TRANSACTION;
INSERT INTO matching (matching_id, book_id, demand_id)
VALUES (@matching_id, @book_id, @demand_id);
SELECT ROW_COUNT() AS inserted;

UPDATE donated_book SET status = 'Matched'
WHERE book_id = @book_id AND status = 'Approved';
SELECT ROW_COUNT() AS book_changed;

UPDATE demand SET status = 'Matched'
WHERE demand_id = @demand_id AND status = 'PartiallyMatched';
SELECT ROW_COUNT() AS demand_changed;
ROLLBACK;

-- 预期为 0、Approved、Approved。
SELECT (SELECT COUNT(*) FROM matching WHERE matching_id = @matching_id) AS matches_left,
       (SELECT status FROM donated_book WHERE book_id = @book_id) AS book_status,
       (SELECT status FROM demand WHERE demand_id = @demand_id) AS demand_status;
