import streamlit as st
import pandas as pd
import os

# Page Config
st.set_page_config(
    page_title="数据库应用实验1：电商模型设计",
    page_icon="🛒",
    layout="wide",
    initial_sidebar_state="expanded"
)

# Sidebar Navigation
st.sidebar.title("实验导航")
selection = st.sidebar.radio("跳转至", [
    "1. 实验大纲 (Experiment Outline)",
    "2. 环境与指南 (Environment & Guide)",
    "3. 数据模型 (ER Diagram)",
    "4. 脚本与执行 (Scripts & Execution)",
    "5. 结果与分析 (Results & Analysis)"
])

st.sidebar.markdown("---")
st.sidebar.info("本实验平台旨在辅助《数据库应用》课程教学，提供脚本下载、执行逻辑说明及预期结果展示。")

# Helper to read file content
def read_file(path):
    try:
        with open(path, "r", encoding="utf-8") as f:
            return f.read()
    except FileNotFoundError:
        return "File not found."

# Paths
BASE_DIR = "lab1_ecommerce"
DOCS_DIR = os.path.join(BASE_DIR, "docs")
SQL_DIR = os.path.join(BASE_DIR, "sql")

# --- Section 1: Experiment Outline ---
if selection == "1. 实验大纲 (Experiment Outline)":
    st.title("实验1：数据库模型设计与ER图")
    
    st.markdown("""
    ### 实验目的
    1.  掌握数据库概念模型设计方法，能够熟练绘制ER图。
    2.  掌握将概念模型转换为逻辑模型（关系模式）的方法。
    3.  熟悉 MySQL 8.0 数据库环境及 DataGrip 工具的使用。
    4.  能够编写 SQL 语句进行建表、插入数据、查询及简单的性能分析。

    ### 实验内容
    本实验以“电商系统”为背景，设计并实现一个包含用户、商品、订单、支付等核心模块的数据库模型。
    
    #### 核心任务
    1.  **需求分析**：理解电商系统的业务流程和数据需求。
    2.  **ER图设计**：使用 Mermaid 或其他工具绘制实体-关系图。
    3.  **数据库实现**：
        *   创建数据库模式 (Schema)。
        *   生成并导入种子数据 (Seed Data)。
    4.  **查询与验证**：
        *   执行业务查询。
        *   使用 `EXPLAIN` 分析查询计划。
    5.  **报表生成**：生成用于可视化的统计数据。

    ### 实验材料
    *   **实验指导书**：请参考附件 `实验1：数据库模型设计与ER图-1.pdf`。
    *   **脚本库**：包含建表、数据生成、查询等 SQL 脚本。
    *   **预期结果**：包含各步骤执行后的预期数据统计。

    ---
    *注：本网页整合了实验所需的全部资源，请按照左侧导航栏顺序进行操作。*
    """)

# --- Section 2: Environment & Guide ---
elif selection == "2. 环境与指南 (Environment & Guide)":
    st.title("环境准备与运行指南")
    
    guide_path = os.path.join(DOCS_DIR, "datagrip_run_guide.md")
    content = read_file(guide_path)
    
    # Filter out the title from markdown since we added our own
    lines = content.split('\n')
    filtered_content = '\n'.join([line for line in lines if not line.startswith('# DataGrip')])
    
    st.markdown(filtered_content)

# --- Section 3: Data Model (ER Diagram) ---
elif selection == "3. 数据模型 (ER Diagram)":
    st.title("数据模型设计 (ER Diagram)")
    
    st.markdown("### 实体关系图")
    st.markdown("以下是本实验设计的电商系统核心ER图：")
    
    er_path = os.path.join(DOCS_DIR, "er_diagram.mmd")
    er_code = read_file(er_path)
    
    # Render Mermaid
    st.markdown(f"```mermaid\n{er_code}\n```")
    
    with st.expander("查看 Mermaid 源码"):
        st.code(er_code, language="mermaid")

# --- Section 4: Scripts & Execution ---
elif selection == "4. 脚本与执行 (Scripts & Execution)":
    st.title("实验脚本仓库")
    
    st.markdown("请按顺序下载或复制以下脚本并在 DataGrip 中执行。")
    
    scripts = [
        "01_schema.sql",
        "02_seed_data.sql",
        "03_queries_and_explain.sql",
        "04_reports_for_chart.sql",
        "05_validation_tests.sql"
    ]
    
    for script in scripts:
        file_path = os.path.join(SQL_DIR, script)
        content = read_file(file_path)
        
        with st.expander(f"📄 {script}", expanded=False):
            st.download_button(
                label=f"下载 {script}",
                data=content,
                file_name=script,
                mime="text/plain"
            )
            st.code(content, language="sql")
            
            # Simulated Run Button
            if st.button(f"模拟运行 {script}", key=script):
                st.success(f"✅ {script} 执行成功！(模拟环境)")
                if "01_schema" in script:
                    st.info("已创建表：customer, category, product, orders, order_item, payment")
                elif "02_seed_data" in script:
                    st.info("已插入种子数据：Customer(20), Product(30), Orders(80)...")
                elif "05_validation" in script:
                    st.info("验证结果：ALL PASS")

# --- Section 5: Results & Analysis ---
elif selection == "5. 结果与分析 (Results & Analysis)":
    st.title("运行结果与分析摘要")
    
    st.markdown("以下图表基于 `02_seed_data.sql` 生成的确定性数据。")
    
    # Define Data
    # 1. Core Tables
    st.subheader("1. 核心表数据量统计")
    df_core = pd.DataFrame({
        "Table": ["order_item", "orders", "payment", "product", "customer", "category"],
        "Rows": [240, 80, 80, 30, 20, 6]
    })
    st.bar_chart(df_core.set_index("Table"))
    
    col1, col2 = st.columns(2)
    
    with col1:
        # 2. Order Status
        st.subheader("2. 订单状态分布")
        df_status = pd.DataFrame({
            "Status": ["PAID", "SHIPPED", "PENDING", "CANCELLED", "COMPLETED"],
            "Count": [16, 16, 16, 16, 16]
        })
        st.dataframe(df_status, hide_index=True)
        # Streamlit pie chart is not native in basic wrapper, use bar for simplicity or altair if needed. 
        # Using bar chart for robustness.
        st.bar_chart(df_status.set_index("Status"))
        
    with col2:
        # 3. Monthly Trends
        st.subheader("3. 月度订单趋势")
        df_trend = pd.DataFrame({
            "Month": ["2025-01", "2025-02", "2025-03"],
            "Orders": [31, 28, 21],
            "Total Amount": [12014.00, 11114.00, 8524.00]
        })
        st.line_chart(df_trend.set_index("Month"))
    
    # 4. Category Sales
    st.subheader("4. 品类销售额排行 (Top Categories)")
    df_category = pd.DataFrame({
        "Category": ["Food", "Beauty", "Sports", "Books", "Home Appliances", "Electronics"],
        "Sales": [4632.20, 3936.80, 3648.00, 2966.40, 2221.80, 1264.40]
    })
    st.bar_chart(df_category.set_index("Category"))

    # Analysis Summary Text
    st.markdown("---")
    st.header("分析摘要 (Analysis Summary)")
    
    # Load result_tables.md content but maybe render it nicely or just show raw
    result_path = os.path.join(DOCS_DIR, "result_tables.md")
    result_content = read_file(result_path)
    
    with st.expander("查看详细数据表与 Explain 分析", expanded=True):
        st.markdown(result_content)
