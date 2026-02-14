# DataGrip 运行指南（MySQL 8.0）

## 1. 准备

1. 打开 DataGrip，创建 MySQL 8.0 数据源。
2. 确认连接可用（Test Connection）。
3. 建议关闭自动提交以外的复杂事务设置，保持默认即可。

## 2. 执行顺序

按以下顺序执行脚本（每个脚本执行成功后再执行下一个）：

1. `/Users/liujingwuerjiao/Documents/New project 3/datagrip_lab/sql/01_schema.sql`
2. `/Users/liujingwuerjiao/Documents/New project 3/datagrip_lab/sql/02_seed_data.sql`
3. `/Users/liujingwuerjiao/Documents/New project 3/datagrip_lab/sql/03_business_logic.sql`
4. `/Users/liujingwuerjiao/Documents/New project 3/datagrip_lab/sql/04_reports.sql`
5. `/Users/liujingwuerjiao/Documents/New project 3/datagrip_lab/sql/05_validation_tests.sql`

## 3. 预期关键结果

执行完 `03_business_logic.sql` 后，关键规模应为：

- `student = 300`
- `teacher = 40`
- `course = 80`
- `section = 240`
- `enrollment = 5000`

执行完 `05_validation_tests.sql` 后，会输出 `validation_results`，期望核心测试均为 `PASS`。

## 4. 图表生成（DataGrip）

运行 `04_reports.sql` 后，对任意报表结果网格进行如下操作：

1. 在结果面板切换到 `Chart`。
2. 选择图表类型：
   - 院系维度：`Bar`
   - 学期趋势：`Line`
   - 课程通过率 Top：`Bar`
   - 教师负载 Top：`Bar`
   - GPA Top：`Bar`
3. 将 `x_axis` 设为类别轴，`value` 设为数值轴，`series` 设为系列分组。

## 5. ER 图

ER 图源文件：

- `/Users/liujingwuerjiao/Documents/New project 3/datagrip_lab/docs/er_diagram.mmd`

可用 Mermaid 插件或在线 Mermaid 渲染器打开该文件导出图片，用于实验报告提交。

## 6. 常见问题

1. `SCORE_OUT_OF_RANGE`：说明触发器或检查约束生效，属于预期保护。
2. `SECTION_CAPACITY_EXCEEDED`：说明容量触发器生效，属于预期保护。
3. 重复执行 `03_business_logic.sql`：会重建并重灌业务数据（字典表不变），用于重复实验。

