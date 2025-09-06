## 项目架构与逻辑梳理

本项目用于评估直接空气捕集（DAC）技术的成本，包含蒙特卡洛模拟与敏感性分析两条主流程。核心以 Excel 输入为源，计算 EPC、TPC、LCOC、VOM、FOM 及 LCOR，并输出多工作表的结果文件。

### 技术栈
- Python ≥ 3.8
- 依赖：numpy、pandas、XlsxWriter

### 目录结构
- `main_monte_carlo.py`：蒙特卡洛主入口
- `main_sensitivity.py`：敏感性分析主入口
- `code_library/`：核心计算模块
- `inputs/`：输入 Excel（单/多技术版本）
- `output/`：运行时生成
- `docs/`：文档（本文件）

### 数据模型与缓存容器
- `InputTemplate`：封装输入数据表及两类缓存：
  - `unlearned`（FOAK 情形）
  - `learned`（NOAK/扩展容量情形）
- `UnlearnedVars`/`LearnedVars`：缓存阶段性计算结果（如 `epc_cost`、`total_plant_cost`、`lcoc`、`vom`、`fom`、`lcor`、`component_costs`）。大多数函数按容量是否等于 FOAK 规模决定读取/写入哪个缓存，避免重复计算。

### 输入数据
来自 Excel 多工作表：
- `Universal_Inputs`（全局参数、因子、能源场景年份等）
- `Technology_Inputs`（各技术参数：学习率、能耗、规模、纯度、COP、容量因子等）
- `EPC_Cost`（分部件直接材料成本、指数、学习率）
- `Electricity_Prices`、`Heat_Prices`（价格与碳强度；用年份列索引）
- `Monte_Carlo`（变量分布、位置、参数）
- `Sensitivity`（变动类型、新值/百分比、定位信息）

### 核心流程
1) 蒙特卡洛（`main_monte_carlo.py`）
   - 读取输入 → 为每个技术 tech：
     - 计算 FOAK 调整规模 `adjusted_foak_scale`（含能耗×碳强度修正）
     - 生成 `capacity_list`（从 FOAK 到上限，按 2 倍序列）
     - 多次 trial：
       - `monte_carlo` 按分布对输入取样并写回 `input`
       - 对各容量：依次计算 `LCOC`、`VOM`、`FOM` → 汇总得 `LCOR`，并记录组件成本与学习率
     - `summarize_output` 生成按容量分组的分位数表
     - `summarize_components` 取每个容量 LCOR 位于 45–55 百分位段内的均值，输出成本与学习率的“典型”分解
     - 将 RAW 与汇总写入 Excel 多 Sheet

2) 敏感性（`main_sensitivity.py`）
   - 读取输入 → 为每个技术 tech：
     - 构造容量集合：`[FOAK, 1.1e9]`
     - 遍历 `Sensitivity` 的 `Set`：
       - `sensitivity` 根据 "new value" 或 "pct_change" 修改 `input`
       - 清空缓存 → 计算 `LCOC`、`VOM`、`FOM`、`LCOR` 并记录到输出行
     - 结果按 `tech_foak`、`tech_noak` 两 Sheet 写出

### 关键函数与依赖
- `energy_price`：从全局场景选择电/热价格与碳强度，并缓存
- `adjusted_foak_scale`：用能耗与碳强度修正 FOAK 规模
- `epc_cost`：按学习率缩放部件成本，叠加 EPC 加成，保存组件明细
- `total_plant_cost`：在 EPC 基础上加项目/工艺应急费用，支持缓存与组件明细拼接
- `annual_labor_cost`：基于 TPC_unlearned 和人员/维护因子计算
- `variable_opex`：基于能耗与能源价格、运输与存储等计算 VOM，并施加 OPEX 学习
- `fixed_opex`：基于保险/税费与学习率计算 FOM
- `levelized_cost_of_capital`：计算 TCR → 年化 → LCOC，并把组成分摊到 $/t
- `levelized_cost_of_removal`：LCOR = LCOC + FOM + VOM，再乘 LCOR 学习率
- `learning_factor`：由学习率换算学习指数并输出倍率

### 运行与输出
- 运行：
  - `python main_monte_carlo.py`
  - `python main_sensitivity.py`
- 输出：`output/output_*.xlsx`
  - RAW：不同技术为 Sheet
  - 汇总：分位数、组件均值/学习率（中位带 45–55%）

### 发现的问题与改进建议
- 可能的拼写/缓存 bug：
  - `adjusted_foak_scale.py` 将结果写入 `input.unlearned.adjsuted_foak_scale`（拼写错误），而读取判断用的是 `adjusted_foak_scale` 字段，导致缓存失效。应统一字段名为 `adjusted_foak_scale`。
  - `summarize_output.py` 存在重复函数定义与注释段，建议精简为一个清晰实现。
- 健壮性与一致性：
  - 对 `energy_price` 的年份列名与唯一性断言已有，但读取 Excel 时应显式 `dtype` 或对缺失值做提示。
  - `main_*` 中 `output_filename` 常量建议带时间戳/参数哈希，避免覆盖。
  - `monte_carlo` 的 `Variance` 字段语义应是标准差或方差需在 README 明确。
- 性能与可复用：
  - 对 `input` 的深拷贝较频繁，可将“随机抽样后覆盖”的字段集中，或采用不可变视图减少复制。
  - 组件成本明细的构建和拼接频繁，可抽象成帮助函数，避免重复代码。
- 可维护性：
  - 在 `code_library` 内添加 `__init__.py` 以显式包化，并统一相对导入。
  - 添加类型注解与 Docstring 参数类型，提升可读性与 IDE 支持。
  - 在 `docs/` 增加输入 Excel 字段字典与示例，明确各表必需/可选项。

### 后续可选改动（不影响计算结果）
- 增加命令行参数（输入/输出文件、trial 数、技术列表等）
- 通过 `pyproject.toml` 管理依赖与脚本入口
- 为长任务增加进度条（如 `tqdm`）

