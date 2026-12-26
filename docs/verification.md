# 演示库验证记录

[返回项目首页](../README.md)

在 Windows 上使用 MySQL 8.0.31 和独立空实例执行。验证日期为 2026-12-26。验证范围仅限随附脚本。

## 正向测试

建库前实例仅含系统库。执行 01 和 02 后，information_schema 中有 9 个主键、10 个外键、3 个额外唯一约束和 10 个 CHECK。中文书名、审核意见可正确读回。

| 表 | 行数 | 表 | 行数 | 表 | 行数 |
|---|---:|---|---:|---|---:|
| student | 14 | donated_book | 43 | demand | 56 |
| matching | 30 | exchange | 5 | admin | 5 |
| approval | 81 | statistics | 9 | system_admin | 2 |

共 245 行。查询 01 至 11 依次返回 3、14、49、30、25、5、5、14、36、5、0 行。D010 已分配两本，M006 尚未产生交接单，A002 审核量为零。

[04_verify.sql](../sql/04_verify.sql) 的六项检查均返回 0 条异常，覆盖书籍状态、需求数量与状态、书名与时间、匹配前的通过记录、交接状态与时间、日报快照。该脚本仅用于初始样本核对。审核检查只判断是否曾通过，未处理后续撤销。

## 视图、事务与索引

- [05_views.sql](../sql/05_views.sql) 的待配书清单与查询 09 逐行相同，共 36 行。D045 申请 2 本，已配 1 本。学生捐赠统计中，2023005 捐出 7 本，6 本已匹配、1 本未匹配。
- [06_transaction.sql](../sql/06_transaction.sql) 使用 B011 和 D001。正常路径的影响行数为 1、1、1，回滚后模拟状态冲突，影响行数为 1、1、0。再次回滚后查不到 M101，书籍和申请均为 Approved。这里用两次显式回滚验证数据恢复，没有自动异常处理。
- [07_explain.sql](../sql/07_explain.sql) 前两条查询均通过 idx_student_stats 做等值查找，估计检查 6 行。增加 title 后不再覆盖。忽略该索引时计划为全表扫描，估计检查 43 行。数据分布、版本和统计信息变化都可能改变执行计划。

## 约束测试

以下 11 次写入逐条在独立事务中测试，全部返回预期错误。仅在演示库复测，每次选一条语句，先执行 `START TRANSACTION;`，收到报错后执行 `ROLLBACK;`。不要在日常导入时运行本节。

| 测试 | 预期错误 | 检查内容 |
|---|---|---|
| T1–T3 | 1062 | 学号重复、实体书重复分配、同一匹配重复交接 |
| T4–T5 | 1452 | 无效需求、无效管理员 |
| T6–T7 | 3819 | 审核目标同时为空或同时存在 |
| T8–T10 | 3819 | 申请数量为零、负统计值、交接状态拼错 |
| T11 | 1048 | 申请数量为空 |

```sql
USE campus_book_demo;

-- T1   ERROR 1062
INSERT INTO student (student_id, name) VALUES ('2023001','Test');

-- T2   ERROR 1062
INSERT INTO matching (matching_id, book_id, demand_id) VALUES ('MX','B005','D001');

-- T3   ERROR 1062
INSERT INTO `exchange` (exchange_id, matching_id) VALUES ('EX','M001');

-- T4   ERROR 1452
INSERT INTO matching (matching_id, book_id, demand_id) VALUES ('MX','B001','D999');

-- T5   ERROR 1452
INSERT INTO system_admin (admin_id) VALUES ('A999');

-- T6   ERROR 3819
INSERT INTO approval (approval_id, admin_id, result) VALUES ('AX','A001','Approved');

-- T7   ERROR 3819
INSERT INTO approval (approval_id, admin_id, book_id, demand_id, result) VALUES ('AX','A001','B001','D001','Approved');

-- T8   ERROR 3819
UPDATE demand SET quantity = 0 WHERE demand_id = 'D001';

-- T9   ERROR 3819
UPDATE `statistics` SET statistics_result = -1 WHERE statistics_id = 'S001';

-- T10   ERROR 3819
UPDATE `exchange` SET status = 'Compeleted' WHERE exchange_id = 'E001';

-- T11   ERROR 1048
UPDATE demand SET quantity = NULL WHERE demand_id = 'D001';
```

## 数据来源与调整

根据课程练习、追加数据脚本和验收查询重建。演示数据使用化名、模拟联系方式和固定时间。B010、B011、B012 没有对应匹配，统一设为 Approved。B015 至 B019 按已有匹配设为 Matched。调整审核样本以覆盖所有已匹配对象，日报按演示日期重新计算。脚本统一采用小写字段 student_id、statistics_date，并允许统计结果为零。

演示库用于复现业务案例。未导出个人数据库，也未验证原库中每行数据或每条约束。
