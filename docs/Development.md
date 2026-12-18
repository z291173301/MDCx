# Development

MDCx 开发文档。记录架构、模块职责、口径与纪律；第 18 章为 2026-11-15/16 的专题调研与实现笔记（由原根目录 `development.md` 合并而来）。

> **阅读口径**：本章只记架构、模块职责与规范口径；长期规则集中在 `docs/MEMORY.md`，版本变更在 `docs/Changelog.md`，2026-11-15/16 专题调研笔记在第 18 章。章节编号被代码与测试注释引用，整理时保持不变。
排查过程与踩坑记录见 `docs/MEMORY.md`，版本变更记录见 `docs/Changelog.md`。

**章节索引**：1 项目结构 / 2 架构 / 3 核心模块 / 4 爬虫框架 / 5 网络层 / 6 缓存 / 7 配置 / 8 依赖 / 9 测试 /
10 代码规范（10.1–10.12） / 11 状态区图标 / 12 筛选框 / 13 版本号 / 14 构建发布 / 15 迁移 / 16 命令行 /
17 大图预览 / 18 专题调研笔记。编号被代码与测试注释引用，保持不变。

---

## 1. 项目结构

```
mdcx/
├── base/          # 基础能力：web 客户端、版本检查、通用工具
├── cmd/           # 命令行入口
├── config/        # Pydantic 配置模型
├── controllers/
│   └── main_window/   # 主窗口控制器（28 个 mixin + init/load_config）
├── core/          # 核心业务：刮削、命名、NFO、图片、翻译、马赛克、演员
├── crawlers/      # 爬虫（37 个站点）
├── gen/           # 生成物：枚举等
├── models/        # 数据模型
├── tools/         # 独立工具（Emby 演员管理）
├── ui_theme.py    # 主题与 QSS
├── utils/         # 工具函数
└── views/         # 视图组件
```

- `main_window.py` 只做类装配 + 49 个 `pyqtSignal`，业务逻辑全在 mixin 里。
- `tools/emby_actor_manager_ui.py` 已拆为 `emby_actor_clean_rules.py` / `emby_actor_source_catalog.py` / `emby_actor_ui_kit.py` / `emby_avatar_fetch.py`（依据 `docs/Decoupling-Review.md` 3.6）。
- 出厂模板在 `resources/userdata/`，运行时数据在 `manager.data_folder/userdata/`。

---

## 2. 架构

MVC 分层：UI → 控制器 → 核心业务 → 爬虫框架 → 基础设施。

数据流程：

```
文件扫描 → 番号识别 → 爬虫执行 → 数据整合 → 翻译 → 命名生成 → 资源下载 → NFO 生成 → 文件移动
```

数据模型链：`FileInfo → CrawlerInput → CrawlTask → CrawlerResult → CrawlersResult → ScrapeResult → ShowData`。

- 关键类在 `mdcx/models/model_types.py`，`CrawlerData` 在 `mdcx/crawlers/base/base_types.py`。
- `BaseCrawlerResult` 23 个字段；`CrawlersResult` 带字段来源追踪。

---

## 3. 核心模块

`core/scraper.py` 的 `Scraper` 统筹全流程，渐进式任务调度。

| 模块 | 职责 |
|---|---|
| `core/file_crawler.py` | 番号识别 + 多站并发 + 字段级优先级合并 |
| `core/naming/` | Jinja2 命名模板 |
| `core/nfo.py` | Emby/Jellyfin/Kodi 兼容 XML，30+ 字段（含 javdbid/javlibid） |
| `core/image.py` | 下载、多尺寸修复、9 宫格水印 |
| `core/translate.py` | 6 引擎（Google/Bing/Baidu/DeepL/DeepLX/LLM），字段级配置，多引擎降级 |
| `core/amazon.py` | 条码快路径 → 标题搜索 → 演员兜底 |
| `core/tmdb_actor.py` | TMDB 演员查询，令牌桶 3.5 req/s，Excel+内存双层缓存 |
| `core/face_crop.py` | OpenCV YuNet ONNX 人脸检测，裁 2:3 海报 |
| `core/mosaic.py` | `normalize_mosaic()` 归一为 有码/无码/无码破解/流出/无码流出/国产 |

**番号格式纪律：FC2/个摄番号必须兼容 `FC2-` 与 `FC2-PPV-` 两种写法（2026-11-15 用户定规，细则见 `docs/MEMORY.md` 通用纪律）。** 归一公共件是 `utils/shared_fields.py::fc2_digits`（fc2/fc2cmadb 同源）与 `javdb_number_key`（FC2PPV 折叠成 FC2）；涉及 FC2/个摄的爬虫（fc2、fc2cmadb、javfree、7mmtv、missav、javbus、javdb/javdb_app、iqqtv、javlibrary 等）输入侧双写都要识别，输出统一标准短形 `FC2-{digits}`；站侧只认 PPV 形的（javfree 搜索、7mmtv 标题、missav 详情 slug `fc2-ppv-*`）在生成关键词/URL 时自行映射。

### 3.1 分离模式开关口径

配置项：`separate_reuse_metadata`、`separate_overwrite_meta`（默认 False）。

- `extend.py::should_reuse_metadata(meta_root)` / `should_overwrite_meta(meta_root)`
  = `meta_root is not None and is_separate_mode() and 配置值`。
- 复用跳过条件额外含 `not overwrite_meta`（覆盖优先）。
- 界面互斥在 `settings_actions.py`：勾一个自动取消另一个；去勾选不动作。

### 3.2 分离模式 STRM

- `should_overwrite_strm()` = `is_separate_mode() and separate_generate_strm and separate_overwrite_strm`。
- `should_generate_strm(meta_root, skip_reorganize)` = 元数据根有效 + 非跳过整理 + 分离模式 + 已勾生成。
- 写入 `meta_folder`，内容为最终绝对路径：开移动写 `file_new_path`，不开写 `file_path`。
- `extend.py::normalize_strm_policy(generate, overwrite)` 是加载/保存的唯一口径。
- `migrations.py::_migrate_strm_overwrite_linkage()` 补旧配置；`SEPARATE_META_EXTS` 含 `.strm`。

### 3.3 命名系统

- Jinja2，24 个变量（number/title/actor/all_actor/studio/series/year/release…）。
- 文档与 issue 里的 `{number}` 是**排版简写**，实际模板必须写 `{{ number }}` / `{% if studio %}`；单双花括号不可互换（`{number}` 原样输出，`{%ifstudio%}` 报 unknown tag）。旧单花括号模板仅由 `migrations._migrate_builtin_naming_templates` 转写。
- `year` 刮不到留空，不写哨兵 0000；`score` 同理（`_deal_res` 把 0/0.0 归一为空）。

### 3.4 评分

- JavDB 系用共享 helper `extract_javdb_score()`：拼接文本 + 正则，兼容中文「分」、英文 points、整数分、`8.5, 120人`，无标记数字不抓。
- JavLibrary 先 strip 空白再去括号并校验数字，另用 review 块括号数字兜底。
- 非零评分追加来源站点后缀（`8.5(Javlibrary)`、`4.2(Javdb)`），站点取 `field_sources[SCORE]`，标签首字母大写（`javdb` → `Javdb`）。
- 数字消费统一走 `mdcx/utils.parse_score_number()`：NFO 只写数字、命名模板保留原文、相似推荐先去括号。

### 3.5 Amazon 图片

- 封面统一请求 `SL2560` 原图变体，输出官方下划线式 `https://m.media-amazon.com/images/I/{image_id}._SL2560_.jpg`。
- `_normalize_amazon_image_url` 处理四种输入：标准下划线式 `._AC_UL320_.jpg`、旧点号式 `.SL1500.jpg`、无后缀原图、已是目标尺寸。
- **适用范围（2026-11-20 用户定规）**：日亚成人影像只收录日本有码 DVD 及其官网商品，其它类型番号实测只得到 MP3 下载/无结果，条码扫描 → 标题搜索 → 演员兜底整条链路纯属浪费。故 `core/web.py::amazon_images_allowed()` 成为唯一入口守卫，只放行 `YOUMA` / `OFFICIAL`；`_get_big_poster()` 用它决定是否调用 `get_big_pic_by_amazon()`，Thumb/Poster 候选在 `_build_poster_candidates()` / `_order_*_candidates()` 中剔除 Amazon 档（group 0）后再进入尺寸探测与下载，避免仍向 `media-amazon.com` 发请求。
- 自动判断的兜底分支（`classify_scrape_task` 末尾）把无特征前缀番号一律归为有码，欧美站点（如 ThepornDB_JSON）兜底拿到的结果因此仍带 `YOUMA` 类型。`_result_looks_like_other_type()`（日亚 / DMM 两条门禁共用）用两条信号复核：纯无码/国产马赛克，以及 number/title/originaltitle/thumb/poster 主字段来源是否落在「其它类型专属站点」集合（`TYPE_DEFAULT_SITES` 其它组站点减去有码/官网组，跨组共用的 JavDB / DMM 等不在其中）。日亚另排除里番/动漫/同人/书籍马赛克；流出/破解按有码母带口径保留日亚搜索。DMM 侧允许类型与过滤入口见「有码番号图片下载架构」章节。
- 直调 `amazon.get_big_pic_by_amazon()` 的离线测试不受守卫影响（守卫在下载层入口，不在爬虫模块内）。

### 3.6 Emby 演员工具

四模块单向依赖：`emby_shared.py` ← `emby_actor_manager.py` ← `emby_actor_image.py` / `emby_actor_info.py`。

- `emby_shared.py` 提供 `_generate_server_url` / `_build_jellyfin_headers` / `_is_jellyfin_server` / `_append_query` / `_upload_actor_photo`。
- manager 提供 `get_gfriends_index` / `_parse_graphis_html` / `fill_actor_info_from_sources`（local→wiki→minnano→db）/ `build_local_avatar_index` / `search_actor_info` / `from_graphis`。
- `Minnano-av.com` 品牌显示名首字母大写（6 处），代理域名一律全小写。

### 3.7 补全模式下方选项（2026-10-23 收敛后）

补全模式（`main_mode == 7`）本身只做两件事：**本地已有优先**（nfo 字段、nfo 文件、图片、字幕、mediainfo 先读本地）+ **只补缺失**（缺的字段联网补、缺的图下载、缺的字幕从字幕目录复制）。

2026-10-23 对下方五个迁移来的选项做过一次审计并收敛为两项 + 合并策略：

| 现状 | 说明 |
|---|---|
| ① 按更新模式重新整理分类 | **保留，仍有已知冲突**：`extend.is_update_rules_active()` 为真时，`file._get_folder_path` 的 A/B/C/D 分支把基准目录换成文件当前位置，**不再指向成功输出目录**；已在成功目录内的文件走原地分支，该选项对它们无效。用户明确要求保留，改动前先确认归档位置口径 |
| ② 重新下载封面图片等文件 | 保留。关掉 `web.keep_local_image()` 的保留语义，回到「设置→下载/保留」的下载口径。**复核结论：不存在「重下不打水印」缺陷**——下载函数每成功写出一张新图都会把 `*_marked` 复位为 False，`add_mark` 照常执行；被「保留目标文件」挡住没重下的旧图标记保持 True，正好避免二次水印 |
| ③ 允许更新 NFO 文件 | **已删除**。补全模式补到空字段即写回（`update_nfo` 在合并结果处定稿），不再需要单独开关；原先由它控制的两处读侧行为改为：标题/简介按「设置→翻译」的字段语言决定取原文还是译文，tag 剥离改为「非读取模式一律剥离」（读取模式只展示、不重建标签） |
| ④ 无 NFO 按正常模式重新刮削 | **已删除**。无 nfo 时本来就无条件回退正常模式，该开关全仓无消费点 |
| ⑤ 本地信息合并及策略 | 保留，**收敛为 3 档**：全新数据优先 / 合并数组去重 / 仅填补空字段（默认）。`prefer_nfo`、`preserve_existing` 已删除（与 fill_missing_only 语义重合），旧配置自动映射到 `fill_missing_only`；`fill_missing_only` 的含义改为「本地已有值一律保留，只把本地空着的字段用刮削值补上」。**2026-12-01 起作用域收窄为仅补全模式**：合并只在 `core/scraper.py` 的补全模式分支做（合并后再写文件），`core/nfo.py::write_nfo()` 一律以传入的新数据为准；正常/分离/更新模式重新刮削直接覆盖旧 NFO，NFO 库表单编辑也不会被磁盘旧值盖回 |

配置升级见 `config/migrations.py::_migrate_read_mode_options` / `_migrate_nfo_merge_strategy`（每次加载都跑，幂等）。

#### 3.7.1 补全模式「只补不删」硬约束（2026-12-01）

补全模式跑完写出的 NFO，**任何原本非空的字段不得变空、任何数组不得少条目、演员 tmdbid 与站点 external_id 不得丢**。三档合并策略都在这条约束之下——「全新数据优先」也不能把本地内容整体丢掉。

实现落在 `core/nfo_merger.py::preserve_local_content(new, old)`（逐字段保底：标量空则回填本地值；数组按归一化键补回缺失条目；`actor_tmdb_ids` / `external_ids` 取并集），调用点有三处：

1. `core/scraper.py` 合并完立刻兜底一次（合并策略本身可能整体丢弃本地内容）。
2. 演员 tmdbid 查询处取并集，不整体覆盖（同名冲突以本次查到的为准）。
3. 写盘前最后兜底一次——翻译、演员映射、标签重建等后处理也可能把本地已有内容清空。

配套修掉的两处独立漏洞：

- `write_nfo(update=False)` 在「下载/保留」设置下会删本地 NFO，补全模式改为**保留磁盘原文件**（没补到字段时不动它）。
- `core/translate.py::map_actor_names()` 映射后与前面演员重名时原本直接丢弃该演员，现改为保留原名（同一人去重逻辑不变），避免 NFO 里凭空少一条演员。

回归：`tests/test_nfo_merger.py`（`preserve_local_content` 系列 + 三策略遍历）、`tests/test_complete_mode.py`（不删本地 NFO / 覆盖策略仍保内容 / 本地 tmdbid 保留）、`tests/test_actor_mapping_decoupled.py`（重名不丢演员）。

#### 3.7.2 时长补全与校验（独立模块，2026-12-01）

视频 / STRM 时长读取与时长校验都收在独立模块 `core/video_duration.py`，`core/scraper.py` 只做编排。

**单位先统一再比。** 两边的原始单位不同：视频探测出来是秒（OpenCV / PyAV / ffprobe），站点给的可能是 `96` / `96分钟` / `01:36:00` / `1:36`。`to_minutes()` 统一复用 `utils/shared_fields.py::clean_duration()` 折算成分钟（小时、秒都折进分钟），比较与写盘都只认分钟。踩过的坑：早先直接 `round(float(runtime_text))`，遇到 `01:36:00` 会解析失败 → 比对被静默跳过；把秒当分钟直接相减则必然误判。

**STRM 怎么读时长。** STRM 内部只是一行链接文本，OpenCV / ffprobe 都打不开（`Invalid data found`）；`utils/video.py::_strm_duration_seconds()` 用 PyAV 直接打开链接指向的视频（http 走 Range 请求，只读文件头尾，不下载整个文件），本地路径则拼成相对 `p.parent` 的绝对路径。读不到再回退本地视频的 OpenCV → PyAV → ffprobe 链路。

**读取节奏（2026-12-01 用户定规）**：STRM 指向的视频都存在网盘上，探测是真实网络请求，必须压着节奏；本地视频文件则是纯本地 IO，可以放开并行。

| 对象 | 方式 | 限制 |
| --- | --- | --- |
| STRM | **串行** | 同时只跑一个；每发一个请求后至少等 1 秒；任意 1 秒窗口内不超过 2 个；任意 60 秒窗口内不超过 120 个 |
| 本地视频文件 | **并行** | 同时最多 5 个任务 |

实现都在 `core/video_duration.py`：`_StrmRateLimiter` 用 `asyncio.Lock` 保证串行，滑动窗口（`_recent` 队列）保证每秒 / 每分钟配额，`finally` 里 `asyncio.sleep(STRM_MIN_INTERVAL)` 实现「每个请求后至少等 1 秒」；本地视频走 `asyncio.Semaphore(VIDEO_MAX_PARALLEL)`。锁与信号量绑定到具体事件循环，所以按运行中的循环分别保存（`weakref.WeakKeyDictionary`），换循环必须换新实例。

**模式矩阵**（`core/scraper.py` 的时长分支）：

| 模式 | 刮削不到时长 → 补全 | 刮削到时长 → 对比 |
| --- | --- | --- |
| 正常 / 分离 / 更新 | 读视频 / STRM 时长，填进结果由写 nfo 流程落盘 | 对比，超 3 分钟判番号错误 |
| 视频 | 读视频 / STRM 时长填进结果（供界面显示）；视频模式随后会删掉伴生 nfo，时长不落盘 | 同上 |
| 整理 | 就地补 nfo 的 runtime 字段，补完的 nfo 随文件一起搬走 | **不对比** |
| 补全 | 填进结果由写 nfo 流程落盘 | **不对比** |
| 读取 | **不补**（只读本地数据，补全是别的模式的任务） | **不对比** |

触发开关：补全走「补全时长字段」，对比走「补全时长字段」或「校验时长字段」任一。刮削根本没拿到时长时不做对比（没数据不和空值比）。分集视频（`file_info.cd_part`）跳过对比——单集实际时长与整部刮削时长不可比。

**判定番号错误后的去向**：`core/scraper.py` 返回 `None, None` → `core/scraper.py::_process_one_file_impl` 识别失败原因里的「判定数据不一致」，**视频与已刮削数据保留在原目录**，只记入失败列表，不搬去失败目录。

回归：`tests/test_get_video_duration.py`（单位归一、补全 / 校验 / 读取模式行为、3 分钟阈值、时钟写法不误判）。

#### 3.7.3 整理模式「新 NFO 字段不得少于旧 NFO」（2026-12-01 用户定规）

整理模式整理完之后，**目标位置的 NFO 字段数必须 ≥ 整理前源目录那份旧 NFO 的字段数**；目标位置原本就有 NFO 时，它同样算「旧 NFO」。整理模式不重写 NFO（`update_nfo=False`，`write_nfo()` 根本不会被调用），字段只增不减、已有值不改。

**为什么整理模式也会掉字段**（整理模式不写 NFO，但 NFO 是「搬」过去的，搬的过程一样能丢）：

| 漏洞 | 现象 | 处理 |
| --- | --- | --- |
| 目标位置已有旧 NFO + 「保留目标文件」策略 | 目标 NFO 不搬，整理完还是那份旧的，字段可能比源 NFO 少 | 整理后把源 NFO 缺的字段补进目标 NFO |
| 目标位置已有旧 NFO + 「覆盖目标文件」策略 | 目标旧 NFO 里独有的字段被覆盖掉 | 覆盖后把这些字段补回新 NFO（新旧取并集） |
| 同名 NFO 被两个视频共用，归属不唯一 | NFO 根本不进搬运计划，目标位置连 NFO 都没有 | 整理后按源 NFO 补出目标 NFO |

**实现**（`core/nfo_guard.py`，原在 `core/nfo.py`，已拆成独立模块）：

- `count_nfo_fields(content)`：统计 `<movie>` 下的直接子元素个数——即「字段总数」。
- `merge_missing_fields(target, source)`：把 source 里 target 缺的字段补进 target。目标整个缺少的标签整条补上；可重复字段（`actor` / `genre` / `tag` / `country` / `director` / `writer` / `producer` / `studio`）按「标签 + name」配对，只补目标没有的那几条；单值字段（`plot` / `title` 等）目标已有就不动，**避免写出重复标签**。补的方式是在原文里插一段 XML（`</movie>` 前），不动其余内容与格式。
- `ensure_field_count_not_shrunk(nfo_path, old_contents)`：整理后兜底——目标 NFO 字段数少于任一旧 NFO 就补齐后写回。

调用点在 `core/organize.py::organize_files()`：搬运前把旧 NFO 内容留底（计划里的源 NFO + 源目录里与视频同名的 NFO + 目标位置原有的 NFO），事务提交后校验并补齐。与「成功输出目录内既有文件不移动、不覆盖、不删除」的硬规则不冲突——补字段只往里加，不删也不覆盖任何已有内容。

回归：`tests/test_organize_nfo_fields.py`（字段计数与合并、保留目标文件时补齐、覆盖目标文件时取并集、归属不唯一时补出 NFO、源目录本来没 NFO 时不凭空生成）。

#### 3.7.4 NFO 字段保护：独立模块（所有刮削模式字段只增不减，2026-12-01 用户定规）

正常 / 分离 / 更新 / 补全 / 整理模式跑完写出的 NFO，**字段总数必须 ≥ 旧 NFO 的字段总数**；刮削不到的字段从旧 NFO 读回来补进新 NFO。原先这套逻辑只长在整理模式里（`core/nfo.py` 的几个私有函数），其余模式没有——用户要求把它做成**独立模块**，供所有可能调用到的刮削模式或其它功能使用：`core/nfo_guard.py`。

**为什么这些模式都会掉字段**（写盘模式都是「按刮削结果重写」，重写就是覆盖）：

| 漏洞 | 现象 | 处理 |
| --- | --- | --- |
| 旧 NFO 被 `deal_old_files()` 搬走 / 删掉后才写新 NFO | 旧内容没了，刮削不到的字段（简介 / 演员 / 标签 / 片商）无处可取 | 留底放在 `deal_old_files()` **之前**，写完新 NFO 再补 |
| 站点没返回某个字段 | 新 NFO 直接缺这一条，字段数比旧 NFO 少 | 从旧 NFO 补同名标签；可重复字段按「标签 + name」配对只补缺的那几条 |
| 补全模式清空了占位简介 | 旧 NFO 里的「发行日期 2025-11-13」「看更多」被补回来 | 清空的字段列入排除名单，不复活 |
| 用户在「NFO 写入哪些字段」里关了某字段 | 旧 NFO 里有也被补回来，等于没关 | 关掉的标签列入排除名单，不复活 |
| `write_nfo(update=False)` 在「不下载 nfo 且不保留 nfo」下会删本地 NFO | 新 NFO 没写出来时凭空补一份 | 写盘模式默认 `create_if_missing=False`，补不出就不写 |

**模块边界**（`core/nfo_guard.py`）：

- `count_nfo_fields(content)`：统计 `<movie>` 下的直接子元素个数——即「字段总数」。
- `merge_missing_fields(target, source, *, exclude_tags=())`：把 source 里 target 缺的字段补进 target。目标整个缺少的标签整条补上；可重复字段（`actor` / `set` / `genre` / `tag` / `country` / `director` / `writer` / `producer` / `subtitle`）按「标签 + name」配对，只补目标没有的那几条；单值字段（`plot` / `title` / `studio` / `series` 等）目标已有就以新值为准，**不写重复标签**（Emby 只认一个）。合并方式是**在原文本上插入**而不是重新序列化整个 XML：用户的排版、缩进、自己加的标签都原样保留，只在 `</movie>` 前补上缺的那几条。
- `supplement_fields_from_old()` / `ensure_field_count_not_shrunk()` / `protect_nfo_fields()`：读盘 → 合并 → `write_file_atomic_async()` 原子写回，返回补上的字段数（0 = 无需补）。
- `collect_old_nfo_contents(*paths)`：留底多份旧 NFO（媒体同目录那份 + 目标位置原本就有的那份），去重、跳过读不到或空文件。
- `disabled_nfo_tags(nfo_include_new)` / `cleared_field_tags(cleared_fields)`：两条排除名单的来源。前者把「NFO 写入哪些字段」开关映射成 nfo 标签名（`NFO_INCLUDE_TAGS` 与 `write_nfo` 的写法一一对应），后者把补全模式返回的中文占位名（「简介」「原简介」）映射成 nfo 标签。用户自己加的未知标签不在排除名单里，照旧保留。

**为什么不复活用户主动不要的东西**：补字段的诉求是「别丢」，但用户主动关掉的字段、主动清空的占位简介恰恰是「不要」——补回来等于把用户的意思推翻。排除名单按标签粒度生效，因此用户自加的未知标签仍然安全。

**模式矩阵**：

| 模式 | 旧 NFO 留底 | 补字段 | 说明 |
| --- | --- | --- | --- |
| 正常 / 分离 / 更新 | 是（源目录 + 目标位置原有） | 是 | 新 NFO 写完后补；不写 NFO 时不凭空造 |
| 补全 | 是 | 是（排除清空的占位简介） | 补全模式下 `write_nfo` 已改为保留磁盘原文件 |
| 整理 | 是 | 是（`create_if_missing=True`） | 整理后目标位置本该有 NFO，缺就按旧 NFO 补出 |
| 视频 | — | — | 视频模式不生成 NFO（伴生 nfo 照旧删除），保持现状 |
| 读取 | — | — | 只读本地数据，不写 NFO |

**日志**：只在真的补了字段时写一行 `📖 nfo 字段不足，已从旧 nfo 补齐 N 个字段：<路径>`；补字段本身不产生任何额外网络请求。

回归：`tests/test_nfo_guard.py`（计数 / 合并 / 补字段 / 字段数保底 / 两条排除规则 / 不凭空造 NFO / 正常模式端到端）、`tests/test_organize_nfo_fields.py`（整理模式）、`tests/test_complete_mode.py`（补全模式占位简介不复活）。

### 3.8 NFO 写入保真（2026-11-12 用户定规）

**NFO 写入值保持从站点刮削到的原值，不做修改不做替换。** 写出路径只做 XML 编码必需的两步：`utils/xml.py::escape_xml_text()`（实体幂等化 + XML 转义）与 `build_cdata()`（实体幂等化 + `]]>` 转义）；两者对同一份原值给出同一结果，读回来再写不会把 `&amp;` 越叠越长。

- 已移除的改值点：`normalize_xml_text()` / `REP_WORD` / `XML_TEXT_FIELDS` 整体删除——它会删掉全角空格 `\u3000`、不换行空格 `\xa0`、盲文空位 `\u2800` 与 `<br/>`，并把 `・`→`·`、`“”`→`「」`、`...`→`…`；`core/nfo.py` 写入前 8 个字段的调用、`core/file_crawler.py::_deal_res()` 刮削后的同款清洗一并去掉；`<runtime>` 不再 `replace(" ", "")`。
- 上游替换表只去「美观类」（2026-11-12 用户口径）：`manual.py::ALL_REP_WORD` 删掉 `・`→`·`、`“”‘’`→`「」`、`...`/`……`→`…`、`’s`→`'s`、`! `→`！`、全角字母/数字→半角、`\t`→空格；`TITLE_REP`（标题上下集/蓝光版标记剥离）整表删除，`core/utils.py::replace_word()` 不再剥标题。**保留**：HTML 实体解码（`&lt;`→`<`、`&hellip;`→`…` 等）、`&`→`＆` / `<`→`＜` / `>`→`＞`（防 Emby 读 NFO 误判）、`<br/>` 网页残留清理、`SPECIAL_WORD` 反和谐与半角片假名还原（`強●`→`強制`、`ﾒｲﾄﾞ`→`メイド`）、字段语言选简体时的 `CHINESE_REP_WORD` 用字归一。
- 匹配键不在保真范围内：`utils.convert_half()`、`config/resources.py::_normalize_info_key()`、番号归一、标题匹配、搜索 query 里的全角转半角与去空格都是比较键，照旧。
- 保留的两类不算改值：① **解码**——`normalize_linebreaks()` 只把爬虫转义过的 `\r\n` / 字面 `\n` / `<br>` 还原成真实换行；② **既有功能**——标题命名模板、`originaltitle`/`sorttitle` 的番号前缀与 CD 后缀、tag 模板（`系列: series`）、`outline_format` 的原文拼接与「由 X 提供翻译」、`OUTLINE_NO_CDATA` 单行化、评分量纲（`parse_score_number`）、日期归一、`N/A` 导演过滤、占位简介清理，都按配置生效。
- 字段值也不在爬虫里单独删空格（`mgstage` / `prestige` 演员名，2026-11-12）。
- 回归：`tests/test_nfo_write_escape.py::test_write_nfo_keeps_scraped_values_verbatim`、`tests/test_file_crawler_runtime.py::test_deal_res_keeps_scraped_text_verbatim`、`tests/test_field_value_fidelity.py`（美观类不再替换 / 解码与 Emby 兼容保留 / 反和谐保留）。

### 3.9 软件设置独立功能模块（2026-12-02）

**「设置」界面的每个开关都被抽成独立的功能模块，供刮削模式与其它功能调用。**

原先十三组设置的判定逻辑散落在 `core/`、`base/`、`controllers/`、`tools/` 四层里，
同一个开关常被多处各读一次，改一处漏另一处就会出现「界面勾了但行为没变」。
现在按「设置」分组拆成下列模块，**每组判定只有一处实现**：

| 设置分组 | 模块 | 提供的功能 |
|---|---|---|
| 刮削目录 | `core/scrape_dirs/paths.py` | 刮削目录（待刮削 / 成功输出 / 失败输出 / 数据存放 / 链接存放目录与刮削排除目录） |
| | `core/scrape_dirs/scanning.py` | 文件扫描设置（跳过小文件 / 跳过已刮削文件 / 记录成功文件 / 检查失效软链接 / 软链接分辨率 / 不排除目录 / 过滤文件名字符） |
| | `core/scrape_dirs/cleaning.py` | 文件清理设置（需清理与不清理规则、刮削时自动清理、免责确认） |
| | `core/scrape_dirs/formats.py` | 文件格式设置（视频格式 / 字幕格式与按扩展名判定） |
| 刮削模式 | `core/scrape_modes/threading.py` | 多线程刮削（线程数量 / 线程间隔 / JavDB 延时、并发数按任务数收敛） |
| | `core/scrape_modes/mode.py` | 刮削模式分组的统一门面（转调下面七个模式模块） |
| | `core/scrape_modes/modes/{normal,separate,video,update,read,organize,complete}.py` | 七种刮削模式各自独立、彼此零依赖的模式模块 |
| | `core/scrape_modes/update_rules.py` | 更新模式规则（只更新C / 更新B和C / 同时更新A / 创建D 四档与 A/B/C/D 命名模板） |
| | `core/scrape_modes/link.py` | 软链接 / 硬链接档位与「刮削中自动建链」 |
| | `core/scrape_modes/rename.py` | 刮削成功重命名文件（分离模式取右侧开关） |
| | `core/scrape_modes/move_success.py` | 刮削成功后移动文件（分离模式取右侧开关） |
| | `core/scrape_modes/move_failed.py` | 刮削失败时移动文件（含模式 / 开关 / 软硬链接三条硬限制） |
| | `core/scrape_modes/empty_folder.py` | 刮削结束删除空目录（视频目录侧走左侧、数据目录侧按模式取左右） |
| 刮削网站 | `core/scrape_sites/preference.py` | 网站偏好（字段优先 / 速度优先 / 指定网站、锁定类型、字段优先的图片开关） |
| | `core/scrape_sites/type_sites.py` | 类型刮削网站（八档类型的启用名单 / 禁用名单 / 字段优先级 / 自定义网址） |
| 下载 | `core/download/files.py` | 下载 / 使用本地文件（下载与保留成对判定） |
| | `core/download/hd_pics.py` | 下载高清图片（Amazon 源 + 大图预检 / DMM 兜底 / 封面超分） |
| | `core/download/stills.py` | 显示剧照、创建剧照副本 |
| | `core/download/theme_video.py` | 创建主题视频（预告片目录约定） |
| 命名 | `core/naming/video/` | 视频命名规则（包：目录名 / 文件名 / 标题 / 排序标题模板、防屏蔽字符五个子功能模块） |
| | `core/naming/field_rules/` | 字段命名规则（包：字段改写 / 无演员占位 / 发行日期格式 / 后缀顺序四个子功能模块） |
| | `core/naming/length/` | 长度命名规则（包：目录名长度 / 文件名长度 / 演员名截断三个子功能模块） |
| | `core/naming/mosaic_style/` | 马赛克命名规则（包：样式字符 / 追加开关 / 版本识别三个子功能模块） |
| | `core/naming/moword.py` | 版本命名字符是否追加与拼接（原有模块） |
| | `core/naming/episode/` | 分集命名规则（包：分集识别 / 分集格式化两个子功能模块） |
| | `core/naming/media_names/` | 图片 / 预告片命名规则（包：图片命名 / 预告片命名两个子功能模块） |
| | `core/naming/quality/` | 画质命名规则（包：清晰度名称 / 清晰度来源 / 写入开关三个子功能模块） |
| 翻译 | `core/translation/engines.py` | 翻译引擎各方式（含 LLM）的凭据检查与降级选择 |
| | `core/translation/{title,outline,actor,tag,series,studio,publisher,director}.py` | 各字段的翻译 |
| | `core/translation/mapping.py` | 本地映射表翻译的共用底座 |
| 字幕 | `core/subtitle/cnword.py` | 中文字幕字符规则（判断字符、命名字符、写入开关） |
| | `core/subtitle/attach.py` | 添加外挂字幕（字幕包查找、复制、`.chs` 同步） |
| 水印 | `core/watermark/` | 水印（包：水印设置 / 打哪些水印 / 位置规则 / 图标资源四个子功能模块） |
| NFO | `core/nfo_settings/` | NFO（包：写入字段 / 标签 / 合并策略 / 简介格式 / 是否写五个子功能模块） |
| 演员 | `core/actor/settings/` | Emby/Jellyfin 设置（包：服务器 / 功能开关 / 数据源 / 演员库 / Kodi 头像五个子功能模块） |
| | `core/actor/complete.py` | 补全演员信息 / 补全演员头像 / 补全 Kodi 头像 / 刮削后自动补全 |
| Cookie | `core/cookie_check/` | Cookie（包：公共类型 / 会话清理 / JavDB / JavBus / FC2 / FC2CMADB / AVE / JavDB_APP 八个子功能模块） |
| 网络 | `core/network_settings/` | 网络设置（包：代理 / Cloudflare 绕过 / 请求参数 / 生效动作四个子功能模块） |
| | `core/token_check/` | API Token（包：ThePornDB / TMDB 两个子功能模块） |
| | `core/site_settings/` | 网站设置（包：类型名单 / 自定义网址 / 字段优先级 / 落盘四个子功能模块） |
| 高级 | `core/advanced/features.py` | 高级功能（任务与刮削节奏、任务模式、移动文件策略、时长补全/校验、入口与站点显隐、界面外观） |
| | `core/advanced/debug_mode.py` | 调试模式（显示刮削过程信息 / 显示字段来源信息 / 显示字段内容信息） |
| | `core/advanced/log_persistence.py` | 保存日志（日志是否落盘 + 写盘动作） |
| | `core/advanced/version_check.py` | 检查更新（未开启时不发任何请求） |

**统一门面**：`core/settings.py` 按分组聚合导出全部模块，调用方只需
`from mdcx.core import settings` 一行即可拿到所有能力，不必记住每个子模块路径。

**2026-12-02 归属索引的三处修正**（详见「10.36」）：

- **索引的适用条件**：判据是「伴生文件的目标目录是否与源目录相同」，不是「模式允不允许用索引」。分离模式的元数据永远落在数据目录（与视频目录不同），所以即便关掉「成功后移动文件」也必须有索引。
- **降级方向**：判定不了归属时宁可**少搬**——路径唯一的单文件照旧处理，剧照等四个目录一律不整目录搬走或删除。整目录端走会连累同目录里别的番号的剧照。
- **索引不可用时的口径**：就地建一个单目录索引（范围限于当前目录），口径与运行级索引一致；不退化成「固定路径清理」。

**2026-12-02 再拆一层**（七种刮削模式 → 七个独立模块）：

- 「设置-刮削模式-刮削模式」里的七种模式原先都挤在一个 `core/scrape_modes/mode.py`
  里，模式之间靠 `if 模式 == X` 互相比对——整理模式依赖读取模式、读取模式依赖
  更新模式，改一个模式就会牵动另一个。现按模式逐个拆成独立文件。
- **拆法**：新增 `core/scrape_modes/modes/` 包，`_base.py` 是公共底座（模式值、
  运行时模式覆盖、模式中文名），七个模式模块**只依赖底座、彼此零 import**；
  跨模式查询（本次是否走更新模式规则、是否走归属索引事务、扫描要不要摘掉成功
  输出目录）统一由 `modes/__init__.py` 汇总，模式模块之间互不调用。
- **统一接口**：每个模式都提供 `is_active()`（本次运行是不是这个模式）、
  `is_selected()`（用户选的是不是这个模式，不受运行时覆盖影响）、
  `rules_active()`（是否走更新模式规则）、`uses_companion_index()`（伴生文件是否
  走归属索引事务）——同构的接口让「换模式」只是换一个模块，不是一堆 if。
- **分层倒置的处理**：`config/extend.py` 的模式判定（`is_separate_mode` /
  `is_read_only_mode` / `is_organize_mode` / `is_complete_mode` /
  `is_organize_selected` / `is_complete_selected` / `is_update_rules_active` /
  `should_*_strm` / `should_*_meta` / `eff_*`）改成**薄封装转调**，且必须用
  **函数体内延迟导入**——core 层反过来依赖 config 层，模块级 import 直接成环。
  旧入口与测试替身注入点因此都不受影响。
- **一个容易踩的坑**：`core/scraper.py` 里 `from ..utils.dataclass import update`
  已经占用了 `update` 这个名字，模式模块 `modes.update` 不能直接 import 成
  `update`，否则会遮蔽掉 dataclass 的 `update()`。该文件统一写成
  `modes.update.is_active()`。

**2026-12-02 追加三组**（刮削目录 / 刮削模式 / 刮削网站，共 14 个分组）：

- 这三页是刮削链路上**读配置最密**的地方——软硬链接判定、更新模式四档、移动 /
  重命名 / 删空目录开关、清理规则、文件扩展名名单原本散在 `base/file.py`、
  `core/file.py`、`core/scraper.py` 三层各判一次，正是「同一开关多份口径」的
  重灾区，因此按界面分组逐个抽成模块。
- **拆法**：`core/scrape_dirs/`（4 个）、`core/scrape_modes/`（8 个）、
  `core/scrape_sites/`（2 个），包名与界面 Tab 同名，`__init__.py` 聚合导出，
  再由 `core/settings.py` 统一门面转出。
- **低层仍是唯一实现**：`config/extend.py` 的 `eff_*` 与 `is_update_rules_active()`
  不动，模块按分组命名转调（`move_success.should_move()` →
  `eff_success_file_move()`），避免同一互斥规则出现两套实现。
- **两个踩过的坑**：① `update_mode` 空串不能兜底成 `"c"`——读取模式会因此走
  「只更新C」分支直接返回原文件夹名，`tests/core/test_name_flags.py` 立刻回归；
  ② `thread_number` 不能夹逼到 1，旧行为是 `0` 表示不并发。
- **与既有模块的边界**：`core/scrape_sites/type_sites.py` 转调
  `core/site_settings.py`（站点名单 / 禁用名单 / 字段优先级的唯一实现），
  只补上原先只在界面层存在的「八档类型中文名」；`core/site_settings.py` 本身
  归「设置-网络」分组，两处不重复实现。

约定：

- **纯判定 + 显式注入**：判定函数尽量是纯函数（不读全局状态），需要读配置时用
  「缺省读 `manager.config`、可显式覆盖」的参数（如
  `download_policy(..., download_files=[...])`、`translate_with_best_engine(...,
  translate_fn=..., skip_check=...)`、`version_check.check_for_update(check_fn=...)`），
  便于预览未保存的设置效果与写单测。
- **配置层仍是互斥开关的归一口径**：`core/advanced/features.py` 的「移动文件策略」
  与「任务模式」转调 `config/extend.py::get_file_move_policy()` /
  `is_task_store_netdisk()`——那两枚开关的互斥归一规则由配置层统一负责，业务层
  不重复实现，避免出现两套口径。
- **旧入口保留薄封装**：原有调用点（如 `core/file.py::_match_cd_index`、
  `controllers/main_window/cookie_checks.py::javbus_cookie_verdict`）保留同名转发，
  不破坏既有调用点与测试替身注入。
- **分层不倒置**：`core/` 不反向依赖 `tools/`——演员补全入口
  （`core/actor/complete.py::auto_complete_after_scrape`）在函数体内延迟导入
  `tools`（那里会传递引入 PyQt6），`core` 层保持 Qt-free。
- **回归**：`tests/core/test_settings_modules.py`（十组设置的关键行为 +
  统一门面的分组可达性）、`tests/core/test_advanced_modules.py`（「高级」四个分组）、
  `tests/core/test_scrape_settings_modules.py`（「刮削目录 / 刮削模式 / 刮削网站」
  三组 14 个分组的关键行为，56 个用例）、
  `tests/core/test_scrape_mode_modules.py`（七种模式各自的独立模块，43 个用例）。

---

## 4. 爬虫框架

- 基类 `GenericBaseCrawler[T]`（`crawlers/base/base.py`）。
- 生命周期六步：`_generate_search_url` → `_search` → `_parse_search_page` → `_detail` → `_parse_detail_page` → `post_process`。
- `CrawlerData` 25 个可选字段，默认 `NOT_SUPPORT`。
- `register_crawler()` 注册到 `crawler_registry`，站点下拉由注册表动态生成。
- **加新爬虫 6 步**：新建文件 → 继承基类 → 实现 `site`/`base_url_`/`new_context`/`_generate_search_url`/`_parse_search_page`/`_parse_detail_page` → 可选 `post_process` → `Website` 枚举加值 → `crawlers/__init__.py` 导入注册。
- 下拉能力文案短词规则（严格执行）：当前网站/指定网站下拉能力文案用短词（有码番号→有码、无码番号→无码、个摄番号→个摄、欧美番号→欧美、国产传媒→国产、国产短剧→短剧、动漫里番→动漫），与候选区悬停全称解耦；类型刮削、指定网站、当前网站三者独立互不影响。
- `DomainRotator`（`utils/domain_rotate.py`）：镜像轮询，声明 `_domains` 类属性，已接 javbus(7)/freejavbt/xcity；`_init_rotator(domains, custom_url)` 支持自定义 URL 优先。
- `AioSiteCrawler`（`crawlers/aio_site.py`）：Vue SPA + JSON API 的字段对齐参照（网页版已下线，JSON 版爬虫走 `_AioApiCrawler`）。
- `check_urls()` 返回检测 URL 列表；动态域名站覆写（javlibrary 用 `get_javlibrary_domain`）。
- **18+年龄门统一模块**（`crawlers/base/age_gate.py`）：五站成人Cookie常量（MGStage`adc=1`/Hbox`age_check_ok=true`/DMM`age_check_done=1`/GetchuDL`adult_check_flag=1`/JavBus`age=verified`片段）+`is_age_gate_page`（MGStage年齢認証/Getchu年齢認証ページ/JavBus年龄验证三站特征并集+Hbox门壳`page":"/age_check`+`/age_check?redirect=`）+`extract_adult_entry_url`（只回成人入口，剧场版/未成年分支永不返回；Hbox门页无链接，返回None属预期）+`follow_adult_entry`（命中即点选重取一次，无链接/重取失败原样交回）+`is_hbox_age_gate_shell`（落地URL含`/age_check`或命中门壳标记，供连通性与Hbox爬虫先确诊）。MGStage的`_get_page_text`经它兜底，Hbox的`_fetch_detail`先认门壳直抛年龄验证错误（非门壳才3次重试），JavBus的POST确认+验证码层保留站内实现（验证码需用户去真实浏览器过一遍）。

### 4.1 联动站点组（网页版 ⇄ JSON 通道）

同一数据源的多条访问通道登记为一个**联动组**，组内站点互为替代。实现唯一来源是 `config/models.py`：`SITE_GROUPS`（组成员，顺序即组内顺序）+ `WEB_TO_JSON_SITE`（JSON 优先方向，反转得 `JSON_TO_WEB_SITE`）；界面侧在「软件设置-刮削网站-类型刮削网站-编辑网站」弹窗。

规则（改联动行为只改这两张表，不要在 UI 层另写判断）：

1. **定义**：网页版 / JSON 通道 / 官方 API / 移动端 APP / 镜像站，只要读的是同一份数据，就登记为一组。
2. **加入补齐**：在「可用网站（按类型分组）」加入组内任一站点，同组其余站点一并加入（`expand_site_groups`；候选区没有的成员不补，避免加进无法刮削的站）。
3. **移除不复活**：加入后可在「启用网站」手动移除单个站点，移除结果原样保存，不会被自动加回。
4. **排序独立**：启用列表（从左到右优先级递减）里的手动排序对组内站点相互独立，移动一个不带动其余。
5. **移除只删选中项**：一次只删选中的那几个，不连带同组站点。
6. **JSON 优先 + 网页版兜底**：组内同时有网页版与 JSON 版时，`WEB_TO_JSON_SITE` 指定 JSON 版优先（`core/file_crawler.py::_prefer_json_site`），JSON 不可用或字段缺失时按 `JSON_TO_WEB_SITE` 回退网页版补齐。
7. **一站一组**：`_SITE_GROUP_OF` 由 `SITE_GROUPS` 派生、后写覆盖先写，同一站点只能登记在一个组里（LibreDMM 因此挂在 DMM 组、FC2 与 FC2CMADB 同组）。
8. **边界**：联动只作用于「编辑网站」的加入/移除，不改类型默认名单 `TYPE_DEFAULT_SITES`、不改检测网络的分组行与勾选展开。

新增一组时同步三处：`SITE_GROUPS` 加元组、`WEB_TO_JSON_SITE` 加映射（有 JSON 版时）、`tests/test_site_group_linkage.py` 的期望清单。当前 21 组见 `docs/MEMORY.md`「联动站点组规则」。

---

## 5. 网络层

- httpx（默认）+ curl-cffi（指纹伪装）。
- 指纹池默认 7 种画像轮换：Chrome 124/131/136 Win、Chrome 136 Mac、Firefox 133/135 Win、Safari 17.2 iOS；Amazon 用纯桌面 6 种池（不含 Safari iOS）；Madouqu / Madou.club / Lulubar / MissAV / JavDB 各有专属池（详见 §5.1）。
- 限流：并发数 + 全局线程延时；Amazon 另用 `AdaptiveRequestThrottle`（429 自动降速冷却）+ 指数退避。
- **CF Bypass** 走 `mdcx/cf_bypass/trawl_adapter.py`（TRAWL `/scrape` 或 FlareSolverr `/v1`）。内置 CF Bypass（cloakbrowser + cf_bypasser）已于 v2.0.6 移除。
- **代理路由**：`use_proxy` 与 `proxy_route_all` 出厂默认开启（2026-11-29 用户定规），默认全部请求经代理；关闭「全部走代理」后按「走代理网站」名单分流，默认名单覆盖除「默认直连站」外的全部数据源站点（站点值 + 必要域名混合，站点值经 `_web_dic_domains_by_value` 展开到爬虫 `known_hosts()` 全域），另含 amazon.co.jp、github.com、google.com 等必要域名。**默认直连站**（2026-12-01 用户定规：Airav、FC2CMADB、JavDay、JavDB、JavDB_JSON、JavLibrary、LibreDMM、Lulubar、Madouqu、TheJavDB、ThepornDB）不进代理名单，改由出厂「直连白名单」`direct_sites` 覆盖——白名单优先级高于 `proxy_route_all` 的 `*` 通配，所以「全部走代理」开着这批站也直连；JavLibrary 用站点值 `javlibrary` 入白名单，动态镜像（f101w.com 等）经 `_web_dic_domains_by_value` 跟随。**新增数据源站点必须同步默认名单**（或直连名单），`tests/test_default_proxy_sites.py` 逐站点校验；存量配置仅在仍等于旧出厂名单时由迁移整体升级，自定义过的不动。
- **TRAWL/FlareSolverr 适配层**：对外暴露 cf_bypasser 三端点 `/cookies` `/html` `/mirror`；trawl 走原生 `/scrape`（响应无 `responseHeaders`/`body`，适配层走 html 回退）；flaresolverr 走 POST `/v1`（`cmd=request.get/post`），响应头从 `solution.headers` 还原；配置 `cf_bypass_trawl_url` + `cf_bypass_trawl_backend`（默认 trawl）；`AsyncWebClient` 自动拉起 `TrawlAdapterServer`（随机端口 + uvicorn 子进程）；回环 https 经 `normalize_trawl_url` 降回 http（否则 60s 探活失败永久禁用）；`is_proxy_host` 名单写主域时同站动态镜像自动跟随走代理，直连白名单优先。
- **动态域名**：`get_javlibrary_domain()` 认 zlibz.com 发布的地址图（sha256 查表）得到当前中文地址，失败回退已知镜像；AIO 三站（avmoo/avsox/avheat）固定使用内置直连地址，不再动态解析。
- **网络检测**（`core/network_check.py`）：检测项由 `check_urls()` 动态生成；API 类爬虫走真实刮削探测 `_probe_crawler_by_run`；探针番号优先级 `NetworkCheckSpec.probe_number` > 爬虫 `probe_number` 类属性 > 全局 `SCRAPE_PROBE_NUMBER`（默认 SSNI-647）；Official·有码 29 站与无码五站各有独立 `Website`、各带本站探测番号（`official_sites.py::OFFICIAL_SITE_SPECS`、`official_uncensored.py::UNCENSORED_OFFICIAL_SITES`）；`_DETERMINISTIC_PROBE_MARKERS` 命中即首次定论（含年龄确认页/年龄认证/年龄验证/adcCookie/AgeVerification），其余按 `SCRAPE_PROBE_ATTEMPT_TIMEOUTS`（30s→45s）递进重试；搜索探测优先经 `crawler._fetch_search`（含各站18+兜底）而非raw`client.request`；终局说明只在两档都真超时时写「均超时」，站点可达但番号不存在单独出提示不计故障；结果持久化到 `userdata/network_check_cache.json`（`merge_site_check_cache` / `load_site_check_cache`），各站以站点值为键，同一站点多条结果只在本轮内取最差。
- **检测里的 DMM GraphQL POST 是网页版探测、不是 JSON 通道**（2026-11-13 排查）：点【开始检测】后，`Website.DMM`（网页版）走真实刮削探测 → `dmm/__init__.py::fetch_digital` 打 `https://api.video.dmm.co.jp/graphql` 补简介，与 `Website.DMM_JSON` 的 affiliate ItemList 探测（hits=1）同轮并发，两条日志挨着容易被看成同一件事。`DMM_JSON` 自身带 validator，**不**走爬虫探测（`network_check.py` 的 crawl 探测分支要求 `not spec.validator`），所以这条 POST 与 JSON 通道无关，也与「查看JSON / 浏览器」按钮无关——那两个入口只在下拉框里点按钮才触发。
- **FC2 文章页必须带 fc2 Cookie**（2026-11-13 排查）：`adult.contents.fc2.com/article/{id}/` 不带 Cookie 时返回「登录 FC2」空壳页（约 14KB，无 `items_article_*` 结构、无 ld+json），DOM 与 ld+json 解析全空 → FC2_JSON 的演员/标签/发行日/时长/厂商/剧照/标题全丢。刮削器 `FC2JsonCrawler._get_cookies` 一直带配置项 `fc2` 的 Cookie；`controllers/main_window/json_view.py` 的 FC2 分支原先没带，已补（同源 `fc2_cookie_to_dict`）。

### 5.1 JavDB 专属 UA 指纹池与多 Cookie 轮换（2026-11-18）

**背景**：JavDB 有 CF 墙且风控严格，账号曾因「浏览速度远超正常用户」被临时停用。此前 JavDB 走通用默认指纹池（7 种随机）、Cookie 用单一静态值（`manager.config.javdb`），无轮换机制。

**UA 指纹池**（`mdcx/network_fingerprint.py`）：
- 新增 `_JAVDB_FINGERPRINTS` 专属池，6 种指纹：Chrome 136 Win / Chrome 131 Win / Chrome 136 Mac / Firefox 135 Win / Firefox 133 Win / Safari 17.2 iOS。
- `select_fingerprint()` 对 `javdb582.com` / `javdb.com` 及子域名命中专属池。
- 轮换由 `web_async.py` 统一驱动：lifetime 20–45 分钟 + 请求数 120–240 双重过期；CF 挑战失败时 `exclude_fingerprint_id` 排除当前指纹重试。
- 指纹与 `_solver_cookie_jar` 的 cookie 配对（CF 挑战成功后钉住），cookie 失效时解钉并轮换指纹。

**多 Cookie 轮换**（`mdcx/crawlers/javdb.py`）：
- `parse_javdb_cookies(raw)`：按换行分割、`strip()` 去空、去重保序，返回 `list[str]`。
- `JavDBCrawler.__init__`：从 cookie 池 `random.choice` 选一个作为本次刮削的会话身份（sticky per-instance），模拟单一用户连续浏览；不同文件刮削用不同 cookie 分散单账号请求压力。
- `_current_cookie()`：返回选中 cookie；`_rotate_cookie(exclude_current=True)`：登录态失效时切换到另一个。
- `_get_headers()`：返回 `{"cookie": self._current_cookie()}`，无 cookie 时返回 `None`。
- `actor_name_javdb.py::default_javdb_cookie()`：演员番号搜索也随机取 cookie。

**兼容层**：
- `core/network_check.py`：连通性检测取第一个 cookie（`parse_javdb_cookies(config.javdb)[0]`）。
- `controllers/main_window/net_check.py::_check_javdb_cookie`：UI 检测取第一个 cookie，多 cookie 时提示「共 N 个 Cookie 轮换」。
- 配置字段 `javdb` 不变（`str`），用户在文本框每行粘贴一个 cookie 即可；单 cookie 旧配置完全兼容。

**测试**：`tests/test_network_fingerprint.py`（专属池命中 + 重试排除）、`tests/test_javdb_meta_throttle.py`（cookie 解析去重、实例随机选择、轮换切换、空 cookie 4 例）。

---

## 6. 缓存系统

- TMDB 双层缓存：Excel + 内存，限流 3.5 req/s、并发 3。
- Amazon ASIN 库 `amazon_asin_database.xlsx`：`save_asin_to_excel` 按番号去重、`query_asin_database` 查询、`update_asin_record` 原地更新 poster_url。
- 出厂库 `resources/userdata/amazon_asin_database.xlsx`（git 跟踪）+ 用户库 `userdata/amazon_asin_database.xlsx`，首启复制。
- `merge_asin_db_from_backup` 按番号合并：md5 标记跳过、只增不删、不覆盖用户已填值；新增行按番号整体重排。

---

## 7. 配置系统

- Pydantic `Config`（200+ 项）JSON，旧 INI 自动迁移。
- `ConfigManager` 单例管理加载/保存/热切换。
- `Computed` 派生对象随配置变更重建。
- 敏感字段导出脱敏为 `***`。
- `config_version` 永久固定为 2，三处必须一致：`migrations.py::CURRENT_CONFIG_VERSION`、`Config.config_version` 默认值、`resources/config/default_config.json`（`tests/test_config_conversion.py::test_config_version_frozen_at_two_everywhere` 钉死）。
- **`config_version` 不能当迁移判据**：`version >= 3` 恒假会导致每次启动重复迁移。结构性判据用 `_SEPARATE_MODE_KEYS`（`separate_success_file_move` / `separate_failed_file_move` / `separate_success_file_rename` / `separate_del_empty_folder`）。规律：判据和它的前提必须一起改。

---

## 8. 依赖

核心：PyQt6 6.11.0、httpx、curl-cffi>=0.17.0、lxml + parsel + beautifulsoup4、Pillow + opencv-contrib-python-headless、Jinja2、openpyxl、uvicorn。

**cp315 wheel 下限清单**（改依赖务必守住）：

```
aiohttp>=3.14.5      av>=19.0.2          lxml>=6.2.1
pillow>=13.0.0       numpy>=2.5.5        pyinstaller>=6.22.3,<7
aiofiles>=25.1.0     cffi>=2.1.1         jiter>=0.19.0
markupsafe>=3.0.4    pydantic-core>=2.50.5  PyQt6-sip>=13.13.1
pyyaml>=6.0.4
```

- `requires-python` 固定 `>=3.15`（3.15 是当前唯一构建目标），不带 upper bound。
- **依赖升级同步军规**（真源顺序：`uv.lock` > `pyproject.toml` > `requirements.txt`；`pyproject.toml` 与 `requirements.txt` 不一致时，以 `pyproject.toml` 为准修改 `requirements.txt`，例外 cap 除外）：
  1. `pyproject.toml` 的版本要与本机保持一致：本机（`.venv`，`uv sync --locked` 之后的状态）某个包做了**升级**，`pyproject.toml` 与 `requirements.txt` 里对应包的版本下限必须同步上调到已安装版本；**降级不用理会**（不下调下限）。
  2. 标准流程：`uv lock --upgrade-package <pkg>` → `uv sync --locked` 验证 → 同步 `requirements.txt` 镜像行 → 若涉及 cp315 wheel 起步包，同步更新 `tests/test_dependency_floors.py` 的声明/锁定元组/文档 → ruff 走 `python -m scripts.sync_ruff_version`（自动同步三处声明点）→ 跑通 floors/sync 相关测试。
  3. 例外 cap 保持不动：`pyqt6<6.12`（上游 .pyi 语法问题，见 `requirements.txt` 注释）、`ruff<0.18`（由同步脚本按 lock 自动推导 upper bound）。
（3.15 是当前唯一构建目标），不带 upper bound。
- 112 个锁包里 109 个有 wheel（mdcx 自身除外；sdist-only：oshash/zhconv）。pyyaml 6.0.4 起提供 cp315 wheel（含 libyaml C 扩展），dev 组显式钉 `>=6.0.4`，3.15 下直接装官方 wheel，无需纯 Python 构建的兼容开关。
- ruff 版本以 `uv.lock` 为唯一来源。升级 ruff 后运行 `python -m scripts.sync_ruff_version`，自动同步 `pyproject.toml`（`ruff>=X,<Y`）、`requirements.txt`（`ruff>=X`）和 `uv.lock` 根 metadata 的 specifier；`--check` 只校验不改文件。`scripts/check.py` 发现漂移会自动同步并以非 0 退出，提交同步结果后重跑即可。标准升级流程：`uv lock --upgrade-package ruff` → 同步脚本 → 全量 format/check；`tests/test_ruff_version_sync.py` 钉死一致性。

---

## 9. 测试

- pytest + pytest-asyncio；标记 `network`（默认跳过）、`integration`（默认跳过）。
- 命令：`uv run pytest tests/`；离线子集 `uv run pytest tests/ --tb=short -m "not network" -x`。
- CI 分工：Linux 跑 ruff/mypy/完整离线测试/数据库检查/线程安全检查；Windows（`windows-2025`）跑同一组离线 pytest + PyInstaller 冒烟构建；Release 在 macOS/Windows/Ubuntu 分别构建 DMG/EXE/Linux 单文件。
- `CI Pipeline.yaml` **只监听 `pull_request`（目标 main），不监听 push** → 直推 main 无 CI 门禁，改为两道：提交前 `uv run quick-check`，推送前 `uv run check --skip-hook-install`（守卫 `tests/test_ci_workflow_triggers.py`）。
- 主要测试文件：
  - `tests/test_ui_structure.py`：groupBox 不重叠、无负间距、objectName 唯一、界面文件构建流水线同步（跑 `scripts/build_ui.py all` 后 git 工作区无变化）。
  - `tests/test_actor_clean.py`、`tests/test_check_actor_db.py`（jp 重复/tmdbid 重复/url 错配/孤儿 hyperlink）。
  - `tests/test_actor_db_button_consistency.py`：`_ACTOR_DB_IDLE_TEXT_MAP` ↔ `.ui` 控件 ↔ `MyMainWindow` 顶层 pyqtSignal ↔ `actor_db_finished` 四层一致。
  - `tests/test_window_state_matrix.py`：窗口状态矩阵、滚动条厚度、统计栏/NFO 各处对齐。
  - `tests/test_advanced_page_tail_align.py`、`tests/test_actor_manager_*.py`。
  - `tests/test_py315_release_workflow.py`（15 项）、`tests/test_workflow_action_pins.py`、`tests/test_sr_bundling.py`。
  - `tests/test_version_consistency.py`、`tests/test_version_metadata.py`、`tests/test_version_check_*.py`。
- `actor_db` 并发信号契约：`actor_db_finished = pyqtSignal(str)` 带 task_id；所有 `_run_actor_db_*` 走 `_run_actor_db_async(btn_attr, busy_text, log_prefix, coro_factory)` 模板，防重入靠 `_actor_db_running` 集合。
- `scripts/check_ui_layout.py` 只作手工诊断（warning 不阻断），结构约束锁在 `test_ui_structure.py`。
- **测试文件命名禁止带日期后缀**（2026-11-18 用户定规）：测试文件一律用 `test_<功能名>.py`，禁止写成 `test_<功能名>_YYYY_MM_DD.py` 或 `test_<功能名>_YYYY_MM.py`。日期信息写进 `docs/Changelog.md` 的对应日期段，不要塞进文件名。新增测试用例优先追加到已有同主题测试文件，不另起新文件。**已有功能、逻辑、界面等已有测试覆盖的内容，一般不新增测试用例，优先直接修改原测试用例**（2026-11-24 用户定规）；语义相同或相近的用例应合并，不再使用或已失效的用例应删除。只有新增功能或新边界确实没有既有用例可承载时才新增，并优先追加到已有同主题测试文件。已有的 15 个带日期后缀的测试文件已全部重命名为无日期版本。
- **全量用例上限 5000**（2026-11-27 用户定规）：同一行为优先合并为表驱动用例，循环内逐项断言并保留独立边界。`tests/conftest.py` 在收集完成后强制检查总数，达到 5000 直接失败，新增用例前必须先合并或删除已有冗余用例。

---

## 10. 代码规范

### 10.1 界面问题的取证与验证

1. 界面问题一律以「渲染出来的像素」为准，不以控件属性为准。量像素用 `widget.grab().toImage()`，必须从整窗合成图 `win.grab()` 取；属性全绿不构成「已修复」证据。
2. 量之前先断言目标真的显示了：`page_setting` 在 `stackedWidget` 下标 **4**（不是 2），`page_setting.isVisibleTo(win)` 不通过前任何测量都不算数；短窗口切 NFO 页（tabWidget 下标 8）会让进程崩，造溢出靠正常窗宽 + 逐页切换。
3. 「异常落在哪几个」会变 = 在和事件循环赛跑，不是病因。遇到随机性先假定竞态，把定时修复下沉到控件自身事件钩子，别挂 `QTimer.singleShot(0)`。
4. 改了几何不等于改了绘制。样式表驱动的子控件要重新 polish（`style().unpolish(w); style().polish(w)`），`update()+repaint()` 完全无效。
5. 「控件内部数据对」与「用户看到的对」是两类断言，测试各写一条。离屏 pytest 不绘制，`grab()` 拿到空后备存储，像素断言放宽为 None 或期望值。
6. 诊断脚本要自动驱动，不能依赖用户手工点。
7. 宣称「已修复」前先问「这个探针能不能判别出故障」。
8. 宣布失败要干脆。

### 10.2 高 DPI 字体取证顺序

1. 先量 `app.primaryScreen().devicePixelRatio()`（本项目 dpr=1.25，Windows 125%）。参考截图是设备像素：657×677 含 40px 原生标题栏 → 客户区 657×637 设备像素 = 524×509 逻辑像素。
2. QSS `font-size: Npx` 是逻辑像素会被 dpr 缩放；`QLabel.setFont()` 会被祖先样式表覆盖完全失效，字号只能靠 QSS 或富文本内联。
3. 别只看 `font().pixelSize()`，要量墨迹：`grab()` 取设备像素图，判 `min(R,G,B) <= 140` 求包围盒。`geometry()` 是逻辑像素、`grab()` 是设备像素，必须 × dpr 换算。
4. 区分「尺寸」（墨迹 bbox 宽高 / 每字 advance）与「墨迹密度」（墨迹像素数 ÷ bbox 面积）。
5. 同尺寸不同密度 = 字体回退 / 渲染路径差异（QPushButton 走 drawItemText + CJK 回退，density 0.409；QLabel 走 QTextDocument，density 0.364，差 12% → 同样高度但更淡）。
6. 别把富文本当嫌疑人，除非做过 A/B。
7. 颜色也改变视觉重量，要「一样大」时优先保证不小于（本项目最终取 16px）。
8. 定向字体取证必须 `QT_QPA_PLATFORM=windows`（offscreen 下 `QFontDatabase.families()` 返回 0 个字体）；这只用于目标用例的可视化核对，全量测试仍保持 offscreen。

### 10.3 离屏渲染校验流程

- monkeypatch 掉 `run_startup_health_checks` / `show_netstatus` / `check_version` / `save_remain_list` 等副作用。
- **不要 stub `set_style()`**，否则 QSS 不生效。
- `resources.qtr` 指向真实 resources 目录。
- 遍历目标尺寸区间逐档断言几何，把关键档位 `grab()` 存 PNG 肉眼复核。
- 断言落在不变量上，不要写死 y 值。

### 10.4 UI 同步军规八条

1. `setGeometry` 不触发 resizeEvent（须 `resize()`）。QStackedWidget 只 resize 当前页，`currentChanged` 要先 resize 所有 pages 再算内部几何。
2. 容器几何变化后 `invalidate()+activate()`。pyuic 生成的 QLayoutWidget 必须调在它 `.layout()` 返回的网格上，不能调在控件自身（调错会静默失效或让 pytest 进程 access violation）。
3. 一律用「设计基准坐标 + extra」固定公式，双向幂等，绝不增量累积。
4. 同步清单与设计器控件清单一一对账。
5. min 尺寸宽用 `layout.minimumSize()`、高用 `layout.sizeHint()`，禁取 childrenRect。
6. 底部余量按页属性，由 `set_content_bottom_margin()` 覆盖。
7. `.ui` 残留 maximumSize 会静默夹断自定义拉伸。
8. 改公式前 grep 公式变量名，同步既有断言。

补充约定：

- 主窗口 centralwidget 无布局、全部绝对定位。`resizeEvent` → `_sync_page_layouts`（`layout_master.py`）。设计基准宽 820，`cover_scale = 主页面宽 / 820`；两类锚定：右缘锚定、左缘对齐。
- 最大化用 `self.isMaximized()`；`changeEvent` 收到 WindowStateChange 后 `QTimer.singleShot(0, self._sync_page_layouts)` 补一次重排。
- 命名页是**有意例外**：非最大化也会随宽度上下平移。`groupBox_8` 高度 = 网格 sizeHint + `_NAMING_BOX_PAD`；预览框 `setFixedHeight(128)`；说明文字 `setFixedHeight(heightForWidth(width))` 前必须先解除上一轮固定高。
- `CustomScrollArea` 宽幅容器登记表存设计几何，`sync_wide_children_width()` 每遍按设计几何 setGeometry，**只改宽不改高**。
- 演员管理器硬规则：禁止 `setFixedHeight/setFixedSize` 锁大窗格；禁止在 resizeEvent/changeEvent 里 `setGeometry` 自身；禁止为还原/对齐留存几何快照。行数对齐只许纯内部手段（表行高 + `splitter.setSizes()`，余数进日志侧底部）。用户拖过分隔条后本次打开不再自动重排（`_user_moved_splitter`）；自有 setSizes 必须用 `_setting_splitter_sizes` 守卫包住（try/finally 复位）。
- 运行日志贴底：Qt 竖向滚动按整行换档，pageStep = (视口高-1) // 行距；末行贴底要两件事同做——压滚动上限 + 视口高吸附整行。量「内容底」用 Σ `blockBoundingRect(block).height()`；`contentOffset()` 与 `documentSize().height` 都不可用；`QScrollBar.maximum()` 单位不是像素。

### 10.5 改 UI 的标准流程

改 `.ui`（唯一权威源）→ `uv run python -m PyQt6.uic.pyuic`（相对路径）→ `scripts/fix_qt_enums.py` → `ruff format` → `tests/test_ui_structure.py`。禁止手工改 `MDCx.py`。

### 10.6 质量门禁

- **全量测试保持离屏**（2026-11-27）：全量 pytest 使用 `QT_QPA_PLATFORM=offscreen` 或沿用测试文件自身的 offscreen 默认值，不设置 `QT_QPA_PLATFORM=windows`、不批量打开真实 Qt 窗口，避免并发测试卡死。`QT_QPA_PLATFORM=windows` 只用于定向视觉、字体和像素取证；offscreen 字体不足时单独跑目标用例补验，不把全量测试切到 windows。
- ruff 行宽 120（isort/pyupgrade/flake8）。
- mypy 全项目零 `disable_error_code`。`mdcx/controllers/main_window/` 下 28 个 `*Mixin` + `init.py` + `load_config.py` + `views/` + `gen/` 用 `pyproject.toml` 的 `[[tool.mypy.overrides]] module=[...] ignore_errors=true` 豁免（**不是 exclude**，mypy 对被 import 的模块不认 exclude），CI 强制执行。pyright 只在 pyproject 保留配置，不入 CI。
- Git 钩子：仓库自带 `.githooks/`（`pre-push` 快速门禁 + `prepare-commit-msg` 自动追加 co-author 署名），一次性启用 `git config core.hooksPath .githooks`。
  - **Windows 四坑**：①Git Bash 里没有 `python3` 只有 `python.exe`，钩子做 `uv` → `python3` → `python` 三级探测；②`.githooks/*` 在 `.gitattributes` 钉 `text eol=lf`（否则 core.autocrlf=true 让 sh 钩子静默失效）；③两钩子入库模式必须 100755（100644 时 Linux/macOS 静默跳过、Windows 反而照跑掩盖问题）；④Windows 上 pip 常把 exe 装进 `%APPDATA%\Python\Python315\Scripts`（不在 PATH），`check.py` / `quick_check.py` 用 `resolve_tool()` 兜底退回「当前解释器 `-m ruff` / `-m mypy`」。
  - 不要求 pre-commit（`.pre-commit-config.yaml` 是历史遗留）。

### 10.7 变更日志纪律

> **铁律（2026-10-23 用户定规）**：**界面改动默认不写 `docs/Changelog.md`**。只有需求里明确出现
> 「写进 changelog / 记一条变更日志 / 更新变更日志」这类字样时才写；没写明就一律不占 Changelog 行，
> 哪怕改动量很大、截图对比很显眼。判定口径见下表。

**只记功能逻辑的变更。** 判定标准只有一条：改完之后用户可观察到的行为是否变化。行为没变就是纯界面，不写。

| 类别 | 是否写入 | 例子 |
|---|---|---|
| 纯界面 | 不写 | 按钮平移若干像素、间距调整、setGeometry 常量微调、QSS 配色/字号/圆角、图标替换、控件 z 序、提示词措辞、控件 id/类名整理 |
| 界面 + 行为 | 写 | 增删/隐藏控件改变可达路径、改点击后的默认值或分支、新布局导致窄窗不可用、顺带加了状态记忆 |
| 纯功能 | 写 | 抓取/翻译/命名/图片/网络/配置字段/依赖等任何逻辑或行为变更 |

配套规则：

- 纯界面改动仍要按 10.1 取证并留回归测试，只是**不写 Changelog**（用户 2026-10-23 定规）。
- 拿不准是「纯界面」还是「界面 + 行为」时，按「用户能不能察觉到行为变化」判断；只是控件换了位置/间距/措辞，一律算纯界面。
- 顺带改到功能语义时按功能条目写。
- 同一日期段已有功能条目提到该界面区域时并进那条。
- 历史段不动，本纪律只对新增条目生效。
- Changelog 每条只写「做了什么 / 改了什么 / 修了什么」，不写原因与排查过程；原因与过程写进本文件与 `docs/MEMORY.md`。

### 10.8 站点收录边界

改 `TYPE_DEFAULT_SITES` 七组默认名单前先问「这站在这一类番号上真的有条目吗」：

- `AVEntertainments` 只无码番号（正規無修正 DVD 販売/配信商城）→ 只在无码组。
- `Getchu` 对大陆 IP 过不了 CF 墙 → 前六组不收（Getchu 只随动漫里番一组）。
- `Official·有码 33 站`按番号前缀锁定对应官网，国产/欧美/个摄没有收录 → 只在有码组；无码五站只收无码 → 只在无码组。
- `MyWife` 不属于任何类型 → 七组都不该有。
- 移除站点只动默认名单，不动爬虫注册与 `Website` 枚举。

### 10.9 界面文案纪律

菜单项/提示词/状态提示/日志提示一律**不写空格、不写括号、不写分号**（`（）`、`()`、`；`、`;` 都不行）。

**日志与所有界面文字：英文语境之间的空格照留，中文之间的空格不留，行首图标后保留一个空格**（用户 2026-10-28 定规，2026-11-12 修订口径）。日志出口统一经 `mdcx/utils/__init__.py::strip_log_spaces()` 洗一遍：`LogConsole.log_text()`、`LogConsole.add_log()`、`Signals.show_log_text()`、`LogPageMixin.show_log_text()` 以及 `add_html()` / `add_html_plain_text()` 把行内连续空白（空格 / Tab / 全角空格）当成一段再判断——两侧都是半角可见字符（英文单词之间、单词与数字之间、英文标点之后）时留一个空格（`I Want Clips:Blacked Out Fm`、`Start time`、`HTTP 403`、`videos, Please`），只要有一侧是中文、全角标点或图标就删掉（`连接 Gfriends 网络` → `连接Gfriends网络`）；同时保留 `\n`、HTML 标签内部语法（如 `<font color="red">`）、双引号里的原文（响应体/引用）、每行行首图标后的一个空格（如 `🔐 授权状态：`）、URL 与紧随其后的「失败」之间的空格，以及源码里本来就写漏空格的固定搭配（`MDCx 20261027`、`GET https://a.com`、`CF Bypass`、`HTTP 403 body=`）；新写的日志与界面文案仍不要主动加多余空格。

**刮削到的字段值按站点实际值走，不单独删空格、不做字符替换**（用户 2026-11-12 定规）。2026-11-12 起 `mgstage` / `prestige` / `prestige_web` 的演员名不再 `replace(" ", "")`（`prestige_web::_split_names` 只按 `[,、，]` 分隔、不按空白切开名字），`美月 さくら` 这类带空格的姓名按实际保留；标题/简介/系列/片商/发行写入 NFO 前也不再过 `normalize_xml_text()` 的字符清洗（细则见 §3.8）。番号归一、标题匹配、搜索 query 那类临时比较键里的去空格属匹配逻辑，不在本条范围内。

- 正例：`复制本组：30个站点`、`复制列表：45个站点`、`已启用：12个站点`。
- 反例：`复制本组：30 个站点`、`复制本组「有码」（30个站点）`、`已启用（12 个站点）`。
- 数字与「个/次/条/项」之间不留空格，需要停顿用冒号或顿号。
- 界面文案没有 lint 守，靠测试按字面逐字比对（如 `tests/test_site_source_copy_menu.py`）。
- 本纪律属纯界面措辞，不单独占 Changelog 一行；但版本段里已有条目若引用这些文案要一并更新。

### 10.10 提交与推送纪律

**默认不碰 git。** 只有需求里明确出现「提交」「推送」「commit」「push」「提交到 GitHub」「推到远程」这类字样时，才允许动 git；「改完了」「修好了」「继续」「优化一下」都不构成授权。

- 授权只对当次需求有效，不跨需求延续。下一轮需求默认重新回到「只改工作区、不动 git」。
- 未获授权时交付口径是「文件已改好 + 未提交」，不 `git add`、不 `git commit`、不 `git push`，也不擅自建分支。
- 说「提交」= 只 `git commit`；说「推送」「推到 GitHub」「推远程」才 `git push`。两件事不合并推断。
- 理由：本仓库直推 `main` 不触发 CI（见 10.6），误提交会直接进主干历史；事后回滚要 `git revert` 甚至 `reset`，恢复成本远高于少提交一次。
- 获授权后的动作仍守 10.6 门禁与 `docs/MEMORY.md` 的「检查与提交纪律」：`git add -- <具体文件>`、提交前看 `git status` 查残留、按需 `uv run quick-check` / `uv run check --skip-hook-install`。
- **推送网络口径以 `docs/MEMORY.md`「协作与质量」章为准**（2026-11-17 更新）：命令行优先直连，直连失败才走 7897 代理 + openssl；下面 10.6 的门禁流程不变。

### 10.11 大模型输出纪律

默认**只返回修改后的片段**，不重复输出未改动的全文；注明文件路径与定位（函数名/小节名/行号）。
新建文件、用户明确要求全文、或只给片段会产生歧义时才输出全文。口径见 `docs/MEMORY.md`「协作与质量」。

### 10.12 共用逻辑必须单独成文件或函数

共用的功能/方法一律抽成独立文件或函数，不允许复制粘贴出第二份；跨模块复用或体量大时抽独立文件
（如 `core/file_association.py`、`tools/emby_actor_ui_kit.py`）。旧位置保留薄封装转调，改共用实现前先 `grep` 全部调用点；
共用函数要有语义化名字、写清约束的 docstring，并被至少一个回归测试覆盖。细则见 `docs/MEMORY.md`「通用纪律」。

### 10.13 xlsx 导出列宽纪律（2026-11-18 用户定规）

**设定列宽是多少，导出后打开文件看到的就必须是多少**，不允许「设定 15 导出 14.22」这类偏差。

- 根因：openpyxl 的 `column_dimensions[..].width` 写的是原始字符数，WPS/Excel 显示时会扣掉
  网格内边距，实测显示值恒比写入值小 **0.78**（2026-10-17 用 `ET.Application` COM 实测，
  见 `tools/emby_actor_export.py::WPS_COLUMN_WIDTH_OFFSET` 的注释）。
- 规则：任何写 xlsx 列宽的代码，写入值一律 = 显示设定值 + `WPS_COLUMN_WIDTH_OFFSET`，
  统一从 `tools/emby_actor_export.py` 导入该常量，禁止各处再手抄 0.78 或裸写设定值。
- 回归：`tests/test_missing_audit.py::test_excel_column_widths_written_as_displayed`
  （演员番号/缺失番号导出表）、`tests/test_actor_export.py`（演员数据表）。
- 2026-11-18 落地：「查询演员番号」/「检查缺失番号」共用的
  `tools/missing.py::_write_missing_excel` 补上补偿；同时应用户要求把时长/类型两列
  从 12 收窄为 6（`_COLUMN_WIDTHS = (15, 12, 12, 6, 6, 12, 60, 100)`）。

### 10.14 DMM 演员番号去重的联网复核与两处根因（2026-11-18）

用户质疑「三上悠亜 700 多个原始番号去重后只剩 428 个，是不是丢了」。复核不靠推断，
直接把 `actor_sources._fetch_dmm_api` 的原始返回落盘再逐条比对：

- **方法**：给 `src._http_json` 套一层 spy（记录 `{url, data}` 后转调原函数），实拉四位演员
  （三上悠亜 / 明日花キララ / 深田えいみ / 波多野結衣）的 digital + mono 两条产品线，抽出每条的
  service/cid/title/url/date/volume/actresses/maker/label/series；再按 `normalize_key` 算
  「原始键集合 − 命中键集合」得 `lost_keys`、反向得 `extra_keys`，并按标题相似度（difflib）
  把同一键下的不同标题分组，逐组人工判定是不是真不同作品。脚本与原始 JSON 落系统临时目录，不进仓库。
- **判定口径**：标题差异组只要 cid 剥壳后同键，就是介质/版本/分卷变体，不算丢番号。实测最极端的几组：
  OFJE-227（DVD4枚 vs Blu-ray4枚）、EHM-001（`h_295ehm00001` vs `n_650ehm0001`，素人厂两条厂商码）、
  VRAD-801（4 个 VR 話 + `n_1155vrad801`）、DVAJ-391（td028/037/043 三档特価 + `537dvaj391` + bod）、
  DASD-785（Standard vs High-Quality）。四位演员 `lost_keys` 全为 0，用户附件 428 行与联网结果
  双向差集为空 —— **去重本身没有丢番号**。
- **根因一（重复没去干净）**：剥壳只覆盖了 bod/dod/4k，租赁与促销版的 `r`/`x`/`f`/`re`/`redod`/`sodod`、
  総集編的 `ai`/`soai`/`mtn`/`jo01`/`sa1`、赠品的 `tk1`/`tktb`/`dl`/`dp`、分卷字母 `a`，
  以及 `td0NN` / `d1`…`d6` 促销前缀都漏了，三位演员分别残留 11 / 6 / 89 个非标准形态番号。
  **两次失败尝试**：① `(?<=\d)[a-z][a-z0-9]*$` 直接剥字母尾 → 白名单回放 73066 条回退，
  数字结尾的厂商码后面整段「厂牌+编号」都被当成标记（`h_1743aabh00001`→`H-1743`）；
  ② 收窄成 `(?<=\d)(?:[a-z]+\d{0,2})+$` → 仍 1858 条回退，2 位编号的路由组合（`h_086abba01`、`13acb01`）
  与「厂牌+标记」在字符串层面同构，靠尾部正则区分不了。**可行解**：先结构化 fullmatch 认出核心
  `((?:[hn]_\d+|\d+)?[a-z]{1,10}\d{2,7})`，剩下的才算标记；促销前缀在切分前剥、`4k` 在切分后剥
  （KIRI 厂商码恰为 4）。101146 例回放 0 回退、1263 修正、9 中性。
- **根因二（真丢番号，与去重无关）**：翻页护栏写死 `offset <= 3000`。波多野結衣 digital
  `total_count=3937`、mono `4581`，两条线各截掉 937 / 1581 部，2518 条原始记录根本没进取号流程 ——
  这才是「大目录演员导出缺号」的真凶。改成按每页 `result.total_count` 收手，护栏放宽到 20000
  只防异常跑飞。修复后波多野結衣 8518 条原始 → 4193 个番号（原 3263，找回 930 个）。
  护栏是「单演员 × 单产品线」口径、不跨演员累计：多演员在 `tools/missing.py` 的
  `for actor_name, actor_type in actor_entries:` 里串行逐个查，`offset` 每条产品线重置为 1，
  传进 `_fetch_dmm_api` 的 `names` 只是同一演员的名字变体（`_pick_name(names, 2)` 试到解析出
  actress_id 就 break）。**真正会先截断的是超时**：DMM_JSON 原先没进 `_SITE_TIMEOUTS`、
  吃 `Source.timeout` 默认 120s，照 HBOX_JSON 先例放宽到 300s；DMM 网页版仍 60s 且转调同一 fetcher。
- **回归**：`tests/test_dmm_cid_number.py` 29 → 63 例。

### 10.15 「格式化番号名」为什么接在 `_merge` 而不是取完再格式化（2026-11-18）

用户要求把 DMM/DMM_JSON 那套剥壳口径推广到**所有站点**，做成独立文件独立函数、
由工具页复选框控制、默认不勾选、旧配置自动升级。三个设计判断记录在此：

- **为什么不能只调 `display_number`**：`_merge` 本来就已经对每个站点的番号调
  `display_number`（`9SSIS287` 原样大写返回），所以「格式化」必须比它更强 ——
  真正剥壳的是 `dmm_number_from_cid`。新模块 `utils/number_format.py::format_number`
  就是「`dmm_number_from_cid` + MyWife 例外」这一层工具页策略，剥壳规则本身不搬家。
- **为什么接在 `_merge`**：grep 全部调用点确认 `_merge` 有 37 处调用，而
  `NumberHit(` 在 `mdcx/` 里只有一处构造（就在 `_merge` 内）—— 它是全部站点番号的
  唯一漏斗。在这里按 ContextVar 分流，逐站原始结果（`per_site_out`，供取号准确率对比表）
  与合并结果天然同口径。**若改成「`collect_numbers` 返回后再统一格式化一遍」会有真问题**：
  对比表里逐站番号仍是旧形态、汇总表是新形态，同一番号在两处对不上。
  漏斗口径的漏网之鱼是 MyWife：它在 `_merge` **之后**用
  `replace(hits[key], number=authority_number(...))` 把 `Mywife No.1693` 恢复成站内权威号
  （两处：WP REST 与官网兜底），因为 `display_number("Mywife No.1693")` 会压成 `MYWIFENO.1693`。
  这一处、以及「将来自己拼 `NumberHit` 不走 `_merge` 的新刮削器」，由 §10.16 的**站点出口**
  兜住 —— `format_number` 的 MyWife 分支本身就返回权威形态，出口再走一遍是幂等的，
  不会把恢复结果覆盖掉。
  ContextVar 而非参数透传，是因为 `_merge` 被 37 处 fetcher 调用，逐个加参数改动面太大；
  `asyncio.gather` 派生的子任务会 copy context，开关照样传得进去（与既有
  `_OFFICIAL_NAMES` / `_JAVDB_KEYWORD_ONLY` 同一套写法，`finally` 复位）。
- **为什么本地键也要格式化、但缓存不能**：勾选后网络番号变成 `SSIS-287`（键 `SSIS287`），
  本地若仍按原值 `9SSIS287` 算键（`9SSIS287`），去重就失效、本地已有的片被报成缺失。
  所以 `_scan_local_numbers` 的返回键与 `_report_actor_result` 的 Flags 回退集合都要过
  `format_number`。但 `Flags.local_number_set` / `local_number_cnword_set` 与
  `number_list.json` 是**其它工具共用**的，写格式化值会污染它们，故仍写原值 ——
  「比对键」与「共享数据」分开处理。`format_number` 必须幂等：写表前的
  `enrich_missing_metadata` 会再按 `normalize_key(hit.number)` 建索引，不幂等就会漂移。
- **文案与对齐**：`label_8`（移动…Movie_moved 提示）是 x=50 / 宽 591，右缘 641 ≥
  组宽 701×0.9=630.9，被 `CustomScrollArea._classify_inner` 判为 `_DOCK_RIGHT`。
  两条新提示语必须同 x 同宽，才能在页面拉宽时同样右缘锚定、保持左缘上下对齐；
  宽度改一点就会掉进 `_KEEP` 分支，宽态下与 `label_8` 错开。三枚复选框宽 112、
  右缘最大 480 < 630.9，判为 `None`（保持原位），不受拉宽影响。
- **回归**：新增 `tests/test_format_number_option.py` 69 例（§10.16 扩到 224 例）；
  既有 5 个测试文件随文案更新断言，并给 fake Ui 补上两枚新复选框属性。

### 10.16 文案遮挡的像素预算 + 70 站全部接入格式化番号名（2026-11-18 二次修订）

用户当日追加三条：①「刮削排除目录:」改中文冒号以便与「本地文件路径」「番号链接地址」
等左对齐；② 三枚复选框文案回退成 6 字，否则末字被遮挡；③ 70 个网站刮削器全部接入
格式化番号名，两个工具导出的 xlsx 都要格式化。

- **①的排查结论：冒号从来就是全角，问题是标签窄了 1px**。先 grep `.ui` 与 git 全历史，
  `label_41` 的文案一直是 `刮削排除目录：`（U+FF1A），没有任何半角版本，所以「换冒号」
  无从下手。改用 offscreen Qt 真实度量（`QFontMetrics.horizontalAdvance` + 工具页 QSS）：
  13px 字体下 7 个全角字符需 **91px**，而 `label_41` 只有 **90px** —— 冒号被裁掉，
  视觉上就成了「这个标签比别的短一截、没对齐」。兄弟标签 `label_3`（本地文件路径：）
  与 `label_10`（番号链接地址：）都是 x=46 / 宽 **94**，所以把 `label_41` 宽 90→94
  即与它们逐像素同几何。输入框 `lineEdit_escape_dir_move` x=136 不动：控件矩形虽有
  4px 重叠，但文字墨迹到 ~130px 就结束，实际不相撞。
- **②的根因：指示器边框吃掉了 2px**。工具页 QSS 只写 `* { font-size: 13px; }`，
  但 `centralwidget` 的 QSS 会 cascading 到子页，其中
  `QCheckBox::indicator{ width:14px; height:14px; border:1px solid #B8C0CC; }`
  按 Qt 盒模型实占 **16px**（14 + 左右各 1px 边框）。offscreen 量得
  `SE_CheckBoxContents` 起点 x=22、宽 **90px**（112 − 22）。7 个汉字需 **91px**，
  差 1px 裁末字；6 个汉字 **78px**，留 12px 余量。只量工具页 QSS（不带指示器边框）
  会得到「文字区 92px、7 字放得下」的错误结论 —— 这是第一次排查踩的坑，
  必须把 cascading 的那份 QSS 一起加上才复现用户看到的现象。
  修法取「改文案不改宽度」：加宽复选框会挤到右侧控件，而 6 字文案语义无损。
- **③的实现：站点出口兜底，而不是逐站改 fetcher**。审计 70 个注册刮削器后确认
  `NumberHit(` 在 `mdcx/` 里只有 `_merge` 一处构造，`_merge` 之后改 `number` 的只有
  MyWife 两处权威号回填，`enrich_hit_meta` / `enrich_missing_metadata` 只补
  release/duration/image 不动番号 —— 也就是说 §10.15 的漏斗口径**当时已经覆盖全部站点**。
  但用户要的是「70 站都接入」这条结构性保证，所以再加一道出口：
  `_run_source` 是唯一的站点结果边界（`_run_group` → `_collect_with_sources` 都经它），
  在 `if hits:` 处按 `_FORMAT_NUMBERS` 调 `_format_site_hits`，内部复用 `_merge`
  重新格式化 + 按新键去重 + 元数据按字段补齐。这样将来新增刮削器即使自己拼 `NumberHit`
  也自动接上，不必记得调 `_merge`。四个 `clean_*` 归一函数都幂等
  （`clean_meta` 逗号拼接、`clean_date` 委托 `normalize_release_date`、
  `clean_duration` 纯数字、`clean_image` 只认 http(s)），重复走不漂移；
  不勾选时出口原样返回，连这一遍都省掉。
  **刻意不放在 `collect_numbers` 返回之后**：那样 `per_site_out` 与合并结果口径会分裂（§10.15 ①）。
- **回归**：`tests/test_format_number_option.py` 69 → **224 例**。关键是把 70 站
  逐站参数化（× 开关 = 140 例），桩 fetcher **故意不走 `_merge`、直接构造 `NumberHit`**，
  再经真实的 `build_sources_for_sites` → `_run_group` → `_run_source` → `_collect_with_sources`
  跑一遍，断言逐站与合并结果的番号都格式化、演员/日期/时长/封面不丢；
  另有 70 站齐跑 × 三类型（有码/FC2/无码，三个注册表是 import 期 `{**_SITE_FETCHERS}`
  拷贝，patch 必须三份一起换）× 开关 6 例、注册表恰好 70 站、MyWife 权威号出口兜住、
  不勾选时出口 pass 被跳过（spy `_format_site_hits`）、两个工具 xlsx 番号列端到端 4 例。
  新增 `tests/test_tool_page_text_width.py` **10 例**：从 `.ui` 读设计几何与文案，
  用真实字体度量断言「文字宽 ≤ 控件文字区宽」，不写死字数 —— 换字体或改文案后
  只要放得下就通过，放不下会报出差多少像素。

### 10.17 「获取演员原名」四个设计判断（2026-11-20）

用户要求：两组各在「格式化番号名」右侧加一枚复选框；点查询按钮时先按输入框
的名字去 JavDB 取全部原名/艺名/曾用名（JavDB_JSON 优先、失败回退网页版），
用英文逗号回填输入框供直观查看，这批名字分别去各站取号、合并成一张表，
回填文本不落盘、重启恢复手动输入名。四个容易踩坑的地方记在此：

- **不新写解析器，复用 `core/actor_name_javdb.py`**。该模块原本就为「官网只认
  日文原名」而做：JavDB_JSON 的 `/api/v2/search?type=actor` 拿 id（带 token 时
  不受网页限流影响）→ 网页搜索兜底 → 抓 `/actors/{id}` 解析
  `actor-section-name` 名字块与 `section-meta` 别名，正好覆盖用户举的两个例子。
  本次只做三处增量：`JavdbActorNames` 加 `page_names` 字段保留**名字块原序**
  （`aliases` 原本把 meta 别名排在名字块其它写法之前，`candidates()` 又强制把
  日文原名排第一，两种顺序都不等于页面顺序）、新增 `all_names()` 用于展示、
  演员页被限流时直接用 App API 的 `name / name_zht / other_name` 兜出一份清单。
  `candidates()` 一字未改，官网搜索名不受影响。
- **名字变体上限用 ContextVar 而不是逐个改 fetcher**。70 个刮削器里有 25 处
  写死 `_pick_name(names, 2)`、还有 `(names, 1)`，即使把 6 个名字传进
  `collect_numbers`，每站也只吃前两个，用户拿到的 6 个名字等于白取。逐个加参数
  改动面太大且与 §10.15 的 `_FORMAT_NUMBERS` 同一套问题，故加
  `_MIN_NAME_VARIANTS`（默认 `None`），`_pick_name` 里 `limit = max(limit, floor)`；
  `collect_numbers(all_name_variants=True)` 把它设成 `len(names)` 并在 `finally`
  复位。不勾选时 ContextVar 为 `None`，所有调用点的行为一字不变。
- **回填文本是「展示态」，绝不能回流成查询输入**。`parse_actor_entries` 按逗号
  拆多个演员，若把回填的 6 个名字当输入框内容提交，就会跑 6 轮、生成 6 张表，
  与用户要的「合并一张表」相反。所以后端解析发生在**任务内部**：以
  `parse_actor_entries` 拆好的原始条目为准，把每个条目的解析结果记进
  `resolved_names`，循环里作为 `name_variants` 传给 `_fetch_actor_numbers`；
  报表仍用原始 `actor_name`（`_excel_target` / `excel_target` 都以它命名）。
  回填只发一次 `actor_names_filled(slot, text)` 信号，由主线程 `setText`。
- **「默认不保存」靠 `textEdited` 而非 `textChanged`**。`setText()` 不触发
  `textEdited`，只有用户真实手打/粘贴才更新 `_manual_actor_names` 影子值；
  `save_config` 仅当输入框当前文本**恰好等于**最近一次程序回填文本时改存影子值
  （相等说明用户没再动过），随后 `load_config` 又会 `setText` 回配置值并清空
  回填标记。用户手动改过回填内容时 `textEdited` 会清掉该槽的标记，保存与查询
  都按编辑后的文本走，不会被影子值覆盖。两个槽（`missing` / `actor_number`）
  各记各的，互不串改。

- **回归**：`tests/test_fetch_actor_names.py` 21 例，含用户举的 6 名 / 3 名顺序、
  JavDB_JSON 命中时断言不发 `/search?`、JSON 空时断言发了 `/search?`、演员页
  返回登录页时 App API 兜底、ContextVar 设置与复位、回填信号的槽位与英文逗号、
  只跑一次 `_fetch_actor_numbers`（一张表）、配置迁移幂等等。

### 10.18 「获取演员原名」独立化、四种开关组合与 xlsx 数据源下线（2026-11-20 追加）

用户追加四条：把功能做成**独立文件 / 独立函数**（以后还有别的功能要调用）、
规定两枚复选框四种组合的取号与格式化口径、并明确「`actor_database.xlsx`
数据可能有错，无论什么情况都不要再拿它取演员原名，把功能和逻辑删掉」。

- **独立模块的边界**：`core/actor_original_names.py` 只做「输入名 → JavDB 全部名称」
  这一件事，主函数 `fetch_actor_original_names()` 自带默认 HTTP 通道（项目通用
  `AsyncWebClient`，与取号链路共享 JavDB 限速）并允许注入 `fetch_text` /
  `fetch_json` / `javdb_api`，因此离线单测不需要网络、其它功能不需要经过工具页。
  纯解析仍在 `core/actor_name_javdb.py`（`parse_actor_page` / `JavdbActorNames`
  / `resolve_jp_names_via_javdb`），两层分工：解析层不碰网络客户端，业务层不碰
  HTML。`join_original_names()` / `actor_name_variants()` 是纯函数，调用方自己决定
  拿去回填还是拿去取号 —— 展示态和取号态不再共用一份被 `parse_actor_entries`
  误当成「多个演员」的字符串。
- **四种组合的落点只有一处**：`missing._fetch_actor_numbers` 的
  `names = list(name_variants) if name_variants else [name]`。`name_variants`
  只有勾选「获取演员原名」时才由后端解析填充；不勾选时直接 `[name]`，从而
  `resolve_actor_names`（xlsx + JavDB App + 网页演员页 + 简转繁）整条自动扩展
  链路被彻底移除。格式化仍由 `_merge` 的 `_FORMAT_NUMBERS` ContextVar 决定，
  与名字来源完全正交；`normalize_key` 去重在两种格式开关下都发生。

    | 格式化番号名 | 获取演员原名 | 各站用的名字 | 番号 | 导出 |
    |---|---|---|---|---|
    | ✗ | ✗ | 仅用户输入名 | 原展示形态，照常去重 | 一张 xlsx |
    | ✓ | ✗ | 仅用户输入名 | `format_number` 后去重 | 一张 xlsx |
    | ✗ | ✓ | 用户输入名 + JavDB 全部原名 | 原展示形态，照常去重 | 一张 xlsx |
    | ✓ | ✓ | 用户输入名 + JavDB 全部原名 | `format_number` 后去重 | 一张 xlsx |
- **xlsx 下线的连带影响**：官网 fetcher 原本靠 `_official_name_candidates` 拿
  「演员库日文原名」，删库后这条链路会整组哑火。故 `_prepare_official_names`
  从 async + xlsx 读线程 + JavDB 网络兜底，简化成同步的「本轮名字去重」，
  `_official_name_candidates` 在准备阶段没跑时直接 `_pick_name(names, limit)`。
  代价是官网（MGStage 等）不再自动把中文名转日文名，用户输入什么就搜什么 ——
  这正是用户要的口径；要用日文原名时勾「获取演员原名」即可，届时
  `_MIN_NAME_VARIANTS` 会把各站写死的 `limit=2` 抬到全部名字数。
- **没有删的东西**：`actor_database.xlsx` 本身、演员库维护 / 补全中文名 / 同步别名
  等**写入**功能全部保留（`config/resources.py`、`actor_db.py`、
  `tool_handlers.py`）；删的只是「读它做演员原名映射」这一个用途。

### 10.19 「自动判断」探测路由与站点改名（2026-11-20 第三批）

用户追加：四个复选框要对全部 70 站生效；「检查缺失番号 + 自动判断」先拿
AVMOO / AVSOX / AVHeat 探测类型，再分别跑命中的类型组、汇总成一张 xlsx；
`Mmtv_JSON` 改名 `7mmtv_JSON` 并重排刮削兜底组与下拉选项。

- **探测与取号分离**：`actor_type_probe.probe_actor_types()` 只回答「该演员
  大概率属于哪些类型」，返回的番号**不并入导出**。理由：探测站与正式取号站
  有重叠（AVMOO_JSON / AVSOX_JSON / AVHeat_JSON 本身就在各固定链里），把探测
  结果并进去会与正式结果重复、且探测时用的名字可能与正式取号不同，去重口径
  会分裂。三站并发、同站按名字串行，`_DEADLINE` 给每次探测设 60s 软超时
  （2026-11-20 由 30s 放宽；预算按「每个候选名字」计，不是整站总时限，
  6 个名字时单站最坏 6 × 60s）——探测只需要知道有没有番号，不必翻完演员的全部作品页。
- **为什么 AVSOX 要试完所有名字**：AVSOX 一个名字可能只返回非 FC2 番号，
  另一个名字才返回 FC2 番号。`_site_complete()` 对 AVSOX 要求「非 FC2 与 FC2
  都命中」才提前收手，AVMOO / AVHeat 命中一次即可停，兼顾正确性与请求数。
  实测这也正是需求 3 的关键：三上悠亚用简体输入名时 AVMOO 返回 0，换成
  JavDB 取到的「三上悠亜」后返回 417 个番号。
- **多组只出一张表**：命中 N 组就调 N 次 `_fetch_actor_numbers`（各自
  `use_config_sites=False` → `_AUTO_SITE_ORDER[类型]`），结果按
  `normalize_key` 合并去重后**一次**交给 `_report_actor_result`。因此
  「只获取单演员」「获取本地番号」的过滤/去重天然覆盖所有组的所有站点，
  不必逐组各写一张 xlsx 再让用户自己合并。四个开关在默认流程与每组取号里
  用的是同一组参数，不存在「探测路由绕过某个开关」的分支。
- **三站全空要能退回原流程**：探测全空时 `routed_types=[]`，循环走原来的
  单一 `actor_type` 分支（`use_config_sites` / `sites` / `per_site_out` 全部
  原样保留），所以「查询演员番号」工具、下拉指定类型、以及探测无结果的场景
  行为与改动前一致。
- **改名只动展示值，不动内部标识**：`Website.MMTV_JSON` 成员名保留（Python
  标识符不能以数字开头，且内部标识无需跟着 UI 文案改），只把 value 改成
  `7mmtv_JSON`；`_rename_site` 与 `Website` 别名表都保留 `"Mmtv_JSON"` 旧键，
  存量配置不会因改名被静默剔除。排序按用户口径只重排两处：`TYPE_DEFAULT_SITES`
  / `default_config.json` 的**兜底刮削组**（数字 7 开头移到 `Airav_JSON` 之前），
  以及 `JSON_VIEW_SITES` / 运行时 `_site_sort_key` 的**下拉选项**；优先刮削组
  与其它列表位置一律不动。

### 10.20 工具页输入框宽度随机缩小：滚动区独立 resize 漏跑定制对齐（2026-11-21）

- **现象**：软件工具页「本地文件路径 / 番号链接地址」输入框与「开始刮削」等宽按钮在运行一段时间后变窄约 43px，右侧按钮位置不变、行内间隙变大；重启软件恢复。
- **取证**：离屏 Qt 探针在 1080 窗宽下逐项打印滚动区视口宽、`extra`、按钮 x、输入框宽。正常态 426px（`pushButton_select_file.x() - 19 - 158`）；只要让 `scrollArea_10` 自己 `resize()` 一次、不跑 `_sync_page_layouts`，输入框立刻变 383px（`设计宽 351 + extra 32`），`extra` 与按钮 x 都没变，随后 hide/show 也不恢复，只有切页 / 改窗宽 / 重启（触发全量同步）才拉回。383 与 426 的差正是「设计间隙 62px − 目标间隙 19px」，与截图量到的 43px 一致。
- **根因**：`CustomScrollArea.resizeEvent/showEvent` 会单独跑一次 `sync_wide_children_width()`，把 `_STRETCH` 输入按「设计宽 + extra」铺开；工具页这些行的终态却由 `_sync_tool_page_input_fill` 按右侧按钮的实时位置钉到「按钮左缘 − 19」。此前只有 `_sync_page_layouts` 会在通用拉伸后补跑工具页三步对齐，而 `scrollArea_10` 不在 `tabWidget` 内、没被安装 `_post_wide_sync_hook`（演员页 / NFO 页 / 高级页等都装了），于是任何一次不经过全量同步的独立事件都把终态覆盖成通用拉伸的中间态，并一直保持。
- **修复**：新增 `LayoutActorMixin._sync_tool_page_wide_hook()` 收口三步（演员库紧凑排布 → 封面补图选项行 → 输入框右缘锚定），`main_window.__init__` 给 `scrollArea_10` 安装为 `_post_wide_sync_hook`；`layout_master._sync_page_layouts` 里显式 `sync_wide_children_width()` 之后改为调用同一个方法，两条入口共用一套顺序，日后新增对齐项不会只照顾一处。钩子自带重入保护，`setGeometry` 触发嵌套 resize 时不会递归（离屏实测嵌套场景宽度仍稳定）。
- **回归**：`tests/test_tool_page_right_align.py` 追加 6 例——钩子安装、1080/1170/1600 三档窗宽下独立 resize / hide-show / 切页后宽度逐像素不动、窗宽往返与反复全量同步不漂移；断言落在「右缘 = 同行按钮左缘 − 19」这一不变量上，不写死像素值。临时摘掉钩子后其中 4 例必红，确认测试锁住的就是修复点。70 个 GUI/布局测试文件串行全绿，ruff format/check、mypy（297 文件）、线程安全门禁全绿。

### 10.21 刮削目录页「检查待刮削目录并清理文件」右缘对齐（2026-11-21）

- **需求**：按钮右缘向右移到与「文件名包含」输入框右缘严格上下对齐，输入框位置不变；宽态（最大化）时按钮保持窄态相同的宽度，不跟着输入框拉成长条。
- **取证**：离屏 Qt 实测（box61 局部坐标，`extra = 窗宽 − 1048`）：按钮 `160,430,321,40`（右缘 481 恒定）；两处「文件名包含」输入框右缘 `565 + extra`（1000→517 / 1030→547 / 1082→599 / 1920→1437）；同行「刮削时自动清理」左缘 `571 + extra`（宽态换到记录列，1920 下 800）。两者右缘天然差 6px，与 extra 无关。
- **两个不能踩的坑**：① 按钮设计宽 321 < 组框内半宽 340.5、右缘 481 < 0.9×701，`_classify_inner` 判为 None，**通用宽幅同步从不登记/搬动它**——所以宽度只能由定制方法运行时 `setGeometry` 给；若图省事直接改 `.ui` 把宽度写到 405，就会跨过 340.5 阈值变成 `_STRETCH`，宽态被拉成 `405 + extra`，恰好违反用户第二条。② 输入框在 `_STRETCH` 布局容器里，右缘随 extra 变，右缘差值不能写死，必须每遍按运行时 `mapTo` 实测（跨分支经公共祖先 content 中转）。
- **做法**：新增 `LayoutSettingsMixin._sync_guaxiaomulu_check_button_align()`，左缘/y/高一律不动，只改宽度 = 实测输入框右缘 − 160。非宽态逐遍对齐并记录窄态宽度；宽态（`isMaximized()` 或 `extra > _GUAXIAOMULU_WIDE_EXTRA=600`，与同页「自动清理」换列共用判据）冻结该宽度，直接在最大化态启动则退到「输入框右缘 − extra」的设计态宽度。右缘守卫取「组框内缘」与「自动清理终态左缘 − 6」的较小值。挂在 `_sync_guaxiaomulu_page_align` 第三步（前两步之后才能读到自动清理终态），并在 `layout_master._sync_page_layouts` 追加同一调用，钩子/全量同步两个入口共用。
- **回归**：`tests/test_clean_check_button_align.py` 6 例——两输入框同列假设、4 档非宽态右缘严格相等且只改宽度、与「摘掉新方法」基线比对、用户窗口→最大化宽度不变且输入框确实拉宽、幂等与窄↔宽往返、只跑钩子也能补齐。临时让方法 early-return 后 4 例必红。270 例相关回归 + 71 个 GUI/布局测试文件串行全绿，静态门禁（ruff format/check、mypy 297 文件、线程安全）退出码 0。

### 10.22 「去重复番号」独立模块 + 合并键与展示形态解耦（2026-11-22）

> 本节记录当时实现；站内策略、出口与逐名重试的最终口径以 §10.24 为准。

用户要求：①「格式化番号」的去重功能**迁出**成独立的「去重复番号」选项，70 个站点
全部接入，默认不勾选、写入配置文件、旧配置自动升级；②「去重复番号」再独立成
**一个模块和一个函数**，供各站点调用；③五枚复选框改名并缩间距，保证最右一枚不
超出所在组框右缘。四个容易踩坑的地方记在此：

- **「格式化」与「去重」是两件事，不能共用一个键**。格式化决定*番号名长什么样*
  （`format_number` 剥壳：`9SSIS287` → `SSIS-287`），去重决定*哪些写法算同一部影片*
  （合并键）。若沿用旧思路「格式化时顺带合并」，就会出现「不勾去重、但格式化后
  番号名相同 → 被合并成一条」，正是用户明确要否掉的对比效果。故新模块
  `utils/number_dedupe.py` 给两套口径：`dedupe_key(raw)` = `normalize_key(format_number(raw))`
  （同一部影片的各种写法收敛成一条）、`spelling_key(raw)` = `normalize_key(display_number(raw))`
  （只归一大小写/分隔符、**不**剥厂商码），`number_key(raw, dedupe=)` 按开关二选一。
- **合并键必须从原始番号算，不能从展示形态反推**。这是本轮最容易写错的一处：
  `spelling_key` 在格式化之后会变（`spelling_key('9SSIS287') != spelling_key('SSIS-287')`），
  所以 `_merge` 必须用**入参原文** `raw` 算键
  （`number_key(raw, dedupe=_DEDUPE_NUMBERS.get())`），跨站同番号分支直接在
  `merged[key]` 上补元数据、**不再回调 `_merge` 重算键** —— 回调会把展示形态
  （可能已被格式化）当原文再算一次，键会漂。
  `dedupe_key` 幂等是「先格式化再去重」与「直接去重」得到同一个合并键的保证。
- **站点出口必须按去重开关分两条路，不能一律重跑 `_merge`**。§10.16 的出口
  `_format_site_hits` 原本无论什么开关都重跑一遍 `_merge`（那时只有格式化一个开关，
  重跑是安全的）。加上「去重」后这就是陷阱：**去重未勾选时重跑 `_merge` 会按番号
  重新合并**，把 7mmtv「同一番号的多版本（有码原版 / reduced-mosaic / 中文字幕）」
  压成一条，直接违背「未勾选就不去重」。故出口分两路：去重未勾选时**只**把展示形态
  按格式化开关改写、保留原条目与原键；去重勾选时才重跑 `_merge` 重算合并键。
  7mmtv 站内的多版本保留同理：去重未勾选时按 `detail_url` 为键保留每一条网页条目，
  勾选时才走 `_merge`。
- **「独立模块供各站点调用」的落点是 `dedupe_numbers(numbers)`**。站点自己把番号收成
  列表后过一遍即可收敛成一条（保留首次出现的写法与顺序，空串与去不出来的丢弃）。
  模块只依赖 `number_format` / `shared_fields` 两个纯字符串工具，**不反向依赖业务
  模块**，避免循环导入；70 站本身经 `_merge` 这一个漏斗接入（ContextVar
  `_DEDUPE_NUMBERS`，与 `_FORMAT_NUMBERS` 各自独立，`collect_numbers` 设置、`finally` 复位）。
- **改名的像素预算**：用户要求在「格式化番号」右侧、「获取演员名」左侧插入第五枚
  「去重复番号」，沿用旧的 6 字文案 + 112px 宽则最右一枚会超出组框右缘。故五枚统一
  改 5 字、宽 100、x=158/263/368/473/578（间距 116px → 105px），最右一枚右缘 678 <
  组框右缘 631+100=731。5 字是上限：13px 字体 + `QCheckBox::indicator` 实占 16px
  （§10.16 的 cascading 坑），100px 复选框文字区剩 84px，5 字 65px 留 19px 余量；
  6 字 78px 只剩 6px、7 字 91px 直接裁末字。
- **回归**：新增 `tests/test_number_dedupe.py`（四个公开函数 + 「展示键与合并键解耦」
  这条设计不变量 + 模块独立性）；`tests/test_format_number_option.py` 补四种组合矩阵、
  70 站注册表共享键、全部 70 站同开同关、文案改名与位置、配置默认值与旧配置升级
  幂等、load/save 接线、工具页三入口传参等用例。

### 10.23 开关边界收口：入口预先剥壳、键漂移、按名命中即停（2026-11-22）

> 本节记录当时实现；逐名请求现在每个名字空结果会重试一次，最终口径以 §10.24 为准。

§10.22 把两个开关接进了 `_merge` 与站点出口，但**漏斗之前**、**键的算法**和**名字
维度**上仍有绕过开关的地方，全量审计 70 站 + 联网实测 32 种组合才暴露出来：

- **站点在入口就剥壳，等于两个开关都被抢先执行**。`_fetch_dmm_api` 原来传
  `_dmm_number_from_cid(cid)` 给 `_merge`：未勾「格式化番号」也剥了壳，更糟的是
  `9ssis287`（mono）与 `ssis00287`（digital）剥完是同一个番号，未勾「去重复番号」
  也被压成一条。改为**传原始 cid**，剥壳与合并全交给开关。实测 `白上咲花`
  DMM_JSON 由「剥壳后与 JavDB 大量重合」变成 224 条独立条目（digital + mono 两线），
  未勾格式化时导出表直接显示 `9FWAY031` / `301MBDD02141` 这类原始 cid。
  同理 `_fetch_aventertainments` 的 `re.sub(r"^DL", "", raw)`：DL 是下载版标记，
  无条件剥掉会让 DVD 原版与下载版同品番合并，故**只在勾选去重时剥**。
  判断口径：站点入口只准交「站点原样的番号」，任何剥壳/归一都属于两个开关的职责。
- **`dedupe_key` 必须经得起 `display_number`，否则出口重算键就漂**。§10.22 说
  「`dedupe_key` 幂等」，但那只对 `format_number` 自己的输出成立：`display_number`
  会把 `h_346rebd00872` 的下划线换成连字符，而剥壳正则只认 `[hn]_`，于是
  `dedupe_key(display_number(cid))` = `H346REBD00872` ≠ `dedupe_key(cid)` = `REBD872`。
  站点出口 `_format_site_hits` 勾去重时只剩展示形态可用，键一漂就漏合并。修法是在
  `dmm_number_from_cid` 入口把 `h-`/`n-` 还原成 `h_`/`n_`（只动厂商码分隔符，其余
  正则不变），而不是去掉出口的重算——出口重算还要兜住「不走 `_merge`、自拼
  NumberHit」的刮削器。按 `dmm_cid_routes.json` 全表构造 11327 个 cid 校验：修复前
  3818 个漂移（全是 h_/n_），修复后 0 个；实测 `白上咲花` 勾去重不勾格式化由 133 行
  收敛到 125 行。**教训：幂等性要按「链路上真实会经过的变换」验证，不是只看函数自身。**
- **补齐元数据不能按番号建索引回填**。`enrich_missing_metadata` 原来用
  `{normalize_key(hit.number): hit}` 反查，未勾去重时同一展示名可以有多行
  （各站原写法 / 同站多版本），这些行会互相顶替——`merged[0]` 直接被换成另一行
  （站点/链接/时长全串台）。改为**按行号回填**：`todo_index` 记下待补行的下标，
  `gather` 结果按 `zip(todo_index, enriched)` 写回。行号是唯一稳定的身份，番号不是。
- **「命中即停」让曾用名下的作品整批漏掉**。各 fetcher 都是「按名字顺序试、命中即
  返回」，所以 §10.22 抬 `_MIN_NAME_VARIANTS` 上限只解决了「名字被截断」，没解决
  「只用第一个命中的名字」。新增 ContextVar `_ALL_NAME_VARIANTS`，由 `_run_source`
  把整份名单拆成**逐个名字的多轮请求**再归总（`_accumulate_hits` 只按原键累加、
  不重算键，理由同 §10.22）。三个配套细节：① 每个名字独享一份 `source.timeout`
  预算，某个名字超时只跳过它；② 官网 fetcher 读 `_OFFICIAL_NAMES` 而不是入参，
  每轮必须把它收窄成 `(name,)`，否则每轮都把全部名字重搜一遍；③ 这条路径**不再
  整站重试**——每个名字各有一次完整机会，全空说明站点不可达，再跑一遍只翻倍耗时。
  落点选在 `_run_source` 而不是逐个 fetcher：70 站自动接入，新增刮削器也自动生效。
- **未勾去重时 7mmtv 不与别站合并是预期结果**。7mmtv 按 `detail_url` 为键保留每条
  网页条目（§10.22），URL 键与其它站的 spelling 键天然不相等，所以它的条目全部
  独立成行、日志里「独占」数等于取号数。这是「不去重」的字面效果，不是漏合并。
- **已知未改**：ThePornDB 的 `get_number` 用「厂牌.年.月.日」构造欧美番号，同厂牌
  同日的多部 scene 会共用一个番号。那是全 App 的欧美命名约定（NFO/文件名同源），
  不是去重开关的职责，改它会牵动刮削主链路，故本轮不动。

### 10.24 五个选项最终语义与全组合复核（2026-11-24）

本节取代 §10.22 / §10.23 中与当前实现不一致的站内策略、出口和重试描述。

- **三层开关分开**：`_FORMAT_NUMBERS` 只改展示形态；`_SITE_INTERNAL_DEDUPE` 只管站内记录如何保留；`_DEDUPE_NUMBERS` 只管跨站是否合并。`_merge` 始终从原始番号算站内键，再按格式化开关生成展示值，不从展示值反推键。
- **两个工具入口的站内口径不同**：2026-11-24 用户再次确认，「检查缺失番号」无论是否勾选都按 `dedupe_key` 收敛站内写法，跨站是否合并只由「去重复番号」决定；「查询演员番号」未勾选时按 `spelling_key + 详情 URL` 保留同站每条记录，勾选时站内与跨站都按 `dedupe_key` 收敛。未勾跨站去重时再用 `cross_site_key(site, key)` 按站点分行。
- **站点出口不能从展示值反推原写法键**：`_format_site_hits` 在站内不归一化时保留 `_merge` 已算好的键，只改展示；否则同一详情链接下的 `9SSIS287` / `SSIS-287` 在只勾格式化后会在出口意外合成一条。站内归一化时仍重走 `_merge`，兼容 MyWife 权威号回填。Airav 来源时长始终清空。
- **演员名字每站每名都跑**：JavDB_JSON 优先、JavDB 网页兜底取得全部名字后，`_run_source` 逐名请求；每个名字有独立时间预算，空结果单独重试一次；官网搜索名逐轮收窄为 `(name,)`；`_accumulate_hits` 只按各名字已经算好的原键累加。`missing.py` 显式传 bool，不把名字字典当开关值。网页演员页的作品数兼容 `325 部影片`、`76 movie(s)`、`76 movies`、`76 videos`，统计文本不会进入别名清单。
- **本地原值精确比对**：本地扫描结果与 Flags 回退集合均不归一化；网络侧用每行展示形态与本地维护值精确对照。「格式化番号」「去重复番号」只作用于网站侧，不改变用户本地番号。
- **请求预算与错误可见**：`_http_text` / `_http_json` / `_http_json_list` 及 Jav321 搜索 POST 的单次请求以站点剩余预算为上限，避免最后一页把硬超时余量全部吃掉；传输错误指纹加入 host，防止一个站点的代理失败抑制其它站点；JavDB 演员定位异常不再裸吞。JavBus 末页请求受同一预算约束，超时后循环收手并保留已完成页，不捕获 `CancelledError`，用户主动取消仍向上传播。AVEntertainments 的 `DL` 下载版前缀按 `_SITE_INTERNAL_DEDUPE` 处理，不再误用只控制跨站的 `_DEDUPE_NUMBERS`。
- **实测隔离**：真实配置只复制到临时沙箱，userdata、本地库、导出目录全部指向临时路径。每个进程在启动时记录真实配置字节基线，结束时复核本进程未改写，后续联网台架串行运行。位序固定为 `single local format dedupe names`。首轮缺失矩阵结束时曾发现真实配置的 JavDB 用户名与 Token 被应用自动刷新，差异与刷新模式一致但未证明具体写入进程，因此保留当前真实凭据，不用旧沙箱副本回写，并以新基线重跑后续项目。

### 10.25 32 组合联网结果与最终审查修复（2026-11-24）

五个组合位仍为 `single local format dedupe names`，即 `00001` 是获取演员名，`00010` 是去重复番号，`00100` 是格式化番号，`01000` 是读本地番号，`10000` 是获取单演员。真实站点为 JavDB、JavDB_JSON、JavBus、7mmtv_JSON、DMM_JSON，演员为白上咲花，本地合成库只含 FWAY-031 与 OFJE-464。

「检查缺失番号」32 项全部完成，站内规范键无重复，16 项勾选去重的跨站规范键唯一，16 项读本地均扫描到这两个样本。总耗时 2185.7 秒，最长单项 194.8 秒。

| 组合 | 行数 | 唯一规范数 | 站点数 | 秒 |
|---|---:|---:|---:|---:|
| 00000 | 360 | 129 | 5 | 65.6 |
| 00001 | 360 | 129 | 5 | 69.7 |
| 00010 | 129 | 129 | 3 | 21.3 |
| 00011 | 129 | 129 | 3 | 27.2 |
| 00100 | 360 | 129 | 5 | 108.3 |
| 00101 | 360 | 129 | 5 | 126.3 |
| 00110 | 129 | 129 | 3 | 24.1 |
| 00111 | 129 | 129 | 3 | 27.3 |
| 01000 | 352 | 127 | 5 | 116.4 |
| 01001 | 352 | 127 | 5 | 115.1 |
| 01010 | 127 | 127 | 3 | 24.6 |
| 01011 | 127 | 127 | 3 | 24.6 |
| 01100 | 352 | 127 | 5 | 119.3 |
| 01101 | 352 | 127 | 5 | 118.3 |
| 01110 | 127 | 127 | 3 | 22.8 |
| 01111 | 127 | 127 | 3 | 24.6 |
| 10000 | 360 | 129 | 5 | 125.9 |
| 10001 | 360 | 129 | 5 | 119.9 |
| 10010 | 129 | 129 | 3 | 21.8 |
| 10011 | 129 | 129 | 3 | 23.1 |
| 10100 | 360 | 129 | 5 | 194.8 |
| 10101 | 360 | 129 | 5 | 115.5 |
| 10110 | 129 | 129 | 3 | 15.8 |
| 10111 | 129 | 129 | 3 | 16.0 |
| 11000 | 352 | 127 | 5 | 110.5 |
| 11001 | 352 | 127 | 5 | 116.1 |
| 11010 | 127 | 127 | 3 | 17.5 |
| 11011 | 127 | 127 | 3 | 18.5 |
| 11100 | 352 | 127 | 5 | 108.8 |
| 11101 | 352 | 127 | 5 | 110.2 |
| 11110 | 127 | 127 | 3 | 18.5 |
| 11111 | 127 | 127 | 3 | 17.3 |

「查询演员番号」32 项全部成功产出，JSON 中行数与番号数组长度一致，16 项勾选去重的规范键唯一。该入口的读本地只扫描和统计，不过滤导出，因此行数不应随本地样本单调减少。

| 组合 | 行数 | 唯一规范数 | 唯一展示数 | 站点数 | 秒 |
|---|---:|---:|---:|---:|---:|
| 00000 | 208 | 123 | 128 | 3 | 102.5 |
| 00001 | 626 | 129 | 244 | 5 | 81.3 |
| 00010 | 123 | 123 | 123 | 3 | 9.2 |
| 00011 | 123 | 123 | 123 | 3 | 12.1 |
| 00100 | 208 | 123 | 123 | 3 | 81.1 |
| 00101 | 208 | 123 | 123 | 3 | 82.9 |
| 00110 | 123 | 123 | 123 | 3 | 9.4 |
| 00111 | 123 | 123 | 123 | 3 | 11.0 |
| 01000 | 199 | 120 | 124 | 3 | 97.5 |
| 01001 | 199 | 120 | 124 | 3 | 77.9 |
| 01010 | 129 | 129 | 129 | 3 | 13.2 |
| 01011 | 129 | 129 | 129 | 3 | 13.4 |
| 01100 | 198 | 119 | 119 | 3 | 75.5 |
| 01101 | 198 | 119 | 119 | 3 | 93.2 |
| 01110 | 129 | 129 | 129 | 3 | 12.2 |
| 01111 | 129 | 129 | 129 | 3 | 15.6 |
| 10000 | 360 | 129 | 138 | 5 | 103.7 |
| 10001 | 360 | 129 | 138 | 5 | 135.5 |
| 10010 | 129 | 129 | 129 | 3 | 27.4 |
| 10011 | 129 | 129 | 129 | 3 | 27.5 |
| 10100 | 360 | 129 | 129 | 5 | 196.1 |
| 10101 | 360 | 129 | 129 | 5 | 155.4 |
| 10110 | 129 | 129 | 129 | 3 | 27.2 |
| 10111 | 129 | 129 | 129 | 3 | 24.7 |
| 11000 | 360 | 129 | 138 | 5 | 99.3 |
| 11001 | 360 | 129 | 138 | 5 | 112.3 |
| 11010 | 129 | 129 | 129 | 3 | 13.4 |
| 11011 | 129 | 129 | 129 | 3 | 12.9 |
| 11100 | 360 | 129 | 129 | 5 | 143.8 |
| 11101 | 360 | 129 | 129 | 5 | 147.1 |
| 11110 | 129 | 129 | 129 | 3 | 13.3 |
| 11111 | 129 | 129 | 129 | 3 | 14.2 |

8 对格式化对照中 5 对规范番号多重集完全一致。`00001 → 00101` 因后一轮 JavDB/JavDB_JSON 空结果少 418 条，`01000 → 01100` 与 `01001 → 01101` 各少 1 条，日志同时出现 HTTP 403、429、TLS 中断和详情补齐超时。格式化只改展示、不改原始合并键的不变量由离线四组合矩阵锁定，不能把实时网络波动误报为格式化去重。

miru 逐名复验使用 DMM_JSON 与 JavDB_JSON。关闭获取演员名时 702 行，开启时 1399 行，实际名字为 miru、坂道美琉、坂道みる，两站每名都有独立请求日志。按站点加规范番号比较新增 429 个组合、减少 5 个组合，差异来自网络结果变化，作品数文本没有混入演员名。

最终审查另修四个边界：

1. 自动类型探测的返回键与 `collect_numbers` 对齐，未勾去重时带站点前缀，调用方不再重复拼接。
2. 查询报表的独占统计按规范影片身份判断，避免不同详情 URL 把跨站同号误判为两站独占，行数仍按保留记录统计。
3. Airav 时长在站点入口、跨站补齐和自动路由汇总三条路径都保持为空。
4. MissAV 搜索翻页改走统一 `_http_text`，单次请求受站点剩余预算限制。

对应回归覆盖探测两档键、探测与正式取号同号不重复、跨站同号分行与合并、独占统计、Airav 两条补齐路径和 MissAV 20ms 预算下 1 秒内返回。

### 10.26 视频刮削自动路由边界与独立模块（2026-11-26 用户定规）

- **总开关只有「锁定刮削类型 = 自动判断」**：本节所有番号形态识别、官网前缀路由、AIO/Madou 搜索探测和跨类型兜底只在该模式启用。手动选择「官方网站 / 有码番号 / 无码番号 / 个摄番号 / 欧美番号 / 国产传媒 / 国产短剧 / 动漫里番」时，直接使用该类型配置的网站组，不套用任何自动判断规则，也不跨组级联。
- **实现收敛**：视频自动路由规则集中维护在 `mdcx/core/auto_route.py`；`file_crawler.py` 只负责接入分类结果和执行既有官网失败回退，不再散落第二套规则。路由列表 Excel 与运行时共用官网前缀数据源。
- **规则顺序**：保留原有不冲突规则；导出路由前缀先直路由对应官网，官网无结果再由对应有码/无码组补齐；MyWife 走 MyWife_JSON/MyWife；FC2/FC2PPV/FC2-PPV 走个摄组；纯数字番号与 Tokyo/Heyzo/1Pondo/10Muse/Paco/C0930/Carib 等无码特征走无码；字母.数字.数字走欧美；数字字母-数字走有码；其余有效番号按 AVHeat → AVMOO → AVSOX 顺序探测，分别命中欧美/有码/无码，三站均未命中再试 Madou.club → Madouqu，命中国产传媒。字母-数字等歧义番号必须先探测再决定分组。
- **无有效番号**：日文/日文字符标题路由动漫里番组，简体/繁体中文标题路由国产短剧组；没有有效番号时不把整个标题当番号发送给探测站。所有未覆盖情况最终由有码组兜底。全部匹配不区分大小写。

### 10.27 演员番号详情页直取与逐条预算（2026-11-27）

- **根因不是 Airav 没有字段，而是工具没有复用详情页解析**：演员番号来源此前只取搜索卡片，演员和发行日期留给后续补齐；固定 300 秒总预算又让 1558 行只处理到前 393 行。现在 Airav 详情页一次请求同时读取 DOM 女优、`fa-clock` 发行日期和封面，JSON-LD 的 `uploadDate` 与样片 `duration` 不再冒充正片字段。
- **预算必须随工作量线性增长**：详情页单个最多 60 秒，总上限为待处理记录数 × 60 秒。来源站仍缺演员、发行日期或时长时，按最终类型把三个字段合并到一次跨站查询，每个番号独立 120 秒，不再让所有番号共享 900 秒，也不设全局总时长。两类任务均使用 16 并发，队列中的后续番号不会被前序慢请求耗尽全局预算。
- **JavDB 只保留演员身份解析**：演员工具的来源站详情页和类型化跨站候选都排除 `JavDB_JSON`、`JavDB`，不再请求 JavDB App 批量时长索引、App 详情/搜索或网页详情。查询演员番号只有显式勾选两站时才用它们取号；未勾选而回退自动链时排除两站。检查缺失番号的自动站点分组和排序保持不变，两站仍可用于勾选「获取演员名/获取单演员」时的原名、艺名、曾用名解析。
- **跨站查询不处理无关媒体**：`CrawlerInput.metadata_only` 让 DMM 封面升级直接返回原图，避免图片探测挤占 120 秒预算；DMM 升级共享 Future 在调用方取消时改为 `cancel()`，不再把 `CancelledError` 当成未读取异常。
- **缺演员不能提前收尾**：详情页待处理队列和两个导出入口都以演员、发行日期、时长、封面四项齐全为跳过条件；跨站演员逐名走 `clean_actor_name`，「素人」和年龄/作品描述占位串返回空，继续尝试后续站点而不是假补齐。
- **附件实测**：`藤森里穂2026-11-27 09-35-11.xlsx` 共 1558 行，详情页 16 并发约 159 秒完成、0 请求失败；补出演员 926 行、发行日期 1162 行。剩余 380 行是 Airav 页面本身没有演员字段，剩余 3 行是页面本身没有发行日期，不能用上传日期或标题猜测硬填。

### 10.28 AIO 三站重新参与演员工具元数据补齐（2026-11-29 用户定规）

- **背景**：`ad60f76d` 把 AVMOO / AVSOX / AVHeat 加入 `ACTOR_METADATA_EXCLUDED_SITE_VALUES`（当时四站一起排除，含 JavLibrary），只保留取号入口，理由是担心拖慢补齐。用户 2026-11-29 要求三站回到「查询演员番号」「检查缺失番号」的发行日 / 时长 / 演员补齐；排除名单收敛为只含 JavLibrary（CF 拦截、镜像全挂）。
- **来源行直取详情接口**：`_collect_meta` 新增 AIO 分支。movieId 就在本行详情地址里（avsox 是 `/cn/movie/{id}`，avmoo/avheat 是 `/cn/movies/{id}`，复用 `_AioApiCrawler._extract_movie_id`），直接 POST `getMovie` 取 `releaseDate` / `length` / `posterLarge` 与 `star` 演员名；地址缺 movieId 时按番号 `search` 精确匹配 `movieFanHao` 再 `getMovie`。命名空间映射 `jav` / `javu` / `wav` 固定在 `_AIO_NAMESPACE_BY_SITE`。
- **演员名取详情而非列表**：`getFilterMovies` 列表行的 `starId` 是点分多 ID（多演员作品），按单个匹配 starId 查表基本拿不到演员；详情 `star` 数组才带 `starName_ja/en/cn/tw/starName`。补齐按这个顺序取首个非占位名（跳过 `-`、`－`、`N/A`），西部片名走 `starName` 兜底（AVHeat 实测）。
- **请求经济性**：详情阶段预热 Cookie 按站点 root 缓存在本轮 `_META_AIO_COOKIES`（同 host 几百行只预热一次），请求统一走 `_meta_fetch` 的 429/5xx 自适应退避；`_aio_numbers` 合并列表行时把 `posterLarge/posterSmall` 写进封面 —— 列表自带日期、时长、封面，单演员行四字段齐全后不再打详情。来源行演员仍缺时不再重复调来源站刮削器（与 Airav 同款短路），交给 `_collect_meta` 的详情结果。
- **跨站候选**：排除名单收敛后，三站自动回到 `duration_sites` 按最终类型分组的候选序列（有码优先组含 AVMOO、无码优先组含 AVSOX、欧美优先组含 AVHeat），`fill_missing_metadata` / `fill_missing_durations` 无需改逻辑。回归钉板：`tests/test_actor_missing_numbers.py` 的候选序列与调用顺序断言、`test_collect_meta_aio_*`、`test_aio_meta_cookies_reused_within_one_completion_round`、`tests/test_aio_json_view.py::test_actor_sources_aio_list_rows_carry_poster_into_hits`。

### 10.29 补齐模式只取元数据：不探测图片、不解析预告片（2026-11-29 用户严规）

- **背景**：补齐只是给导出表回填发行日 / 时长 / 演员，但跨站候选调用 DMM 网页版、DMM JSON、LibreDMM_JSON 的完整刮削流程时，会顺手做封面/剧照可用性探测（如 AWS `?w=120&h=90` 抽检）、GraphQL 简介与预告片解析、mono ajax/lj 页预告片抓取，日志里刷满「检测链接」「✅GET」「预告片」行，十几行番号就要跑很久。用户明确要求：补齐不关预告片和图片的事，不需要的东西不许加。
- **开关**：`CrawlerInput.metadata_only`（`Context.metadata_only` 只读属性转出）是唯一口径，`_enrich_hit_actors` 与 `duration_fallback.lookup_metadata` 置 True。JSON→网页版兜底复用同一个 `task_input`，开关自动透传。
- **各爬虫短路点**：DMM 网页版 `_detail` 跳过 `_sanitize_candidate_images`（不并发抽检候选图）、跳过 `_finalize_result_images`（不探 poster/thumb），`fetch_and_parse` 跳过 `_fetch_mono_trailer`，`fetch_fanza_tv` / `fetch_digital` 整段预告片构建与校验不执行、不打印；DMM JSON `_run` 跳过 `_fetch_digital_extras`（GraphQL）与 `_fetch_trailer`（html5_player）；LibreDMM_JSON 直接保留 JSON API 返回的图片地址，不做 AWS 升级或可用性探测。图片字段照常返回原图，不影响导出表封面列。
- **不是全局 gate**：没有在 `check_url` 层统一拦截——MyWife 等站 `check_url(real_url=True)` 承担导航重定向语义，全局短路会改变跳转行为。只在爬虫里用 `ctx.metadata_only` 做定点短路，新增爬虫涉及图片/预告片等非元数据请求时必须接这个开关。
- **回归**：`tests/crawlers/test_dmm_api.py::test_run_metadata_only_skips_graphql_trailer_and_image_probe`、`test_web_detail_metadata_only_keeps_raw_images_without_probe`、`test_web_mono_metadata_only_skips_trailer_fetch` 用抛错桩锁死「不能发生」的调用；LibreDMM_JSON 直接使用 API 图片地址，不做额外图片探测。
- **第二轮：全站审查（同日）**：逐文件审查 70 个注册刮削器的补齐路径，发现并修复两类漏网——① 预告片网络请求：jav321 `get_dmm_trailer`、freejavbt `get_trailer`、mgstage `sampleRespons` 接口、javdb `preview_url` 预览流，全部改为 `ctx.metadata_only` 时返回空串、整段请求不发出；② 画廊 JSON（只为 extrafanart）：onepondo / pacopacomama / tenmusume 与 `sites_official_uncensored/base.py::_crawl_json_site` 统一加 `not ctx.metadata_only` 前置条件。其余站点核实结论：要么走统一门控的 `upgrade_dmm_cover`，要么图片/预告只在下载与后处理阶段获取（mywife 的 `check_url(real_url=True)` 是导航重定向、fc2_json / missav 的额外抓取只出简介），补齐路径不再有非元数据网络请求。TheJavDB_JSON 17:49 的「整批升级 AWS」日志追查为旧 exe 行为，当前源码由 `DmmCrawler.post_process`（`dmm/__init__.py:874`）在 `metadata_only` 时跳过 finalize，`test_thejavdb_json_metadata_only_skips_aws_batch_upgrade` 用抛错桩钉死；其余回归 `test_javdb_metadata_only_skips_preview_stream_request`、`test_uncensored_official_gallery_skipped_in_metadata_only`，外加源码守卫 `test_trailer_network_helpers_guarded_in_source` / `test_gallery_fetch_guarded_in_source`。
- **第三轮：全局兜底闸门（同日）**：用户随后又贴出 17:45 的 `✅检测链接通过:返回大小(3696) …125umd00808ps.jpg` 与 `🔴检测链接失败:图片已被网站删除[pics.dmm.com] …now_printing.jpg`，两条均为 `_validate_dmm_image_url` 的 DMM 图片分支日志，同样出自未重编的旧 exe。为了让「漏网路径」从此不可能，在 `BaseCrawler.run` 用 ContextVar `metadata_only_scope` 注入补齐作用域（与 `request_timeout_override` 同模式，子任务继承、并发不串扰），`check_url` 在作用域内非 `real_url` 调用直接返回 None，`get_imgsize` 直接返回 (0,0)——不发请求、不打印任何「检测链接」日志。这是第二层保险，不替代各爬虫的 `ctx.metadata_only` 定点短路；`real_url=True` 仅 mywife 导航重定向使用，保持可用。回归 `tests/test_metadata_only_scope.py`（行为 + 源码守卫；注意该测试放 `tests/` 根目录，`tests/crawlers/conftest.py` 的 autouse `check_url` 离线桩会把整函数替换掉，放子目录会恒过）。

### 10.30 日志页始终不自动滚到底（2026-11-29 用户定规）

- **背景**：日志页打开、追加日志、展开失败列表都会把滚动条拉到底，用户复制文字与查看历史详情都被打断。用户定规：始终不自动滚到底。
- **实现**：`_append_log_preserve_scroll` 在 `append()` 前后保存/恢复内层滚动条值与文本光标（append 会把光标甩到末尾，后续重排 `ensureCursorVisible` 会再跳到底）；`_on_stacked_page_changed` 只做 `_mirror_log_scrollbar()` 同步外置条范围，首次打开置顶逻辑与 `_log_page_opened` 标记一并删除；`show_hide_failed_list(True)` 删掉 `setValue(maximum())`；失败列表新增条目改接 `_on_failed_logs_show` 走同一条保位置通道。别再加回任何 `moveCursor(End)` / 滚到底行为。
- **回归**：`tests/test_window_state_matrix.py::_case_test_log_append_keeps_scrollbar_at_top`（追加不拉底、用户中间位置不被抢占）。

### 10.31 三站探测地址改详情页 + 查看JSON 走代理 + TMDB 进检测（2026-12-01 用户定规）

- **探测地址**：用户指定 AVMOO_JSON 打 `https://avmoo.shop/cn/movies/kproord`、AVSOX_JSON 打 `https://avsox.click/cn/movie/kxzyjaw`（单数 `/movie`）、Official·1Pondo_JSON 打 `https://www.1pondo.tv/movies/050623_001/`，且连通性检测与刮削探测同址。改动落在 `network_check.SPECIAL_CHECK_PATHS` 与 `_build_site_specs`：AVMOO/AVSOX 原来只有连通性打详情页、刮削探测是关掉的（`crawl_probe=False`），现改为 `probe_url=detail_url` + `crawl_probe=True`；1Pondo 原来探 JSON 接口地址（`/dyn/phpauto/movie_details/movie_id/050623_001.json`），现改为详情页。三站同时并入 `site_fields.DIRECT_PROBE_SITES`，导出表「方式」列随之显示“直连”（`test_probe_mode_matches_network_check_probe_urls` 钉死两集合相等，改一处必须同步另一处）。
- **为什么走 appoint_url 分支**：AIO 爬虫的 `_extract_movie_id` 能从详情页路由反解 movieId（`/cn/movies?/<id>`），于是「探测 → 详情页 → movieId → getMovie」全程不打 POST 番号搜索口。该口在部分网络下握手即被重置（curl 35），是查看JSON 报错的同一个根因。
- **查看JSON 连接重置的根因**：`json_view.json_view_target` 对 AIO 三站硬编码 `use_proxy=False`，绕过了代理软件直连被拦站点 → `curl: (35) Recv failure: Connection was reset`。改为 `use_proxy=True` 后由 `AsyncWebClient.request` 里的 `use_proxy and self._is_proxy_host(host)` 按站点名单判定，与刮削链路同一条路由（`web_async.py:2237`）。注意 `use_proxy=True` 是「允许走代理」而非「强制走代理」，直连白名单仍然优先。
- **TMDB 进检测**：放在「账号/API」组（与 ThePornDB Token 同列），打 `{tmdb_api_base}/3/configuration?api_key=…`——比「只测连通」更能反映演员 TMDB ID 匹配能否用：200 = Key 有效，401 = Key 无效/过期。TMDB v3 无 header 鉴权，Key 只能进 query，失败串会把完整 URL 带进检测报告（报告可复制、可外发），因此 `_clean_error` 统一把 `api_key=` 后的值脱敏成 `***`。配置读取走 `tmdb_actor._resolve_tmdb_config(config)`，由调用方传入配置对象，避免网络检测读到全局 manager 的另一份配置。
- **回归**：`tests/test_network_check.py` 新增 TMDB 两组（配 Key 判 200/401、无 Key 只警告）与 `api_key` 脱敏用例；`tests/test_site_fields_export.py::test_probe_mode_matches_network_check_probe_urls` 与 `tests/crawlers/test_json_channels.py::test_aio_page_checks_use_detail_urls` 同步新口径。

### 10.32 TheMovieDB_JSON 进网络检测下拉 + 查看JSON/浏览器（2026-12-01 用户要求）

- **诉求（三轮演进）**：① 账号/API 组引入 TMDB 验 API Key（10.31）→ ② 把它列进检测网络页左侧站点筛选框，能单独测 → ③ 用户把检测项改名（先 `Themoviedb_JSON`、后定为 `TheMovieDB_JSON`，与 `ThepornDB_JSON` 的驼峰口径一致）、检测地址改用作品详情页 `https://www.themoviedb.org/movie/1084244-toy-story-5`（连通性检测与刮削探测同址），并要求行右侧加「查看JSON」「浏览器」两个按钮 → ④ 行右侧再加内容口径短词「聚合：电影/电视」。
- **为什么不留 API Key 检测**：TMDB v3 的 Key 只能进 query（无 header 鉴权），检测项打 `/3/configuration` 时失败串会把带 Key 的完整 URL 带进可复制、可外发的检测报告；改打详情页后检测不依赖 Key（未填 Key 也能测，只在结论里提示「演员 TMDB ID 匹配与封面补全不可用」）。Key 校验的职责仍在演员 TMDB ID 匹配链路上（`core/tmdb_actor.py`），API Key 依旧从配置读、不入检测报告。
- **共用模块**：新增 `mdcx/core/themoviedb.py` 放检测/取数共用的四样东西：检测项名 `TheMovieDB_JSON`、作品详情页地址与请求头、配置里的 API 地址+Key（`tmdb_actor._resolve_tmdb_config`，即软件设置 → 网络 → API Token 的「TMDB API URL」「TMDB API KEY」两项）、详情页 ld+json 作品对象提取（复用 `crawlers/json_ld.py`）。
- **判定口径**：`network_check._classify_themoviedb_page(status, text)`——挑战页先认（CF 挑战常回 200，不先认会被误判成「连接正常但没作品数据」，走 `_classify_http_result` 出「被 Cloudflare 挑战页拦截」提示）；200 且取得到作品 JSON-LD = 「连接正常，刮削正常（详情页含作品 JSON-LD）」；200 但取不到 = 警告「连接正常，但详情页未找到 ld+json 作品 JSON，刮削探测失败」；其余状态码回通用判定。检测项开 `enable_cf_bypass=True`：撞挑战页时走已配置的 CF 服务解一次。
- **下拉侧**：两个站点复选下拉共用 `_net_filter_option_rows()`，但 TheMovieDB_JSON 只对网络检测下拉有意义（工具页「查询演员番号」按演员取号，TMDB 不参与），故该函数加 `include_api` 开关：网络检测下拉传 True，插入位置由 `_net_filter_sorted_index` 按显示名 A-Z 算（与站点行同一把排序尺 `_net_display_sort_key`）。`setup_actor_number_site_filter` 不传，保持两个下拉在「站点项」上逐项一致。行右侧的能力短词由 `_site_combo_caption` 给：TMDB 没有 `Website` 枚举值、查不到类型名单会返回空串，故在函数开头按 `core.themoviedb.SITE_VALUE` 单独放行返回「聚合：电影/电视」（用户 2026-12-01 指定），最终行文本为「TheMovieDB_JSON 聚合：电影/电视」。
- **定向检测侧**：TheMovieDB_JSON 没有 `Website` 枚举值（不是刮削站点），原先定向检测按 `spec.site.value` 过滤，勾了它也会被整条跳过。新增 `network_check.site_check_cache_key(spec)`：站点项返回站点值，TheMovieDB_JSON 返回检测项名，其余无站点归属的静态项（GitHub Raw / 通用 HTTPS / CF Bypass）返回空串。定向检测的静态项筛选改用这个键，`join_site_specs` 的站点项筛选不变。
- **徽标回标**：`merge_site_check_cache` 原先只收 `spec.site` 非空的项，TheMovieDB_JSON 的结果进不了缓存 → 下拉行永远空白圆点。现同样按 `site_check_cache_key` 取键；`net_check` 的逐项回调（`on_item_result`）原先对 `spec.site is None` 直接 return，改为按缓存键判定，否则实时徽标不会随单项结果刷新。
- **查看JSON**：它不是 JSON 刮削器，**不进 `Official·JSON` 组**（那组=全部已注册的 `*_JSON` 爬虫，加非爬虫会让 `test_json_group_covers_every_registered_json_crawler` 的「组内不得有多余项」断言失效），但行上同样给双按钮：`row_has_json_view` / `row_has_json_button` 对 `TheMovieDB_JSON` 单独放行。取数两段式：配置里有 API 地址 + Key 就取 `/3/movie/1084244`（`json_view_target` 返回 API 地址）；API 走不通（代理 TLS 中断等）退回详情页的 ld+json 作品对象，并把展示地址改成详情页；没填 Key 则直接取详情页。`json_view._mask_api_key` 把展示地址里的 `api_key=` 脱敏成 `***`（同检测报告口径）。
- **浏览器按钮**：下拉行的「浏览器」开作品详情页 `https://www.themoviedb.org/movie/1084244-toy-story-5`（`json_browser_url` 里在 `Website(value)` 之前单独放行，TMDB 没有枚举值）；弹窗里的「浏览器」仍按惯例写临时 JSON 文件（该站没有浏览器可直接 GET 的 JSON 端点）。
- **实测**：走代理（Clash 127.0.0.1:7897）用应用同款 Chrome 152 指纹打详情页 = 200 且带 ld+json，检测项判「连接正常，刮削正常」；直连则被 Cloudflare 挑战页拦（403「Just a moment...」），所以该检测项必须跟着代理路由走。`/3/movie/1084244` 带 Key 走代理 1 秒内返回完整作品 JSON。
- **回归**：`tests/test_net_filter_themoviedb.py` 五组（下列出、工具页不列、缓存键、定向只跑它、检测项打详情页与判定）；`tests/test_themoviedb_json_view.py` 八组（双按钮、JSON 组不收它、浏览器地址、目标地址两条、API/详情页取数与 API 失败回退、Key 脱敏）；`tests/test_actor_number_check.py::test_site_options_are_identical_to_net_filter` 改为「去掉 TheMovieDB_JSON 行后逐项一致」；`tests/test_official_group_coverage.py::test_show_web_sites_switch_controls_three_sites` 的行数断言 +1（四个分组行 + TheMovieDB_JSON）。

### 10.33 AVMOO/AVSOX 探测与 1Pondo 探测号 404 的两个真根因（2026-12-01 用户二次报错）

10.31 把三站的连通性与刮削探测改到详情页，但用户复测仍报「一个都没解决」。复现后是两个**互相独立**的代码缺陷，跟「探测地址选哪个页面」无关——所以再怎么换地址都不会好。

- **根因一：AIO 接口请求被硬编码直连（AVMOO / AVSOX / AVHeat）**。`crawlers/aio_api.aio_post_json` 的 `use_proxy` 默认是 `False`，而 `_AioApiCrawler._api_search` / `_api_get_movie` 两处调用都不传这个参数。`AsyncWebClient.request` 里 `use_proxy` 是**硬开关**（`use_proxy = use_proxy and self._is_proxy_host(host)`，False 时连「按名单判定」都不做，直接 `request_proxy=None`），于是这三站的 search / getMovie POST **永远直连**，绕过用户的代理软件直连被拦站点 → `curl: (35) Recv failure: Connection was reset` → 爬虫抛「获取详情失败」→ 检测页显示「站点无效：刮削探测2次45s/60s均失败，获取详情失败」。10.31 只修了查看JSON 侧（`json_view.json_view_target` 的 AIO 分支显式 `use_proxy=True`），爬虫侧漏了，**真实刮削同样是坏的**。修法：`aio_post_json` / `aio_post_json_sync` 的 `use_proxy` 默认改 `True`，路由交回客户端按 `proxy_sites` / `direct_sites` 判定（与 `javdb.py` 的「路由交给全局代理配置决策」同一口径），爬虫两处调用再显式写 `use_proxy=True` 防回退。`use_proxy=True` 是「允许走代理」，直连白名单仍优先。
- **根因二：探测爬虫的 base 没剥掉带斜杠的探测路径（1Pondo / Getchu）**。探测爬虫的 base = 检测地址去掉 `SPECIAL_CHECK_PATHS` 里那段站点专属路径（否则拼出畸形 URL，议题 #77）。但比对用的是 `crawler_base.endswith(special_path)`，而 `crawler_base` 已被 `rstrip("/")`：`SPECIAL_CHECK_PATHS` 里 1Pondo 是 `/movies/050623_001/`、Getchu 是 `/item/1300711/`（带尾斜杠），AVMOO/AVSOX 是不带尾斜杠的 `/cn/movies/kproord`——于是**恰好是 1Pondo 这类带斜杠的路径漏判**，详情路径留在 base 里，1Pondo 爬虫拼出的 JSON 接口地址变成 `https://www.1pondo.tv/movies/050623_001/dyn/phpauto/movie_details/movie_id/050623_001.json` → 404 → 检测页显示「探测番号 050623_001 未被该站点收录（该番号页面已 404）」。注意番号本身是好的：`/dyn/phpauto/movie_details/movie_id/050623_001.json` 直连代理请求返回 200 与完整作品 JSON，404 的只是被污染的地址。修法：抽出 `network_check._probe_crawler_base(spec)`，比对前把 `special_path` 也 `rstrip("/")`，命中后按去斜杠后的长度裁剪。
- **教训**：改「探测地址」前先确认「探测请求最终打的是哪个 URL」——详情页地址 ≠ 爬虫实际请求的地址（1Pondo 爬虫只打 JSON 接口，AVMOO/AVSOX 爬虫只打 AIO 接口，详情页只是用来反解 movieId / 番号）。上一轮把「连通性地址」与「刮削探测地址」对齐时，漏看了爬虫自身拼 URL 的那一步，于是两处各自错一半。
- **实测（用户代理 127.0.0.1:7897，走应用自身链路）**：AVMOO_JSON / AVSOX_JSON / AVHeat_JSON / Official·1Pondo_JSON 四项均判「连接正常，刮削正常」；真实刮削 AVMOO_JSON（SODS-099）、AVSOX_JSON（111026_001）、Official·1Pondo_JSON（050623_001）均取到标题与演员。AVSOX 的 `probe_number` 是 `111026_001`（站内 ID 不是 DMM 番号 `DEX-024`，后者搜不到，属正常）。
- **回归**：`tests/test_aio_json_view.py` 新增两条（AIO 接口请求默认走全局代理路由，异步/同步各一条）并在既有的 `_api_search` 用例里钉 `use_proxy is True`；`tests/test_network_check.py` 新增 `test_probe_crawler_base_strips_the_site_specific_probe_path`（1Pondo/AVMOO/AVSOX/Getchu 四站的 base 都回到站点根）与 `test_probe_crawler_base_keeps_paths_that_are_not_the_probe_path`（自定义网址的前缀不被误删）。

### 10.34 LibreDMM 网页版刮削器恢复（2026-12-01 用户要求）

- **诉求**：用户把 2026-12-01 下线的 LibreDMM 网页版刮削器要回来，并指定三件事：① 刮削探测与网络检测都打 `https://www.libredmm.com/movies/IPX-535`；② 网络检测页的「LibreDMM」行右侧要有「查看HTML」「浏览器」两个按钮；③ 两个按钮的功能要真的能用。
- **恢复范围**：网页版爬虫 `mdcx/crawlers/libredmm.py` 原样恢复（`git show e7d62046^:mdcx/crawlers/libredmm.py`），连同 `crawlers/__init__.py` 的注册、`base/base.py` 的 `_DEPRECATED_WEBSITES` 去掉 LibreDMM、`site_fields.py` 的 `number_link` 直拼 `/movies/{番号}` 与 `all_actors` 字段关闭项。注册站点数 71 → 72。
- **主源关系不变**：网页版仍是 `hidden_in_ui() -> True`，只作 `LibreDMM_JSON` 的兜底；`config/models.py` 的 `WEB_TO_JSON_SITE` 保留 `LIBREDMM → LIBREDMM_JSON`，`JSON_TO_WEB_SITE` 随之派生出 `LIBREDMM_JSON → LIBREDMM`（这轮把原先「排除 LibreDMM」的过滤去掉，否则 JSON 版失败时没有网页版可退）。`resources/config/default_config.json` 的 `site_prority` 仍是 `LibreDMM_JSON`，即真实刮削优先走 JSON 通道。
- **检测与探测同址**：`network_check.SPECIAL_CHECK_PATHS[Website.LIBREDMM] = "/movies/IPX-535"` 让检测地址 = base + 详情路径；`_build_site_specs` 的默认分支把 `url` 同时写进 `probe_url`，于是连通性检测与刮削探测（`appoint_url` 分支）打的是同一个作品详情页，与站点既有直连例外口径一致（`site_fields.DIRECT_PROBE_SITES` / 导出表「方式」列）。
- **双按钮接线**：网页版爬虫已注册，`html_view.row_has_html_view("LibreDMM")` 自然为真，「保存HTML」与「浏览器」两个按钮自动生效，无需另写分支；取数地址来自 `site_fields.number_link` → `https://www.libredmm.com/movies/IPX-535`，「浏览器」按钮直接开这个地址（`request_html_browser` → `webbrowser.open`）。
- **实测（用户代理 127.0.0.1:7897，走应用自身链路）**：检测项 LibreDMM 判「连接正常，刮削正常」（约 1 秒内）；真实刮削取到番号 IPX-535、标题「3・2・1 GO！いきなり追撃ピストンSEX…」、演员「桜空もも」、片商「アイデアポケット」。
- **回归**：`tests/test_libredmm_web_restored.py` 五组（爬虫重新注册、JSON↔网页双向配对、双按钮与目标详情页、下拉行提示含两个按钮、检测项 url/probe_url 同址）；`tests/crawlers/test_libredmm.py` 恢复爬虫字段与图片候选用例；`tests/crawlers/test_crawler.py` 回补 9 条同步用例 + 2 条异步用例。

### 10.37 工具页 / 信息管理页 / 检测网络页 / 演员管理页：功能模块化（2026-12-02）

**背景**：软件设置九组、刮削模式七种已经各自拆成独立模块，但**另外四个界面**
（软件工具页、信息管理页、检测网络页、演员管理页）的功能仍与界面代码混在一起，
业务逻辑要么躺在控制器里（工具页「移动视频字幕」的搬移本体就在
`controllers/main_window/tool_page.py`），要么埋在 7000 行的 Qt 模块里
（演员管理页 `tools/emby_actor_manager_ui.py`）。

**分层纪律**（与 §10.36 同源，写在这里是为了四页一致）：

1. **core 层不引 PyQt6 GUI**：界面胶水（读控件、发信号、弹窗）一律留在
   `controllers/` 与 `tools/`；core 模块的进度与日志走**回调注入**。
2. **模块之间零 import**：同一页的各功能模块彼此不 import，跨模块查询只走聚合
   门面（`__init__.py`）。回归里用 AST 做源码级断言守着。
3. **重依赖延迟导入**：`tools/` 层（会带入 Qt 信号）、`scripts/` 层（爬虫依赖）
   一律在函数体内导入，模块导入期保持轻量。
4. **底层数据层允许反向引用**：core 层调 tools 层的纯函数时用**延迟导入**
   （`core/actor/complete.py` 是先例），不做模块级 import。

**模块清单**：

| 界面 | 包 | 模块 |
| --- | --- | --- |
| 软件界面页 | `mdcx/core/main_page/` | `scrape_stop`（停止确认 / 停止统计文案）、`success_list`（列表解析 / 排序拼串 / 状态栏文案）、`auto_scrape`（定时与启动自动刮削判定 / 循环文案）、`result_text`（删除预览 / 文案截断 / 错误归一 / 批量统计） |
| 软件工具页 | `mdcx/core/tool_page/` | 九个工具各自成模块（多个已包化拆子功能）：`actor_db`（十枚按钮各一模块）、`single_file/`（请求组装 / 发起）、`image_crop/`（源图选择 / 几何 / 落盘）、`cover_backfill/`（解析 / 执行）、`symlink/`（规则 / 建链）、`movie_move/`（冲突 / 扫描 / 搬移）、`actor_numbers/`（选项 / 检查缺失番号 / 查询演员番号）、`scrape_cache/`（统计 / 导出 / 写操作） |
| 软件日志页 | `mdcx/core/log_page/` | `colored`（彩色行校验与渲染）、`queue`（队列裁剪 / 批量刷送 / 清屏阈值）、`failed_export`（另存失败列表路径）、`failed_retry`（一键重刮） |
| 信息管理页 | `mdcx/core/nfo_library/` | `batch/`（修改器 / 批量机制）、`save`、`crop` |
| 检测网络页 | `mdcx/core/net_check/` | `site_filter`（下拉选项）、`selection`（全选全不选）、`retry`（重试失败项）、`report`（复制结果）、`runner`（开始检测） |
| 演员管理页 | `mdcx/core/actor/` | `connection`、`fetch`、`sync`、`source_test`、`cache`、`settings_panel/`（数据源优先级 / 获取过滤） |
| 演员管理页·八个获取模式 | `mdcx/core/actor/fetch_modes/` | `missing_info`、`missing_image`、`missing_both`、`missing_all`、`force_info`、`force_overview`、`force_image`、`force_all` |
| 演员管理页·四个数据工具 | `mdcx/core/actor/data_tools/` | `fetch`、`clean`、`export`、`import_data` |

**搬动时守住的几条口径**：

- **移动视频字幕**：目标同名时先把旧文件改名保留（`_conflict_1`、`_conflict_2`…），
  `shutil.move` 会静默覆盖同名目标，不做这一步等于丢文件。
- **裁剪图片**：选中的是 poster 本身时**不得先删**（`save` 失败会丢原图）；
  「封面替换缩略图」的判据是 poster 的**宽和高都严格大于**当前图，不能用像素面积代替。
- **软链接助手**：本地已存在文件或有效符号链接时**跳过**，不覆盖；无效符号链接先删再重建。
- **单文件刮削**：网址认不出站点就**不发起刮削**，不猜。
- **批量保存 / 保存当前 nfo**：写盘一律 `update=True, preserve_tag_order=True`（**覆盖**，
  不合并）；表单没有但写盘会读的字段必须从原数据继承。
- **检测网络页**：报告里的**代理地址必须脱敏**（报告会直接贴到公开 issue 上）；
  「重试失败项」只重测失败与警告，成功项不重测。
- **演员管理页**：「缺头像 / 缺简介」的判定只有一份实现（`core/actor/missing.py`）；
  占位简介按缺处理；八个获取模式的下拉项与 `mode_map` **一一对应且同序**。

**顺带修掉的重复**：演员管理页的「设置」窗与「快速设置面板」原本各写一份
「从 config 填列表 / 从列表写回」，现在统一走 `core/actor/settings_panel/`。

**踩坑（写测试时）**：推导式的循环变量别取名 `module`——`ast` 节点有 `.module` 属性，
pytest 改写断言后报出来的错会指向不明（`module 'xxx' has no attribute 'FETCH_MODES'`）。
看到这类报错先查**同名遮蔽**，别急着怀疑被测代码。

### 10.38 图片去重：自实现感知哈希 + SHA1 精确层（2026-12-03）

**起因**：用户反馈「编译后的 exe 双击启动要等一两分钟」。实测源码态启动只要
5.2 秒（import 2.1s + 主窗口构造 2.9s + 首帧 0.2s），差的 55~115 秒全发生在
Python 代码还没执行时——PyInstaller `--onefile` 每次启动都要把整包解压到
`%TEMP%\_MEIxxxxxx`，而 Defender 实时防护（实测已开、无排除项）要逐个扫描
解压出的 7000+ 个文件。**包体积是这件事的放大器**，于是先从依赖瘦身入手。

**1. scipy 为什么进了包**

剧照去重用 `imagehash.phash`，imagehash 的 `Requires-Dist` 里有 scipy。
PyInstaller 静态分析会把 scipy **整个**连同所有用不到的子包收进去：

| 包 | 体积 | 运行时是否需要 |
| --- | --- | --- |
| scipy | 87MB（stats 13MB / special 13MB / optimize 13MB / sparse 10MB / linalg 10MB…） | 启动不导入 |
| scipy.libs | 20MB | 启动不导入 |
| PyQt6 | 218MB | 需要 |
| cv2 | 162MB | 启动不导入（`face_crop` 延迟导入，但静态收包） |

`import scipy.fftpack` 单独会拉起 **140 个 scipy 子模块**、耗时 0.64 秒。

**2. 为什么不能直接用基矩阵实现 DCT**（本轮最关键的坑）

第一版实现用 DCT-II 的基矩阵：`D[k,n] = 2*cos(pi*k*(2n+1)/(2N))`，二维变换
写成 `D @ x @ D.T`。数学上等价，随机图上 phash 位也完全一致——**但纯色等退化
输入上对不上**：

```
常量输入：scipy.fftpack.dct 非DC系数 max abs = 0.0（精确 0）
          基矩阵实现         = 5.97e-10（浮点残差）
```

残差会翻转「与中位数比较」的布尔结果（`dctlowfreq > med`），于是纯色图的哈希
从 `8000000000000000` 变成 `d72028d628d6d7d6`——**这是真实的行为变更**，会让
剧照去重误判。

**根因**：`scipy.fftpack.dct` 走 FFT 路径，对退化输入天然给出精确 0；基矩阵
相乘则残留浮点误差。**修法不是「把误差压小」，而是「换同一条浮点运算路径」**：
改用镜像延拓 + 实部提取的 FFT 写法（`_dct_1d`），与 scipy 走同一套运算顺序。
修完实测：

- 二维 DCT 相对误差 `7.9e-17`（float64 极限）
- 常量输入 `np.array_equal` 为 True
- 611 个用例（随机图/纯色/1×1/RGB/RGBA/真实图片）与 `imagehash.phash` 逐位一致

**教训**：替换一个第三方实现时，「数学等价」不等于「输出等价」。凡是**下游还有
布尔比较**（阈值判断、去重判定）的算法，必须按位对齐——浮点误差会被比较放大成
行为差异。

**3. SHA1 层的定位**

原先只有 phash 一层。实测对比发现 SHA1 与 phash 的覆盖差异：

| 场景 | SHA1 | phash 距离 | phash 判定 |
| --- | --- | --- | --- |
| 同图两次编码 | 相同 | 0 | 重复 |
| 同图不同 JPEG 质量 | **不同** | 2 | 重复 |
| 同图不同尺寸 | **不同** | 0 | 重复 |

SHA1 只能抓「字节完全一致」，站点返回的剧照常是同一张图的不同尺寸/质量编码——
**phash 已覆盖 SHA1 的场景且严格更广**。所以 SHA1 层的价值不在覆盖面，而在两点：

1. **快**：只读一遍字节流，不解码图像、不做 DCT；且 SHA1 命中的是字节级重复，
   必然也是感知重复，先剔掉能让 phash 少算一部分哈希。
2. **零误判**：判据确定，没有阈值可调。

**3.1 两层拆成两个独立模块（2026-12-03 用户要求）**

初版把两层放在同一个 `utils/image_dedupe.py` 里（`find_duplicates()` 内部串联）。
用户要求拆开：SHA1 精确去重与 phash 感知去重各写一个模块，剧照去重在调用处按
「先 SHA1 后 phash」两阶段串联。落地：

- `utils/exact_dedupe.py` —— 精确层：`sha1_of_bytes` / `sha1_of_file` /
  `exact_digests` / `dedupe_by_sha1`。
- `utils/perceptual_hash.py` —— 感知层：原有 phash 计算之外补上 `hamming_distance` /
  `phash_digests` / `dedupe_by_phash`，模块自包含感知哈希的完整能力。
- `utils/image_dedupe.py` 删除（合并模块不再需要）。
- `core/image.py::prune_duplicate_extrafanart()` 改成显式两阶段：

```python
survivors, sha1_duplicates = await asyncio.to_thread(dedupe_by_sha1, files)
survivors, phash_duplicates = await asyncio.to_thread(dedupe_by_phash, survivors, threshold=threshold)
```

**3.2 实测收益（这个数字要会读）**

42 张图（其中 24 张字节重复），预热后取 7 次中位数：

| 方案 | 耗时 |
| --- | --- |
| 仅 phash（处理全部 42 张） | 22.0ms |
| 串联（SHA1 → phash，只处理剩余 18 张） | **13.7ms** |

省 37.8%。

**注意第一次测的时候得到了「开销增加 116%」的相反结论**——那是**冷启动噪声**：
numpy / PIL 的首次初始化被算进了第一次测量里。基准测试必须**先预热再计时**，
并取多次中位数，别用单次结果下结论。分解测量（42 张图）：

- 仅读字节 + SHA1：0.1ms
- 读字节 + 解码 + DCT（冷）：53.0ms
- 读字节 + 解码 + DCT（预热后）：15.0ms

**3.3 踩坑：测试素材不能用随机噪声**

写感知去重的测试时，最初用随机噪声图当素材，断言「同图不同质量判为重复」失败
（只删了 1 张而非 2 张）。查下去发现**随机噪声对 JPEG 压缩极敏感**：

| 素材 | q95 vs q60 的感知距离 |
| --- | --- |
| 随机噪声 | 4（超出阈值 2） |
| 平滑渐变 | 2（命中） |

而且距离随 quality 参数波动（q75/q60 为 2，q70/q65/q55 为 4）——**「同图不同质量
必然落在阈值内」本身就不是可靠假设**。修法两条：

1. 素材换成**有视觉结构的图像**（平滑渐变 + 色块），低频特征稳定；
2. **阈值断言直接用构造的哈希**（`0000000000000000` vs `0000000000000003`），
   不依赖 JPEG 压缩的偶然距离。

**4. 踩坑：按路径值判定会误伤保留项**

`find_duplicates()` 第一版用 `set(duplicates)` 反推保留项，遇到**同一路径在传入
列表里出现多次**（硬链接、调用方重复收集）时，`kept` 会算成空——因为路径值相同，
保留的那份也被当成重复项踢掉了。

**修法**：所有判定改走**下标**（`_split_by_digests` 返回下标而非路径），
`duplicate_indexes` 记下标，`kept` 按下标过滤。返回的两份列表都保持传入顺序。
回归里专门加了 `test_find_duplicates_handles_same_path_repeated` 守着这条。

**5. 顺手删掉的死代码**

`field_parse.py::contents_duplicate()` 生产代码无调用方（只有测试引用），删掉。
`hash_distance_hex` / `_hamming_hex` 保留——剧照去重仍要用。

### 10.39 保存HTML：后台浏览器存档层的六个真问题（2026-12-03）

**背景**：「保存HTML」在 2026-12-02 从 Playwright 改走 Edge + CDP 后，实测暴露出一批
「不是写错、而是根本没测过」的坑。这轮的教训是：**改写通道时只验了 happy path，
而真实机器上的失败点全在启动、收尾、落盘这三段**。

**1. Edge 找不到：漏了用户级安装路径**

候选路径只有 Program Files 与 macOS/Linux 路径。免管理员装法的 Edge 落在
`%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe`，这类机器一律报
「找不到本机 Microsoft Edge」，后台浏览器根本起不来。补进候选列表。

**2. 握手超时误报「启动失败」：本机环回地址被发给了代理**

本机开着代理时环境里有 `http_proxy`，`urllib.request` 默认读它，于是
`http://127.0.0.1:<port>/json/version` 也发给代理，代理连不上环回地址 →
握手超时 → 误报「Edge 启动失败」，而 Edge 其实已经起来了。
修法是显式挂不走代理的 opener：`build_opener(ProxyHandler({}))`。

**注**：本机 `no_proxy` 恰好含 `127.0.0.1`，所以在开发机上复现不出来——
这正是「写完必须在本机真实跑一遍」的必要性。代理规则一变就会复发。

**3. 端口文件读到空内容：Edge 是先建文件再写内容**

`DevToolsActivePort` 由 Edge **先建空文件再写内容**，直接
`read_text().splitlines()[0]` 会 IndexError。改成按行容错解析 + 重试；
等待上限从 10 秒放宽到 30 秒（慢机/杀软扫描下建 profile 慢）。

**4. 进程残留：只 terminate 主进程杀不掉子进程**

Edge 是多进程架构，主进程之外还有渲染器、GPU、工具进程。**实测 terminate 后
仍有 8 个 `msedge.exe` 活着**，它们占着 profile 目录里的文件句柄，导致临时
目录删不掉、内存与句柄一路堆积。Windows 改用 `taskkill /PID <pid> /T /F`
按进程树强杀，POSIX 走 `start_new_session=True` + 进程组信号；
删临时目录带重试（子进程刚被杀时句柄释放有延迟）。

**5. 落盘不完整：半截文件 + 静默吞写**

原先直接 `write_bytes`，写一半被打断会留下**半截** MHTML（用浏览器打开会报错，
用户却以为存档成功）；某些映射盘/云盘会静默吞写。改成同目录临时文件 +
`os.replace` 原子替换 + 写后回验（存在且大小一致），回验不过就抛错，绝不假报成功。
空快照直接判失败，不再写出一个 0 字节文件。

**6. 网络静默判定算错：加减计数两个方向都会错**

原先 `pending` 是纯加减计数：

| 场景 | 实际行为 | 后果 |
| --- | --- | --- |
| 重定向 | 同一 `requestId` 发两次 `requestWillBeSent`，`loadingFinished` 只发一次 | pending 永远降不回 0，**每站白等满 15 秒静默上限** |
| 命中缓存 | 既发 `requestServedFromCache` 又发 `loadingFinished`，两处都减 | pending 减成负数，**提前判空闲**、快照拿到没加载完的页面 |

改用 `set` 记 `requestId` 计数，两个方向的错一起消掉。
另有一处竞态：导航过程中旧执行上下文被销毁，`Runtime.evaluate` 报
"Cannot find context" 属正常而非失败，原先直接抛出等于把整站存档判失败。

**7. 实测数据（本机真实 Edge 跑通全流程）**

| 项 | 结果 |
| --- | --- |
| Edge 启动 | 端口文件 0.3 秒内出现，握手返回 `Edg/158.0.4370.45` |
| 空端口文件容错 | 先写空文件、后填 `65432`，正确取到 65432 |
| 真实页面快照 | `data:` URL 渲染后取到 845 字节 MHTML，内容含页面关键字 |
| 原子写落盘 | 文件存在、大小一致、无残留临时文件 |
| 进程树清理 | 关闭前 msedge 进程 19 个 → 关闭后 8 个，**回到启动前基线、无残留** |

**8. 回归归属**：`tests/test_html_save_browser.py`（28 个用例），
覆盖 Edge 定位、端口文件容错、代理绕过、进程树清理、原子写与回验、
pending 计数、文案。**反向验证有效**——回退生产文件后 24 个用例转红。

**9. 全量门禁**：改动前后在同参数下跑全量离线 pytest，失败项完全一致
（均为 `test_extrafanart_fallback` 的既有夹具失真，与本改动无关），**零回归**。

### 10.40 「Edge 启动失败（进程已退出）」误报与无头 Edge 残留（2026-12-03）

**背景**：10.39 的加固上线后，用户仍报 `❌ DMM 浏览器存档失败：RuntimeError: Edge 启动失败（进程已退出）`。
先排除了一个假方向：全仓 `except A, B:` 看着像 Python 2 语法错误，但项目锁 Python 3.15，
PEP 758 已让这种写法合法（本地系统 Python 是 3.13 才解析不了）——**不是 bug，未改**。

**1. 报错其实挂在首站上，不代表 DMM 有问题**

`_save_pages_async()` 启动浏览器失败时会给**每一个** job 播报同一条错误，首站是 DMM 只是因为它在列表最前。
所以这是**浏览器整体没起来**，不是 DMM 站点的问题。

**2. 根因：把「我启动的 PID 退出」当成「浏览器起不来」**

`_wait_devtools_port()` 原逻辑：`proc.poll() is not None` → 只给端口文件 0.3 秒宽限 → 抛
「Edge 启动失败（进程已退出）」。但 Edge 有两种**合法**的「启动的进程退出」：

| 情形 | 证据 | 实测退出码 |
| --- | --- | --- |
| compat layer 自重启：Edge 自己再拉起一个浏览器进程，原进程退出 | 残留进程的启动参数带 `--edge-skip-compat-layer-relaunch` | — |
| profile 锁被已有实例占用，新进程被接管后秒退 | 用同一 profile 第二次启动可稳定复现 | **21** |

端口文件要等**真正起来那个进程**写（实测晚约 1 秒），这段空窗期正好撞上 0.3 秒宽限 → **误报**。

**3. 实证链**（本机现场）

- 用户失败那两次的 profile `mdcx-html-1hl1234f` / `mdcx-html-d887zzej`，
  `DevToolsActivePort` 写于 **12:34:31 / 12:35:23**，而软件早已放弃；
- 这两个 profile 对应的 Edge 进程到 **12:57 仍活着**（`Get-CimInstance Win32_Process` 实测，
  每个实例带 GPU / 网络 / 存储 / 2 个渲染器 / crashpad 共 7 个子进程）；
- 另有 4 个 `mdcx-html-*` 临时目录残留（文件句柄被这些进程占着，删不掉）。

**4. 根因二：清理杀不掉真正的浏览器 → 整批残留**

`_kill_process_tree()` 第一行是 `if proc.poll() is not None: return`。
自重启场景下启动 PID **早就死了**，于是 `taskkill` 一次都没发出去——真正的浏览器（另一个 PID）
连同整棵子树全部留下，临时 profile 也因句柄被占而删不掉。
**这是 10.39「按进程树强杀」那一条没覆盖到的分支**：当时验的是「主进程还活着」的情况。

**5. 根因三：失败时零诊断信息**

Edge 的 stdout/stderr 直接丢 `DEVNULL`，报错也不带退出码，用户永远只看到同一句话，无法定位。

**6. 修法与其取舍**

- **就绪判据换成「DevTools 端点应不应答」**：自己挑空闲端口（`socket.bind(("127.0.0.1", 0))`）、
  用 `--remote-debugging-port=<端口>` 启动，探 `http://127.0.0.1:<端口>/json/version`。
  端点应答 = 浏览器活着，与 PID 换没换无关。
  - 取舍：`--remote-debugging-port=0`（Edge 自选端口）**只有自动选端口时才会写 DevToolsActivePort**，
    实测指定端口时该文件根本不生成——所以改用「指定端口 + 探端点」而不是「端口 0 + 读文件」，
    端口文件只留作兜底（Edge 没按指定端口起时从文件捞）。
- **进程退出不再判死**：`_wait_devtools_port()` 等满 30 秒上限，端口文件晚写照样取得到。
- **按端口反查持有者再杀**：Windows 下 `netstat -ano` 找真正监听该端口的 PID，`taskkill /T /F` 按树强杀；
  启动 PID 也照杀一遍。启动 PID 已死时不再「提前 return」，否则这步形同虚设。
- **stderr 落盘 + 带退出码**：失败文案形如「…；退出码 21；Edge 输出：DevTools port binding failed」。
- **启动失败重试一次**（换端口、换 profile）。

**7. 实测数据（本机真实 Edge）**

| 项 | 结果 |
| --- | --- |
| 正常启动 | 端点应答，`Browser.getVersion` 返回 `Edg/158.0.4370.45` |
| 复现「启动进程秒退（21）但浏览器活着」 | 改前必报启动失败；改后正常取到端点 `Edg/158.0.4370.45` |
| 按端口反查持有者 | `netstat -ano` 定位到 PID 20964，`_terminate_edge` 后端口无残留监听 |
| 临时 profile | 关闭后已删除 |

**8. 回归归属**：`tests/test_html_save_browser.py`（39 个用例，新增 12 条）。
**反向验证有效**——回退生产文件后 12 个用例转红。

**9. 全量门禁**：全量离线 pytest 2949 个用例全部通过，零回归；ruff format/check、mypy 均通过。

### 10.36 归属索引的适用条件、降级方向与视频模式删除失败（2026-12-02）

**背景**：七种模式抽成独立模块后复查「归属索引事务」的覆盖面，发现三处问题。

**1. 索引的适用条件判错了（分离模式剧照被整目录端走）**

- 索引只在「成功后移动文件」开着时才建（`core/scraper.py` 的 `_prepare_organize_index`）。
- 但分离模式的 `meta_folder`（数据目录）**永远**与视频目录不同——移动开关开着是
  `mirror_meta_folder(...)`，关着是 `meta_root / folder_old_path.name`，两者都与
  视频目录不同。
- 于是「分离模式 + 成功后移动关」这条组合上：`deal_old_files` 拿到 `index=None`，
  `filtering=False`，`extrafanart` / 剧照副本 / `backdrops` / `behind the scenes`
  这四个**目录**走 `shutil.rmtree` / `move_file_async` 整目录端走——同目录里别的
  番号的剧照被一并带走（第一个文件触发 `Flags.extrafanart_deal_set` 去重后，
  后面的番号连剧照目录都没有了）。
- **修法**：把判据改成「伴生文件的目标目录是否与源目录相同」
  （`Scraper._companion_index`），并在运行级索引没覆盖到本文件时退回**按目录缓存
  的单目录索引**（`Scraper._folder_index`，口径相同、范围限于当前目录）。
- 顺带修好：补全模式无 nfo 时回退到正常模式分支，原实现按「模式不启用归属索引」
  把已经建好的索引丢掉，白白退化成整目录端走；现在一律优先用运行级索引。

**2. 降级方向反了（判定不了归属时应当少搬）**

- 无索引时的原实现是「整目录搬走 / 整目录删掉」——这是**多搬**，安全降级应当是
  **少搬**。
- **修法**：`deal_old_files` 无索引时，剧照等四个目录一律不整目录搬走或删除，
  路径唯一的单文件（nfo / poster.jpg / 番号-poster.jpg 等）照旧处理。

**3. 视频模式删除失败没人管 + 索引不可用时口径收窄**

- 视频模式的口号是「只保留视频本体」，伴生文件删不掉就等于清理没做完。原实现只
  写一行错误日志，任务仍被 `save_success_list` 记成成功，残留在原目录里没人知道。
- **修法**：`delete_companion_files` 逐个删除时某个文件失败**不打断**（继续删后面
  的），全部遍历完后对失败的文件以**管理员权限**重试一次（新增
  `utils/file.py::elevated_delete_file`：Windows 走 `runas` 的 `del /F /Q` /
  `rd /S /Q`，POSIX 走免交互 `sudo -n rm -rf`），仍失败的把清单交回调用方 →
  `Scraper._record_failed_companion_deletes` 并入 `Flags.failed_list` 并刷新失败计数。
- 索引不可用时原实现直接返回 `no-index`，调用方退化成「固定路径清理」——范围比
  索引口径小得多，会漏删一堆残留。**修法**：就地建一个单目录索引再算计划，口径
  与有索引时一致。

**长记法**：归属索引的价值全在「只搬/删归属当前番号的文件」这一条上。任何时候
拿不到索引，行为都必须是**更保守**（少搬、少删），而不是退回更宽的口径。

**回归测试归属**（断言只在「行为的专属归属地」写一份，别处不重复）：

| 断言 | 归属文件 |
| --- | --- |
| 索引适用条件（目标目录 ≠ 源目录时必须有索引、运行级索引优先、退回单目录索引、链接模式不需要索引）、分离模式剧照端走的端到端回归 | `tests/test_companion_index_scope.py` |
| `deal_old_files` 无索引时安全降级为「少搬」 | `tests/test_normal_mode_association.py` |
| `delete_companion_files` 索引不可用时**口径不收窄**（就地建单目录索引，仍只删归属当前番号的文件） | `tests/test_video_move_companions.py` |
| 视频模式删除失败：提权重试 + 并入失败列表 | `tests/test_companion_index_scope.py` |

### 10.35 LibreDMM 进有码番号组的兜底刮削（2026-12-01 用户要求）

- **诉求**：用户要求「LibreDMM 加入到有码番号组的兜底刮削里」。界面口径即「设置 → 刮削网站 → 有码番号 → 编辑网站」里启用列表的 `兜底刮削：` 那一档要有 `LibreDMM`。
- **分组机制**：`TYPE_DEFAULT_SITES[YOUMA]` = 优先组（`TYPE_PRIORITY_SITES[YOUMA]`）+ 兜底组（A-Z）。运行期刮削层用 `split_type_priority_sites` 按「启用名单里属于优先组的站 / 其余站」切两档：优先组取不到某字段时才按需请求兜底组，兜底组不进并发预取集合（`file_crawler.py` 的 `priority_set` 判定）。所以「加进兜底组」= 既进 `TYPE_DEFAULT_SITES[YOUMA]` 的启用名单，也进该组的字段优先级名单。
- **改动清单**：`config/models.py` 的 `TYPE_DEFAULT_SITES[YOUMA]` 兜底组加 `Website.LIBREDMM`（排在 `JavLibrary` 与 `Lulubar` 之间，守住组内 A-Z）；`resources/config/default_config.json` 的 `website_youma` 同步，`type_field_configs.youma` 的 19 个字段名单里在 `LibreDMM_JSON` 之后插入 `LibreDMM`（与 `DMM_JSON`/`DMM` 的配对写法同款）；软件内使用说明（`MDCx.py` / `MDCx.ui`）的有码番号清单同步。
- **字段优先级为何也要补**：字段名单是「这条字段向哪些站要数据」的唯一驱动（`f_sites = [s for s in type_field_config.site_prority if s in type_site_set]`），只进启用名单而不进字段名单的话，这一站永远不会被请求到（等于没加）。`Config._normalize_type_field_config` 用启用名单做交集裁剪，名单里有才留得住。
- **存量配置**：`migrations._migrate_libredmm_youma_fallback` 补齐旧配置的 `website_youma` 与 `type_field_configs.youma`。判定条件是「名单里仍用着 `LibreDMM_JSON`」——用户把 JSON 版整个删掉即视为不要这一家，网页版也不塞回去；已经有该站则不重复插入（幂等），其余类型名单不动。之所以要迁移：出厂默认只对新建配置生效，存量配置不迁移的话这次改动对老用户等于没做。
- **回归**：`tests/test_priority_fallback_groups.py::test_libredmm_web_sits_in_youma_fallback_group`（`LibreDMM` 在有码兜底组、不在优先组；`split_type_priority_sites` 把它切进 tail）；`tests/test_config_conversion.py` 三条（迁移补齐、幂等不重复、不动其它类型）；`tests/test_site_source_type_groups.py` 的有码名单补 `LibreDMM`，候选区站点集合补上爬虫层隐藏的 `LibreDMM`（本文件钉的是「勾选显示网页站点」时的全量候选区，隐藏网页版与官网隐藏网页版同样要进候选区）。

### 10.36 字段优先模式的类型首选站点（2026-12-03 用户要求）

- **诉求**：网站偏好为字段优先时，六类番号各自先从指定首选站点取字段数据（有码=AVBase、无码=AVSOX、个摄=FC2/FC2CMADB、欧美=ThePornDB、国产传媒=Madou.club/Madouqu、动漫里番=DMM_JSON）；首选站已取到的字段不再请求其他网站，缺失字段按该类型「优先刮削、兜底刮削」的网站排序获取，取到即停。
- **改动**：`models.TYPE_FIELD_FIRST_SITES` 六组常量（均为对应 `TYPE_PRIORITY_SITES` 子集）；`file_crawler._priority_first` 增加 `first_set` 参数（首选层 → 优先组 → 兜底组）；`_call_crawlers` 字段优先模式（`scrape_like == "info"`）下预取集合收窄到首选站点（+官网路由 primary），字段循环与 RUNTIME 特殊排序同套首选层；`image_fallback_sites` 排除口径改为 `field_first_set or priority_set`（其余优先组站点不再预取后仍留给下载层补图源）。速度优先/指定网站与图片候选排序不动。
- **回归**：`tests/test_priority_fallback_groups.py` 新增 5 例——`test_field_first_sites_definition_contract_matrix`（常量矩阵 + 优先组子集）、`test_priority_first_puts_field_first_sites_before_priority_group`（个摄排序）、`test_field_first_hit_never_requests_other_sites`（首选站命中后其余优先组/兜底组零请求）、`test_missing_field_first_requests_priority_rest_on_demand`（缺失字段按优先组序按需请求）、`test_field_first_orders_fc2_sites_ahead_of_avsox`（FC2 首选层越过 AVSOX_JSON + RUNTIME 排序）。
- **自动判断同样套用**（用户 2026-12-03 追加确认）：`classify_auto_scrape_task` 的分组分类返回的就是具体分组类型，字段优先层按 `classification.scraping_type` 查首选站点表，无需为自动判断另设一套；官网路由兜底与级联兜底的分类同样是具体分组。回归 `test_auto_classification_applies_type_field_first_sites`。
- **开关门控**（用户 2026-12-03 追加，当日再迭代）：首选站点行为改为勾选「优先从首选站点刮削」（`Config.field_priority_first_sites`，**默认勾选**；存量配置由 `_migrate_first_sites_default_enabled` 一次性升级，标记键 `first_sites_default_enabled_migrated`，之后用户取消勾选不再被覆盖）才生效——勾选框在网站偏好行「优先从Amazon、DMM、官方网站下载图片」右侧（`MDCx.ui` 的 `horizontalLayout_field_priority_options` / `MDCx.py` 同源），**任何网站偏好档位都可勾选/取消并正常保存**（`result_actions.update_field_priority_try_all_images_state` 只禁用两枚图片勾选框），与两枚图片勾选框共用存取接线（`load_config` / `save_config` / `premium_gate._SCRAPE_SITE_STATIC_WIDGETS`）与 `default_config.json` 出厂值。未勾选或非字段优先时 `field_first_set` 为空集，`_priority_first` / 预取 / `image_fallback_sites` 全部回到首选站点逻辑加入前的路径。回归 `test_field_first_switch_off_keeps_priority_group_prefetch`（未勾选时优先组整组预取、字段来源按优先组序）。
- **三枚开关拆成独立功能模块**（用户 2026-12-03 追加）：「尝试下载所有图片 / 优先从Amazon、DMM、官方网站下载图片 / 优先从首选站点刮削」各自拆成 `core/scrape_sites/field_priority/` 包下的独立模块（`try_all_images` / `image_source_priority` / `first_sites`），同形 API：`switch_on(config=None)` 勾选态、`enabled(config=None)` 实际生效态（字段优先且勾选），`first_sites` 另有 `first_site_set(scraping_type, type_site_set, config=None)` 供 `file_crawler` 直接取首选集合。三模块彼此零 import 互不影响（契约测试 `test_field_priority_modules_are_independent`）；消费点 `file_crawler`（try_all_images / first_sites）与 `core/web.py`（try_all_images / image_source_priority）已改走模块 API，`preference.py` 不再收口三枚开关；`_crawl_request_signature` 缓存键补入 `field_priority_first_sites`（切换勾选不会命中旧缓存）。回归 `tests/core/test_scrape_settings_modules.py` 的三例模块测试与 `test_config_conversion.py` 的三例迁移测试。

### 10.37 国产短剧按优先/兜底分组 + 七类「优先组拿到即不打兜底」口径（2026-12-17 用户要求）

- **诉求**：国产短剧里 Huangguoai 为优先刮削来源网站，JavDay、Lulubar 为兜底刮削来源网站，像有码、无码等类型的优先刮削和兜底刮削来源网站一样——**从优先刮削网站获取到了的图片、字段数据就不要再尝试从兜底刮削来源网站**，节省刮削时间。同时审查官方网站、有码番号、无码番号、个摄番号、欧美番号、国产传媒、动漫里番七类是否已是这个语义，不符的自动修正。
- **审查结论**：「优先组拿到即不打兜底」在刮削层只有一套实现，七类共用：①**字段**——兜底组站点不进并发预取集合（`_call_crawlers` 预收集时 `priority_set and site not in priority_set` 直接跳过），字段循环按「首选层 → 优先组 → 兜底组」站序取值，拿到有效值即 `break`（「尝试下载所有图片」勾选时的图片候选收集例外）；②**图片**——`image_fallback_sites` 只收兜底组里尚未请求成功的站点，留给下载层在**优先组图片候选全部下载失败**时才按需刮削补图源（`fetch_image_fallback_sites`）；③**官网聚合**不进 `TYPE_PRIORITY_SITES`——自带同义两段语义「官网优先路由 → 官网被禁用/无结果/字段不全由启用网站补齐」，官网优先结果注入 all_res 置顶、缺失字段才按需请求。六类分组（有码/无码/个摄/欧美/国产传媒/动漫里番）早已符合；**唯一不符的是国产短剧未分组**（`priority_set` 为空 → Huangguoai/JavDay/Lulubar 三站整组并发预取，没有优先/兜底界限），已修正。
- **改动**：`models.TYPE_PRIORITY_SITES` 新增 `DUANJU: (Website.HUANGGUOAI,)`——Huangguoai 优先组、JavDay/Lulubar 落兜底组；`models.TYPE_FIELD_FIRST_SITES` 新增 `DUANJU: (Website.HUANGGUOAI,)`（字段优先模式首选站点 = 优先组唯一成员）；`split_type_priority_sites` / `file_crawler._group_split_sites` / `site_priority_dialog._sort_sites_for_priority` 等处「国产短剧不分组」的注释与 docstring 全部同步为七类分组口径；`tools/duration_fallback.py` 的 `ENRICH_FIRST_SITES` 注释同步（演员工具补全仍以 JavDay/Lulubar 为首选——按剧名/番号搜得到条目，Huangguoai 剧名专查页落阶段三兜底）。
- **界面**：编辑网站启用列表的「优先刮削：/兜底刮削：」方框黑粗标签对国产短剧自动生效（`_setup_site_list` 按 `TYPE_PRIORITY_SITES` 插标签，无需界面改动）；候选区分组（`PALETTE_GROUP_TYPES`）不变。
- **回归**：`tests/test_priority_fallback_groups.py`——`test_priority_group_definition_contract_matrix`（常量矩阵加 DUANJU + `split_type_priority_sites` 拆分断言）、`test_field_first_sites_definition_contract_matrix`（矩阵加 DUANJU）、`test_duanju_enabled_list_splits_priority_and_fallback`（替代原 `test_DUANJU_enabled_list_has_no_split_labels（现 test_duanju_enabled_list_splits_priority_and_fallback）`，断言启用列表为「优先刮削：→ Huangguoai → 换行占位 → 兜底刮削：→ JavDay → Lulubar」且两条标签行齐全）。

### 10.38 短剧书名号剧名提取 + 集数区间起点 + 前缀标签剥离 + 同名本地图片（2026-12-17 用户实测《母上攻略》5 集全败）

- **现象**：`《母上攻略》EP1-25大结局完结【EP12-16】.mp4` 等 5 个文件在 Huangguoai 全部「搜索页未解析到结果」——搜索词被污染成「母上攻略25大结局完结EP1216」（站点整串匹配 0 结果），且 5 个文件 5 个不同番号（Same Number 共享失效）。
- **根因**：①文件名《母上攻略》是剧名本体（站上条目就叫「母上攻略」），但没有任何逻辑提取书名号内容；②`EP1-25`/`【EP12-16】`是「全集区间/本文件区间」分段标记（多集合并发布形态），被单集标记模式误剥（EP1-25 → 剥 EP1 剩「25大结局完结」），`clean_title_keyword` 的 split 再把 `EP12-16` 拆碎，前 3 个搜索候选全是污染词；③短剧番号归一（`file.get_file_info_v2` 调 `series_name_from_file`）对整串剥不出任何标记 → 各集 number 不同。
- **改动（`core/tvshow/episode_index.py`）**：新增 `_EPISODE_RANGE_RE`（`EP1-25`/`EP12-16`/`ep.1~25` 分段标记；EP 前非字母数字防 `DEEP1-25` 误伤、区间尾后非数字防 `EP1-2516` 误匹配）与 `strip_episode_range_marks`；新增 `strip_leading_labels`（剥行首连续 `【…】`/`[…]` 标签——`【AI短剧】【短剧】【国产短剧】【5部】【2.82GB】` 等发布标记不进剧名）；`series_name_from_file` 按序剥离——行首标签 → 集数区间 → 书名号剧名（集数从书名号之外的剩余文本识别，无单集尾巴时**取本文件覆盖区间起点**：`【EP7-11】`→ 7、`【EP22-25】`→ 22，单集尾巴优先——同剧各分卷文件区间起点互不相同，剧集输出 S01E01/S01E07/… 不同名冲突；目录名回退同样剥标签）。番号归一、scraper tvshow 聚合键、JavDay/Huangguoai 搜索词剥尾共用本函数。
- **改动（`core/web.py` 同名本地图片，用户 2026-12-17 需求1）**：视频同目录下与视频同名的本地图片（`.jpg/.jpeg/.png`，stem 相同大小写无关）直接作为封面不再网络下载——`find_same_name_local_image` 查找 + `_copy_same_name_image` 按方向落位（竖图高>宽 → poster、横图 → thumb；`F:\国产短剧` 实测 5 张同名图全为 1080x1920 竖图 → poster）。`thumb_download`/`poster_download` 增加 `video_path` 参数（`scraper.py` 传 `file_info.optional_file_path`），插入点在「确实要下载」分支内（keep_local_image 与下载/保留策略判定之后），不改变任何开关语义；`thumb_from`/`poster_from` 记 "local same name"，水印标志复位照走后续流程。
- **改动（`core/tvshow/output.py` 剧级图片与剧目录平铺，用户 2026-12-17 需求2/3）**：
  - **需求2（无同名图不生成每集图）**：视频同目录**没有**同名本地图片时，短剧所有集共用剧级 ``thumb.jpg``（新常量 `TVSHOW_THUMB_NAME`），不生成每集 ``-thumb``/``-poster``——剧级三张 ``poster.jpg`` / ``thumb.jpg`` / ``backdrop.jpg`` 由 thumb/poster/fanart 下载各写一份（同剧 URL 相同 + `file_done` 注册，只落一次盘）；`thumb_download`/`poster_download` 的 cd 复制分支对剧级共享路径（`done == target`）直接复用不再复制。有同名图片时每集保留独立 ``-thumb.jpg``（横图）与剧级 ``poster.jpg``（竖图落位）。
  - **需求3（剧目录平铺，emby/jellyfin 识别口径）**：短剧的**所有视频、图片、nfo 必须落在同一个剧目录内**（``JAV_output/剧名 (年份)/妈妈陪儿子高考.2024.S01E01.第1集.mp4 + .nfo + poster.jpg + thumb.jpg + backdrop.jpg + tvshow.nfo + season.nfo``），每集不再建子目录——每集一层子目录（视频+图+nfo 各自独立目录）会让 emby/jellyfin 无法把整部剧识别为电视节目（实测：`JAV_output/未知演员/123/` 平铺形态可识别、`JAV_output/未知演员/黄果剧场/每集子目录/` 形态不可识别）。`get_tvshow_output_name` 的 file/nfo/thumb/poster/fanart 路径全部直接落在 `folder_new_path` 下，无子目录段。
- **回归**：`tests/core/test_tvshow_output.py::test_series_name_from_file` 参数补书名号/区间/标签 11 条；`test_get_tvshow_output_name`（无同名图 → 剧级 thumb.jpg）与 `test_get_tvshow_output_name_keeps_per_episode_thumb_with_same_name_image`（有同名图 → 每集 -thumb.jpg）；同名图片落位断言见 `tests/core/test_keywords.py` 之外的 web 层用例（`find_same_name_local_image` 冒烟）。

### 10.39 按刮削类型的关键词提取包 `core/keywords/`（2026-12-17 用户需求 4-10）

- **诉求**：各类型的「名称提取」（番号/剧名 → 搜索关键词候选）此前散落在各爬虫里（`guochan.get_number_list`、javday/huangguoai 各自的标题清洗），加新网站只能复制粘贴；按类型收敛成独立模块，组内网站共用一份口径，词生成与 URL 拼装解耦。
- **结构**：一个类型一个模块（模块内 `SCRAPING_TYPE` 常量标注归属）——`duanju.py`（国产短剧）、`guochan.py`（国产传媒）、`youma.py`（有码）、`wuma.py`（无码）、`fc2.py`（个摄）、`oumei.py`（欧美）、`dongman.py`（动漫里番）、`common.py`（番号变体公共口径 `number_variants`：标准连字符/无连接/空格/补零四件套 + `format_number` 归一置前）；`__init__.build_keywords(scraping_type, number, appoint_number, file_path)` 统一分发（懒加载防包初始化环）。
- **新网站接入三步**：确认所属类型组（`TYPE_DEFAULT_SITES`）→ 调 `build_keywords`（或直接 import 对应模块 `extract_keywords`）拿候选列表（已按优先级排序、去重、剥噪）→ 按站点 URL 模板拼搜索页；标题搜索挑结果复用 `duanju.title_match_score`（低于 `MIN_TITLE_MATCH_SCORE` 丢弃）。
- **各模块口径**：`duanju` 书名号剧名排最前 → 剥标签/区间/单集尾巴的干净剧名 → 清洗与原始变体殿后（≤3 词；`clean_title_keyword`/`extract_book_title_keyword`/`title_match_score`/相似度常量自 javday 迁入）；`guochan` 委托 `crawlers.guochan.get_number_list`（延迟 import）；`youma`/`dongman` 番号变体、`wuma` 加无码数字番号归一（前缀站名保留防 1Pondo/Pacopacomama 误路由）、`fc2` 的 `FC2-xxx`/`FC2PPV-xxx`、`oumei` 长番号截回「站名.年.月.日」（番号形式跟随文件名）。
- **接入**：Huangguoai/JavDay 的 `_generate_search_url` 标题分支整体改调 `duanju.extract_keywords`（JavDay 繁简双变体包装保留；javday re-export 迁走的符号保持既有导入兼容）；Lulubar 无番号分支接入同一口径（有搜索词保持原样直搜，行为不变）。其余类型站本轮不改 URL 拼装（模块为其提供统一入口，新站照抄接入即可）。
- **回归**：`tests/core/test_keywords.py`（七类分发参数化 + 标签剥离 + 未覆盖类型回退 + 三站接入契约）。

### 10.40 短剧分集图片目录级二选一 + 多集合并文件区间命名 + 剧集 NFO emby/jellyfin 识别加固（2026-12-17 用户需求 3；2026-12-18 重申定规）

- **总原则（2026-12-18 用户重申定规）**：**国产短剧本来就要按照电视节目（TV Show）进行刮削整理**——短剧生成的 nfo 文件必须确保能被 emby/jellyfin 等媒体库正确识别为电视节目。识别要素四件套（均已实现，缺一不可）：**剧目录平铺**（所有视频/图片/nfo 落同一个剧目录，每集不建子目录）+ **tvshow.nfo**（`<tvshow>` 根 + `<title>`；不写 `<season>`/`<episode>`，-1 占位会让部分解析器把剧误当季条目）+ **SxxEyy 文件名**（多集合并文件按 emby/jellyfin 多集口径 `S01E01-E06`）+ **每集 episodedetails**（真实 `<season>`/`<episode>` 数字 + `<showtitle>` 剧名）。改 tvshow 输出/nfo 时必须守住；实现落点 `core/tvshow/nfo_series.py`、`core/tvshow/output.py`、`scraper.py` 剧集分支。
- **改动（2026-12-18 剧级三张图网络优先二定 + 黄果每集详情页刮削，用户三测 F:\国产短剧）**：①**剧级三张图网络优先不受「使用本地文件」影响**——用户 actor.json 的 keep_files 海报/缩略图/剧照实际勾选，上一轮「勾保留 → 剧级图回本地优先」与真实意图冲突；二定口径：**勾选「生成剧集缩略图，本地缩略图优先」只对分集生效，剧级 backdrop.jpg/poster.jpg/season01-poster.jpg 一律网络下载**（站点封面，huangguoai.world/series/{id} og:image），`show_level_network_first`/`network_backdrop_first` 去掉 `¬should_keep` 因子，「使用本地文件」保留语义只作用于分集缩略图与其余伴生文件；另注意用户运行目录 exe 构建时间早于修复提交（2026-12-17 18:23 < 2026-12-18 12:24），需重打包。②**黄果每集详情页刮削**——/video/{id} 页面结构：badges 行（连续剧/第N集/M:SS 时长/SD·HD·FHD 画质）+ uploader-row 发行年月（2026年9月）+ stat 发布日期（09-19）+ tag-row 题材标签（NTR/乱伦/长辈）+ series-ep-chip（title="第N集 · M:SS"，剧页与每集页都有）；实现 `get_episode_chips`/`get_episode_badges`/`get_episode_release`（发行年月+发布日 → 2026-09-19，完整日期直用，只有年月落 2026-09）/`get_episode_tags`（题材 + badges 非时长标记，六标签全进 tags）/`duration_text_to_minutes`；`_parse_detail_page` 按 cd_part（S01E17 → 17，区间取起点）匹配 chip 抓本集页合并四字段，探测路径（CrawlerInput 无 cd_part）不抓；播放窗口时长 JS 异步加载静态页取不到 → badges 时长为准（窗口与标签仅差 1 秒）、每集页失败回退 chip 时长再回退剧总时长；每集页抓取全局串行锁 `_VIDEO_PAGE_LOCK`（各集 URL 不同、同 URL 合并无效，19 集并发 429 同理）+ 复用 `_fetch` 同 URL 合并与 TTL 缓存。③**Same Number 共享对短剧停用**（`core/scraper.py` enable_shared_json 排除 DUANJU）——每集发行日期/时长/标签各不相同，共享会让 19 集全拿首集数据；每集都跑爬虫，搜索页/剧详情页由爬虫层同 URL 合并兜住防 429，日志不再出现短剧的「[Same Number] 首次刮削」。④**发行日期/年代落点**：每集 episodedetails `<aired>`、tvshow.nfo `<premiered>`、剧目录名 `剧名 (年份)`（年代从每集页取，短剧剧页无年份，此前目录名不带年份段）。测试：test_huangguoai.py 每集页 5 例 + 剧级图 keep 反转 2 例。
- **改动（2026-12-18 剧级三张图网络优先 + backdrop/season01-poster 横图优先，用户需求1/需求2）**：勾选「生成剧集缩略图，本地缩略图优先」时，本地同视频重名的图片**只作为分集缩略图**（横图 `***-thumb`、竖图 `***-poster`），剧级 `poster.jpg` / `backdrop.jpg` / `season01-poster.jpg` **仍使用从网络下载的图片**——分集同名图是各分段批次封面（EP1-6 与 EP12-16 各不相同），剧级图用站点正式封面更稳定；`backdrop.jpg` / `season01-poster.jpg` **横图优先**（横图分集 `***-thumb` 或网络横版封面），下载不到横图才使用竖图兜底。实现：①`poster_download` 新增 `show_level_network_first` 门（`same_name_enabled ∧ duanju_episode_thumb ∧ cd_part 为 SxxEyy ∧ ¬poster_policy.should_keep`）——真时跳过「本地同名竖图作剧级 poster」与「已落位分集竖图复制」两个分支、「不裁剪直接复制缩略图」分支对本地落位 thumb 也跳过，走网络下载链拿站点正式封面；网络全失败时兜底复制已落位分集竖图（新helper `_show_poster_from_placed_portrait`，竖图才作 poster），不让剧级海报缺失；未勾选开关或勾选保留项时保持既有「本地竖图优先」语义与原分支位置。②`fanart_download` 加 `network_thumb_url` / `thumb_is_local` 参数（scraper._download_images 传 `res.thumb` 与 `thumb_from` 是否 local same name）——thumb 是横图直接复制作 backdrop（横图优先）；thumb 来自本地同名图落位且为竖图、且勾选开关（未勾「使用本地文件-剧照」）时改为**下载网络封面图**作 backdrop（`Fanart done! (network thumb)`，注册 `file_done_dic` 供同剧后续集 `copy cd-fanart` 复用），下载失败回退复制本地竖图；thumb 是网络下载的图时复制它即网络图，不重复下载。③`ensure_tvshow_level_files` 的 `season01-poster.jpg` 横图优先——新helper `_landscape_thumb_in_folder` 扫剧目录 `*-thumb.*` 取第一张宽>高的图作源，拿不到横图回退竖图 `poster.jpg`。需求2：**同时勾选「软件设置-下载-使用本地文件」组对应项**（海报/缩略图/剧照）时本地已有的图片/文件直接使用、不从网络下载——`should_keep` 使 `show_level_network_first`/`network_backdrop_first` 归 False，回到本地优先语义（已勾保留时输出目录已有文件的既有跳过语义不变）。测试：`tests/core/test_duanju_show_level_images.py` 新增 8 例（poster 网络优先/网络失败兜底/未勾选保持本地/勾保留用本地；fanart 网络封面下载/横图直接复制/勾保留不下载/网络图 thumb 不重复下载），`tests/core/test_tvshow_output.py` 新增 season01-poster 横图优先与竖图兜底 2 例；`tests/test_complete_mode.py` 下载桩 `_fanart` 补 `**_kwargs` 兼容新形参。
- **改动（2026-12-18 重命名语义收尾，用户实测源目录残留原名图片）**：同名本地图片的落位原为**复制**（`_copy_same_name_image` 用 `copy_file_async`）——视频搬走后源目录残留原名图片。用户再次定规（2026-12-18）：**落位改移动语义 + 类型/模式限定**——遇到与视频重名的图片文件时先将视频命名并移动，图片随后**移动并重命名**为 `视频文件名-poster`/`视频文件名-thumb`（复制费时拖垮性能）；且只在**刮削类型为国产短剧**（锁定 DUANJU 或自动判断路由到 DUANJU——两者最终 `scraping_type` 都是 DUANJU，判定与剧集输出 `is_duanju_tvshow_output` 同源）与**正常/分离/更新模式**适用，**整理/读取/补全模式不适用**，其他刮削类型（有码/无码/个摄/欧美/国产传媒/动漫里番）同样不消费同名图片（源文件保持原名）。实现：①`_copy_same_name_image` 加 `move` 参数——真时 `move_file_async` 直接把源图移动重命名到目标路径（源目录无残留、零复制开销），失败自动回退复制；②新增 `_same_name_image_enabled(scraping_type)`（非国产短剧类型直接 False；正常/分离/更新生效；整理（不联网）/读取（只读）/补全（原地不动）/视频（只留视频本体）模式不消费同名图片）；③新增 `_same_name_image_use_move()`（勾选「刮削成功后移动文件」且未开软/硬链接才移动——链接模式视频本体不动、源目录要保持完整，回退复制）；④`thumb_download`/`poster_download` 三处调用点按 `same_name_enabled ∧ use_move ∧ ¬other.dont_move_movie` 计算 `same_name_move` 传入；⑤`poster_download` 新增竖图兜底——竖图已被 thumb_download 以移动语义落位为每集 `***-poster`（源图已离开源目录、剧级同名查找落空）时，剧级 poster 从已落位竖图复制，保持「本地竖图优先于网络图」语义（只认 thumb_from 为 local same name 的情形）。同轮移除上一版「复制+登记+搬运后清理」机制（`_CONSUMED_SAME_NAME_IMAGES` 登记表与 `cleanup_consumed_same_name_image` 已删除——移动语义下源图自动跟走，无需收尾清理）。配套：`folder_all_videos_have_same_name_image` 目录级判定缓存（`_FOLDER_SAME_NAME_IMAGE_CACHE`）保留——源图被移走后同剧后续集复用首判，不因少图翻转成剧级图出现混搭。
- **改动（2026-12-18 新增「生成剧集缩略图，本地缩略图优先」开关，显示名当日由「下载剧集缩略图」改名）**：软件设置-下载页「短剧封面不裁剪，直接复制缩略图」行下方按既有「QCheckBox + 青色 QLabel」模式新增 `checkBox_duanju_episode_thumb`（文字「生成剧集缩略图，本地缩略图优先」、提示「 国产短剧单集生成缩略图，优先使用本地同名缩略图」），配置字段 `Config.duanju_episode_thumb`（默认 False；旧配置缺键由 Pydantic 默认值自动补、保存即写回，无迁移函数；字段名不含「下载」字样，显示名改名不动字段名与配置键）；`load_config`/`save_config` 直接 bool 绑定。勾选后 `get_tvshow_output_name` 以 `episode_thumb_forced or folder_all_videos_have_same_name_image(...)` 跳过目录级判定，强制每集 `-thumb.jpg` 命名：本地同名图优先落位（竖图 `***-poster`、横图 `***-thumb`，没有横图的集不生成 thumb），本地缺失的集走网络下载分集缩略图（下载竖图按 `_orient_episode_image` 宽高比改名 `***-poster`）；竖图一般都有，连竖图都获取不到即刮削失败；剧级三张 poster/thumb/backdrop 照常。未勾选保持「每个视频都有同名图片才走分集图」的既有口径。UI 产物 `mdcx_ui/page_setting/download.py` 已随 `build_ui.py all` 重编译。
- **改动（2026-12-18 混合目录同名图片按剧分组判定，用户实测 F:\国产短剧）**：`folder_all_videos_have_same_name_image` 原按**整个源目录**统计「每个视频都有同名图片」——混合目录（多部剧共存的刮削目录）里其它剧没有同名图，会把本剧也判成 False → `get_tvshow_output_name` 落到剧级 `thumb.jpg` 命名 → `thumb_download` 竖图分集落位分支（要求每集 `-thumb` 命名）不触发 → 本剧同名 jpg 不落位为分集 `***-poster`。修复：函数加 `series_number` 参数——非空时只统计「文件名剥集数后剧名与当前番号一致」的视频（`_series_name_key` 复用 `series_name_from_file` 归一口径，NFC + casefold），同剧视频数 0 返回 False，不传番号保持旧口径；判定缓存键改 `(源目录, 剧名)` 各剧互不污染；`get_tvshow_output_name` 调用点传 `file_info.number`（锁定短剧时已归一为剧名）。净效果：混合目录里各剧按各自同名图覆盖度独立二选一，母上攻略合集竖图正常落位 `母上攻略.S01E01-E06-poster.jpg` 等。
- **诉求（需求3）**：视频同名图片（`【AI短剧】《母上攻略》EP1-25大结局完结【EP1-6】.jpg` 与同名 `.mp4`）在刮削时要被重命名为 `***-poster`（竖图）或 `***-thumb`（横图）——本例竖图 → `母上攻略.S01E01-E06-poster`，视频 → `母上攻略.S01E01-E06`；源目录里**不是**每个视频都有同名图片时，只刮削下载剧级 `thumb.jpg` / `poster.jpg` / `backdrop.jpg` 三张图就够了；**只有每一个视频都有同名图片**时才给每个视频生成分集 `***-poster`/`***-thumb`。
- **改动（`core/tvshow/episode_index.py`）**：新增 `_EPISODE_RANGE_PAIR_RE` 与 `detect_episode_range`（最后一个区间标记的 `(起点, 终点)`，`【EP1-6】`→ `(1, 6)`）；`series_name_from_file` 返回值扩为三元组 `(剧名, 集数, 区间终点)`——区间终点仅在集数来自区间标记时 > 起点，单集标记（第5集/S01E05/EP3）命中返回 0。
- **改动（2026-12-18 集数标记紧贴汉字剧名的识别，用户实测 F:\国产短剧 妈妈陪儿子高考 19 集全败）**：`SxxEyy`/`Eyy`/`EPN` 模式的前置锚定原只认行首与分隔符（空格/下划线/点/短横线）——`妈妈陪儿子高考S01E05.mp4` 这种集数标记**直接粘在剧名上没有任何分隔符**的发布形态整名当番号：锁短剧番号归一剥不出集数（number 各集不同、Same Number 共享失效）、搜索词带「S01E05」尾巴，黄果剧场站内搜「妈妈陪儿子高考S01E05」零结果 19 集全败。修复：模式表在分隔符锚定版（消耗式，`剧名.S01E07.720p` 剥出 `剧名.720p` 不留残点）之后追加**紧贴汉字版**（lookbehind 认 CJK 汉字，不消耗字符）——SxxEyy/Eyy/EPN 前是汉字即命中；S/E/EP 前是英文或数字仍不放开（防 DEEP1-25 之类番号名误伤）。修复后 number 归一 `妈妈陪儿子高考`、episode=5、cd_part=S01E05，同剧 19 集共享番号数据与站点请求合并，搜索词干净剧名排最前。
- **改动（2026-12-18 指定网站模式沿用锁定的刮削类型，用户实测：正常模式·指定网站·Huangguoai 刮 F:\国产短剧，妈妈陪儿子高考 19 集全无分集 -poster/-thumb、母上攻略 EP1-6 合并文件只落 S01E01 普通名、同名 jpg 未跟随重命名）**：`_crawl` 的**指定网站分支**此前调用 `classify_scrape_task(task_input, config, use_fixed_type=False)`——指定网站时**忽略锁定的刮削类型**走自动识别，无番号短剧文件被识别成 GUOCHAN，`apply_scrape_classification` 把 `res.scraping_type` 写成 GUOCHAN，与 FileInfo 层（按 `fixed_scraping_type=DUANJU` 归一剧名、`cd_part` 写 SxxEyy）**错位**——`is_duanju_tvshow_output`（剧集输出判定）与 `_same_name_image_enabled`（同名图/分集图消费判定，本节上方两条改动）都只认 DUANJU → 2026-12-17/18 落地的整条剧集链路（剧集格式输出、每集分集图、`S01E01-E06` 区间命名、同名图片落位）在指定网站模式下全部失效，输出落在普通单影片目录（`未知演员\黄果剧场\母上攻略母上攻略\母上攻略S01E01.mp4`）。修复：指定网站分支改回 `classify_scrape_task(task_input, config)`（`use_fixed_type` 默认 True）——锁定类型时 `res.scraping_type` 落锁定的 DUANJU；指定网站分支只按 `website` 单站请求，`classification.sites`（类型站点名单）在该分支不被消费，锁定类型只影响结果类型标记；未锁定类型（AUTO）时仍走自动识别，行为不变。测试：`tests/test_file_crawler_runtime.py::test_specified_site_keeps_fixed_scraping_type`（锁 DUANJU + 指定 HUANGGUOAI → `scraping_type==DUANJU` / `scraping_type_source=="fixed"` / 只请求指定单站）。
- **改动（`core/tvshow/output.py`）**：`build_episode_naming_rule` 支持 `episode_number_end`——多集合并文件按 emby/jellyfin 多集文件口径输出 `剧名[.年份].S01E01-E06`（不带「第N集」尾巴），单集仍是 `剧名[.年份].SxxEyy.第N集`；`get_tvshow_output_name` 的分集图判定从**逐个视频**改为**源目录级**——新函数 `core/web.folder_all_videos_have_same_name_image`（目录直属视频按「文件格式设置」的视频扩展名判定，每个视频都查到同名图片才 True；没有视频/目录不存在 False）。True → `thumb_final_path` = 每集 `-thumb.jpg`（竖图由 web 落位成每集 `-poster.jpg`）；False（一张都没有/部分有）→ 所有集共用剧级 `thumb.jpg`，不生成分集图。
- **改动（`core/web.py`）**：① 新增 `folder_all_videos_have_same_name_image`（懒加载 `scrape_dirs.formats.is_video_file` 防包环）；② `thumb_download` 增加竖图分集落位分支——cd_part 为 `SxxEyy` 且 thumb 目标是每集 `-thumb` 命名（= 目录级判定 True）时，竖向同名图片直接落位为该集 `***-poster`（方向判定见 `_copy_same_name_image`），thumb 槽视为已满足，**不再网络下载分集缩略图**；横图路径不变（第一个分支按 `portrait=False` 落位 `-thumb`）。剧级三张图（`poster.jpg`/`thumb.jpg`/`backdrop.jpg`）两种形态下都照常下载/落位。
- **改动（`core/tvshow/nfo_series.py`，剧集 NFO 识别加固）**：① `tvshow.nfo` 去掉 `<season>-1</season>` / `<episode>-1</episode>` 占位——它们不是剧级 NFO 的合法字段，-1 占位会让部分解析器把剧误当季条目；② 每集 `episodedetails` 新增 `<showtitle>`（剧名，关联剧级条目）；`write_episode_nfo` 支持 `episode_number_end`——多集合并文件标题写 `第1-6集`，`<episode>` 仍取区间起点（集区间由文件名 `S01E01-E06` 承载）。剧集识别三要素（平铺目录 + `tvshow.nfo` + `SxxEyy` 文件名）不变。
- **接入**：`FileInfo` 新增 `episode_number_end` 字段（`file.get_file_info_v2` 短剧分支赋值）；`scraper.write_episode_nfo` 调用传区间终点。
- **回归**：`tests/core/test_tvshow_output.py`（`test_series_name_from_file` 参数表扩为三元组 + `test_detect_episode_range`、`test_build_episode_naming_rule` 区间断言、`test_get_tvshow_output_name_episode_range_naming`（《母上攻略》【EP1-6】→ `母上攻略.S01E01-E06.mp4`）、`test_get_tvshow_output_name_show_level_thumb_when_only_part_videos_have_image`、`test_write_tvshow_nfo` 去 -1 占位断言、`test_write_episode_nfo` showtitle + `test_write_episode_nfo_episode_range`）；`tests/core/test_tvshow_image_orientation.py` 补 `folder_all_videos_have_same_name_image` 五例（全配对/部分配对/无图/非视频忽略/空目录）与同名图片匹配冒烟。

### 10.41 全量 pytest 收集修复 + 单进程 65% 强杀根因与修复（2026-12-17）

- **现象一（收集期）**：全量收集直接 `Interrupted: 2 errors during collection`——①`mdcx/tools/emby_actor_worker_threads/source_test.py` 是「数据源测试」的**业务模块**（`ActorSourceTestThread`），文件名撞上 pytest 默认收集模式 `*_test.py`，被当测试模块导入：pytest 顶层导入该包 `__init__` 触发两级相对导入（`from ..emby_actor_manager import …`）→ `ImportError: attempted relative import beyond top-level package`；②`tests/test_stream_body_replay.py` 从 `curl_cffi.requests.models` 导 `STREAM_END`——curl_cffi 0.17.1 移除了该哨兵与公开 `queue` 语义（流式本体改走私有 `_stream`），模块导入即失败。
- **修复一**：`pyproject.toml` 显式钉 `python_files = ["test_*.py"]`（仓库测试命名约定一直是 `test_*.py`，生产代码不再被收集）；`tests/test_stream_body_replay.py` 的流式响应桩重写为自带队列协议的 `FakeStreamResponse`（哨兵 `_QUEUE_END`、异常元素原地抛出，`aiter_content`/`acontent` 同语义），不再依赖 curl_cffi 内部符号；`web_async._peek_response_body` 补上 0.17 非流式响应判定（`_stream` 与 `queue` 皆无 → 非流式，content 即完整本体；此前空非流式响应会落进 `aiter_content()` 的 `assert isinstance(stream, _AsyncStreamBody)` 直接崩）。
- **现象二（65% 强杀，稳定复现 3 次）**：`pytest -n 0` 全量单进程跑到 **65%**（约第 2580/3833 个用例）进程被杀，退出码 `-1073740791`（0xC0000409），无任何总结输出。单独跑 `tests/test_license_buttons.py` 22 例 5s 全过——崩溃需要前序约 2579 个用例的累积状态；区段回放（leak_style→license_buttons）也不崩。WER 全量转储（`python.exe.19768.dmp`）证实：**`abort()` → fastfail `FAST_FAIL_FATAL_APP_EXIT(7)`**——Qt `qFatal` 家族；但 fatal 消息文本不在转储堆内存里（qFatal 写 stderr 后立即 abort，经 PowerShell 管道转发的缓冲随进程被杀一起丢失）。
- **诊断手段**：`tests/conftest.py::pytest_configure` 装 `_install_qt_message_recorder`（`qInstallMessageHandler` 把每条 Qt 消息**立即** append 到 `%TEMP%\mdcx_qt_messages.log`（可用 `MDCX_QT_MESSAGE_LOG` 覆盖），每条 open/append/close 无进程内缓冲，abort 前必已落盘）。重跑复现，fatal 消息落地：
  `RuntimeError: wrapped C/C++ object of type QLabel has been deleted`——`init.py` 的 `set_javdb_app_status_slot` 槽 lambda（`getattr(self.Ui, f"label_javdb_app_login_result_{slot}", None) is not None and ….setText(text)`）在**窗口存活但 label 的 C++ 对象已删**时执行：Ui 属性持有的是 PyQt 包装器，C++ 对象删除后包装器仍非 None，`is not None` 守卫防不住；RuntimeError 从 Qt 槽逃逸 → PyQt6 默认行为 print traceback + `qFatal` → `abort()` 杀死整个进程。触发链：JavDB App 登录状态检测线程（`cookie_check._spawn_check`）emit 状态回投信号 → 排队事件在后续用例的 `processEvents()` 里派发，而彼时对应窗口的 label 已随 teardown 删除。**生产环境同链路成立**：用户在检测进行中关闭窗口即可复现同类崩溃，是真产品缺陷不只是测试问题。
- **修复二（产品层）**：`init.py` 两处分槽状态 lambda（`set_javdb_status_slot` / `set_javdb_app_status_slot`）改走 `_set_slot_label_text` 帮助函数——`label is None` 短路 + `try: label.setText(text) except RuntimeError: pass`（吞「wrapped C/C++ object has been deleted」），槽内不再有可逃逸异常；直连 bound-method 的连接（receiver=label 本身）由 Qt 自动断连语义天然安全，无需处理。conftest 的 Qt 消息记录器保留为常驻诊断设施（后续任何 Qt fatal 都能留下文本）。
- **顺带修复（强杀修好后新暴露的 3 个预存顺序失败）**：强杀修好、总结恢复输出后，暴露出此前一直被掩盖的顺序相关失败——`tests/test_actor_detail_display.py::test_detail_dialog_folder_edit_autosaves` 的 `_replace_config` 测试桩副作用把真 `Config` 挂上 `manager.config` 且 monkeypatch 不会恢复，泄漏给后续所有用例：`test_actor_sources_sites` 的 2 个 JavLibrary 用例对 `manager.config` `setattr` 自定义方法撞 pydantic「object has no field」校验、`test_complete_mode` 的标题保全用例被真默认配置改变行为。修复：桩前先 `monkeypatch.setattr(manager, "config", manager.config)` 登记，测试结束由 monkeypatch 自动恢复。基线对照证明 3 例均为预存失败（stash 后基线全量跑进度行同样出现 4 个 F 标记，其中 1 个是本排查用的 `MDCX_PYTEST_NO_FORCE_EXIT=1` 环境变量触发的 conftest_robustness 断言，干净环境不存在）。
- **复现/验证口径**：三次复现均在同一用例 `tests/test_license_buttons.py::test_bound_machine_without_license_is_not_licensed` 前稳定崩溃（退出码一致）；stash 基线对照跑同样在 65% 处 `-1073740791` 强杀，修复后全量 `pytest -n 0 --timeout=120` 完整跑出总结（3858 passed + 污染修复后 0 failed）。
- **附带修正（成功路径也丢了总结）**：排查中发现 conftest 在 `pytest_sessionfinish` 里的 `os._exit(0)` 会把 pytest 9 的终端汇总（`N passed in Xs`）一起吞掉——该汇总由 `TerminalReporter.pytest_sessionfinish`（wrapper 钩子）的 yield 之后半段打印，而 conftest 钩子在 wrapper 的 yield 点执行。全量单进程跑的成败判据就是这条总结，成功路径也不能没有它：强制退出移到 `pytest_unconfigure`（汇总已打印完），xdist worker 仍按原设计在 sessionfinish 无条件硬退。`_must_skip_force_exit` 豁免语义不变（`test_conftest_robustness` 全组通过）。
- **工具遗留**：WER LocalDumps 注册项（`HKCU\…\LocalDumps\python.exe`，DumpFolder=%LOCALAPPDATA%\CrashDumps）保留——后续 native 崩溃自动留全量转储；诊断脚本 `scripts/parse_dump.py`（minidump 解析异常码/模块/栈）已入库可复用。

---

## 界面文件拆分（2026-12-03）

「软件界面」曾集中在一个 3 万行的 `MDCx.ui` 与一个 1.6 万行的编译产物 `MDCx.py`
里，管理麻烦。现按页面拆成多个模块/文件，彼此独立、互不影响。拆分过渡期曾保留
合并视图 `MDCx.ui` 与门面 `MDCx.py` 两个文件，2026-12-04 起二者已删除：完整 .ui
只在构建时临时合并（`MDCx.generated.ui`，用后即删），`Ui_MDCx` 直接从
`mdcx.views.mdcx_ui` 导入。

**源片段（人工编辑的对象）**——`mdcx/views/ui/`：

| 片段 | 对应页面 |
| --- | --- |
| `common.ui` | 主窗口框架 + 左侧导航 + `stackedWidget` 壳 |
| `page_main.ui` | 软件界面 |
| `page_log.ui` | 软件日志 |
| `page_net.ui` | 网络检测 |
| `page_tool.ui` | 软件工具 |
| `page_setting.ui` + `setting_tabs/*.ui` | 软件设置外壳 + 十三个分组（刮削目录 / 刮削模式 / 刮削网站 / 下载 / 命名 / 翻译 / 字幕 / 水印 / NFO / 演员 / Cookie / 网络 / 高级，各一个片段） |
| `page_about.ui` | 使用说明 |
| `page_nfo_library.ui` | 信息管理 |
| `manifest.json` | 页/tab 顺序与「控件名 → 所属片段」映射 |

演员管理与赞助作者不在主窗口界面里：演员管理器是独立窗口（`tools/emby_actor_manager_ui.py`），
赞助窗是 `views/donate_window.py`，二者各自独立文件。

**构建产物（脚本生成，禁止手工编辑）**：

- `mdcx/views/mdcx_ui/`：编译产物按页面拆成的 Python 包——`window.py`（`Ui_MDCx`
  编排：common → 七页 → post 跨片段语句 → 尾部编排）、`common.py`、`page_*.py`
  （七页）、`post.py`（跨片段语句）、`page_setting/__init__.py` + 十三个分组子模块
  （`page_setting/naming.py` 等）。控件属性全部挂载在同一个 `Ui_MDCx` 实例上，
  `self.Ui.<控件名>` 的既有引用方式不变；运行时 `from mdcx.views.mdcx_ui import Ui_MDCx`。
- 合并出的完整 .ui 与 pyuic6 编译产物只落在临时文件（`MDCx.generated.ui` /
  `MDCx.generated.py`），构建结束即删除，不进仓库。需要完整 .ui 语义的测试用
  `tests/ui_source.py` 的 `merge_fragments()` 基准（与删除前的 MDCx.ui 语义一致）。

**构建流水线**：`python scripts/build_ui.py all`——

1. 合并：`common.ui` 壳 + 各页片段 → 完整 .ui（临时文件）；
2. `pyuic6` 编译 → `scripts/fix_qt_enums.py` 枚举迁移 → `ruff format`；
3. `split-py`：按 manifest 把 setupUi/retranslateUi 的每条语句归到所属片段模块
   （无 self 引用的局部变量块跟随下一使用语句；跨片段语句进 post）。

**编辑规约（新增/修改界面一律照此）**：

1. 改界面先改 `views/ui/` 里对应页面的 .ui 片段；
2. 跑 `python scripts/build_ui.py all` 重新生成 mdcx_ui 包；
3. **禁止手工编辑** `mdcx_ui/` 的任何生成文件——一切改动先改片段再跑流水线；
4. 新增页面/分组：在 `scripts/build_ui.py` 的 `PAGE_ORDER` / `SETTING_TAB_FILES` 登记
   片段与模块，新增对应 .ui 片段与 mdcx_ui 子模块，再跑流水线；
5. 流水线同步由 `tests/test_ui_structure.py` 的 `generated-source-sync` 用例守护：
   跑 `all` 后 git 工作区必须无变化。
6. `self.Ui.<控件名>`（controllers 各处）与 `views/ui/` 片段里的 objectName 对应；
   片段里 objectName 是拆分的唯一分组依据，新增控件务必命名。

## 八页面界面与功能逻辑分离（2026-12-04）

八个页面均已按「**界面装配**（视图）→ **控制器胶水**（信号连接与状态编排）→
**功能逻辑**（core/tools 功能模块）」三层分离，改功能逻辑不碰界面、改界面不碰逻辑：

| 页面 | 界面装配 | 功能逻辑（判定/持久化/网络） | 控制器胶水（controllers/main_window/） |
| --- | --- | --- | --- |
| 软件界面 | `views/mdcx_ui/page_main.py` | `core/main_page/`（刮削控制/成功列表/自动刮削/结果树等） | `scrape_control.py` `success_list.py` `auto_scrape.py` `result_tree.py` `result_actions.py` `folder_select.py` |
| 软件日志 | `views/mdcx_ui/page_log.py` | `core/log_page/` | `logs.py` |
| 演员管理 | `tools/emby_actor_manager_ui.py` | `core/actor/*` + `tools/emby_actor_manager.py`（批量取数/同步）`emby_actor_worker_threads.py`（六根工作线程）`emby_actor_edit_state.py`（行内编辑状态）`emby_actor_clean_rules.py`（清洗规则）`emby_actor_export.py` `emby_actor_image.py` `emby_actor_info.py` `emby_actor_threads.py`（线程基座） | `actor_db.py` `actor_info.py` + UI 内信号连接 |
| 信息管理 | `views/mdcx_ui/page_nfo_library.py` | `core/nfo_library/` | `nfo_library.py` `nfo_library_handlers.py` `nfo_lib_layout.py` |
| 软件设置 | `views/mdcx_ui/page_setting/`（13 分组子模块） | `core/settings.py` 门面 + 各分组功能模块（`scrape_dirs/` `scrape_modes/` `scrape_sites/` `download/` `naming/` `translation/` `subtitle/` `watermark/` `nfo_settings/` `actor/` `network_settings/` `advanced/` 等） | `load_config.py` `save_config.py` `settings_actions.py` |
| 网络检测 | `views/mdcx_ui/page_net.py` | `core/net_check/` | `net_check.py` |
| 使用说明 | `views/mdcx_ui/page_about.py` | 纯静态文案，无逻辑 | 无 |
| 赞助作者 | `views/donate_window.py` | `tools/bill_import.py`（榜单数据读取，窗口内延迟导入） | 无（弹窗自足） |

**本轮收尾（演员管理器残留逻辑下沉）**：`tools/emby_actor_manager_ui.py` 此前还
留有六根业务工作线程（取数/预览/同步/清洗/详情回写/数据源测试）与行内编辑状态
函数——业务编排混在界面文件里。现抽至独立功能模块，UI 文件只留薄壳 re-export
（`from mdcx.tools.emby_actor_manager_ui import FetchActorsThread` 等既有导入不变）：

- `tools/emby_actor_worker_threads/` 包：**每根线程一个模块、彼此零 import**——
  `fetch_actors.py`（FetchActorsThread 拉取演员名单）、`prepare_preview.py`
  （PreparePreviewThread 按获取模式并发取头像/简介）、`sync_batch.py`
  （SyncThread 批量同步）、`clean_data.py`（CleanDataThread 存量清洗）、
  `detail_sync.py`（DetailSyncThread 详情回写）、`source_test.py`
  （ActorSourceTestThread + `_actor_source_test_execute` 数据源测试），
  共享的 `_future_result_or` 单独放 `future_utils.py`；`__init__.py` 聚合门面
  re-export 全部线程类与工具。全部线程统一继承
  `emby_actor_threads._CancellableWorkerThread`，线程内只做业务编排（调
  `emby_actor_manager` / `core.actor` 功能模块），经 Signal 回传界面。
- `tools/emby_actor_edit_state.py`：`_split_list_text` `_inline_edited_fields`
  `_mark_inline_edited` `_clear_inline_edited` `_effective_pending`
  `_pending_info_fields`——纯业务无 Qt，与 `update_person_info` 的「有值才写」
  口径共置一处。

守护测试：`tests/test_actor_manager_close_threads.py` 与
`tests/test_actor_detail_sync_thread.py` 的 AST 断言改为指向
`emby_actor_worker_threads/` 包内各模块；运行期导入仍走 UI 薄壳路径。

## 11. 左下角状态区图标规范

实现文件：`mdcx/controllers/main_window/layout_actor.py`。

| 场景 | 图标 | 文案 |
|---|---|---|
| 单文件模式首行 | 💡 | `单文件刮削` |
| 刮削模式行 | 💠 | `{main_mode} · {站点/字段}` |
| 单站刮削首行 | 💡 | `{website_single} 刮削` |
| 软/硬链接行 | 🍯 | — |
| 配置文件行 | 🛠 | — |
| 版本行 | 🐰 | `MDCx {localversion}` |
| 默认末行 | 🔍 | `点击检查最新版本` |
| 有新版本末行 | 🍉 | `有新版本了！<font color="red">{latest}</font>` |

五条硬规则：

1. `before_info` 只 `strip()`，不得过滤 emoji（已删的 `SCRAPE_INFO_EMOJI_RE` 不得复活）。
2. 仓库地址不硬编码，全部由 `consts.py::GITHUB_REPO`（`z291173301/MDCx`）派生。改 UI 先改 `.ui` 再 pyuic + ruff format。
3. 每行必须图标+文字同时存在，不允许 `💠 ·` 这样的光杆。`Flags.reset()` 不得清空 `main_mode_text` / `scrape_like_text`，但必须清空 `mode_text_override`（单次运行态）。
4. 改规范须同步 `tests/test_left_status_icons.py` 的 `_REQUIRED_ICON_LITERALS`。
5. `mdcx/utils/path.py::is_descendant()` 必须用 realpath 默认 `strict=False` 语义 + 词法基准（abspath + normcase）兜底；跨盘符 `commonpath` 抛 ValueError 按「不是后代」处理（否则网盘上整理模式认不出「已在成功输出目录内」）。

---

## 12. 信息管理筛选框匹配规则

文件：`nfo_library.py`。关键函数：`lineEdit_nfo_lib_filter_changed` / `_split_keyword` / `_token_variants` / `_nfo_matches` / `_parse_nfo_search_text` / `_nfo_lib_search_text`。回归：`tests/test_nfo_library_filter_fields.py`（14 项）。

1. **拆词**：按逗号/顿号/分号/空白/斜杠切分；全角标点先归一（`_FULLWIDTH_MAP`）再拆。`_DATE_PIECE_RE` 先把日期片段整体抠出，`/` 不切断日期；空段丢弃。多词 AND，顺序无关。
2. **文件名快路径**：列表项文本只有番号（stem），任一候选子串命中即显示（`261` 能定位 `ARM-261`）。
3. **NFO 慢路径按词形分流**：
   - 日期形词：`_token_variants()` 展开 [原串, YYYY-MM-DD, YY-MM-DD]，与发行日集（release/releasedate/premiered）**精确比对**。
   - 纯数字词（`_NUMERIC_TOKEN_RE`）：只与数字集（year/runtime/rating，criticrating 换算回 10 分制）**精确相等**。
   - 其他文字词：在文本池 `_NFO_TEXT_XPATHS`（演员名/标签值 + title/originaltitle/director/studio/maker/publisher/label/plot/outline/originalplot）内**子串匹配**。
4. `series` 不在文本池（经「系列：xxx」标签命中）；`criticrating` 只进数字集不进文本。增删可搜字段只改三个 XPATHS 常量。
5. 占位符必须与实际能力一致：`筛选：番号/标题/演员/导演/片商/发行商/简介/标签/发行日/年份/时长/评分（逗号分隔）...`。改 `.ui` 后必须 pyuic 重生成 + ruff format。

三条禁令：

- 数字与日期永远精确比对，禁止用 startswith / 子串去碰数字集与发行日集。
- `_DATE_PIECE_RE` 的分隔符不含空白。
- 文字池如再被要求收窄，必须同步改占位符，并把旧用例改名 `*_not_searched` 反向锁定。

---

## 13. 版本号管理

> **铁律（2026-10-23 用户定规，取代 2026-10-19 的「LOCAL_VERSION 领先当天是既定口径、不许顺手改」）**：
> 只要改了软件代码，`mdcx/consts.py::LOCAL_VERSION` 就必须同步成**当天日期** `YYYYMMDD`。
> 例：代码里是 `20261022`、当天是 2026-10-23，就改成 `20261023`；跨天多次改动按最后一次的日期。
> 改完再按 §13.2 复核四个同步点、§13.3 复核测试。**不需要用户每次提醒，改代码即自动同步。**

### 13.1 两处定义

`mdcx/consts.py`：

- `LOCAL_VERSION`：纯数字 `YYYYMMDD`（GitHub release tag 必须同值纯数字，`check_version` 对 `tag_name` 做 `int()`）。
- `VERSION_NAME`：展示名 `vX.Y[.Z]`，v3.0 起固定 `v3.0`，不再随发布递增。界面/日志显示 `VERSION_NAME (LOCAL_VERSION)`，更新检查时也作为版本号维度参与比较。

### 13.2 四个同步点

1. `consts.py::LOCAL_VERSION`
2. `consts.py::VERSION_NAME`
3. `pyproject.toml` 的 `version`（去 v 前缀）
4. `uv.lock` 根包 `mdcx` 的 `version`（CI `uv sync --locked` 强校验）

`docs/Changelog.md` 自 v3.0 起按**日期**分段（`## YYYY-MM-DD`），不再是版本号同步点，只与 LOCAL_VERSION 对**日期**（必须有与当天同日期的段）。

> 事故记录（2026-09-27）：只升 pyproject 漏同步 uv.lock，四个构建腿齐刷刷在 Install locked dependencies exit 1。

### 13.3 改版流程

0. 改完代码先把 `LOCAL_VERSION` 同步成**当天日期**（见本章开头的铁律），再往下走。
1. 在 Changelog 顶部按日期写条目（当天没段就新建，有段就并进）。
2. `uv run bump --version <YYYYMMDD>`（`--dry-run` 预览、`--force` 免交互；只有真要改展示版本号才加 `--name X.Y[.Z]`）。
3. 复核 `uv run pytest tests/test_version_consistency.py tests/test_version_metadata.py`。
4. 打纯数字 tag 触发 `build-py315.yml`。

「已发版」判据 = 数字 tag 已推送。版本号归属维护者，不擅自开新段。`scripts/build.py` 与主窗口不留版本常量。

### 13.4 更新检查六条不变量

代码：`mdcx/base/web.py::check_version()` / `is_remote_version_newer()`，主窗口 `window_ops.py::_show_version_thread()`。

1. 取 tag 最大的 release：遍历全部条目收集 `tag_name.isdigit()` 取 `max`（`/releases?per_page=10` 按 created_at 倒序不按 tag 倒序，补发会顶到第一位）。
2. 版本号优先，版本号相等才比日期；任一侧解析不出退回只比日期。刻意不做字面 OR（会提示降级）。
3. 源码版本号高于线上时不提示（`LOCAL_VERSION` 常先于线上 release bump）。
4. API 失败必须回退 `GITHUB_RELEASES_ATOM`（`github.com/releases.atom`；匿名 api.github.com 配额 60 次/小时/出口 IP 共享）。atom 侧用 `parse_release_atom()` 同样取最大 tag，标题过 `html.unescape()`。
5. 结果落 6 小时本地缓存 `userdata/version_check_cache.json`（`_VERSION_CACHE_TTL = 6*3600`，tmp + `os.replace` 原子写，路径走 `resources.u()`）。新鲜命中不发请求；网络失败回退任意年龄缓存；缓存损坏静默降级为纯联网。`_read_version_cache(max_age)` 刻意不给默认参数（避免 def 时绑死 TTL），写测试必须把 `_version_cache_path` monkeypatch 到 `tmp_path`。
6. 12h `timer_update` 改连 `self.show_version` 走完整提示链，`_notified_new_version` 做 transition 去重；提示副作用（红字日志、下载链接、标签刷新）必须整体进 gate。

返回类型是 `RemoteVersion(tag, name)` NamedTuple（带 `display` 属性），测试桩有 12 处 `lambda: None`。

---

## 14. 构建与发布

### 14.1 本地构建

PyInstaller，入口 `main.py`。Linux 手动构建依赖见 `Install.md#linux-额外步骤`。
`uv sync --locked --all-extras --dev` → `uv run build --debug`。

### 14.2 唯一发版工作流

`.github/workflows/build-py315.yml`（Build and Release Python3.15），三平台矩阵：macOS ARM64 / Windows x86_64 / Linux x86_64。

- tag 为纯数字 `LOCAL_VERSION`。
- **发布目标只有公开仓库**：默认 `z291173301/MDCx`，可用仓库变量 `MDCX_PUBLIC_REPO` 覆盖；目标分支默认 `main`，可用 `MDCX_PUBLIC_BRANCH` 覆盖。私有开发仓 `MDCx-Beta` **不创建 Release**，本仓库 `GITHUB_TOKEN` 只有 `contents: read`；跨仓库写全程用 PAT `MDCX_SYNC_TOKEN`。
- **产物绝不能走 Actions artifacts（账户级配额硬阻断）**：Actions artifact 存储是**账户级**、按整个计费周期的 **GB-小时累计**（Free 500MB，与 Packages 共享）。删产物、设 `retention-days: 1` 只降低当前占用，**不退还本周期已累计用量**，配额 6–12 小时重算的也是累计值；账户无有效支付方式时，配额耗尽会硬阻断上传直到下个计费周期，报 `Artifact storage quota has been hit. Unable to upload any new artifacts.`——重试/清理/缩短保留期都解不开。
  - 唯一根治：**发版链路完全不调用 `actions/upload-artifact` / `download-artifact`**。改用公开仓库一个临时 **draft Release** 做中转：Release assets 不计入 Actions/Packages 存储配额。
  - 流程：`init-matrix` 建草稿（`tag=mdcx-staging-<run_id>-<run_attempt>`，draft、非纯数字 tag 会被客户端 `check_version` 跳过，也不进 latest/atom），输出 `staging_tag` / `staging_release_id`；三平台构建后按 **release id** 直传 `uploads.github.com`；`publish-release` 按 **asset id** 走 REST + curl 下载到 `dist/`（草稿没有 git tag，按 tag 上传/下载都不可靠）；后续核对、重命名、正文、删旧建新逻辑不变；`cleanup-staging` 用 `always()` 无论成败都删掉草稿与残留 tag。
  - 「删旧 Release」的过滤显式跳过 `mdcx-staging-*` 前缀，避免误删中转草稿。守卫 `test_build_assets_bypass_actions_artifact_quota`。
- 跨仓库写用 Secrets 里的 `MDCX_SYNC_TOKEN`（公开仓库 Contents: Read and write）。未配置时发布步骤直接报错，不会退回私有仓库。
- 资产名 `MDCx-<tag>-<平台>-<架构>-<40位sha>.<ext>`（2026-10-22 起去掉展示版本号段；客户端只读 `tag_name` 不解析资产名，故零影响）。资产名同时写在本文档与 `tests/test_py315_release_workflow.py::_EXPECTED_ASSETS`，**三处同改**。
- Release 标题 `MDCx <日期版本号>`，日期取自源码 `consts.py::LOCAL_VERSION`；补发旧 tag 时按 tag 取日期并告警。由 `test_asset_names_and_release_title` 与 `test_release_title_date_comes_from_source_code` 钉住。
- **重名先删后建**：公开仓库已有同 tag 或同标题的 Release 时，先 `gh release delete <tag> --cleanup-tag`，再 `gh release create`；旧 tag 没有 Release 时也要清掉残留 tag。删除发生在三平台产物核对、正文截断、资产重命名之后，构建失败不会先删线上版本。
- 2026-10-20 起 macOS Intel 腿退役（macos-15-intel / x86_64）：**矩阵项、产物核对项、资产重命名项三处必须同删**。只删矩阵项会因核对项永远缺 `dist/MDCx-x86_64.dmg` 而 exit 1 卡死全平台。守卫 `test_macos_intel_leg_is_gone`。
- 触发方式：push tag `2*`（如 20260928）自动发正式版，prerelease 一律 false；`workflow_dispatch` 手动补发（tag 留空取 `consts.py::LOCAL_VERSION`，prerelease 由输入决定）。
- 2026-09-28 删除 `build-py313.yml` / `build-windows.yml` / `build-linux.yml`，2026-10-27 删除 `mirror-release.yml` → **发版路径自始至终只有一条**。

### 14.3 Python 3.15 专属

- `python-version: 3.15`、`UV_PYTHON: 3.15`、构建前断言 `sys.version_info[:2] == (3, 15)`。
- `uv sync --locked` 失败自动回退 `uv sync`（只改 CI 临时工作树）。
- PyYAML 6.0.4 起已有 cp315 wheel（含 libyaml C 扩展），dev 组显式钉 `>=6.0.4`，3.15 下直接装官方 wheel；`PYYAML_FORCE_LIBYAML` 兼容开关已从所有工作流移除。工作流另设 `UV_NO_SYNC: "1"`。

### 14.4 五条护栏

1. **缺产物不发版**：`build-app` 不设 continue-on-error（设了会让 `needs.build-app.result` 恒为 success，上传全失败仍会触发发版）；其余腿不阻塞靠 `strategy.fail-fast: false`。`publish-release` 用 `if: !cancelled() && needs.build-app.result == 'success'`，从草稿中转 Release 下载后先核对三平台产物非空，再删旧 Release、建正式 Release。
2. **并发不互杀**：`concurrency` 按 ref 分组 + `cancel-in-progress: false`。
3. **重跑幂等**：公开仓库同 tag 或同标题的旧 Release 先删再建；残留 tag 一并清理。
4. **Release 正文按文件写**：`Extract current changelog` 落 `release-notes.md`，截断后写 `release-body.md`，用 `gh release create --notes-file` 一次写入；不再使用会覆盖正文的 `svenstaro/upload-release-action`。
5. **正文长度上限**：125,000 字符，超了 API 422。写入前按行截到 120,000 并注明「完整内容见 docs/Changelog.md 的 ## <日期> 段」，截断用 `python3`（找不到则跳过并告警）。

### 14.5 文档同步

`.github/workflows/sync-docs.yml` 把私有仓 `docs/*.md` 的改动同步到公开仓库（默认 `z291173301/MDCx`，变量 `MDCX_PUBLIC_REPO` / `MDCX_PUBLIC_BRANCH` 可覆盖）。

- push 到 `main` 且命中 `docs/*.md` / `docs/**/*.md`（含大写 `.MD`）时，按 `github.event.before..github.sha` 的 diff 只处理本次改动/新增/删除的文件；未改动的文档不覆盖公开仓。
- 手动 `workflow_dispatch`、首次推送或 force push 找不到父提交时，才全量同步 `docs` 下的 md。
- 目标文件内容已一致时不产生空提交；源文件删除时同步删除公开仓对应文件。
- 需要 Secrets 里的 `MDCX_SYNC_TOKEN`（公开仓 Contents: Read and write）；未配置直接失败，避免“以为同步了其实没同步”。

---

## 15. 迁移指南

- 旧函数式爬虫 → `GenericBaseCrawler`（5 步）。
- PyQt5 → PyQt6：枚举用 Enum 风格，`QRegExp` → `QRegularExpression`。
- 配置 v1 INI → v2 JSON，由 `migrations.py` 自动转换。

---

## 16. 支持的命令行

| 命令 | 用途 |
|---|---|
| `uv run crawl` | 爬虫调试 |
| `uv run gen_enums` | 生成枚举 |
| `uv run build` | 打包 |
| `uv run bump` | 版本号管理 |
| `uv run changelog` | 生成变更日志 |

---

## 17. 大图预览窗口任务栏与窗口状态

v2.2.1 起。

- `NfoPreviewWindow` 必须 `super().__init__(None)`；对主窗口只保留只读引用，绝不 `setParent` 挂回。
- 图标用 `resources.icon_ico`（延迟导入防循环）。
- 独立 AppUserModelID 固定 `MDCx.NfoPreview`，首次显示前设置。
- **ctypes 三铁律**（都出过访问违例）：`windll` 函数显式声明签名；COM 接口指针先解一层再取虚表函数；`GetValue` 的指针用 `CoTaskMemFree`（同样先声明签名）。
- `showEvent` 读回校验，AppUserModelID 丢了就补 `_ensure_taskbar_app_id`。
- **还原后严丝合缝盖住主窗口**：`changeEvent` 只认「从最小化出来」（最大化状态从 `event.oldState()` 取）；还原时最大化恢复最大化，普通态 `showNormal + setGeometry(主窗口几何)`；最大化盖普通不动、不抢焦点；主窗口还在最小化则挂起 `_cover_pending` 由 eventFilter 执行；`show_matching` 全程 `_placing`（try/finally）；最大化前先钉还原矩形到启动尺寸并泵一次事件。
- **关闭语义**：预览 `WA_QuitOnClose=False`；主窗口 `closeEvent` 收起分支连带 `close()` 预览。再报「关预览退进程」先查构建落点再查事件查看器异常代码，不要直接动代码。

---

## 18. 专题调研与实现笔记（2026-11-15 ~ 2026-11-16）

> 本章由仓库根目录 `development.md` 于 2026-11-18 整体合并而来，原文件已删除。
> 内容是按日期的专题调研、实测结论与实现记录，与前面 1–17 章的架构说明与纪律口径互补；
> 章节标题保留原始日期，层级整体下移一级，正文未作删改。

### AIO 三站（AVMOO / AVSOX / AVHeat）的错误信封与重试（2026-11-16）

tellme.pw AIO 平台（avmoo.shop / avsox.shop / avheat.shop）是一套 Yii2 后端，三站接口形状一致：

```
POST {root}/{namespace}/data/api/search          body=[{"search": 番号, "lang": "cn"}, 60, 1]
POST {root}/{namespace}/data/api/getMovie        body={"movieId": ...}
POST {root}/{namespace}/data/api/getFilterMovies body=["star", starId, "cn", 60, page]
```

命名空间按站分：`jav`（有码，AVMOO）、`javu`（无码，AVSOX）、`wav`（欧美，AVHeat）。

**错误信封（关键）**：后端处理不过来时返回的是 **HTTP 200 + 应用级错误体**：

```json
{"code": 500, "message": "Unable to complete the request. Please try again later.", "data": null}
```

这是本平台最容易踩的坑，三条推论：

1. **HTTP 层不会重试**——状态码是 200，传输层只看 5xx/网络异常/挑战页。必须由业务层识别 `code`。
2. **不能当成「查无此片」**——`data` 是 `null` 不是空列表，按「空结果」处理会把后端抖动当成查无此番。
3. **不能只看 body 里有没有 `"data"` 字符串**——错误信封恰好带 `"data": null`，任何 `"data" in text` 的判定都会把故障误判成正常。

三条已修的地方：

| 位置 | 旧行为 | 现行为 |
|------|--------|--------|
| `crawlers/aio_api.py`（新增协议层） | 无 | 识别错误信封 + 异步/同步两套退避重试（1s / 2.5s，共 3 次） |
| `controllers/main_window/json_view.py` 查看JSON | 一次裸 POST 到写死域名，无 Cookie、无重试 | 固定直连地址（用户配置优先），GET 预热 `_csrf` Cookie 后 POST，命中信封退避重试，失败给可读文案 |
| `core/network_check.py` `_classify_aio_api` | `'"data"' in text` 即判「连接正常，刮削正常」 | 按 `code` 判定，`code != 200` 判为异常并带出后端原文 |
| `crawlers/av{moo,sox,heat}_api.py` | 后端抖动 → 「未找到匹配: XXX」 | 走同一协议层重试 |
| `tools/actor_sources.py` AIO fetcher | 翻页遇错 → 直接 break，**静默少一批番号** | 识别信封重试，中断时写日志报原因 |

**实测特性**：AIO 平台被并发打满时会直接掐 TLS（`curl: (35) BoringSSL SSL_connect: Connection closed abruptly`），单站顺序请求稳定返回 `code=200`。所以「Official·JSON」批量点「查看JSON」一次开二十多个窗口时，这三站最容易翻车——**别把并发度当成无成本的事**。

**域名**：三站固定使用内置直连地址（avmoo.shop / avsox.shop / avheat.shop），用户自定义网址优先。2026-11-30 起不再从 tellme.pw 导航页解析动态域名——该页在部分网络下 TLS 直连即被断开，每次刮削/查看JSON 都要为其重试与 bypass 兜底白耗时间；域名真变了直接改爬虫的 `fallback_domain`（AVSOX 于 2026-12-04 由 avsox.click 迁移到 avsox.shop）。

### 站点默认地址变更同步清单（2026-12-04 用户定规）

改任何站点的默认地址（爬虫 `fallback_domain` / `base_url_()`）时，以下入口全部派生自它，没有第二份硬编码，改完默认地址必须逐项核对：

| 入口 | 地址来源 |
|------|----------|
| 查看JSON | `controllers/main_window/json_view.py::json_view_target` → 各爬虫 `build_probe_url(base)` / `build_json_url(number)` 等类方法 |
| 查看JSON 弹窗「浏览器」按钮 | `json_view.py::json_browser_url` → 各爬虫 `build_detail_url` / `build_probe_detail_url` / `probe_web_url` |
| 站点下拉网址列 + 点击跳浏览器 | `init.py::_resolve_site_url`（`crawler.base_url_()`） |
| 网络检测探测地址 | `network_check._build_site_specs`（与 `base_url_()` 同源） |
| 导出表「链接地址」列 | `site_fields.number_link` |

**json_view 不得自拼地址**（2026-12-04 用户定规）：查看JSON、浏览器按钮的 URL 拼接一律收在爬虫类方法里（`R18ApiCrawler.build_probe_url`、`HeyzoJsonCrawler.build_detail_url`、`DmmApiCrawler.build_detail_url`、`JavdbAppCrawler.PROBE_PUBLIC_ID`、`XcityCrawler.build_probe_detail_url` 等），json_view 只 import 爬虫类调用，站内 ID 不透明就写成爬虫类常量（`PROBE_CID`、`PROBE_DETAIL_ID` 这类）。`tests/crawlers/test_json_channels.py::test_json_view_urls_are_derived_from_crawlers` 逐站断言 URL host 必须在爬虫 `known_hosts()` 里，json_view 里再出现手拼域名/路径该测试会红。

除了改 `fallback_domain`，还必须做三件事，否则查看JSON、浏览器按钮会继续打开旧地址：

1. **清理旧域名残留**：存量配置 `site_configs[*].custom_url` 里可能存着旧默认地址（旧版保存设置时写入的），它以「自定义网址优先」压住新默认。在 `migrations._LEGACY_SITE_DEFAULT_HOSTS` 补「站点值 → 旧域名」一条，迁移自动清空该站指向旧域名的 custom_url 回到新默认（AVSOX 已按此清 avsox.click 残留）。
2. **同步出厂代理名单**：`models.Config.proxy_sites` 默认值里的域名要换，并在 `migrations.py` 存一代旧名单快照，未自定义的存量配置整体升级。
3. **同步测试与文档**：`tests/test_site_default_urls.py`（默认地址契约）、`tests/crawlers/test_json_channels.py`（查看JSON/探测地址）、`tests/test_site_fields_export.py`（导出表链接）、`docs/Scraper.md` 站点表。

### 浏览器操作默认使用 Microsoft Edge（2026-11-16 用户定规）

> **2026-12-02 更新**：浏览器自动化不再引入任何第三方驱动 SDK——Playwright 依赖与其约 110MB 的 Node driver 已彻底移除，项目里**不再保留该工具**（开发调研也不例外）。统一走**本机 Edge + CDP**（Chrome DevTools Protocol）：项目内已有可复用实现 `mdcx/controllers/main_window/html_view.py::_EdgeCdp`（aiohttp WebSocket 直连 Edge 远程调试端口），产品代码与开发调研共用同一口径。

凡是需要操作浏览器的动作——联网调研站点搜索入口、打开搜索页验证参数、查看渲染后的 DOM、点选年龄门 / 翻页、核对详情页链接——**一律默认使用 Microsoft Edge**，不用 Chrome、不用系统默认浏览器、也不用 `webbrowser.open()` 的隐式默认浏览器。

| 项 | 值 |
|----|----|
| 可执行文件 | `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`；用户级安装另认 `%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe`（装在非标准路径时设 `MDCX_EDGE_PATH`） |
| 本机版本 | 157.0.4341.60（2026-11-16 实测） |
| 代理 | Edge 启动参数 `--proxy-server=http://127.0.0.1:7897` |
| 自动化通道 | Edge 远程调试端口 + CDP（`aiohttp` WebSocket），项目实现见 `html_view.py::_EdgeCdp` |

> **2026-12-03 补充（`_EdgeCdp` 已加固）**：`_EdgeCdp.launch()` 现在会**绕过系统代理**做 CDP 握手
> （否则代理会把 `127.0.0.1:<port>` 也发出去、握手超时误报「Edge 启动失败」），
> `DevToolsActivePort` 按行容错读取（Edge 先建文件再写内容），等待上限 30 秒；
> `edge.close()` 会**按进程树整体结束 Edge 及其渲染器/GPU/工具子进程**
> （只 terminate 主进程会残留一整批子进程、临时 profile 删不掉）。
> 复用该实现做调研时无需自己再处理这几处。

具体用法：

- **首选（2026-12-02 本机实测可用）**：起本机 Edge 远程调试端口，用 CDP 取渲染后 DOM：

  ```python
  import asyncio

  from mdcx.controllers.main_window.html_view import _EdgeCdp


  async def dump_dom(url: str) -> str:
      edge = await _EdgeCdp.launch()  # 已带 --headless=new / --remote-debugging-port=0 / 代理设置
      try:
          created = await edge.cmd("Target.createTarget", {"url": "about:blank"})
          attached = await edge.cmd(
              "Target.attachToTarget",
              {"targetId": created["targetId"], "flatten": True},
          )
          sid = attached["sessionId"]
          await edge.cmd("Page.enable", session=sid)
          await edge.cmd("Runtime.enable", session=sid)
          await edge.cmd("Page.navigate", {"url": url}, session=sid)
          result = await edge.cmd(
              "Runtime.evaluate",
              {"expression": "document.documentElement.outerHTML", "returnByValue": True},
              session=sid,
          )
          return result["result"]["value"]  # 渲染后 DOM
      finally:
          await edge.close()


  html = asyncio.run(dump_dom(url))
  ```

  SPA（Next.js `__NEXT_DATA__` / RSC payload）站点必须走这条路，纯 curl 只能拿到空壳。
- **命令行 headless 取 DOM 不可用（2026-11-16 实测）**：`msedge.exe --headless=new --dump-dom <url>` 退出码 0 但 stdout 恒为 0 字节（`--screenshot` 也不落盘），**不要用它抓页面**；一律走上一条 CDP。
- **人工可见验证**：去掉 `--headless=new` 起真实 Edge 窗口，按页面实际呈现确认搜索框、参数、分页与入口。
- **不需要渲染的批量取数**：仍用项目既有的 `curl_cffi` / `httpx` 通道（爬虫与 `actor_sources` 同口径），但**「这个入口能不能用」的结论必须以 Edge 打开验证为准**，不能只凭 HTTP 200 下结论。
- 本规则同时写入 `docs/MEMORY.md`「本机环境」段；两处口径一致，改动时同步。

### 聚合/综合站「按演员名搜番号」调研（2026-11-16，Edge 实测）

本轮 9 站：`FreeJavBT`、`Jav321`、`Lulubar`、`AVEntertainments`、`R18.dev`、`AVBase`、`7mmtv`、`Airav.cc`、`Xcity`。
全部结论由 Microsoft Edge（headless + 本机代理 7897）实际打开页面得到，不凭 HTTP 200 下结论；
成果落在 `mdcx/tools/actor_sources.py` 的 `_SITE_FETCHERS`（「检查演员缺失番号」工具），
URL 模板同时可供刮削层 `_generate_search_url` 复用。

#### 否定结论：R18.dev 不用管

**`R18.dev` / `R18_JSON` 没有通过演员名搜索番号的功能，不实现 fetcher、不再调研**
（用户 2026-11-16 定规，同日 Edge 实测确认，已同步写入 `docs/MEMORY.md`）：

| 试过的入口 | 结果 |
|------------|------|
| `/videos/vod/movies/search/-/keyword=<名字>/json` | 404 Not Found |
| `/videos/vod/actress/list/-/page=1/json` | 404 Not Found |
| `/videos/vod/actress/detail/-/name=<名字>/json` | 404 Not Found |
| 首页 `/videos/vod/movies/list/?id=<id>&type=actress` | 存在，但只认**已知 actress id**，站点没有「演员名 → id」的查询接口 |

站点能力只有按番号直连详情 `/videos/vod/movies/detail/-/dvd_id=…/json`（`crawlers/r18dev.py` 已实现），
刮削行为保持不变；查缺工具不为它注册 `_SITE_FETCHERS`，构建源时按既有逻辑跳过并在日志说明。

#### 逐站实测结论（URL 模板可供刮削层复用）

| 站 | 搜索入口 | 番号位置 | 分页 | 本轮处理 |
|----|----------|----------|------|----------|
| FreeJavBT | `GET /zh/search/{kw}?page=N`（表单另有 `/zh/search?wd=`） | 详情链接末段 `…/IPX-605` | `page=N`；白峰美羽 44 页，page=1/2 内容不同 | ✅ 复核通过，页上限 10 → `_MAX_PAGES` |
| Jav321 | 搜索框**只收番号**（`POST /search` 字段 `sn`）；演员入口是 `/star/{star-id}/{page}`，star-id 从详情页「出演者」链接 `/star/1066537/1` 取 | `div.thumbnail//a` 文本末尾番号（`pbd-529`） | `<li class="next">`，实测 `/star/1066537/2` → `/3` | ✅ 复核通过（两步法依赖 JavDB 可达），页上限放宽 |
| Lulubar | `GET /video/bygirldetail?name={演员名}&page=N`（等价 `?id={id}`，索引页 `/video/bygirl?page=N`）；**`/video/bysearch?search=` 稳定 403 CF，不可用** | `a.imgBoxW > img` 的 `alt`/`title` 开头 `ADN-814 - …`，详情链接 `/video/detail?id=…` | `page=N` | 🆕 新增 `_fetch_lulubar` |
| AVEntertainments | `GET /dvd/search?lang=2&cat=29&keyword={名}&searchby=starring&page=N`（等价 `/dvd/idoldetail?lang=2&cat=29&idol={名}`） | 搜索页 `pro=<id>` 是站内 ID；番号在详情页 `//span[@class="tag-title"]`（`GLDV-006`，与爬虫同去 `DL` 前缀） | `page=N` | 🆕 新增 `_fetch_aventertainments`（并发 5，共用 `manager.config.aventertainments` verifybot Cookie） |
| R18.dev | 无 | — | — | ❌ 不接入（见上） |
| AVBase | `GET /works?q={kw}&page=N`，Next.js SSR | `<script id="__NEXT_DATA__">` 的 `props.pageProps.works[]`（`work_id` 优先）＋ `href="/works/{番号}"` 回退；`pageProps` 另带 `total` / `page` | `page=N` | 🔧 重写分页与内嵌 JSON 解析；连打会 CF 403，空结果不得把 `urbopack-25` 之类 CSS 类名当番号 |
| 7mmtv | `GET /zh/searchform_search/all/index.html?search_keyword={kw}&search_type=searchall&op=search` | 详情链接末段 `/…/ATID-705.html` | 站内分页 | ✅ 复核通过（200，8 个番号） |
| Airav.cc | `GET /cn/search_result?kw={kw}` | `div.oneVideo-body//h5` 文本开头番号（实测 60 条）；`hid=QC-BT-…` 是广告/内部 ID，不能当番号 | 站内分页 | ✅ 复核通过；`Website.AIRAV`（值 `airav`）复用同 fetcher 只改标注 |
| Xcity | `GET /api/search?q={日文名}&type=0&page=N` | `frontprogramlist.program[].itemcode` | `page_ctrl.has_next` | ✅ 复核通过（鈴村 愛里 返回 50KB）；中文名/假名返回 `{"frontprogramlist":null}` 属数据问题，不是接口故障 |

补充说明：

- **刮削层暂未改动**：`mmtv_json.py` / `avbase_json.py` / `airav_json.py` 的 `_generate_search_url` 目前是 `NotImplementedError`（刮削走详情直连，由 `DIRECT_PROBE_SITES` 钉死）。上表 URL 模板可直接复用到这三个爬虫，本轮只落在 `actor_sources.py`，避免牵动网络检测探测口径。
- **自动判断固定链不动**：`_AUTO_SITE_ORDER` 由 `tests/test_actor_missing_numbers.py::test_auto_site_chains_match_user_spec` 精确钉死；新站走「指定类型 → 类型刮削网站」配置组生效（默认无码组含 `AVEntertainments` / `Lulubar`，有码组含 `FreeJavBT` / `Jav321` / `7mmtv` / `Airav` / `Xcity` / `AVBase`）。2026-11-17 起 `build_sources` 不再给固定链追加官网 JSON 版，固定链即全部请求范围（官网只在「官方网站」类型下补齐）；元数据补齐先打本行来源站详情页，仍缺时按最终类型跨站补（JavDB 两站与 JavLibrary 除外，2026-11-27 起），见 `tests/test_actor_sources_filter.py`。
- **既有硬约束不变**：每站最多重试一次（`collect_numbers` 统一控制）、各站番号先 `normalize_key()` 归一再与本地库比较（`DSOD-012` → `DSOD12`，写断言时别按展示形拼 key）。
- **测试夹具**：`tests/crawlers/data/actor_sources/` 下的 `lulubar_girl.html` / `avent_search.html` / `avent_detail.html` / `avbase_works.html` 均由 Edge 打开真实页面后裁剪得到；回归在 `tests/test_actor_sources_sites.py`。

### 「检查演员缺失番号」全链路审查与修复（2026-11-16）

本轮又用 Edge 抽查了 IQQTV / JavDay / Madou.club / FC2 / FC2CMADB / JavFree / JavBus 的搜索页与分页形态，
沿「工具页入口 → `missing.py` → `actor_sources.collect_numbers` → 各站 fetcher」逐层审查。
下表只列**代码里能指出确凿证据**并已修复的条目，回归见 `tests/test_missing_audit.py`：

| # | 问题（ Evidence ） | 修复 |
|----|---------------------|------|
| 1 | 本地对比用全局 `Flags.local_number_set`，该集合跨次运行从不 `clear()`；删片或换库后旧番号仍被当成「本地已有」→ 漏报缺失 | `_check_missing_number_impl` 用本次 `local_movies` 构造 `local_keys`，传给 `_report_actor_result`（不传时保留旧回退） |
| 2 | `number_list.json` 空文件 / 写了一半的 JSON / 非字典内容会让 `json.loads` 抛异常；`executor` 不读 Future 异常 → 任务崩溃但界面「点了没反应」 | 读取包 `except (OSError, ValueError, TypeError)`，回退空缓存并打日志；首次写 `"{}"` 失败也不会连锁 `FileNotFoundError` |
| 3 | 扫描循环里**每部影片都全量重写整份缓存 JSON**（1000 部 = 1000 次整文件写），两个并发查缺任务还会各持快照互相 `os.replace` 覆盖 | 循环内只累积，循环结束后一次性 `_try_write_cache_async` |
| 4 | 前缀剥离 `re.findall(r"\d{3,}([a-zA-Z]+-\d+)")` 把 `300ABCD-123-2` 截成 `ABCD-123`、对 `123FC2-PPV-1234567` 完全不去前缀 | 抽 `_strip_number_prefix()`，用 `^\d{3,}(?=[A-Za-z])` 只削开头数字，保留分集后缀与多连字符番号 |
| 5 | FC2 类型填的是**卖家名**（文件头与 `_parse_actor_entry` 都写明），却与动漫不同、被兜底写进 Excel「演员」列 | `_TYPES_WITHOUT_ACTOR_FALLBACK` 补 `FC2` |
| 6 | `Website.MYWIFE` / `MYWIFE_JSON` 未登记 `_SITE_GROUPS`，`_run_group` 的 `fallback_for` 短路只看组内结果 → JSON 已命中时网页版仍重复请求同一后端 | 两者登记为同组 `mywife` |
| 7 | `_run_source` 把一切异常压成 `{}`，页面改版 / `KeyError` 被显示成「该站未取到番号」；`missing.py` 演员级异常只打 `str(e)` 就 `continue`，末尾照常打印「查询完毕」 | 异常写主日志（站点名 + 异常类型）；演员级异常追加 `traceback.format_exc()` 并标红 |
| 8 | JavDay 只取搜索第一页；Edge 实测分页 `/search/page/{n}/wd/{kw}/` 共 4 页，第 2 页番号（`WAAA-576` 等）与首页完全不重叠 | `_fetch_javday` 加分页循环，无新番号即停；真实两页裁剪成 `javday_p1/p2.html` 夹具 |
| 9 | FC2 站内搜索不带 Cookie 直接 302 到 `fc2.com/cn/login.php`；`crawlers/fc2_json.py` 早有同款 Cookie 口径但查缺没用 | `_fetch_fc2` 复用 `manager.config.fc2` → `fc2_cookie_to_dict()`，搜索页与卖家页都带上 |
| 10 | `_cell_date` 的 `except TypeError, ValueError:` 是 Python 3 合法的 tuple 写法（AST / 导入均正常），但极易被误读成 Python 2 语法 | 括号化 `except (TypeError, ValueError):`，不改行为 |
| 11 | 工具页类型下拉新增「官方网站」后要有完整链路 | `MDCx.ui` → `MDCx.py`（pyuic6 + ruff format 最小 diff）；`_FORCED_TYPE_BY_COMBO` / `_ACTOR_TYPE_TO_SCRAPING[官方网站]=OFFICIAL` / `_TYPE_DISPLAY` / Excel 类型列同步。官网组 34 站里 32 个 studio 详情页无演员索引会被跳过并在日志说明，实际可用 6 源 |

**刻意未改（记录口径，别当漏项）**：

- 重试模型：`_run_source` 重试的是**整段 fetch**（含翻页 / 名字变体 / 详情页），`_fetch_xcity` 内部还有单页 3 次重试，与文件头「每站最多两次请求机会」的措辞不完全一致。改它会动到所有站的可用性与超时预算，本轮不动，只留此说明。
- FC2CMADB `/search?keyword=` 实测返回 39 字节空响应、Madou.club `?s=` 对日文演员名返回无结果页、JavBus `/searchstar/白峰美羽` 404（该站用日文名）：属站点数据 / 反爬 / 名字写法问题，代码均已优雅降级返回空，不改解析。
- 协作式取消与 `finally` 里的全局按钮复位涉及 UI 信号与并发任务状态，用户未点名，按「界面没有要求的不要自作主张修改」保留。

### 厂牌官网按演员名搜番号（2026-11-16，Edge + curl_cffi 实测）

「官方网站」类型下拉此前只能查到 5 家无码官网 JSON 版 + MyWife，34 家有码厂牌官网全是
studio 详情页、没有演员入口，查缺时全部被跳过。本轮给厂牌官网补上「按演员名列全部作品」。

#### 入口表：29 家同源 CMS（`mdcx/crawlers/sites_official/` 29 家）+ DAHLIA

这些站共用同一套 CMS，站内搜索形态完全一致：

| 项 | 实测值 |
|----|--------|
| 搜索入口 | `{base}/search/list?keyword={关键字}&countup=0`（SSR 直出结果，无需浏览器渲染） |
| 作品链接 | `{base}/works/detail/{番号}`，**番号在 URL 末段且多为无连字符形态**（`ONSD340` / `DLDSS581` / `IPX-605`） |
| 分页 | 同一 URL 追加 `&page=N`，每页 30 条 |
| 演员名 | **演员名可直接当关键字**，命中该演员全部作品（无需先找演员 id） |
| 名字写法 | 站是繁体站 → 依次试「原样 → 繁体 → 简体」三种写法（`_brand_name_variants`） |
| 编号对齐 | 站内无连字符 vs 本地库带连字符，`normalize_key()` 两侧都能对齐（`ONSD340` == `ONSD-340`） |

覆盖清单（29 家同源 + DAHLIA = 30 站）：S1S1S1 / Moodyz / Madonna / Wanz / Ideapocket /
Kirakira / E-Body / Bi / Premium / Miman / Tameikegoro / Fitch / Kawaii / Befree / Muku /
Attackers / MKO / Dasdas / MVG / Opera / Oppai / V-AV / To-satsu / Bibian / Honnaka /
Rookie / Nanpa / Hajimekikaku / HHH / Dahlia。

实现落在 `actor_sources._official_brand_fetcher(site, base)` 工厂 + `_OFFICIAL_BRAND_SITES` 表，
注册进 `_SITE_FETCHERS`（在 `_SITE_FETCHERS_FC2` / `_WUMA` 两个变体字典之前 update，
免得 FC2 / 无码组漏掉）。各站域名不同 → 不进 `_SITE_GROUPS`，默认各自独立组并发。

**证据强度**（分两档，如实记录）：

- 29 家**搜索路径全部用站内探测番号实测可用**（`/search/list?keyword=` 200 且有作品链接）。
- 其中 23 家另用「详情页取到的站内真实演员名」实测命中（例：S1「橋本ありな」→ 178 个番号、
  Attackers「夏目彩春」、Madonna「水戸かな」、Premium「山岸逢花」、Dasdas「水川スミレ」…）。
- 余下 6 家（Kirakira / V-AV / To-satsu / Nanpa / Hajimekikaku / HHH）没有女优索引页
  （`/actress/a` 恒 404），详情页「女優」行结构与其它站不同，没能取到名字做端到端验证；
  它们的搜索路径已用番号验证可用，且实现与其它 23 家是同一份代码。

#### 端到端实测（真实网络）

```
collect_numbers("官方网站", ["波多野结衣"], use_config_sites=True)
→ 38 个站点参与（37 组并发），36.9 秒，合并去重后 1453 个番号，25 个站点有贡献
```

单站耗时参考：S1S1S1 178 个番号 / 4.3 秒、Madonna 261 个 / 6.8 秒、MGStage 366 个 / 4.3 秒、
Faleno 27 个 / 1 秒、Kawaii 12 个 / 2.2 秒；30 家厂牌官网同时并发总耗时 13.4 秒（无卡死站点）。

**单站超时上限**（`_SITE_TIMEOUTS`）：厂牌官网 45 秒、MGStage 60 秒（每页约 1MB、要翻 4 页）、
Faleno 45 秒。超时由 `_run_source` 直接收手**且不重试**，个别站卡住不会把整轮查缺拖成好几分钟。

#### 另外两家：独立系统（不是 S1 系同源 CMS），单独实现

| 站 | 演员名入口 | 番号位置 | 备注 |
|----|------------|----------|------|
| `Official·MGStage` | 主入口 `https://www.mgstage.com/search/cSearch.php?search_word={演员名}&type=top&list_cnt=120&page={n}`（站内关键字搜索）；兜底 `…/cSearch.php?type=top&list_cnt=120&actor[]={演员名}_0&page={n}` | 作品链接 `/product/product_detail/{番号}`（番号带连字符，如 `287HZGD-285`） | **必须用日文原名**：繁体「波多野結衣」命中 120 条，简体「波多野结衣」一条不中（站是日文繁体站）→ 查缺侧用 `_official_name_candidates` 依次试「用户输入的写法（原样/繁/简）→ 演员库的日文原名」。**以关键字搜索为准**：演员筛选（`actor[]=`）对「涼森れむ」只给 150 部，站内关键字搜索给 152 部（少的 2 部 KRNK-005 / KRNK-010 确实是她的作品，作品页出演者里有她，只是演员筛选没收进去），与页面标称「152タイトル中　1～120タイトル　1ページ目を表示」一致。首次访问可能返回年龄认证页，按 `crawlers/base/age_gate.py` 的成人入口规则点一次（只选 18+ 入口）后**必须回头重取原来的搜索页**——成人入口指向首页（`./`），直接解析它的内容会拿到首页推荐番号（152 → 149、首页 120 → 117） |
| `Official·Faleno` | `https://faleno.jp/top/wp-json/wp/v2/works?search={演员名}&per_page=100&page={n}` | `acf_custom_images.main_photo_url` 里的标准形态（`FNS-277`），取不到用 slug 还原（`fns277` → `FNS-277`） | 站点是 WordPress，`search` 能命中 `acf.出演女優`（实测「つばさ舞」27 条、「藤沢なみえ」1 条，与演员页列出的作品数一致） |

实测：MGStage「波多野结衣」366 个番号、Faleno「つばさ舞」27 个番号；
官网组从 6 个源涨到 **38 个源**、`skipped` 清零（34 家厂牌官网全部可按演员名查缺）。

#### 官网按名字查：只用日文原名 + JavDB 兜底（2026-11-16 改）

官网的站内搜索基本只认**日文原名**：用户填「凉森玲梦」这种中文名时，MGStage 一条都搜不到
（该站演员栏写的是「涼森れむ」，中文名 / 繁体名 / 别名一律 0 命中）。既然输入原名注定 0 结果，
就没有必要先拿它去 30 多家官网各发一轮请求——**直接跳过**。

现在的流程（`mdcx/tools/actor_sources.py`）：

1. `collect_numbers` 在并发跑站点**之前**调 `_prepare_official_names()` 统一解析一次名字，
   结果放进 ContextVar `_OFFICIAL_NAMES`，各 fetcher 通过 `_official_name_candidates()` 同步读取
   （避免 30+ 个官网各自重复发 JavDB 请求）。名字变体通常只是同一人的不同写法，
   JavDB 兜底一轮只做一次。
2. `userdata/actor_database.xlsx` 能转出日文原名 → **以它为首位**（输入名本来就是日文原名时也用它，
   两者相等，语义一致），不再拼用户输入的原样/繁简变体。
   若同一行 keyword 里还有**汉字+假名的日文艺名别名**，排在后面兜底：库的「日文原名」列
   可能是旧艺名（实测「新有菜」→「橋本ありな」），而官网按现艺名「新ありな」收录，
   只用库给的值会漏。别名经 `_official_jp_aliases` 严格过滤：排除输入原名及繁简变体、
   排除纯假名读音（すずもり れむ）与罗马字（Arina Hashimoto）——这些不是官网搜索写法，
   加进去只会凭空多一轮翻页请求，最多取 2 个。
3. 库里查不到 → 新增的 `mdcx/core/actor_name_javdb.py` 走 **JavDB / JavDB_JSON** 兜底：
   - JavDB_JSON 移动端签名 API `/api/v2/search?q={名}&type=actor`（需登录 token）直接给演员 id；
     API 不可用/未登录时退回网页搜索 `/search?q={名}&f=actor` 取 `/actors/{id}`
     （该页偶发被限流跳登录页，故按输入名 + 繁简变体依次重试，并用标题识别登录页）；
   - 抓演员页解析：`<span class="actor-section-name">新有菜, 新ありな</span>` → 日文原名
     `新ありな`（优先含假名且与输入名不同的项；两个都不含假名时按 JavDB 显示名取），
     `<span class="section-meta">橋本ありな, 上乃木まな, …</span>` → 别名，
     `325 部影片` → 作品数（仅用于日志核对）；
   - 候选顺序 = 日文原名 → 别名（最多 3 个），**用户输入的原名一律剔除**，
     各官网「按候选顺序搜、命中即返回」，所以别名只在日文原名搜不到时才用上。
4. 演员库和 JavDB 都拿不到 → 保留一条输入名兜底并在日志里明确说明，避免官网组整轮 0 结果。

> **【已废止】2026-11-20 用户定规**：``actor_database.xlsx`` 的数据可能有错，
> 「从它取演员原名」的功能与逻辑已整体删除（``mdcx/core/actor_name_map.py`` 移除，
> ``actor_sources`` 里 4 处调用、``resolve_actor_names`` 自动扩展、官网 JavDB 兜底
> 一并删除）。因此上面 1–4 的官网候选来源不再成立：现在官网搜索名直接取本轮名字，
> 未勾「获取演员原名」只有用户手动输入名，勾选时是它加上 JavDB 取到的全部原名。

两个独立模块（其它功能/函数可直接 import）：

```python
from mdcx.core.actor_original_names import fetch_actor_original_names, actor_name_variants, join_original_names
from mdcx.core.actor_name_javdb import parse_actor_page, parse_actor_api, resolve_jp_names_via_javdb

names = await fetch_actor_original_names("新有菜")  # → 6 个名称（JavDB_JSON 优先、网页版兜底）
actor_name_variants("新有菜", names)  # → 用户输入名 + 全部原名（取号用）
join_original_names(names)  # → "新有菜,新ありな,..."（英文逗号回填输入框用）
```

实测（真实 HTTP 通道 + 代理 7897）：MGStage 用「涼森れむ」拿到 **152 部**（首页 120 + 次页 32），
与站点标称一致。另：系统代理模式下所有有码官网均可正常访问，S1 搜索页「波多野結衣」0 结果
是她已引退下架，不是网络问题——现役「白上咲花」同接口能搜到 30 部。

#### HTTP 传输层错误透传

`_http_text` / `_http_json` / `_http_json_list` / `_http_post_json` 原先丢弃底层 `_error`，
代理端口写错时 30+ 站点全部静默返回空，界面只显示「0 个番号」。现在经 `_report_http_error`
把 `curl: (7) Failed to connect ... over proxy` 原文送到日志面板，并提示核对代理端口
（Clash 默认 7890 / mihomo 常用 7897）；按错误指纹去重，一轮查缺同类错误只报一次、
总数封顶 8 条，避免刷屏。超时、组内单站异常、站点组整体异常也都记日志，且不会让整轮查缺崩掉。

#### 与刮削层的关系

厂牌官网爬虫的 `_generate_search_url` 是「按番号搜详情页」，与演员名搜索是两回事，**本轮未改刮削层**；
上表的 URL 模板（S1 系 `{base}/search/list?keyword=`、MGStage `cSearch.php?search_word=`（兜底 `…&actor[]=`）、
Faleno `wp-json/wp/v2/works?search=`）可直接复用，后续要在刮削层支持关键字检索时直接用。

### UI 生成流程（MDCx.ui → MDCx.py）

`mdcx/views/MDCx.py` 和 `mdcx/views/posterCutTool.py` 是 Qt Designer 生成的 Python 代码，**禁止手动编辑**。修改 UI 文案/布局后必须立即执行：

```bash
pyuic6 mdcx/views/MDCx.ui -o mdcx/views/MDCx.py
pyuic6 mdcx/views/posterCutTool.ui -o mdcx/views/posterCutTool.py
python scripts/fix_qt_enums.py mdcx/views/MDCx.py mdcx/views/posterCutTool.py
```

最后一步 `fix_qt_enums.py` 修复 PyQt6 6.11+ 的枚举兼容性（旧 pyuic6 生成 flat enums 会在新 PyQt6 上报 AttributeError）。

**注意**：只改 `.ui` 文件不重新生成 `.py` 会导致界面看起来完全没变——这是最常见的 UI 修改踩坑。

**生成到临时文件、比对后再替换（2026-11-16 定规）**：本机 pyuic6 生成的代码与入库版本会差一两行无关内容（生成器版本不同带来的路径写法等）。直接覆盖会把这些无关差异一起带进 diff。正确做法是先生成到临时文件、格式化后比对，确认只多出本次改动再替换，并手工还原生成器带来的无关差异：

```bash
pyuic6 mdcx/views/MDCx.ui -o /tmp/MDCx.py   # 生成到临时文件
ruff format /tmp/MDCx.py                     # 与入库版本同样式
diff /tmp/MDCx.py mdcx/views/MDCx.py         # 确认只多出本次改动
```

### 站点分组常量（config/models.py）

删除或重命名官网站点后，以下常量必须同步更新，否则 Official·uncensored / Official·pixelated 分组行显示 0 站：

| 常量 | 内容 | 使用场景 |
|------|------|----------|
| `OFFICIAL_CENSORED_SITES` | 33 家有码官网**网页版**（无 JSON 站） | `OFFICIAL_CENSORED_GROUP_SITES` 的网页部分 |
| `OFFICIAL_CENSORED_JSON_SITES` | `Official·MyWife_JSON`（唯一有码官网 JSON 版） | 与网页版合成展示组 |
| `OFFICIAL_CENSORED_GROUP_SITES` | = `CENSORED_JSON_SITES + CENSORED_SITES`（34 站） | **指定网站 `Official` 聚合展开、字段优先级、官方网站源候选区**；网络检测页同名分组行**不用**它 |
| `OFFICIAL_UNCENSORED_SITES` | 无码官网网页版（已删 → **空 tuple**） | 仅兼容 |
| `OFFICIAL_UNCENSORED_JSON_SITES` | TENMUSUME / CARIBBEANCOM / HEYZO / PACOPACOMAMA 共 4 个 | **实际使用** |
| `OFFICIAL_UNCENSORED_GROUP_SITES` | = `UNCENSORED_SITES + UNCENSORED_JSON_SITES`（4 站） | Official·uncensored 分组成员 |

**四个下拉分组的成员选择**（`_net_filter_group_members()`，`init.py`）：

| 分组 | 成员常量 | 按钮通道 |
|------|----------|----------|
| Official·HTML | `html_all_members()`（动态，全部网页） | 保存HTML + 浏览器 |
| Official·JSON | `json_group_members()`（动态，JSON_VIEW_SITES A-Z，**24 站**） | 查看JSON + 浏览器 |
| Official·pixelated | **`html_view._html_group_members()[HTML_GROUP_PIXELATED]`（33 网页，不含 MyWife_JSON）** | 保存HTML（批量同源 33 网页） + 浏览器 |
| Official·uncensored | **必须** `OFFICIAL_UNCENSORED_GROUP_SITES`（4 站 JSON） | 查看JSON + 浏览器 |

**关键约束**（2026-11-15 全量核对后定稿，同日二次口径修订）：

- **两个「有码官网」名单刻意不同，别混**：指定网站下拉的 `Official` 聚合用
  `OFFICIAL_CENSORED_GROUP_SITES`（34 站＝33 网页 + `Official·MyWife_JSON`），
  服务于刮削展开/字段优先级；网络检测页的 `Official·pixelated` 分组行只收
  **33 家网页官网**，成员直接复用 `_html_group_members()[HTML_GROUP_PIXELATED]`。
  用户 2026-11-15 要求把 `Official·MyWife_JSON` 从网络检测页该组移除：它独立行右侧是
  「查看JSON」，混在官网组里会与本组的「保存HTML」批量冲突。
  注册表里所有 `Official·` 开头的真实站点必须恰好落进两个**刮削组**之一，
  由 `tests/test_official_group_coverage.py` 双向钉死。
- `Official·MyWife_JSON` 仍**同时**属于 `Official·JSON`（24 站）与刮削层
  `OFFICIAL_CENSORED_GROUP_SITES`（34 站），跨组复用是刻意的：按 JSON 通道检测、
  按官网通道路由。`Official·JSON` 恒等于「全部已注册 `***_JSON` 刮削器」，
  加入 MyWife_JSON 后仍是 24 站，不要重复加。
- 网络检测页分组行成员（33）与「保存HTML」批量成员（33）**必须相同**：
  `init._net_filter_group_members()` 复用 `_html_group_members()`，
  后者从 `OFFICIAL_CENSORED_GROUP_SITES` 里剔除所有 `JSON_VIEW_SITES` 成员，
  于是勾选展开、行标题计数、批量保存三处永远同源，新增有码官网 JSON 版也不会被误当网页站保存。
- `Official·MyWife` 网页版单站行右侧是「保存HTML」+「浏览器」：
  `row_has_html_view()` 用 `include_hidden=True` 全量注册表判断（与该行所在下拉同源），
  因此按钮绘制、`html_view_target()`（链接地址 `https://mywife.cc/teigaku/model/no/2306`）、
  `request_html_save()` / `request_html_browser()` 一起接通；它不是 JSON 站，
  不会与 `Official·MyWife_JSON` 的「查看JSON」通道冲突。`_batch_members()` 同样用全量注册表
  校验成员存在性，避免分组行标题写 33 站却因开关关闭漏存 MyWife。
- Official·uncensored 是**纯 JSON 分组**，不再画保存HTML 按钮——必须在 `row_has_html_view()` / `row_has_html_batch()` / `_html_group_members()` 三处排除它；同时在 `row_has_json_batch()` / `row_has_json_button()` / `request_json_view_all()` / `request_json_browser_all()` 四处加入它

核心文件：

- [init.py](file:///d:/@Data/MDCx/mdcx/controllers/main_window/init.py) `_net_filter_group_members()` — 分组成员
- [html_view.py](file:///d:/@Data/MDCx/mdcx/controllers/main_window/html_view.py) — 保存HTML 按钮行判断
- [json_view.py](file:///d:/@Data/MDCx/mdcx/controllers/main_window/json_view.py) — 查看JSON 按钮行判断 + 批量入口

**下拉排序键**（2026-11-15 用户指定）：

| 下拉 | 排序键 | 说明 |
|------|--------|------|
| 「当前网站」`comboBox_custom_website` | `_net_display_sort_key()` | 按**实际显示名** A-Z |
| 网络检测筛选 `comboBox_net_site_filter` | `_net_display_sort_key()` | 同上；四个分组行仍置顶不参与排序 |
| 「指定网站」/「不走代理」 | `_site_sort_key()` | 按去前缀展示名 A-Z |

5 个官方 JSON 站在前两个下拉里保留 `Official·` 前缀（`_NET_KEEP_OFFICIAL_PREFIX_JSON`）。
若误用 `_site_sort_key()`（内部会去前缀），它们会被打散到 10/C/H/M/P 各段，与整齐排在
O 段的官网网页站混在一起，视觉乱序且看起来像「少了某站」。

**成员来源**：这两个下拉统一用 `_prefix_combo_site_values()` 取站点（已按显示名排好序），
不要用裸的 `get_registered_crawler_site_values()`。它以 `include_hidden=True` 的
全量注册表（70 站）为底，由「显示网页站点」开关决定 `DMM` / `JavDB` /
`Official·MyWife` 三站的显隐：**勾选 70 站 / 未勾选 67 站**，两态都严格 A-Z
（用户 2026-11-15 二次口径，取代上一版「MyWife 无条件显示」）。
其余界面（指定网站、编辑网站候选区、类型名单、网络检测探测项）仍走各自的开关过滤，
不受这份名单影响（下拉可见 ≠ 参与检测，两条口径不要混）。
分组行勾选展开也只覆盖下拉里真实存在的行：关闭态 DMM/JavDB 无行，
故 `Official·HTML` 批量勾选不会把它们凭空选进来。

### 「显示网页站点」/「启用刮削兜底」两个开关（2026-11-15）

用户指定两个开关共同控制 DMM / JavDB / Official·MyWife 三个**网页版**刮削器
（`Website.DMM` / `Website.JAVDB` / `Website.MYWIFE`，即 `Official·MyWife`）。

| 开关 | 关闭时 | 开启时 |
|------|--------|--------|
| `Switch.SHOW_WEB_SITES`（显示网页站点） | 三个网页版从**所有站点选择窗口**消失 | 三个网页版照常显示，排序口径不变 |
| `Switch.ENABLE_WEB_FALLBACK`（启用刮削兜底） | 三对 JSON→网页版**完全不兜底** | JSON 刮不到数据 / 字段不全时由网页版补全，图片候选随之降级下载 |

#### 涉及的常量（mdcx/config/models.py）

| 常量 | 当前值 | 说明 |
|------|--------|------|
| `SHOW_WEB_SITES_ONLY_WEB` | `{DMM, JavDB, MYWIFE}` | 「显示网页站点」关闭时要藏起来的三个网页版 |
| `SHOW_WEB_SITES_JSON_FALLBACK` | `{DMM_JSON: DMM, JavDB_JSON: JAVDB, MYWIFE_JSON: MYWIFE}` | 三对 JSON→网页版配对 |
| `AIO_JSON_WEB_FALLBACK` | = 上面三对 | 兜底配对表（`aio_web_fallbacks` / `actor_sources` 据此追加网页版） |
| `AIO_JSON_SITES` | = 三对的 JSON 键 | JSON 优先区判定；`file_crawler` 的字段补齐白名单之一 |
| `AIO_WEB_FALLBACK_SITES` | **空**（刻意） | 它会把网页版从网络检测探测项与 `Official·HTML` 组里排除——本轮三站仍要参与，故留空 |
| `AIO_WEB_FALLBACK_HIDDEN_UI_SITES` | **空**（刻意） | UI 隐藏名单改由 `SHOW_WEB_SITES_ONLY_WEB` 单独控制，不牵连其它网页版 |
| `AIO_WEB_TO_JSON_SITE` | **空**（刻意） | 它会把用户显式启用的网页版归一成 JSON 版，与「网页版仍是独立可勾选站点」相反 |

`hidden_web_sites_for_ui(show_web_sites=...)` 是 UI 隐藏的唯一口径：开关关闭返回
`SHOW_WEB_SITES_ONLY_WEB`，开启返回空集。

#### 显隐链路

`_current_hidden_web_sites()`（site_priority_dialog.py）→ `hidden_web_sites_for_ui()`，
三个站点选择窗口都在**名单构建处**过滤，而不是在渲染层过滤：

- 「可用网站：按类型分组」/「启用网站：从左到右优先级递减」→ `_open_site_editor()`
- 字段优先级弹窗顶部「可用网站」面板 + 标题/原标题/简介/原简介等每个字段行 → `_open_priority_editor()`
  （面板与各字段行的允许集合同源于 `type_sites`）
- 候选区分组 `grouped_palette_groups()` 也会剔除隐藏站，避免被分组名单重新带出来

过滤只减不增：勾选态名单与改动前逐项同序（`_sort_sites_for_priority()` 口径不变）。

**连带效应**（改配置时注意）：

- `_parse_sites()` 是所有站点名单解析的统一入口，它会剔除 `_current_hidden_web_sites()`
  里的站点。因此「显示网页站点」关闭时，设置页行输入框、编辑网站弹窗、字段优先级弹窗
  拿到的名单都不含这三个网页版。
- `_refresh_site_priority_line_edits()`（`init.py`）在保存末尾把过滤后的名单写回
  `manager.config.website_*`——即「隐藏即视为未启用」，配置里也会掉这三站；
  重新勾选开关时 `_augment()` 会按 `AIO_JSON_WEB_FALLBACK` 把网页版自动补回
  （`DMM_JSON→DMM`、`JavDB_JSON→JavDB`、`MYWIFE_JSON→Official·MyWife`），不会真的丢失。
- 用户 2026-11-23 起取消未授权锁定：刮削网站设置未授权也允许修改，`save_config.py`
  不再抽 `_restore_website_snapshot()` 还原，本区照常落盘；这段写回不再被授权锁还原覆盖。

#### 兜底链路

`web_fallback_for(json_site, switch_on=...)` 是受开关门控的唯一入口：开关关闭返回 `None`，
开关开启返回 `SHOW_WEB_SITES_JSON_FALLBACK` 里的网页版（LibreDMM 等其它配对不在此表内，
调用方直接查 `JSON_TO_WEB_SITE`，行为不变）。

接入点：

- `file_crawler._call_specific_crawler()` —— JSON 无数据时的**整站回退**
- `file_crawler._supplement_missing_fields()` 链路 —— JSON 有数据但缺字段时的**字段补齐**
  （封面/海报/剧照随之进入图片候选，由 `web.py` 依次降级下载）
- `file_crawler.aio_web_fallbacks(sites, enable=...)` —— 完整 / 速度优先路径把网页版追加到末尾
- `actor_sources._order_aio_sources()` —— 演员番号检查的 JSON→网页版链路

### 站点优先级排序规则

排序入口：`mdcx/controllers/main_window/site_priority_dialog.py` → `_sort_sites_for_priority()`

| 刮削类型 | 排序规则 |
|----------|----------|
| OFFICIAL（官方网站） | 全部站点 A-Z |
| OUMEI（欧美番号） | 全部站点 A-Z |
| YOUMA / WUMA / FC2 / DUANJU / GUOCHAN / OUMEI / DONGMAN | 全组站点 A-Z |

JSON 刮削器判断条件：站点 value 以 `_JSON` 结尾 **或** 在 `_ALL_JSON_SITES` 集合（26 家）里。

应用位置：编辑网站对话框（`_open_site_editor`）、字段优先级对话框（`_open_priority_editor`）的 `selected_sites` / `all_sites` / `type_sites` / 每字段 `site_prority`。

### 配置版本

| 文件 | 说明 |
|------|------|
| `mdcx/config/v2.py` | Legacy INI 格式读取器（含 `ConfigV1` dataclass + `load_v1()`） |
| `mdcx/config/models.py` | Pydantic `Config` 模型，`config_version` 默认值 = 2 |
| `mdcx/config/migrations.py` | `CURRENT_CONFIG_VERSION = 2`，迁移入口 |
| `mdcx/consts.py` | `LOCAL_VERSION`（数值日期 YYYYMMDD，每发版 bump）、`VERSION_NAME`（展示名） |

跨文件引用 `mdcx.config.v1.*` 已全部改为 `mdcx.config.v2.*`，类名 `ConfigV1` / 函数名 `load_v1` 保留。

### 高级页 6 按钮布局（绝对定位）

6 枚功能按钮（网站列表 / 生成授权 / 生成私钥 / 设备编号 / 导入账单 / 路由列表）全部用绝对定位锚在 `gridLayoutWidget_20` 的 row 10~15 锚点中线，纵向间距由 `_even_button_centers(host)` 做 6 点等差数列，浮点 step = 35.2px，取整后 5 段 gap 为 [35, 35, 36, 35, 35]。各 `_sync_advanced_page_*_button` 方法按按钮对应的 row index 取 `centers[i]`。

| 按钮 | row index | 锚点控件 |
|------|-----------|----------|
| 网站列表 | 0 | `checkBox_hide_dock_icon` |
| 生成授权 | 1 | `checkBox_hide_window_title` |
| 生成私钥 | 2 | `checkBox_dialog_qt` |
| 设备编号 | 3 | `comboBox_ui_scale` |
| 导入账单 | 4 | `checkBox_hide_nfo_nav` |
| 路由列表 | 5 | `checkBox_show_web_sites` |

所有按钮左缘锚 `checkBox_show_data_log` 的 x（同一条竖线）。

### 跨分支 import 规范

- 同分支内部可以自由 import
- 配对刮削器（JSON ↔ 网页）**禁止**跨分支 import，各自实现 `build_view_payload`
- 共享基类 / 工具模块（`AIO_JSON_WEB_FALLBACK`、`models.py`、`consts.py`）允许跨分支引用

### 有码番号图片下载架构（2026-11-15 / 2026-11-20 改序）

#### 核心策略

有码番号（YOUMA / OFFICIAL 类型）的 poster / thumb 采用「优先档按来源选优 → 按序下载成功即停 → 全部失败才降级」：

1. **优先档**（group 0~4）：Amazon → DMM 站 → DMM CDN 直构 → 官方网站（番号对应官网 + 配对 JSON 版）→ MGStage 官方直构
2. **其他档**（group 5）：AVMOO_JSON, AVSOX_JSON, JavDB, JavBus, JavLibrary, Madou.club, Lulubar, Xcity 等综合站，保留在队尾

**逻辑流程**：
- 刮削阶段：`file_crawler.py` 的 `_run_scrape_type` 正常收集**所有站点**的 poster_list / thumb_list（不做静态过滤）
- 类型门禁：`amazon_images_allowed()` 对非「有码番号 / 官方网站」的结果剔除 Amazon 候选（见 §3.5）
- 选优阶段：`_rank_image_indices()` 对全部候选按 **来源档优先 → 尺寸更大** 排序；其他站点档排最后，组内仍按尺寸选优
- 下载阶段：按序尝试，第一个下载成功即返回——优先档拿到封面图/缩略图后不再下载其他网站；优先档全部下载失败才轮到 group 5
- `wuma` 只保留官网(3) + 其他(5) 两档；`ordered`（其它类型）不按来源重排

> 2026-11-20 取代 11-12 口径：原先 `_prune_priority_only()` / `_prune_poster_priority_only()` 在排序阶段就把 group 5 候选删掉，优先档全部下载失败时只能靠 `fallback_fetch` 按需补刮；现在保留队尾候选，降级直接可用，两个裁剪函数已删除。

#### 档位定义（`image_source_group`，返回 0~5）

| Group | 来源 | 识别方式 |
|-------|------|----------|
| 0 | Amazon | source 含 `amazon` 或 URL 含 `media-amazon` |
| 1 | DMM 站 | source ∈ DMM 来源集 或 URL 含 `dmm.co.jp` |
| 2 | DMM CDN 直构图 | URL 含 `awsimgsrc` 或 source 为 `dmm_direct/dmm_fallback/dmm_cdn` |
| 3 | 官方网站 | source ∈ `official_sources`（番号对应的官网 + 其 JSON 版） |
| 4 | MGStage | source 或 URL 含 `mgstage` |
| 5 | 其他站点 | 以上均不匹配（含其它官网，见 `_official_image_sources`） |

#### 关键函数位置

| 函数 | 文件 | 职责 |
|------|------|------|
| `image_source_group(source, url, official_sources)` | `core/web.py` | 单条候选 → 0~5 档位 |
| `image_source_plan(result)` | `core/web.py` | 返回 `"youma"` / `"wuma"` / `"ordered"` / `""` |
| `amazon_images_allowed(result)` | `core/web.py` | 是否允许该结果走 Amazon 图片链路 |
| `_drop_amazon_cover_candidates` / `_drop_amazon_poster_candidates` | `core/web.py` | 非允许类型剔除 Amazon 候选（尺寸探测前） |
| `_order_cover_candidates(result, covers, ctx)` | `core/web.py` | Thumb 完整排序列表（含队尾降级候选） |
| `_order_poster_candidates(result, candidates, ctx)` | `core/web.py` | Poster 完整排序列表 |
| `_rank_image_indices(sources, urls, plan, ctx)` | `core/web.py` | 按档 + 尺寸选优排序 |

#### Amazon 封面来源

Amazon 不是常规爬虫，封面由下载层通过条码匹配额外获取：`_get_big_poster()` 在构建候选列表时通过 `extra_candidates` 传入，source 为 `"Amazon"`，在 `image_source_group` 中被识别为 group 0（优先档首位）。非有码/官方网站类型不再调用 `_get_big_poster()` 的搜索分支，已有 Amazon 候选也在构建/定序前剔除。

#### DMM / DMM CDN 图片门禁（2026-11-21）

`amazon_images_allowed()` 与 `dmm_images_allowed()` 共用 `_result_looks_like_other_type()`：自动判断末尾把无特征前缀番号默认归为 YOUMA，欧美站点兜底拿到的结果会带错误类型，故用纯无码/国产马赛克与主字段来源（「其它类型专属站点」= `TYPE_DEFAULT_SITES` 其它组减有码/官网组）复核。两条门禁共用复核但允许类型略有不同：日亚是 `YOUMA`/`OFFICIAL`（另排除里番/动漫等马赛克），DMM 是 `YOUMA`/`DONGMAN`/`OFFICIAL`（官方网站档 2026-11-21 当日追加，两边都放行）。

`_is_dmm_image_candidate()` 复用 `image_source_group` 的 group 1（DMM 站 / `dmm.co.jp` / `pics.dmm.co.jp`）与 group 2（`awsimgsrc` / `dmm_direct` / `dmm_fallback` / `dmm_cdn`）。三个入口在尺寸探测与下载前过滤：Thumb 走 `_order_cover_candidates()`，Poster 走 `_build_poster_candidates()` + `_order_poster_candidates()`，ExtraFanart 走 `extrafanart_download()`（主候选与 `fallback_fetch` 补刮后的两组都过滤，按来源/URL 逐条剔除）。此外 `_direct_image_candidates()`、`_build_dmm_poster_candidates()` 不再为非允许类型生成 CDN 直构候选，thumb 的 `find_valid_dmm_cover()` 兜底也加守卫。爬虫层 `upgrade_dmm_cover()` 产生的 awsimgsrc URL 仍在下载层统一拦截，无需逐站改。MGStage（group 4）与 Amazon 校验用的 DMM 内存参考图不在门禁范围内。

#### extrafanart 不参与来源档排序

extrafanart 从所有站点下载，不经过上述优先档定序/裁剪逻辑；但仍按类型门禁过滤 Amazon 与 DMM / DMM CDN 图源（见上一节），过滤后的候选才进入 `download_extrafanart_task()`。

#### 未来拆分方向

当前定序函数直接写在 `core/web.py` 中。按用户要求，理想架构应将以下职责拆分成独立函数放独立模块（如 `core/image_source.py`）：

1. **Amazon 封面获取函数**：通过条码匹配 Amazon 页面，提取 largest 尺寸封面 URL
2. **DMM 封面候选构建函数**：`_build_dmm_poster_candidates()` + `_sized_poster_candidates()`
3. **官方网站封面候选函数**：从 result.poster + result.poster_list 提取 official_sources 范围内的候选
4. **其他站点封面候选函数**：AVMOO_JSON, JavDB 等综合站
5. **优先档/降级定序函数**：`_order_cover_candidates()` / `_order_poster_candidates()` + `_rank_image_indices()`（原 `_prune_*_priority_only()` 已于 2026-11-20 删除）
6. **尺寸校验函数**：`image.py` 中 `_replace_if_poster_bigger()` + `web.py` 中 `_download_image` 尺寸探测
7. **最终选优函数**：`_rank_image_indices()` 按档 + 尺寸综合排序

### 排查结论与历史状态归档（原 `docs/MEMORY.md` 一次性条目，2026-11-18 移入）

> 以下为某次排查/调研的事实与历史状态，不是「以后每次都该怎么做」的规则；
> 对应改动见 `docs/Changelog.md`，长期规则仍只写 `docs/MEMORY.md`。

- subagent 复盘（2026-11）：宣称 22 项中 11 项编造/夸大；要求先列「已排除假设 + 理由」再逐条独立复现。
- 误判家族（2026-11）：「未命中/空结果」是业务常态，不得当通道故障；空壳 200、哨兵默认值、多节点投票都曾造成误判。
- 2026-11 时点注册爬虫 86 个；数字开头模块名（7mmtv.py）用 importlib 动态导入。
- 【已废止】JavBus 四条线路轮换：2026-11-17 已删除全部回退/镜像，只保留 https://www.javbus.com/。
- Hbox 门壳（2026-11-08）：无 Cookie 回 302 到 /age_check，约 4KB 空壳页不是作品数据；首轮即定论，别重复打节点。
- JavDB 预告片（2026-11-09 线上 JS 实锤）：新版详情页 <video> 的登录态由 preview_url 接口决定。
- 2026-11-14 里程碑：10Musume/1Pondo 等 7 对官网网页版与 JSON 爬虫彻底解耦；网页版改为界面隐藏的 JSON 兜底。
- 【历史状态】2026-11 待办：load_config 填表位置、empty keys 补全等三项尚未落地，别当成已修。
- 【历史状态】2026-10-19 诊断：load_config ↔ pushButton 互调型递归需重入保护，当时修复未落地。
- R18.dev 调研（2026-11-16 Edge 实测）：没有「演员名 → actress id」搜索入口，按番号直连详情；不进查缺 fetcher。
- 【已过时】2026-10-24 曾记录本机无 uv；当前仓库已用 .venv + uv 标准工具链，门禁以 scripts/check.py 为准。


## 演员名查号站点拆分（2026-11-23）

`mdcx/tools/actor_sources.py` 原为 4500+ 行单体，现拆成 `mdcx/tools/actor_search/`：

| 层 | 文件 | 职责 |
| --- | --- | --- |
| 共享层 | `common.py` | 数据结构、HTTP/限速、解析、ContextVar、执行引擎、站点编排 |
| 站点实现 | `fetch_*.py` / `official_*.py` | 每站一个 fetcher，只 `from . import common as _as` |
| 组合根 | `registry.py` | 静态登记 70 站的 `SITE_FETCHERS` / `_FC2` / `_WUMA` |
| 兼容门面 | `actor_sources.py` | 只做聚合，不含实现 |

依赖单向：`common ← fetch_* ← registry ← actor_sources`；站点模块不得反向 import 门面。
门面通过 `sys.modules[__name__] = common` 与共享层**共用同一模块对象**，因此历史的
`monkeypatch.setattr(actor_sources, ...)` 与 `actor_sources._fetch_xxx` 直调语义不变；
站点之间也经该命名空间互调（如 Jav321 借 JavDB 取代表作），所以新增 fetcher 必须
同时写进 `registry._REGISTERED_FETCHERS`。

三条硬约束（都是本次审查修掉的坑）：

- **注册表必须是静态源码**：曾有一版在导入时读临时文件里的函数名清单、再用
  `git show HEAD:...` + `exec` 拼出三张表，换机器、清理临时目录、提交后都会失效，
  还会执行过期代码。禁止任何形式的运行时自举。
- **站点层代码不得写入公共层**：`common.py` 只放真正公共的基础设施（数据结构、
  HTTP/限速、解析、ContextVar、执行引擎、站点编排）；任何属于单站的 fetcher、
  `*_page_meta`、站点 DOM/JSON 解析、站点专属 HTTP 头等逻辑必须写在对应的
  `fetch_*.py` / `crawlers/*.py` 站点模块里，common 只通过薄壳（shim）委托调用，
  保持历史 `actor_sources.xxx` / `monkeypatch` 语义不变。新增站点功能先落站点模块，
  再在 common 留一行委托，禁止把站点实现直接堆进 common。
- **站点模块不得写共享命名空间属性**：拆分时把函数内局部变量 `html` 机械改成
  `_as.html`，会覆盖共享层的标准库 `html` 模块（`_strip_title` 依赖 `html.unescape`），
  并发取详情页时还会串页。HTTP 响应一律用函数内局部变量。
- **外部响应先校验结构再用**：JSON 接口的 `data` / `items` / `title` 等字段可能被
  改版成 list/str，`int(total_count)` 也可能抛；逐层 `isinstance` 后再取，
  并发详情页用 `gather(..., return_exceptions=True)`，单条失败不拖垮整批。

新增站点步骤：① 在 `fetch_<site>.py` 实现；② 在 `registry.py` import、加入
`_REGISTERED_FETCHERS`、登记进 `SITE_FETCHERS`（FC2/无码变体按需覆盖）；
③ 补测试（`tests/test_two_files_split.py` 的结构哨兵会检查登记完整性）。
番号刮削爬虫在 `mdcx/crawlers/`，与查号链路相互独立；部分站点复用通用爬虫或
JSON 源，不必强求「一站一个 crawler 文件」。


## 拆分审查纪律检查清单（2026-11-23 确立，强制）

> 权威条款与理由见 `docs/MEMORY.md` §「拆包与稳定性纪律」；本节是**提交前逐条打勾**的
> 执行清单，由本次拆分审查实际暴露的 12 类问题反推而成。凡涉及模块拆分、代码搬迁、
> 兼容门面改造或新增站点，未逐条确认不得提交。

- [ ] **依赖单向**：共享层 ← 每站实现 ← 组合根 ← 兼容门面；子模块不 import 门面，包 `__init__.py` 不预加载组合根。
- [ ] **零运行时自举**：注册表是静态源码；源码中无 `exec(`、临时文件读取、`git show` / `subprocess`、`import_module` 扫目录。
- [ ] **门面共用命名空间**：`sys.modules[__name__] = impl`，不用 `globals().update()` 造属性副本；`TYPE_CHECKING` 中 re-export，mypy 必须 0 错。
- [ ] **动态符号显式登记**：组合根 `_REGISTERED_FETCHERS` 逐项列全，共享层 `TYPE_CHECKING` 声明互调函数；不靠 `globals()` 自动收集。
- [ ] **新增站点三处同步**：实现文件 + 组合根 import/登记 + 测试；结构哨兵会校验登记完整性。
- [ ] **搬迁等价核验**：规范化 AST 逐函数、逐常量对比原实现，差异清单逐条解释（本次 44 个搬移函数 + 161 个共享层符号，差异仅包层级 `..`→`...`、注册表静态化、一处集合推导式）。
- [ ] **局部变量不升格**：HTTP 响应等中间值一律函数内局部变量，禁止 `_as.html = ...` 之类共享命名空间写入。
- [ ] **外部响应先验后用**：`data` / `items` / `title` 逐层 `isinstance`，`int()` 兜 `TypeError` / `ValueError`。
- [ ] **并发与翻页兜底**：`gather(..., return_exceptions=True)` 逐项过滤；翻页同时受 `_out_of_time()` 与页数上限约束。
- [ ] **测试打公共入口**：monkeypatch 只用兼容门面，不依赖内部模块路径；哨兵基于 `__file__` 绝对路径且断言有实质内容。
- [ ] **文档与架构同步**：不写「每站两个文件、互不影响」这类与分层不符的断言；新增站点步骤必须写清组合根登记。
- [ ] **门禁与回归基线**：`scripts/check.py` 全绿（ruff format/check、mypy、线程安全）+ 受影响测试集全通过；全量用 `-n 4` xdist 取结果，Qt 相关既有失败须隔离复现后判定，不得误判为回归。


## TheJavDB_JSON 与 JavDB / JavDB_JSON 完全解耦（2026-12-06）

### 站点身份：三站完全不同，互不引用、互不影响（用户 2026-12-06 定规）

* **TheJavDB_JSON 的站点地址是 `https://thejavdb.net/`**（API 走它自己的免 CF 子域
  `api.thejavdb.net`）；**JavDB / JavDB_JSON 的地址是 `https://javdb582.com/`**。
  三站是完全不同的网站、完全不同的刮削器、演员取号也完全不同——**代码不得混在一起，
  不得相互引用，彼此相互独立、互不影响**（2026-12-06 用户定规）。
* TheJavDB / TheJavDB_JSON 同属 thejavdb.net（网页版抓静态 HTML field 栏，JSON 版
  走免 CF 接口）；它们与 JavDB 族（JavDB、JavDB_JSON）没有任何关系。

### TheJavDB_JSON 退出演员工具的技术事实（2026-12-06 逐项探测）

* **网页**：thejavdb.net 全站是 React SPA + Cloudflare 托管挑战，curl_cffi
  （chrome124 / safari17_0）抓主页、搜索页、演员页一律 403 `Just a moment...`，
  静态抓取路线不存在。
* **API**：`api.thejavdb.net` 免 CF 的真实端点只有单番号详情
  `GET /v1/movies/{番号}`（未收录回 `{"error": "Movie not found."}`）；
  `/v1/actors*`、`/v1/search*`、`/v1/actresses*`、`/v1/movies?actress=…` 全部被
  CF 挑战/防火墙规则 1020 拦截；`/v1/movies/search` 只是路由匹配到
  `{universal_id}="search"` 的详情 404，不是搜索端点；`/openapi.json`、`/docs`、
  `/v2/*`、`/v3/*` 均 404（`/v1/` 根路径已废弃）。详情 JSON 的 `actresses`
  只是名字列表，不带演员 ID。
* **官方资料**：thejavdb 官方的 `thejavdb-api`、`thejavdb/mdcx` 仓库已下架
  （Repository not found）；官方桌面应用 `thejavdb/JavTurbo` 只剩 README 无源码。
  结论：**thejavdb.net 当前没有任何可编程访问的演员/搜索端点**。

### 演员工具拆除（用户确认「移出演员工具」）

* 旧实现的取号链路「借 JavDB 演员页定位并分页拿番号清单 + 逐番号打
  `api.thejavdb.net` 补详情」与用户「互不引用」的定规冲突，且 thejavdb 没有
  独立取号通道，按用户确认**整体移出演员工具**：
  - 删除 `fetch_thejavdb_json.py`；
  - `registry.py` 撤掉 `_fetch_thejavdb_json` 的 import、`SITE_FETCHERS` 映射、
    `_REGISTERED_FETCHERS` 登记；
  - `common.py` 撤掉 `_SELF_MANAGED_BUDGET_SITES` 成员与 `TYPE_CHECKING` 声明
    （演员工具里它按「清单内无 fetcher」走 skipped 日志点名，不静默）；
  - `fetch_javdb_base.py` docstring 从「六站共用」改回「五站共用」。
* **番号刮削通道完全不动**：`TheJavdbApiCrawler`（DmmCrawler 子类，
  `/v1/movies/{番号}` 免 CF 详情）本就不引用 JavDB，继续正常刮削。
* **守卫**：`test_thejavdb_json_fully_decoupled_from_actor_tool` 断言
  THEJAVDB_JSON 不在 `_SITE_FETCHERS` 与 `_SELF_MANAGED_BUDGET_SITES`，谁再接回
  直接红；`test_json_sites_registered_for_missing_check` 同步把 THEJAVDB_JSON 定为
  「未注册 JSON 站」的唯一例外。
* 相关测试 192 例全过，ruff、mypy 通过。
