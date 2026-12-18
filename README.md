# 校园旧书公益系统 · Campus Book Donation

用 MySQL 记录一本旧书从捐赠、审核、分配到交接的过程。一条求书需求可以申请多本书，每本实体书都有独立编号。

**MySQL 8.0.31 实测** · 9 张表 · 85 条演示记录 · 7 个业务查询

## 先看一个例子

Sam 申请了两本《Java程序设计》。查看需求进度时，管理员只需要看到一行。

| 需求 | 申请人 | 申请本数 | 已分配 | 尚缺 |
|---|---|---:|---:|---:|
| D010 | Sam | 2 | 2 | 0 |

安排交接时，需要区分两本实体书。运行查询 04 和 06 可以逐本追溯。

| 匹配 | 实体书 | 捐赠人 | 交接单 | 状态 |
|---|---|---|---|---|
| M002 | B015 | Lucyna Kushinada | E002 | Pending |
| M003 | B016 | David Martinez | E003 | Pending |

D010 已经配齐，两本书仍在等待交接。另一个例子是 M006，它已经分配到 B019，还没有交接单。查询 05 专门找出这种遗漏。

## 在 MySQL Workbench 中运行

准备 MySQL 8.0.16 或更高的 8.0 版本、建库权限和一个未使用的库名 `campus_book_demo`。文件使用 UTF-8。建议在本地测试实例运行。

按顺序分别打开以下文件，每个文件单独执行。前两个脚本仅在新库初始化时执行一次。如果同名库已存在或任一步报错，请停止后续脚本，检查连接与报错位置。脚本不删除已有数据库。

| 顺序 | 文件 | 结果 |
|---|---|---|
| 1 | [01_schema.sql](sql/01_schema.sql) | 创建演示库、九张表及约束 |
| 2 | [02_seed.sql](sql/02_seed.sql) | 在一个事务中导入演示数据。若执行中断，在原会话执行 `ROLLBACK` |
| 3 | [03_queries.sql](sql/03_queries.sql) | 查看审核队列、捐赠量、配书进度、匹配明细、交接遗漏、交接名单和审核量 |
| 4 | [04_verify.sql](sql/04_verify.sql) | 核对表行数和六项业务规则。初始数据的 violations 应全部为 0 |

命令行用户也可以在项目根目录打开终端，运行 `mysql --default-character-set=utf8mb4 -u YOUR_USER -p`，随后在 MySQL 客户端逐条执行以下命令。

```sql
SOURCE sql/01_schema.sql
SOURCE sql/02_seed.sql
SOURCE sql/03_queries.sql
SOURCE sql/04_verify.sql
```

## 项目范围

本仓库提供数据库结构、样本、查询和验证记录。实际登录、自动配书、并发控制和状态联动仍待开发。管理员手机号是模拟编号，`DEMO_ONLY` 是无登录功能的占位值。

[表关系与业务规则](docs/database-design.md) · [验证记录与复测方法](docs/verification.md)
