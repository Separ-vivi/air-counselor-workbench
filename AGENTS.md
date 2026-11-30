# AGENTS.md

## 项目概述
高校辅导员工作平台：学生 360 档案、班级 360、成绩/党团/心理/家庭/干部/活动/就业等业务模块，含智能 Excel 导入。

## 技术栈
- 后端：FastAPI + SQLAlchemy 2.0 + SQLite（`backend/`，单进程承载 API + 前端 dist，端口 5000，读 `DEPLOY_RUN_PORT`）
- 前端：Vue 3 `<script setup>` + Element Plus + Pinia + ECharts + Vite（`frontend/`，构建产物 `frontend/dist`）
- 数据存储：`data/edu.db`（SQLite）

## 目录结构
- `backend/main.py`：应用入口（启动时 `ensure_schema_up_to_date` 增量迁移 + 多个幂等 startup migration）
- `backend/models.py`：SQLAlchemy 模型（Student 主表）
- `backend/schema_migrations.py`：模型列自愈（PRAGMA 对比后 ALTER TABLE ADD COLUMN）
- `backend/routers/import_router.py`：智能导入（detect / confirm / template）
- `backend/routers/students.py`、`student360.py`：学生列表 / 360 详情
- `frontend/src/views/SmartImport.vue`：导入前端（3 步：上传→映射→确认）
- `frontend/src/views/StudentList.vue`、`Student360.vue`、`components/student360/TabBasic.vue`

## 关键入口 / 核心模块
- 运行入口：`python3 backend/main.py`（部署端口固定 5000，预览脚本 `scripts/preview_run.sh` 从 `.preview` 读端口）
- Schema 迁移：改模型后启动即自动 ALTER 加列（不重建表），勿手写 DROP/CREATE
- 智能导入映射：`import_router.py` 顶部 `STUDENT_COLUMN_SYNONYMS` / `DB_FIELD_NAMES`；学生直属可写字段是 confirm 内 `STUDENT_DIRECT_FIELDS` 列表（import 时不在这列表的字段不会写入）；布尔字段（`is_minority`/`is_off_campus`）在 confirm 内由「是/否」文字转布尔
- 干部导入（cadre）：detect 识别 `职务`/`任职`/`干部` 等列或 `position`/`org_name` 映射；confirm 内按 `&、/，,;；` 拆分复合职务为多条记录，原始职务串写入 notes（`原职务：...` 便于追溯）；`term`（届别/任期/任职学期）、`class_name`（班级）已入 `CADRE_COLUMN_SYNONYMS` 并写入 `StudentCadreRecord.term`
- Student 扩展字段（v 字段补全）：`ethnic/is_minority/student_type/training_mode/study_years/household_place/bed_no/off_campus_type/off_campus_reason` 已入模型、`schemas.py` 的 `StudentCreate/StudentUpdate`、`GET /students/{id}`、GET/POST /students/export 导出表头（24 中文列，含身份证号/民族/是否少数民族/学生类型/培养方式/学制/户籍所在地/校区/宿舍楼/房间号/床位号/是否外宿/外宿地址/外宿类型/外宿原因）、前端 StudentList 增改弹窗（两列布局）、360 展示与学生列表筛选。改这两份 schema 后 create/update 通过 `model_cols` 过滤自动写入，无需改动接口逻辑

## 运行与预览
- 预览型 web 项目：`[dev].build`=`scripts/preview_build.sh`（pip 依赖 + pnpm build），`[dev].run`=`scripts/preview_run.sh`（启动 FastAPI 于 5000）
- 部署：`[deploy]` 同构（deploy_build / deploy_run，端口 5000）

## 用户偏好与长期约束
- schema 变更必须走增量 ALTER（`ensure_schema_up_to_date`），禁止重建表/清数据
- 前端构建只用 pnpm（`frontend/` 同时存在 package-lock.json，勿改用 npm）
- 对外只暴露 5000；不碰 9000

## 常见问题和预防
- 前端 dist 未构建时根路径 503：先 `cd frontend && pnpm build`
- 导入字段写不进：检查 confirm 分支的直属字段白名单是否包含该字段
- 老库列缺失：启动时 schema 自愈自动补齐，无需手动建表
- 学生列表「是否少数民族」筛选：后端 `list_students` 接收 `is_minority=是/否`（也兼容 1/0/true/false），前端 `StudentList.vue` 顶部筛选区传参