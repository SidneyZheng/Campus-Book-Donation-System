# 表关系与业务规则

[返回项目首页](../README.md)

## 关系图

从左向右读，圆圈表示可以没有对应记录，竖线表示一，分叉表示多。两条通向 approval 的关系分别可选，联合约束要求每次审核恰好关联其中一个对象。

```mermaid
erDiagram
    student o|--o{ book : "捐赠"
    student ||--o{ demand : "提交"
    book ||--o| matching : "分配"
    demand ||--o{ matching : "获得"
    matching ||--o| exchange : "交接"
    admin ||--o| system_admin : "授权"
    admin ||--o{ approval : "审核"
    book o|--o{ approval : "书籍审核"
    demand o|--o{ approval : "需求审核"
    admin ||--o{ statistics : "生成报表"
```

## 每行数据代表什么

| 表 | 一条记录 | 主要约束 |
|---|---|---|
| student | 一名学生 | student_id 唯一，姓名可以相同 |
| book | 一本实体书 | donor_id 允许为空，支持匿名捐赠 |
| demand | 一次求书申请 | student_id 必填，quantity 为正整数，默认 1 |
| matching | 一次实体书分配 | book_id 唯一，demand_id 可重复 |
| exchange | 一张交接单 | matching_id 唯一，默认 Pending |
| admin | 一个管理员账号 | 手机号唯一，离职可设为 Disabled |
| system_admin | 一条系统管理权限记录 | admin_id 同时充当主键和外键 |
| approval | 一次审核决定 | book_id、demand_id 恰好一项非空，可保留多次审核 |
| statistics | 一个指标在某一天的快照 | 数值非负，统计日与报表生成时间分开 |

## 分配与交接

查询需求数量时，先确定要统计的是申请单数还是实体书数。D010 的 quantity 是 2，连接两条匹配后如果直接累加 quantity 会算出 4。查询 03 按需求分组，保留原数量，再计数匹配编号。

每条交接单只存 matching_id。沿着 matching → book 找捐书人，沿着 matching → demand 找求书人。匿名捐赠没有对应学生，所以查询 06 对捐赠者使用左连接。

## 业务边界

- 外键保证关联对象存在。匹配前还需确认审核结果、可分配数量和库存状态。校验脚本检查初始样本，不拦截后来的并发写入。
- 唯一约束会阻止同一本书重复分配。交接取消后，原匹配仍占用该书。若要重新分配且保留历史，需要再设计取消和释放流程。
- 书籍状态暂未包含 Rejected。审核表可记录拒绝决定，示例中的拒绝对象为求书需求。审核记录仅覆盖部分历史。
- 日报按自然日统计捐赠本数、发布的需求单数、完成的交接单数。后两项分别使用 created_at 和 completed_at，未完成的交接不计入成功数。
- 后续应将写入匹配、更新书籍和更新需求放进同一事务。当前演示库直接载入业务快照。
