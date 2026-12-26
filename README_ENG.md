# Campus Book Donation System · MySQL Database Design

[简体中文](README.md) · **English**

A student can request several copies of a textbook, but each donated copy can go to only one request. This project uses unique constraints to prevent double allocation, a view to track outstanding requests, and a transaction experiment to show how to undo a partially completed match.

**MySQL 8.0.31 · InnoDB** · 9 tables · 5 views · 11 queries · 245 sample rows

[Database Design](sql/01_schema.sql) · [Business Queries](sql/03_queries.sql) · [Views](sql/05_views.sql) · [Transactions](sql/06_transaction.sql) · [Indexes and EXPLAIN](sql/07_explain.sql) · [Test Results](docs/verification.md)

## Database design · How can one request receive several copies?

The three tables in blue model allocation. Each row in `donated_book` represents a physical copy. The `demand` table stores the requested quantity, and each row in `matching` assigns one copy to one request.

- **A request can be filled in stages.** Multiple matches may share a `demand_id`. A unique constraint on `matching.book_id` prevents assigning the same copy twice.
- **Each copy can be handed over separately.** A unique constraint on `exchange.matching_id` allows at most one handover record per match.

[![Nine tables and ten foreign keys. Arrows point from foreign keys to the tables they reference. Blue headers mark the three tables involved in allocation.](docs/schema-overview-en.svg)](docs/schema-overview-en.svg)

A `CHECK` constraint on `approval` requires each review to reference exactly one donated copy or one request. MySQL rejects rows with both references set or both missing.

[Full diagram with column types](docs/campus-book-erd.svg) · [Business rules (Chinese)](docs/database-design.md)

## Views · Why would a request for two copies show up as four?

Request `D010` asks for two copies of *Java Programming*. The system assigns copies `B015` and `B016`. Joining the request to its matches produces two rows, each carrying the original quantity of 2. Applying `SUM(d.quantity)` would count that quantity twice.

The [allocation progress view](sql/05_views.sql) groups by request and keeps the original quantity. A `LEFT JOIN` preserves requests with no matches, and `COUNT(m.matching_id)` counts only non-null match IDs.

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

Three sample requests show full, partial and zero allocation. Book titles are translated here for readability.

| Request | Book title | Requested | Allocated | Remaining |
|---|---|---:|---:|---:|
| D010 | Java Programming | 2 | 2 | 0 |
| D045 | English Reading | 2 | 1 | 1 |
| D022 | Optics | 1 | 0 | 1 |

**Allocation and handover are separate steps.** Both copies for `D010` have been allocated, but handovers `E002` and `E003` are still `Pending`.

## Transactions · What happens when the final update affects zero rows?

Assigning copy `B011` to request `D001` requires writes to three tables. The [transaction script](sql/06_transaction.sql) calls `ROW_COUNT()` after each write and compares two runs.

The second run simulates a stale assumption about the request. The final `UPDATE` requires the status to be `PartiallyMatched`, while the stored value is `Approved`. The statement succeeds but updates zero rows. The earlier insert and update are still part of the open transaction.

![The three writes affect 1, 1 and 1 rows in the first run, then 1, 1 and 0 rows in the second. Both runs explicitly roll back.](docs/matching-rollback-en.svg)

> **After rollback**, match `M101` is absent. Copy `B011` and request `D001` both have status `Approved`.
>
> Both runs explicitly execute `ROLLBACK` to keep the experiment repeatable. The script has no automatic error handler.

## Indexes and EXPLAIN · Why does only one query need a row lookup?

The [EXPLAIN experiment](sql/07_explain.sql) keeps the filter `donor_id = '2023005' AND status = 'Matched'` fixed and tests which columns the composite index `idx_student_stats (donor_id, status)` can supply.

| Query | type | key | rows | Extra |
|---|---|---|---:|---|
| Select `book_id`, `donor_id` and `status` | ref | idx_student_stats | 6 | Using index |
| Also select `title` | ref | idx_student_stats | 6 | NULL |
| Select the original columns with `IGNORE INDEX` | ALL | NULL | 43 | Using where |

The first two plans both use the composite index and estimate six rows. InnoDB stores the primary key, `book_id`, in the secondary index. This covers the first query. The second query uses the primary key to fetch `title` from the clustered index.

The optimizer estimates `rows` from table statistics. Plans can change with data size and distribution. These estimates alone cannot establish a speedup.

## Tests and reproduction

On a clean sample database, [six consistency checks](sql/04_verify.sql) found no violations and [all 11 invalid writes](docs/verification.md) produced the expected errors. Assigning the same copy twice triggered `1062`. A review referencing both a book and a request triggered `3819`.

Run [01 Create schema](sql/01_schema.sql) and [02 Load sample data](sql/02_seed.sql) in order on a fresh test instance. Run [05 Create views](sql/05_views.sql) before querying `demand_progress`.

<details>
<summary>Run in MySQL Workbench or the command-line client</summary>

Use MySQL 8.0.16 or a later 8.0 release with permission to create databases, tables and views. Clone or download the repository, open a new connection and confirm that `campus_book_demo` does not already exist. The scripts never drop an existing database.

In Workbench, run each file in full in the order below. For the command line, start `mysql --default-character-set=utf8mb4 -u YOUR_USER -p` from the repository root and enter each command separately. Stop on error. If the import or transaction experiment is interrupted, run `ROLLBACK;` in the same session.

| Script | Command | Purpose |
|---|---|---|
| [01](sql/01_schema.sql) | `SOURCE sql/01_schema.sql` | Create the database, tables and indexes once |
| [02](sql/02_seed.sql) | `SOURCE sql/02_seed.sql` | Load sample data once |
| [03](sql/03_queries.sql) | `SOURCE sql/03_queries.sql` | Run 11 business queries |
| [04](sql/04_verify.sql) | `SOURCE sql/04_verify.sql` | Check row counts and six consistency rules |
| [05](sql/05_views.sql) | `SOURCE sql/05_views.sql` | Create five views and list outstanding requests |
| [06](sql/06_transaction.sql) | `SOURCE sql/06_transaction.sql` | Compare both write paths and roll back each run |
| [07](sql/07_explain.sql) | `SOURCE sql/07_explain.sql` | Compare three query plans |

</details>

<details>
<summary>Scope and next steps</summary>

This repository covers the database layer. Sample records use pseudonyms and simulated contact details. `DEMO_ONLY` is a password placeholder. The transaction demo rolls back at fixed points. An application would need to check affected row counts, handle errors and decide whether to commit or roll back.

Planned work includes a Java and Spring Boot API to prevent concurrent allocations from exceeding the requested quantity, release books after cancelled handovers and preserve allocation history.

</details>
