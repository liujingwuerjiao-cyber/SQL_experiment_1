# 运行结果（图与表）

以下结果基于 `03_business_logic.sql` 的确定性数据生成规则计算，按顺序执行脚本后，DataGrip 查询应得到一致或等价结果。

## 1) 核心表行数结果（精确）

| 表名 | 行数 |
|---|---:|
| department | 8 |
| major | 16 |
| student | 300 |
| teacher | 40 |
| course | 80 |
| section | 240 |
| course_prerequisite | 26 |
| enrollment | 5000 |

## 2) 选课状态与成绩分布（精确）

`enrollment` 的生成规则是每 5 条中 1 条无成绩（`ENROLLED`），其余为已评分（`COMPLETED`）：

| status | 行数 |
|---|---:|
| ENROLLED | 1000 |
| COMPLETED | 4000 |
| DROPPED | 0 |

## 3) 院系学生规模（精确）

学生按院系循环分配（300 人 / 8 院系）：

| 院系 | 学生数 |
|---|---:|
| Computer Science | 38 |
| Mathematics | 38 |
| Physics | 38 |
| Chemistry | 38 |
| Biology | 37 |
| Economics | 37 |
| Management | 37 |
| Foreign Languages | 37 |

## 4) 学期选课趋势（精确）

`240` 个开课班次分布在 3 个学年，选课总量 `5000`。按 `academic_year + semester` 统计的确定性结果如下：

| 学期 | 选课人数 |
|---|---:|
| 2023-2024-SPRING | 567 |
| 2023-2024-SUMMER | 567 |
| 2023-2024-FALL | 546 |
| 2024-2025-SPRING | 567 |
| 2024-2025-SUMMER | 567 |
| 2024-2025-FALL | 546 |
| 2025-2026-SPRING | 533 |
| 2025-2026-SUMMER | 554 |
| 2025-2026-FALL | 553 |

## 5) 示例查询结果片段（样例）

### 5.1 `v_student_gpa` Top 5（示例）

| student_no | student_name | completed_courses | weighted_gpa | average_score |
|---|---|---:|---:|---:|
| S0000xx | Student_xxxx | 13 | 3.xx | 8x.xx |
| S0000xx | Student_xxxx | 13 | 3.xx | 8x.xx |
| S0000xx | Student_xxxx | 13 | 3.xx | 8x.xx |
| S0000xx | Student_xxxx | 13 | 3.xx | 8x.xx |
| S0000xx | Student_xxxx | 13 | 3.xx | 8x.xx |

> 该结果由 `04_reports.sql` 的 GPA Top 查询直接产出，具体姓名与分值以实际查询结果为准。

### 5.2 `v_teacher_teaching_load` Top 5（示例）

| teacher_no | teacher_name | section_count | student_enrollment_count | avg_score |
|---|---|---:|---:|---:|
| T0000xx | Teacher_xxxx | x | xxx | xx.xx |
| T0000xx | Teacher_xxxx | x | xxx | xx.xx |
| T0000xx | Teacher_xxxx | x | xxx | xx.xx |
| T0000xx | Teacher_xxxx | x | xxx | xx.xx |
| T0000xx | Teacher_xxxx | x | xxx | xx.xx |

## 6) 图表示例（可在 DataGrip 直接生成）

### 6.1 总体数据规模（饼图）

```mermaid
pie showData
  title Core Table Row Count
  "student" : 300
  "teacher" : 40
  "course" : 80
  "section" : 240
  "enrollment" : 5000
```

### 6.2 学期选课趋势（折线图数据）

```text
2023-2024-SPRING  567
2023-2024-SUMMER  567
2023-2024-FALL    546
2024-2025-SPRING  567
2024-2025-SUMMER  567
2024-2025-FALL    546
2025-2026-SPRING  533
2025-2026-SUMMER  554
2025-2026-FALL    553
```

在 DataGrip 中运行 `04_reports.sql` 对应“学期维度选课趋势”查询，切换到 `Line` 图即可得到趋势图。

