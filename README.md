# 校园旧书公益系统 · MySQL 数据库设计

**简体中文** · [English](README_ENG.md)

学生一次可以申请多本教材，每本实体书只能分配一次。这个项目用唯一约束防止重复分配，用视图跟踪每条申请的配书进度，并通过事务实验验证部分写入后如何恢复数据。

**MySQL 8.0.31 · InnoDB**　｜　9 张表　｜　5 个视图　｜　11 条业务查询　｜　245 条演示数据

[数据库设计](sql/01_schema.sql) · [业务查询](sql/03_queries.sql) · [视图设计](sql/05_views.sql) · [事务管理](sql/06_transaction.sql) · [索引与 EXPLAIN](sql/07_explain.sql) · [测试验证](docs/verification.md)

## 数据库设计｜一条申请如何匹配多本书？

从图中蓝色的三张表看起。`donated_book` 为每本实体书分配独立编号，`demand` 记录申请数量，`matching` 每行把一本书分给一条申请。

- **同一申请可以分批配书。** `matching.demand_id` 允许重复，`matching.book_id` 有唯一约束。
- **每本书可以单独交接。** `exchange.matching_id` 有唯一约束，确保每次匹配最多生成一张交接单。

[![九张表及十个外键，箭头从外键指向被引用的表，蓝色表头标出配书涉及的三张表](docs/schema-overview.svg)](docs/schema-overview.svg)

审核表 `approval` 用 `CHECK` 约束要求每次审核恰好关联一本书或一条申请。两个外键同时为空或同时有值时，数据库都会拒绝写入。

[查看含字段类型的完整关系图](docs/campus-book-erd.svg) · [表关系与业务规则](docs/database-design.md)

## 视图设计｜申请 2 本，为什么汇总后会变成 4 本？

申请 `D010` 需要 2 本《Java程序设计》，分别匹配了 `B015` 和 `B016`。连接匹配明细后，申请数量 2 会出现两次，直接用 `SUM(d.quantity)` 就会得到 4。

[配书进度视图](sql/05_views.sql) 按申请分组，保留原始数量。用 `LEFT JOIN` 保留尚未匹配的申请，再用 `COUNT(m.matching_id)` 统计非空匹配编号。

```sql
CREATE OR REPLACE SQL SECURITY INVOKER VIEW demand_progress AS
SELECT d.demand_id, s.name, d.title, d.quantity, d.status,
       COUNT(m.matching_id) AS allocated,
       d.quantity - COUNT(m.matching_id) AS remaining
FROM demand d
JOIN student s ON s.student_id = d.student_id
LEFT JOIN matching m ON m.demand_id = d.demand_id
GROUP BY d.demand_id, s.name, d.title, d.quantity, d.status;
```

从视图中选取三条申请，可以同时看到已配齐、部分分配和未分配的情况。

| 申请编号 | 书名 | 申请量 quantity | 已分配 allocated | 待分配 remaining |
|---|---|---:|---:|---:|
| D010 | Java程序设计 | 2 | 2 | 0 |
| D045 | 英语阅读 | 2 | 1 | 1 |
| D022 | 光学 | 1 | 0 | 1 |

**配齐和交接是两个独立进度。** `D010` 的两本书都已分配，两张交接单 `E002`、`E003` 仍为 `Pending`。

## 事务管理｜最后一步更新 0 行，前两步怎么办？

为申请 `D001` 分配书籍 `B011` 需要写入三张表。[事务脚本](sql/06_transaction.sql) 在每次写入后调用 `ROW_COUNT()`，对比两轮操作。

第二轮模拟申请状态与预期不符。最后一条 `UPDATE` 要求申请状态为 `PartiallyMatched`，实际状态为 `Approved`。语句执行成功，影响了 0 行，之前的插入和更新仍留在事务中。

![插入匹配、更新书籍、更新申请。正常路径分别影响 1、1、1 行，状态冲突时分别影响 1、1、0 行。两轮都显式回滚。](docs/matching-rollback.svg)

> **回滚后核对三张表。** 匹配记录 `M101` 不存在，书籍 `B011` 和申请 `D001` 均为 `Approved`。
>
> 两轮实验都显式执行 `ROLLBACK`，方便重复验证。脚本未实现自动异常处理。

## 索引与 EXPLAIN｜同样预计检查 6 行，为什么只有一次需要回表？

固定查询条件 `donor_id = '2023005' AND status = 'Matched'`，用 [EXPLAIN](sql/07_explain.sql) 对比联合索引 `idx_student_stats (donor_id, status)` 的覆盖范围。

| 查询 | type | key | rows | Extra |
|---|---|---|---:|---|
| 仅返回 `book_id`、`donor_id`、`status` | ref | idx_student_stats | 6 | Using index |
| 额外返回书名 `title` | ref | idx_student_stats | 6 | NULL |
| 返回第一组的列，临时忽略联合索引 | ALL | NULL | 43 | Using where |

前两组都使用了联合索引。InnoDB 的二级索引包含主键 `book_id`，第一组可以直接从索引取齐所需列。第二组还要按主键回表读取 `title`。

`rows` 是优化器估计要检查的行数。样本规模和数据分布会影响执行计划，仅凭这组数字无法推算提速比例。

## 测试验证与复现

在独立演示库中，[6 项一致性检查](sql/04_verify.sql) 均未发现异常，[11 个无效写入用例](docs/verification.md) 均返回预期错误。重复分配同一本书触发 `1062`，审核记录同时关联书籍和申请触发 `3819`。

在空白测试实例上依次执行 [01 建表](sql/01_schema.sql)、[02 导入样本](sql/02_seed.sql)，再按需运行查询与实验。复现配书进度表前，先执行 [05 创建视图](sql/05_views.sql)。

<details>
<summary>在 MySQL Workbench 或命令行中运行</summary>

准备 MySQL 8.0.16 及以上的 8.0 版本和可创建数据库、表、视图的账号。下载并解压仓库或克隆到本地。在空白测试环境中使用新连接，确保不存在同名库 `campus_book_demo`。脚本不会自动删除旧库。

Workbench 中按顺序完整执行每个文件。命令行可在仓库根目录启动 `mysql --default-character-set=utf8mb4 -u YOUR_USER -p`，逐条输入下表命令。遇错请停止，若导入或事务演示中断，在同一连接执行 `ROLLBACK;`。

| 脚本 | 命令 | 用途 |
|---|---|---|
| [01](sql/01_schema.sql) | `SOURCE sql/01_schema.sql` | 创建数据库、表和索引，仅执行一次 |
| [02](sql/02_seed.sql) | `SOURCE sql/02_seed.sql` | 导入样本，仅执行一次 |
| [03](sql/03_queries.sql) | `SOURCE sql/03_queries.sql` | 运行 11 条业务查询 |
| [04](sql/04_verify.sql) | `SOURCE sql/04_verify.sql` | 核对行数及 6 项一致性检查 |
| [05](sql/05_views.sql) | `SOURCE sql/05_views.sql` | 创建 5 个视图，查询待配书清单 |
| [06](sql/06_transaction.sql) | `SOURCE sql/06_transaction.sql` | 验证正常写入和状态冲突，两轮均回滚 |
| [07](sql/07_explain.sql) | `SOURCE sql/07_explain.sql` | 对比 3 组执行计划 |

</details>

<details>
<summary>项目范围与后续规划</summary>

当前版本覆盖数据库层。演示数据采用化名和模拟联系方式，`DEMO_ONLY` 是密码占位符。事务示例按固定步骤回滚，实际业务仍需要后端检查受影响行数、处理错误并决定提交或回滚。

后续计划用 Java 与 Spring Boot 实现业务接口，优先处理并发配书超量、取消交接后的书籍释放和历史追踪。

</details>
