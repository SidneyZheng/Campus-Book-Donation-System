# 校园旧书公益系统

学生可以捐出闲置教材，也可以一次申请多本书。管理员审核申请，逐本分配，再按匹配记录安排线下交接。这个 MySQL 项目用一组可复现的样本，展示如何追踪每本书的去向和每条申请的进度。

[九表关系图](docs/campus-book-erd.svg) · [设计与业务规则](docs/database-design.md) · [业务查询](sql/03_queries.sql) · [验证记录](docs/verification.md)

| 数据库 | 业务数据 | 查询与视图 | 验证 |
|---|---|---|---|
| MySQL 8.0.31 · InnoDB | 9 张表，245 条演示记录 | 11 条查询，5 个视图 | 6 项一致性检查，11 项约束测试 |

## 同一条申请，如何分批配书？

`demand` 记录申请，`donated_book` 为每本实体书分配独立编号。`matching` 每行关联一条申请和一本书。每次匹配可以单独生成交接单，因此管理员可以先交付已到的书。

[配书进度视图](sql/05_views.sql) 按申请编号汇总。读结果时，先看这三列。

| 字段 | 含义 | 计算方式 |
|---|---|---|
| `quantity` | 原始申请本数 | 取申请单上的数量 |
| `allocated` | 已分配本数 | 每条匹配对应一本书，统计非空匹配编号 |
| `remaining` | 尚缺本数 | 原始申请本数减去已分配本数 |

### Sam 的两条申请

```sql
SELECT demand_id, title, quantity, allocated, remaining
FROM demand_progress
WHERE demand_id IN ('D010', 'D045')
ORDER BY demand_id;
```

| demand_id | title | quantity | allocated | remaining |
|---|---|---:|---:|---:|
| D010 | Java程序设计 | 2 | 2 | 0 |
| D045 | 英语阅读 | 2 | 1 | 1 |

管理员下一轮只需为 Sam 补一本《英语阅读》。如果要核对已经分出的两本《Java程序设计》，可以沿着匹配编号找到各自的交接单。

| demand_id | book_id | matching_id | exchange_id | status |
|---|---|---|---|---|
| D010 | B015 | M002 | E002 | Pending |
| D010 | B016 | M003 | E003 | Pending |

**配齐和交接是两个独立进度。** D010 已经配齐，两张交接单仍待处理。连接明细后，申请数量 2 会出现两次，直接累加就会误报为 4 本。[查询 03](sql/03_queries.sql) 保留原始数量，并用 `COUNT(m.matching_id)` 统计分配本数。

## 数据库如何处理异常？

| 场景 | 处理方式 |
|---|---|
| 两条申请想分配同一本实体书 | `matching.book_id` 有唯一约束，重复分配会触发错误 1062 |
| 一次审核同时关联书籍和申请 | `CHECK` 要求两种审核对象恰好选一个 |
| 匹配已写入，申请状态更新却影响 0 行 | [事务演示](sql/06_transaction.sql) 逐步检查影响行数，显式回滚后核对三张表 |
| 捐赠者信息缺失 | [待交接查询](sql/03_queries.sql) 保留交接单，捐赠者显示为 `Anonymous` |

## 查询计划对比

[执行计划实验](sql/07_explain.sql) 固定捐赠者和书籍状态，比较联合索引 `(donor_id, status)` 对查询的影响。以下是演示库的实测计划，`rows` 是估计值，不能直接换算为提速比例。

| 查询 | key | rows | Extra |
|---|---|---:|---|
| 只取书籍编号、捐赠者学号和状态 | idx_student_stats | 6 | Using index |
| 增加书名 | idx_student_stats | 6 | NULL |
| 第一条查询临时忽略该索引 | NULL | 43 | Using where |

前两条查询定位相同的记录。书籍编号是主键，可以直接从二级索引读取。书名没有包含在该索引中，第二条查询需要回表。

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
| [05](sql/05_views.sql) | `SOURCE sql/05_views.sql` | 创建 5 个视图，运行首页示例前先执行本步 |
| [06](sql/06_transaction.sql) | `SOURCE sql/06_transaction.sql` | 验证正常写入和状态冲突，两轮均回滚 |
| [07](sql/07_explain.sql) | `SOURCE sql/07_explain.sql` | 对比 3 组执行计划 |

</details>

<details>
<summary>项目范围与后续规划</summary>

当前版本覆盖数据库层。演示数据采用化名和模拟联系方式，`DEMO_ONLY` 是密码占位符。事务示例按固定步骤回滚，实际业务仍需要后端检查受影响行数、处理错误并决定提交或回滚。

后续计划用 Java 与 Spring Boot 实现业务接口，优先处理并发配书超量、取消交接后的书籍释放和历史追踪。

</details>
