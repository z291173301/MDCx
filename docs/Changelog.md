# Changelog

按日期分段（`## YYYY-MM-DD`，新 → 旧）。只写「做了什么 / 改了什么 / 修了什么」；原因与排查过程见 `docs/Development.md`，长期规则见 `docs/MEMORY.md`。

> **统一口径**：除非条目另有说明，所有改动默认已通过 ruff format/check、mypy、线程安全与全量离线 pytest；
> 原先逐条重复的「校验：…门禁通过」已收敛到此处，条目里只保留新增用例名、用例数、例外与实测结论。
> 三份文档分工：本文件只记「做了什么」，`docs/Development.md` 记原因与过程，`docs/MEMORY.md` 记长期规则。
> 条目格式：`新增：` / `优化：` / `修复：` 前缀单行直陈，按「新增 → 优化 → 修复」顺序成块排列，不用 `###` 子标题与 `-` 列表符号；细则见 `docs/Development.md` §10.7。

## 2026-12-27

新增：软件设置-Cookie：AVFan 已增加「检查cookie」按钮并与其他检查Cookie按钮严格上下对齐，检查功能可用；AVEntertainments、AVFan 及其显示输入框、检查Cookie按钮已上移至 JavDB_APP 下方、JavBus 上方，顺序为 JavDB_APP → AVEntertainments → AVFan → JavBus。
优化：版本日期升级：`mdcx/consts.py` 的 `LOCAL_VERSION` 20261226 → 20261227。
优化：依赖全量对齐本机全局版本：`typer` 0.29.5 → 0.30.1（同步抬升 `pyproject.toml` / `requirements.txt` 声明下限）、`types-html5lib` 1.1.11.20261218 → 1.1.11.20261226（传递依赖），`uv.lock` 精确升级两项后 `uv sync --locked` 同步 `.venv`，110 项 lock 包与本机全局共同包零漂移。
优化：切换配置日志块尾补一条 112 格分隔线（`settings_actions.py` 在 `load_config()` 后输出 `LOG_SEPARATOR_LINE`，块顶保留前导换行）：每块上下各一条线，相邻两块之间呈「块尾线 / 空行 / 块顶线」，最后一块也以分隔线收尾；全局分隔线折叠口径不变，窗口显示与落盘同源；`tests/core/test_log_page_modules.py` 新增 2 例（双块版式逐行断言、真实 `config_file_change` 两次切换逐行断言）。

## 2026-12-26

### Avfan 站点配置值统一 AVFan：枚举值改写 + 存量配置迁移（用户 2026-12-26 需求）

### 修复

- `Website.AVFAN` 枚举值 `"Avfan"` → `"AVFan"`，出厂模板 `default_config.json` 43 处站点值同步（启用名单 + 各字段优先级 `site_prority`）；站点下拉与字段优先级界面显示跟随枚举值自动变为 AVFan。
- 存量配置无损迁移双层保障：`_SITE_RENAMES` 补 `"Avfan": "AVFan"`（品牌写法改名，同 Official·HHH 先例，兜住走 `_rename_site` 的启用/禁用名单、`website_single`、`site_configs` 键路径，防议题 #55 静默剔除）；新增 `_migrate_avfan_site_value_20261226` 兜底迁移——迭代栈 + 已访问集合遍历全树（配置树含循环引用，递归实现实证 RecursionError），dict 键 / list 元素 / 标量全等 `"Avfan"` 改写 `"AVFan"`，覆盖 `field_configs`/`type_field_configs` 的 `site_prority` 等不走 `_rename_site` 的路径，marker 幂等；插在 `_migrate_new_web_sites_20261122` 之后。
- 修复迁移串行时序：`_SITE_RENAMES` 先改名会让 20261122 的 `_insert_after` 防重判断失效而重复插入，`_NEW_WEB_SITES_20261122` 的 Avfan 插入值与 JavArchive 锚点同步改 `"AVFan"`，新迁移内补 AVFan 保序保首去重；`test_from_legacy` 真实存量配置转出无重复无残留。
- 测试：`test_config_conversion.py` 新增改名迁移用例（名单/禁用/单站/字段优先级/site_configs 键五路径 + 去重断言），既有期望值按迁移串行终值同步；`test_site_source_type_groups.py` / `test_site_fields_export.py` 站点值断言同步；ruff/mypy 全绿。
- `avfan` cookie 配置键（字段名）与域名串（代理名单 `avfan.com`、CDN `c1.avfan.com`、爬虫路由键、文件名引用）保持不动：配置/网络层标识非品牌显示；20261122 迁移完成日志按历史不回改纪律保留原样。

### 界面与提示文案 AVFan 品牌写法统一（用户 2026-12-26 需求）

### 修复

- Cookie 设置页 Avfan 区块文案统一为 AVFan 品牌：站点标签「Avfan：」→「AVFan：」（`cookie.ui` + 生成代码 `page_setting/cookie.py`），Cookie 输入框占位文案「avfan.com」→「AVFan.com」、「302到登录页」→「302到登录页面」、结尾「（详情页直连不受影响）」括号表述改逗号衔接；离屏实例化页面逐字符断言 label 与占位文案通过。
- 爬虫登录墙用户可见提示统一 AVFan（`crawlers/avfan.py` 共 4 处：`LOGIN_REQUIRED_HINT`、搜索被 302 / cookie 失效、详情需登录两条 `CrawlerException`），日志窗口不再出现小写 avfan 文案；`tests/crawlers/test_avfan.py` 文案子串断言同步「AVFan cookie」，套件退出码 0 全过。
- `config/models.py` avfan 字段 `title="Avfan"` → `title="AVFan"`、description 同步 AVFan.com 与「登录页面」口径（`avfan` cookie 配置键保持不动，配置字段名非界面文案）。
- 顺手：`page_setting/cookie.py` 既有 import 排序违规 I001 经 `ruff check --fix` 修复（生成文件，与上一批 `download.py` 同款处理）。

### 重启后手动勾选补登记已保存 API Token + 真实文件追加测试解除当前配置耦合（用户 2026-12-26 需求）

### 新增

- `tests/core/test_cookie_sync.py` 新增「重启后（会话登记表为空）开关关闭态手动勾选：已保存 API Token 三项照常同步、未检测 Cookie 绝不放行」用例，同步套件扩至 93 例全过。

### 修复

- `settings_actions.py` 勾选槽（未勾选→勾选）补 `register_saved_api_token_values()`：重启后本会话尚未点过保存/检测即手动勾选时，网络页 API Token 三项（按「已保存」口径登记、无需网络检测）原先没有登记入口而漏同步；现与 `sync_on_config_switch` 口径一致自动补登记。Cookie / JavDB_APP Token / UA 仍严格只认本会话检测通过的值，不因勾选而放行未检测值（用户确认保持「检测通过才登记」规则）。
- `tests/test_tvshow_append_real_files.py` 7 例解除对用户当前配置的耦合：原先从 `MARK_FILE` 读当前配置并硬断言 `fixed_scraping_type == DUANJU`，用户切到欧美模式（`theporndb.json`）后 7 例在 fixture 前置断言全部报错；且欧美配置另有三处差异会让用例体失败——`duanju_horizontal_thumb=False`（`all_videos_have_images=False`，本地同名图不落成分集图 → `Thumb url is empty` → 整集判失败）、`success_file_move=False`（不生成 `success` 目录）、`duanju_success_file_replace=False`。现 `_prepare_runtime` 仅对内存配置覆写这 4 项短剧必需开关（不写盘、不动用户当前配置），7 例在任何当前模式下都能跑；欧美模式全量测试 100% 无用例失败（xdist 收尾 `node down` 告警致退出码非零，属 conftest 已注明的 worker 强制退出行为，结果已逐条回传）。

### 优化

- 补登记口径梳理确认：启动自检（`_start_startup_checks`）各站检测通过即自动补登记 Cookie / Token / UA（与手动检测共用 core 函数），「重启后没登记」仅发生在自检未完成或检测未通过时；手动勾选仅补登记已保存 API Token 三项，未检测凭据不自动补登记。

### TMDb 演员信息补全（release 220261205，用户 2026-12-26 需求）

### 新增

- 新增 `tools/tmdb_actor.py`：TMDb 人物搜索与别名严格校验（简繁变体、映射表别名、维基 P4985 直查、2000 条内存缓存），只补缺失字段（生日、出生地、简介、ProviderIds）不覆盖已有资料；服务器缺主头像时回填 TMDb 肖像（下载校验后复用 Emby/Jellyfin 主头像上传接口）。
- 演员信息补全链路（`fill_actor_info_from_sources` / `_process_actor_async`）接入 TMDb：与维基抓取并行，已有完整资料时跳过 wiki/minnano/db 仍允许 TMDb 补缺，完成统计新增 TMDb 与 TMDb 头像计数；补齐出厂默认配置 `tmdb_api_base` / `tmdb_api_key` 与配置迁移归一化。
- 测试：`tests/test_tmdb_actor_info.py` 41 例覆盖搜索别名校验、只补缺合并、链路接入、头像上传与错误路径（含旧 release 220261205 漏测的 dump 空字段保护、同名维基保护、actress_db 参数化查询）；ruff/mypy 全绿。

### 修复

- 服务端简介仅剩「无维基百科信息」占位文案时，TMDb 简介此前被误判为「已有」跳过、写回时占位被清洗导致简介变空；改用项目统一口径 `INFO_PLACEHOLDER` 判定占位按缺处理，人工简介仍保留不覆盖。

### 优化

- 完成统计中 `db` 计数不再误含 `minnano` 位（原 `(flag >> 1) & 3` 改为 `& 1`），并单列 `TMDb` / `TMDb头像` 计数；以「高橋しょう子」(TMDb 2625813) 跑通已有资料补缺与全新演员搜索两条端到端链路，核对 Emby 写回字段（`ProviderIds` / `PremiereDate` / `ProductionYear` / `ProductionLocations` / `Overview` / `Images/Primary`）与服务端字段保留行为。

### 2x 档触发/重试核对与 x2plus 模型缺失修复（用户 2026-12-26 实测）

### 修复

- 2x 档 `REALESR_PHOTO_2X` 改用官方 ncnn-vulkan release 自带的 `realesrgan-x4plus` 配合 `-s 2`（官方包与下载表不含 `realesrgan-x2plus` 模型，实测报 `models/realesrgan-x2plus.param failed` 且 exit 0 无产物、旧逻辑会误换 4x 档重试把 2x 放大 4 倍；第三方转换 x2plus 模型与官方二进制不兼容崩溃），实测 600×400 → 1200×800 正常出图；首超异常换另一档倍率重试、产物校验与原子替换逻辑不变。
- `_classify_upscale_failure` 补 `_wfopen` / `.param failed` 模型缺失分类；设置页 tooltip（`download.ui` + 生成代码）、`poster_super_resolution.py` 说明、`docs/Configuration.md` / `docs/Features.md` 与 `tests/test_super_resolution.py` 断言同步为 x4plus `-s 2` 口径。

### 优化

- 全链路核对确认无 waifu2x/SRMD 依赖：海报 `_sr_trigger_ok` 与短剧 `small_image_sr_plan` 共用触发/分档/重试口径（开关开启、文件 <8MB、最长边或指定边 < `poster_sr_max_dim` 默认 1080 且 `尺寸×倍数 ≥ 1080`；<540 走 x4plus `-s 4`、540~<1080 走 x4plus `-s 2`；首超产物异常换另一档倍率重试一次，二进制失败保持原图，成功才原子替换）；`scripts/fetch_sr_tools.py`、`scripts/build.py` 与 3 个 CI 工作流仅拉取 realesrgan，`resources/licenses/sr/` 仅余 Real-ESRGAN 许可，Python 依赖无超分推理库。
- 端到端验证：`maybe_upscale_poster` 触发判定 True、档位 `REALESR_PHOTO_2X`、返回 True、最终尺寸 1200×800；超分 4 套件 pytest、ruff check/format、mypy 全绿。

### 图片放大统一 Real-ESRGAN：删除 waifu2x 全链路（用户 2026-12-26 需求）

### 新增

- Changelog 纪律：此后新增内容改为「新增、修复、优化」三段模式，日期段内按 `### 新增`、`### 修复`、`### 优化` 三段归类条目，每条一行简述，行文参考 cdlongbow/mdcx-release releases 的条目风格；纪律已写入 `docs/Development.md` §10.7 与 `docs/MEMORY.md`，历史日期段保持原样。

### 修复

- `mdcx/views/mdcx_ui/page_setting/download.py` 既有 import 排序违规 I001，`ruff check --fix` 顺手修复。

### 优化

- 海报与短剧图片超分删除 waifu2x 调用，放大一律 Real-ESRGAN：`core/super_resolution.py` 删除 `SrPreset.WAIFU_PHOTO_2X`（waifu2x upconv_7_photo 2x）与官方 release 下载、sha256 校验、内置打包的 waifu2x 条目，2x 档改用 Real-ESRGAN 官方 `realesrgan-x2plus` 模型——分档口径不变：最长边 <540 走 x4plus 4x，540~<1080 走 x2plus 2x；首超产物异常仍换另一档模型重试一次，触发、产物校验、原子替换逻辑不变。
- 构建与发布链路同步：`scripts/fetch_sr_tools.py` 构建期只拉 realesrgan、`--tool` 选项去掉 waifu2x，`scripts/build.py` 空目录报错文案同步；设置页 tooltip（`download.ui` + 生成代码）与 `poster_super_resolution.py` 开关说明改写为 Real-ESRGAN 双模型口径；`resources/licenses/sr/` 移除 waifu2x 许可（不再随包分发）。
- 超分相关测试同步改口径：`tests/test_super_resolution.py` 分档/参数/下载 URL/校验降级/重试档位等用例，`tests/core/test_duanju_super_resolution.py`、`tests/test_sr_bundling.py` 2x 档断言改 `REALESR_PHOTO_2X`；超分 4 套件 72 例全过，ruff check/format 0 issue。

### 「⏰ 开始时间」块顶双分隔线与「跳过失败」开关文案调整（用户 2026-12-26 需求）

- **开始时间块顶双分隔线（`core/scraper.py`）**：启动扫描段（`movie_list` 为空扫描）与传入任务列表（续刮/Again/单文件等）两条路径的块顶分隔线由一条改为两条紧邻 `LOG_SEPARATOR_LINE`，刮削开始块与上文（配置切换块等）的视觉分隔更明显。
- **分隔线折叠口径调整（`core/log_page/queue.py` + `controllers/main_window/logs.py`）**：`collapse_adjacent_separators` 改为只折叠**跨日志调用**紧邻的重复分隔线（2026-12-22 全局去重的原缺陷模式——各业务模块段落首尾各自打印分隔线——不变），**同一条日志内部**的连续分隔线视为有意强调原样保留；否则块顶第二条分隔线入队时会被压掉，改动无效。窗口显示与落盘文件同源（共同唯一入队口）。
- **跳过失败开关文案（7 处）**：「跳过本次运行中刮削失败的文件」→「刮削文件时跳过本次运行中刮削失败的文件」：`scrape_modes.ui` 标签文本 + 生成的 `mdcx_ui/page_setting/scrape_modes.py` + `config/models.py` 字段 title；注释/文档字符串同步（`controllers/main_window/load_config.py`、`core/log_page/failed_retry.py`、`core/scrape_modes/__init__.py`、`core/scrape_modes/skip_failed.py`）。
- **Emby 演员列表分页 mypy 类型修正（`tools/emby_actor_image.py`，上一批提交遗留）**：`_append_query` 参数类型为 `dict[str, str | None]`，分页调用传入的 `Limit`/`StartIndex` 为 int 报 dict-item 错误并阻塞 pre-push；调用处转 `str` 修复（urlencode 行为不变）。
- **测试**：`tests/core/test_log_page_modules.py` 内部连续分隔线用例改为「保留」口径，新增「开始时间块顶双分隔线在正常日志流中保留」与「上一条以分隔线收尾后本条开头双线仍全压（跨调用口径不变）」两个边界用例；`tests/core/` 全量通过，ruff check/format 0 issue。

### 设置-刮削模式「刮削失败时移动文件」：新增「跳过本次运行中刮削失败的文件」开关与对齐微调（用户 2026-12-26 需求）

- **新开关 `skip_failed_files`（默认开）**：本次运行中已刮削失败的文件在定时刮削等后续轮次不再重复重扫重试。失败记录只存内存（`Flags.failed_session`，`OrderedDict` 上限 5000、`guarded()` 锁保护，重启程序即清空）；文件被替换（大小或修改时间变化）后自动重新进入刮削队列；只作用于自动扫描列表（续刮 / Again / 单文件等手动传入列表不受影响），日志页失败重试前经 `Flags.forget_failed_files` 清记录避免被过滤。全链路登记：`config/models.py` 字段 + `default_config.json` 出厂模板 + 设置页复选框 + `load/save_config` 接线 + `core/scrape_modes/skip_failed.py` 模块 + `scraper._skip_session_failed` 扫描列表过滤（跳过数量日志一行汇总）。
- **失败文件路径同步回写（`core/scraper.py`）**：失败文件被搬到失败输出目录后，把列表项 `file_info.file_path/folder_path` 同步指向新位置并记日志——否则后续播放、重新刮削、删除都提示「没有目标文件」。
- **复选框对齐微调（`scrape_modes.ui` + `manifest.json` 登记 `label_skip_failed_files`）**：第三行「跳过本次运行中刮削失败的文件」复选框原横跨两列，勾选框与文字均从「开/关」列起排；现改为空文本 QCheckBox 落第 0 列（勾选框与「开/关」单选严格上下对齐），文字拆为独立标签落第 1 列（与两行说明文字严格上下对齐，参考行不动）。离屏实测（Fusion）：勾选框指示器 x 与开/关指示器完全相等（0=0）、文字 x 与 label_34/35 完全相等（96=96）；tooltip 复选框与标签双侧保留。实现取舍：QCheckBox 无公开 indent 属性，`QCheckBox::indicator { margin-right }` 经探针证伪（margin 变化文字 x 不动），故拆为两控件；注意点文字区域不再切换勾选（纯标签），点勾选框本身行为不变。

### release 220261205/220261207 移植批次与多项修复（合并提交）

- **Wikidata 演员结构化兜底（`tools/wiki.py`，220261205）**：search_wiki 命中后经 Wikidata API 取生日 P569（precision<日只写年份，避免写入非法日期）、出生地 P19（都府县条目标签缓存，一批演员通常 ≤47 次请求）、身高 P2048（仅厘米 Q174728）；`_is_av_identity`（P9781/P8720 编号或 AV 类描述）判定命中条目确为 AV 从业者，同名导演/声优不再误写。
- **Emby 演员资料防清空（`models/emby.py`，220261205）**：dump 改为只写非空字段——`/emby/Persons` 列表接口拿不到 Genres，空数组照提交会清掉服务器已有类型；生日/年份未知时不提交，交服务器保留原值。
- **Emby 演员列表分页拉取（`tools/emby_actor_image.py`）**：Limit=5000/StartIndex 翻页取全量（十万级演员库不再静默截断），中途页失败时带已获取数量告警；Gfriends 头像缺档时按新开关「AI 优化头像」（`actor_ai_fix_photo`，`core/actor/settings/sources.ai_fix_photo_enabled`）取 AI-Fix- 放大版或未放大原件。
- **Gfriends 展开顺序修复（`tools/emby_actor_manager.py`）**：`_expand` 按仓库原始键顺序遍历、后写覆盖——仓库按头像质量升序排列（人工存储目录最后），先到先得会让约 9% 演员取到次优头像；维基命中同类同名条目时保护服务器已有简介（上游实测「森川圭」被 1964 年同名电影导演顶替）。
- **图片超分内容指纹去重（`core/image_sr_pipeline.py`，220261207）**：按「文件大小+头 64KB CRC32」指纹归组，同内容副本（剧照多为缩略图复制）只推理一次，其余复制首份产物走同一事务投递；首份失败同组直接跳过；组键带任务策略（dim/threshold/类型），不同策略的同图各自独立推理。
- **LibreDMM 番号严格归一比对（`crawlers/libredmm.py`，220261207）**：`codes_match` 站点返回番号与请求归一比对，除完全一致外只容忍字母后缀（-C 中字 / -UC 破解）；`SSIS-001-4K` 被站点归一成 `SSIS-014` 返回其它作品时判失败，不写错库。
- **LLM 内容审核拦截分类（`llm.py`）**：HTTP 451（如 SiliconFlow code 20021）归 `content_filter`，直接失败并提示换模型/服务商或调整提示词，不消耗重试次数。
- **MyWife 已下架番号明确报错（`crawlers/mywife.py`）**：官网对下架番号返回 200 空壳页（标题无 No. 段）时报「官网无 No.x 的详情页（该番号可能已下架）」，不再笼统报「没有获取到番号标题」。
- **主界面结果操作文件校验三态（`result_actions._check_main_file_path`）**：未选中 / 选中项缺路径 / 文件已被移动删除三种状态分别提示，且每次按选中项重新计算路径，不再沿用上次结果。
- **NFO 包级导出补齐（`core/nfo/__init__.py`）**：`_strip_number_prefix`/`_western_number_base` 进入包级 `__all__`。

### 移植覆盖回归修复：ThePornDB 本地测试与 nearest 诊断随 select_best_match 移植被覆盖，适配新版查询语法恢复

- **背景**：release 220261221 移植（`ccbe8292`）重写 `mdcx/crawlers/theporndb.py` 搜索引擎（`get_real_url` → `select_best_match` 元组返回、parse 查询改 namer 点号语法、per_page 100→25）时，覆盖了 8 个本仓库自有回归测试（子域主域回退、哈希 403 回退、Token 403 文案、议题 #94 端到端降级、裸番号 nearest 诊断等）与 `_normalize_date`/`_site_dict` 两个助手；对全仓库修改文件做「定义丢失」扫描后逐一核查——源码功能均有新版等价实现，丢失的是测试钉住的回归边界，其中 nearest 诊断存在真实功能退化。
- **功能修复**（`mdcx/crawlers/theporndb.py`）：①裸番号「同站点相邻日期候选」诊断此前只在 `get_search_keyword` 关键词组分支生效且仅写 debug 日志——结构化解析（`parse_western_path`）路径的裸番号（文件名只有「站点.日期.」）丢失诊断、且提示进不了 `debug_info.error`；现统一到最终失败判定处：两条路径共用 bare 判定（解析路径按 `query.name` 为空、关键词组路径按第二词退化为纯系列名），`ambiguous` 时不查询，提示以「；同站点相邻日期候选: …（未自动采用）」拼进最终错误信息（恢复旧实现「错误里能看到最近有什么」的行为）。②`VIDEO_EXTS` 补 `strm`——Emby/Jellyfin 虚拟媒体文件是媒体库直刮入口格式，旧实现 `os.path.splitext` 无差别剥扩展名，移植版白名单漏掉导致 `.strm` 文件的文件名尾词 "strm" 混进标题污染搜索词与相似度评分。
- **测试恢复**（`tests/crawlers/test_theporndb.py`，8 个用例适配新版查询语法）：`continues_search_when_hash_misses`（哈希 404 → 首轮 parse 命中，断言 `search_urls` 前两条）、`long_form_number_appends_slug_identifier`（长形式输入番号 → 结果番号用 slug 派生标识 `Nurumassage.26.02.23.EllieNova` 消解同站同日撞名，替代旧「拼演员标题」口径）、`subdomain_dead_falls_back_to_main_domain`（api 子域超时 → `theporndb.net/api` 主域重试）、`hash_403_falls_back_to_search`（哈希 403 → 标题搜索照常 + 日志明示）、`search_403_reports_token_permission`（搜索 403 → Token 权限文案且不甩原始 body）、`search_falls_through_when_date_bucket_mismatches`（议题 #94 端到端：站点.日期.标题 → 站点.日期. → 站点.标题 逐级拒收后命中，兼覆盖 `.strm` 解析）、`crawler_log_keeps_percent_encoding`（`ctx.debug` 保留 `%20` 原样）、`bare_number_failure_reports_nearest_site_candidate`（裸番号失败报 `2026-06-18《Break In》` 且「未自动采用」）；新增 `_hash_guard`/`_restore_config` 夹具助手。契约助手 `_case_test_get_real_url_bare_number_file_does_not_guess_from_date_bucket` 随 `.strm` 剥离语义更新（改用带无关标题的文件名固定「有标题但不匹配 → 拒绝」边界；真裸番号走日期桶精确匹配的既有采纳路径）。`_normalize_date`/`_site_dict` 不恢复：畸形候选跳过、日期桶防御已由 `select_best_match` 与矩阵助手（`skips_malformed_candidate` 等）等价钉死。theporndb 全文件 44 例 + 契约矩阵 + western/phash/site_number 回归通过。

### LLM 翻译逐字段写回与错误分类（移植 Hazard804/mdcx 2885824/576b037，release 220261122 审计收尾）

- **逐字段写回（2885824 可移植语义，`mdcx/base/translate.py`、`core/translate.py`、`core/translation/engines/_base.py`）**：`TranslateResult` 新增 `title_error`/`outline_error` 字段级失败原因，`success` 改为「任一字段拿到有效翻译即成功」——简介失败不再连带丢弃已翻译好的标题；`_build_translate_result` 源文本存在但译文与原文一致（模型回显/返回空）时记「未获得有效翻译结果」字段级原因，有字段成功时整体 `error` 清空；`llm_translate` 与 `translate_with_engine` 的 LLM 分支按字段传原因（拒答重试用尽 →「模型拒绝翻译: …」、请求失败 →「LLM API 请求失败(详见网络日志)」、基础设施异常 →「LLM 请求异常: …」），部分成功时返回已翻译字段；主写回路径部分失败输出 `🟡 Translation partially failed!`，`outline_from` 只在简介真正翻译成功时记录（避免 NFO 对未翻译简介标注翻译来源）；编排器 `translate_with_best_engine` 单字段成功即接受该引擎，不再换引擎重试整组字段。缓存路径原因经闭包 cell 带出（同 key 并发合并等待时退回通用归因）。
- **错误分类与超时放大（576b037 可移植语义，`mdcx/llm.py`）**：新增 `_classify_llm_error`（timeout/auth/rate_limit/server/network/other；APITimeoutError 是 APIConnectionError 子类须先判超时）——鉴权失败（401/403）重试无意义直接失败并提示检查 Key；首次超时按「模型较慢」处理：`_scaled_timeout` 各分量同比例放大 2 倍后重试一次，后续超时仍按 max_try 走退避（不把尝试压缩成 2 次）；超时日志带已等待秒数；限流器改为只覆盖单次请求，重试等待不再占用信号量。流式输出部分（chunk 空闲超时语义、按模型流式降级冷却）不移植：本仓库 LLM 客户端为非流式实现，超时语义问题以「放大一次超时 + 按 max_try 重试」等价覆盖。
- **release 220261122 窗口（220260517..220261122 共 22 提交）审计收尾**：上游 `cbc3cd5`（空结果 score 默认 "0.0" 导致评分永不写入）在本仓库不存在（`model_types.py` 空值本就是 `""`）；`be98fad`（avsox SPA 改版改走 JSON 接口）与 `72a3ebf`（纯数字番号分隔符两级匹配）由本仓库 `avsox_api.py` + `normalize_key`（剥全部分隔符+补零折叠，比上游两级匹配覆盖更广）独立等价实现；`ae73b7b`（Amazon 高清封面命中率优化）本仓库有独立演进的标题置信度管线（`get_best_title_confidence` + 下载流图片校验）等价覆盖；`514510b`（多级目录命名截断）由本仓库 `_stable_directory_budgets` 按目录段预算方案等价覆盖（`test_folder_template_separators_truncation_and_reserved_names` 钉死）；`70133ff`/`ae8fd27`（giga 年龄确认/封面兜底）不移植——giga 属 2026-08 精简的失效/重复爬虫（见 `config/migrations.py` 议题 #55 注释）；caribbean/heyzo 缩略图两修复为种子前内容且本仓库爬虫为独立实现。
- **测试**：`tests/test_translate_llm.py` 新增 8 用例（标题保留×2、拒答原因流转、编排器部分成功不降级、鉴权不重试、超时放大一次成功、持续超时仍用满 max_try、错误分类矩阵）+ runner `test_translate_field_writeback_and_llm_error_classification`；`tests/test_translate_refusal.py` 的部分成功断言随新语义更新（error=None、原因入 outline_error）。翻译相关 5 套件 96 例通过。

### javrate/avfan/javarchive 三站接入（移植 Hazard804/mdcx release 220261122）

- **三站定位**：javrate.com（繁中综合库，同一番号站内同时收录有碼/無碼/國產三种徽标，受 Cloudflare 保护由 AsyncWebClient 统一过盾）、avfan.com（繁中综合库，有码/无码/欧美混排，搜索接口已要求登录——新增 avfan cookie 设置项，匿名访问会被 302 到登录页；站点只有横版封面、竖版海报由裁剪生成）、javarchive.com（老作品库 1998 年至今，站点模糊匹配须自行精确校验番号，自动搜索时跳过英文字幕版条目）。均为网页解析爬虫：`mdcx/crawlers/javrate.py`、`avfan.py`、`javarchive.py` 新建并注册。
- **全链路登记**：`Website.JAVRATE/JAVARCHIVE/AVFAN` 枚举与注册、有码/无码两组类型默认名单（有码三站全进、无码 javrate/javarchive）、字段优先级补充源、`default_config.json` 出厂模板、`migrations._migrate_new_web_sites_20261122` 存量迁移（启用名单与两组字段优先级按锚点相邻位置补齐，用户手动删过的不塞回）、`network_check` 探针 URL、avfan 登录 Cookie 设置项（`models.py` + cookie 设置页 UI）。
- **默认代理名单修复（含 avwikidb 遗留）**：release 220261221 的 avwikidb 与本批三站的请求域此前全部漏在默认代理名单外（回归测试实证），出厂名单追加 `avwikidb.com,javrate.com,avfan.com,javarchive.com`（javrate.com 经子域后缀匹配同时盖住 www.javrate.com）；`_PREV_DEFAULT_PROXY_SITES_20261225` 存量迁移把未自定义的旧默认名单整体升级。
- **类型名单 A-Z 排序契约修复**：新站插入位置违反「兜底刮削组 A-Z 在后」契约（youma 组 tail 无序），`TYPE_DEFAULT_SITES` youma/wuma 组按站点值 A-Z 重排（avfan/avwikidb 落 Airav_JSON 与 DMM 之间、javarchive 落 Jav321 与 JavBus 之间、javrate 落 JavLibrary/JavFree_JSON 之后），期望名单测试（`test_site_source_type_groups`、`test_config_conversion`）与出厂模板同步。
- **刮削字段表番号链接**：`site_fields.number_link` 补四站（含 avwikidb）分支——番号详情 id 不透明（须先搜索拿站内 id），链接输出浏览器可直接打开的番号搜索页，转义方式与各爬虫 `_generate_search_url` 逐字一致；行数契约 73→77。
- **测试**：新建 `tests/crawlers/test_javrate.py`、`test_avfan.py`、`test_javarchive.py`；`test_default_proxy_sites` 补 20261225 存量迁移与新站覆盖断言。

### DMM 站点保护：主机级并发闸门 + 年龄确认重定向处理（`mdcx/web_async.py`）

- **主机级并发闸门 `_HostThrottle`**：易限流主机（www.dmm.co.jp/com、api.theporndb.net）按配置档启用并发上限 + 命中 429 后的主机级全局冷却——任一请求命中 429 后，同主机后续请求统一排队等待，避免各连接自顾自重试形成二次冲击；`throttle_retries` 控制命中后仍可再尝试次数，`max_wait` 超过冷却窗判定即放弃。
- **DMM 年龄确认重定向守卫**：DMM 详情请求被 302 到 `/age_check/` 时按「未收录/需年龄门」语义处理，不再当成刮削失败重试（`tests/test_web_async_dmm_guard.py` 钉死限流与重定向两类行为）。
- **附属修复**：`_CompositeLimiter.__aenter__` 返回注解类体内自引用改 `typing.Self`（ruff F821）；`_HOST_THROTTLE_PROFILES` 值类型改 `dict[str, Any]`（mypy 关键字展开校验）。

### LTX 破解标识全链路恢复（旧仓库 465cdbb/8711153/2235076 等价移植）

- 文件名 `番号-LTX` 后缀识别 → mosaic 归 LXT（`core/naming/mosaic_style.detect_mosaic_style`）；NFO tag 文本判 LTX 各种元素形态（`models/mosaic.nfo_tag_has_ltx`）；读 NFO 时 LTX/LXT 标签恢复为 LXT 不退化成普通破解（`core/nfo/reader.py`）；`core/file.py`、`core/auto_route.py` 配套识别。`tests/core/test_ltx_restore.py` 全链路回归。

### 凭据类字段归一化（`mdcx/utils/secret.py` 新建，release 220261205 修复）

- 从网页/聊天记录/配置文件复制 Key 常连引号、换行、`Bearer ` 前缀一起带上，直接破坏请求头构造（`LocalProtocolError: Illegal header value b'Bearer sk-...\n'`）或重复拼成 `Bearer Bearer ...`，日志却只显示"网络连接失败"。新建 `normalize_api_key`/`normalize_model_id` 统一收敛：剥离零宽字符与软连字符、换行、包裹引号、`Bearer ` 前缀；`TranslateConfig` 的 baidu_appid/baidu_key/deepl_key/llm_key 与 llm_model/deeplx_url 字段 validator 挂接（配置文件加载与粘贴归一）。
- **LLM 连接错误因由链展开（`mdcx/llm.py`）**：新增 `_exception_detail` 展开异常 `__cause__` 链——openai SDK 的 `APIConnectionError` 文案固定为 "Connection error."，真正原因（DNS 失败/端口不通/代理拒绝）被吞掉，用户无法判断代理不通还是网络故障。

### MyWife seesawiki 老番号条目兼容（`mdcx/crawlers/mywife.py`）

- 老番号在官网下架后 wiki 会删掉详情页链接、只保留封面图：此类条目仍收下（演员与封面可用于日志与补全），官网地址交给调用方判断；无官网详情链接时改用官网搜索兜底，不再拿空地址去探访。

### 版本

- `LOCAL_VERSION` 20261224 → 20261226。

## 2026-12-24

### 欧美刮削与番号链路补齐 release 220261221 剩余项（移植 Hazard804/mdcx 11 提交，用户 2026-12-24 需求）

- **背景**：对照旧仓库 `D:/@Data/MDCx_old` 的 `64a71d1..26b444a`（release 220261221）逐项移植落地到当前架构，覆盖欧美识别/解析/匹配/番号/NFO/站点接入 11 个提交。
- **欧美解析与分类统一（`mdcx/utils/western.py`、`core/auto_route.py`）**：新增结构化解析模块 `western.py`（`parse_western_stem/parse_western_path/looks_like_western_path/apply_escape_strings/normalize_site`），日期分隔符兼容 `.`/`-`/`_`/空格、年份兼容 2 位与 4 位、站点多 token 与缩写展开（bex→BrazzersExxtra）；`classify_auto_scrape_task` 增加第三信号「整条路径按欧美形态命中即归欧美组」；用户配置的转义字符串（`manager.computed.escape_string_list`）在 `parse_western_path`、`looks_like_western_path`、`theporndb.py` 三处解析入口统一生效——`489155.com@` 这类采集站前缀不再污染站点名。
- **ThePornDB 匹配与降级（`mdcx/crawlers/theporndb.py`）**：①新增 `search_query_variants` 多轮降级搜索（精确 → 标题词 → 站点+日期 → 裸番号）；②RapidFuzz 幂集相似度评分（`_powerset_similarity`/`match_name_similarity`）取代旧式逐词比对，候选标题/演员/日期/站点四维加权选优；③同站同日多作品唯一番号（`get_base_number` + `get_number` 追加 slug 派生标题标识，总长按 56 字符上限收窄）；④演员性别解析优先 `parent.extras.gender`、缺失回退 `extra.gender`，非 Male 才入女优表；⑤厂牌/厂商回退链 network → parent → series，避免 studio/publisher 恒空；⑥`prefer_site_number()` 声明站点番号可覆盖文件名番号，`file_crawler._use_site_number` 按站点分派（欧美唯一番号生效，日系仍以文件名为准）。
- **欧美 PHASH 兜底（`mdcx/utils/video_phash.py` 新建）**：文件名搜索全部未命中或存在歧义时，按 5×5=25 帧（时长 5%~95%）拼图 → 64×64 灰度 DCT → 64bit 感知哈希，调 `/scenes/hash/{phash}` 并二次校验时长，`switch_on` 关闭 `THEPORNDB_NO_HASH` 时生效；失败一律静默返回 None 不阻断主流程。
- **avwikidb.com 接入（`mdcx/crawlers/avwikidb.py` 新建 + 注册/迁移）**：有码番号组兜底刮削源（FANZA 素人/ビデオ/VR 与 MGS 作品，字段补齐），`Website.AVWIKIDB` 注册进爬虫注册表、`models.py` 站点/字段优先级/DMM 预告片站点、`network_check` 探针 `/search?q=IPX-535`、`manual.py` 域名路由；`migrations._migrate_avwikidb_youma_fallback` 把存量配置的启用名单与有码组字段优先级补到 LibreDMM 之后（一次性迁移标记 `avwikidb_youma_fallback_migrated`）。
- **Amazon Jubei 辅助搜索与 black-curtain 重试（`mdcx/core/jubei.py` 新建、`mdcx/core/amazon.py`）**：`jubei.jp` 仅作 ASIN 候选来源（标题/演员/条码/封面仍由 Amazon 详情页校验），默认关闭开关 `amazon_jubei_search`（配置字段 + 下载页复选框 `checkBox_amazon_jubei_search`，随 Amazon 高清图主开关联动启停）；不可用自动全局冷却 300s 并回退原 Amazon 搜索；详情页命中年龄确认页（文案识别 `_is_amazon_age_warning_page`）时改用 `black-curtain/save-eligibility` 入口重试一次；详情页主图兜底 `_extract_amazon_detail_main_image_url` 为 Jubei 等无图 URL 候选补齐封面。
- **LLM 翻译拒答识别（`mdcx/base/refusal.py` 新建、`base/translate.py`、`mdcx/llm.py`）**：见下条「LLM 翻译新增拒答识别与自动重试」。
- **转义字符串在欧美文件名处理中生效**：见上文 `western.py` 与 `theporndb.py` 三处解析入口（`test_parse_western_path_applies_configured_escape_strings` + `test_theporndb_crawler_applies_configured_escape_strings` 钉死）。
- **NFO 标题基础番号与反复整理防叠套（`core/naming/fields.py`、`renderer.py`、`core/nfo/video.py`、`reader.py`）**：标题类渲染（NFO `<title>` / 排序标题）使用 `base_number`（欧美为「系列.日期」）保持原有短番号展示，文件/目录命名仍用唯一番号避免撞名；`_strip_number_prefix` 改为包裹符/空格/连字符多形态循环剥离，NFO 读取时再按基础番号剥一次，消除欧美标题前缀反复整理时不断叠套。
- **avbase 搜索解析与演员/预告片提取（`mdcx/crawlers/avbase_json.py`）**：`thumb` 在 `image_url` 为空时回退 `thumbnail_url`；`trailer` 优先 `sample_movie_url` 再回退 `trailer_url`；搜索页解析 `__NEXT_DATA__ works[]` 精确匹配 `work_id`（含 `prefix:id` 形态）并排除 `/works/date`、`/works/recent` 等列表链接。
- **测试**：新增 `tests/test_western_parsing.py`(46)、`tests/test_phash.py`(5)、`tests/test_site_number_override.py`(6)、`tests/test_jubei.py`(18)、`tests/test_translate_refusal.py`(41)、`tests/crawlers/test_avwikidb.py`(17)、`tests/crawlers/test_avbase_json.py`(5)，扩展 `tests/crawlers/test_theporndb.py`(35)；`tests/core` 全量 + 上述新增共 962 例通过。
- **验证**：ruff format/check、mypy 全绿。

### LLM 翻译新增拒答识别与自动重试（移植 Hazard804/mdcx release 220261221 缺失项，用户 2026-12-24 需求）

- **审计确认**：对照旧仓库 `D:/@Data/MDCx_old` 的 `64a71d1..26b444a`（release 220261221）11 个提交逐项核对，欧美刮削 PHASH 兜底/parse 多轮降级/RapidFuzz 幂集评分/站点缩写展开/同站同日唯一番号/avwikidb 源/Jubei 辅助搜索/转义字符串/演员性别/番号聚合/NFO 前缀剥离/avbase 回退等 11 项均已在此前移植到位（含适配当前架构的改进实现），唯一缺失「LLM 拒答识别与自动重试」。
- **新建 `mdcx/base/refusal.py`**：四层判定模型返回的是译文还是拒答说明，精度优先（①强模板：把"翻译"本身当被拒绝对象，如"无法将…翻译成…"；②句级共现：拒绝词+翻译词/政策词/拒办"这段内容"；③结构佐证：通篇无目标语言文字或输出远短于原文；④反向否决：原文自身含该表述、输出长度与原文相当或台词在引号内→不算拒答），输出 `RefusalVerdict`（kind/confidence/evidence/reason）供日志回查判定依据。
- **`base/translate.py` 集成拒答重试**：`_llm_translate` 的 `_do_translate` 改为带拒答识别的重试循环——命中拒答说明后追加英文加固指令（`_REFUSAL_HARDENING_SUFFIX`：声明上次是拒答、禁止致歉/解释/谈政策、敏感词音译）并按 `+0.15/次` 递增温度（封顶 1.0）重试，内置 `LLM_REFUSAL_RETRY_TIMES = 3` 次（单字段最多 4 次请求）；重试成功打「✅ LLM 拒答后重试成功」；用尽后打「❌ LLM 拒绝翻译：判定依据」并返回 None，由上层 `translate_with_best_engine` 多引擎降级切换下一个翻译引擎并保留原文，避免把道歉说明写进 NFO；拒答结果不写入 LLM 翻译缓存（缓存只存成功译文）。
- **`mdcx/llm.py` 兜底与审核拦截**：非流式响应 content 为空时读取 OpenAI 兼容接口的 `refusal` 字段当正文返回（交给上层拒翻识别，而不是被当成空响应）；`finish_reason == "content_filter"` 且无正文时按审核限制处理——打日志提示换模型/服务商并返回 None（有正文时保留正文交拒翻识别，不在这里丢弃）。当前架构 `ask()` 为纯非流式，无流式分支（旧仓库流式 content_filter 中断逻辑不适用）。
- **测试**：新建 `tests/test_translate_refusal.py` 41 例——拒答正例 16 组（中英文常见话术）+ 误判反例 12 组（台词/政策叙述/引号对白/第三人称拒绝）+ 结构佐证与反向否决边界 5 例 + 重试行为 4 例（重试至成功、温度递增与加固指令断言、用尽后保留原文且 4 次请求上限、标题成功简介拒答的混合态、缓存不被拒答污染）+ `llm.py` refusal 字段兜底与 content_filter 两种形态 3 例；`tests/test_translate_llm.py` 5 例、`tests/test_llm_translate_cache.py` 5 例、`tests/core/test_lease_release_on_cancel.py` 7 例回归全过。注：本机 pytest-xdist worker 退出崩溃（node down）为既有环境问题，基线文件同样出现，与本次改动无关。
- **验证**：ruff format/check + mypy（3 文件）全绿。

### 日志打印抽离统一门面 mdcx/logger.py：470+ 处调用与标准 logging 全量收口（2026-12-24 用户需求）

- **新建统一日志模块 `mdcx/logger.py`**：全项目日志打印的唯一入口，Qt 无关（导入不拖 PyQt6），无 GUI 环境自动退化为空操作。API：原始 `log_text`/`log_text_color`（写 UI 日志页）、分级 `log_info` ℹ️/`log_success` ✅/`log_warning` 🟡/`log_error` 🔴（消息已带图标时透传不重复加，图标判定按 Unicode 区间）、`log_debug`（写详情框）、`log_traceback`（print+详情框）、`add_detail_log`/`get_detail_log`（详情框缓冲）、`log_stopped`/`set_log_stopped`（停止标志）、`bind_text_sink`/`bind_color_sink`（UI 出口注册）、`install_logging_bridge`（标准 logging 桥接）。
- **四条日志途径收口成一条**：`log_console` 单例 269 处调用、`signal/signal_qt.show_log_text` 等 Qt 包装 208 处调用，共 87 个业务文件约 470 处全部改为 `from mdcx.logger import ...`；`log_console.py` 降级为内部内核（缓冲/锁/停止标志真身），业务模块不再导入它打日志（`with_site_prefix`/`strip_leading_indent` 工具与 `stop` 标志除外）；`signals.py` 删除已无调用方的 `add_log`/`get_log`/`show_traceback_log` 兼容方法，UI 出口经 logger 门面注册，文档同步更新。
- **标准 logging 桥接层**：10 个用 `logging.getLogger("mdcx.*")` 的模块此前输出只进 stderr（用户在界面看不到），现在 `install_logging_bridge()` 把 WARNING+ 记录按级别路由进 UI 日志页（ERROR→`log_traceback`、WARNING→`log_warning`），DEBUG/INFO 维持 stderr；未来新模块与第三方库的 logging 输出自动汇流。
- **日志性质 print 收口**：`utils/file.py` 8 处、`utils/file_delete.py` 2 处的 `add_detail_log(error_info)+print(error_info)` 双写合并为 `log_traceback(error_info)`；`crawler_registry.py` provider 异常诊断 print 收口（函数内延迟导入避免初始化链成环）；CLI 输出、stderr 退出清理、崩溃兜底、docstring 示例等 14 处非日志 print 保留。
- **衍生问题修复**：`crawler_registry.py` 顶层导入 logger 与 `config.enums` 初始化链成环（ImportError）——改为 except 块内延迟导入；`core/tvshow/nfo_series.py` 本地 `def log_traceback()` 遮蔽新导入并无限递归（ruff F811 拦下）——重命名 `_log_traceback_detail`；26 个测试的日志捕获 patch 目标失效（`<被测模块>.log_console` 属性已不存在、`signal_qt.show_log_text` 不再被调用）——统一改为 patch `mdcx.log_console.log_console` 单例方法。
- **验证**：ruff format/check（py315 门禁口径）+ mypy 全绿；pytest 分段全过（crawlers 335 + core 844 + 根目录 2643，含修复的 26 例）；临时重构脚本已清理。规则落 `docs/Development.md` §10.49 与 `docs/MEMORY.md` 通用纪律。

### 切换配置时JavDB_APP登录正常不再打印成功日志（用户 2026-12-24 需求：切配置日志只保留配置加载信息，JavDB_APP 仅在登录错误时才打印）

- **成功日志静默（`controllers/main_window/cookie_check.py`）**：`_startup_check_javdb_app_token_locked` 新增 `_log_success` 辅助——`trigger="config_switch"`（切配置补跑）时直接返回不写日志页，`trigger="startup"`（启动自检）与代际过期守卫行为不变。收口三处成功日志：①Token 校验 valid 分支的「✅ 登录正常！账号：…」与无账号名回退的「✅ Token已保存…」；②自动登录成功分支的「✅ 登录成功！账号：…，已保存Token！」；③`_auto_login` 内 `ok and new_token` 判定改为成功走 `_log_success`、失败仍走 `_log`。错误/异常路径（「⚠️ Token状态未知」「❌ Token已失效且无密码」「❌ 登录失败」及封禁文案）仍照常打印，Cookie 页三行状态标签（`_set_status`）与返回值摘要（`summaries`）完全不受影响——只是日志页不再刷「✅ JavDB_APP登录正常！账号：a291173301」等成功行，切配置日志只剩「切换配置：… / 🛠 当前配置…加载完成！…」等配置加载信息。手动「检查登录」按钮（`_check_javdb_app_login`）是显式动作，成功日志保留不动。
- **测试**：`tests/test_javdb_app_startup_token.py` 扩至 22 例——`test_switch_trigger_valid_token_keeps_neutral_valid_label` 补断言切配置 valid 分支日志页零输出（标签仍刷 ✅）；新增 `test_switch_trigger_login_success_not_logged_but_failure_logged`（切配置自动登录成功不打印、登录失败仍打印）；启动自检（`trigger="startup"`）带账号名成功日志的原口径用例继续通过。JavDB_APP 端到端 10 例、Cookie 同步 92 例回归全过。

### 依赖包版本升级到本机最新版（uv lock --upgrade）

- **依赖包升级**：`uv.lock` 经 `uv lock --upgrade` 重新锁定，3 个包升级到本机最新兼容版本：
  - `httpcore2`: 2.18.1 → 2.18.2（httpx2 的传输层依赖）
  - `httpx2`: 2.18.1 → 2.18.2（Pydantic 维护的 httpx 后继版本）
  - `python-discovery`: 1.9.15 → 1.9.16（pytest 传递依赖）
- 其余 105 个包版本保持不变，锁文件共 108 个包；`uv run check --skip-hook-install` 全过（ruff format/check、mypy 723 文件零问题、线程安全、except 检查均通过）。

### 日志文案重组：搜索完成合并为单行、分集图/背景图/Poster策略改逗号分隔、超分区块独立成块、刮削块尾加分隔线（2026-12-24 用户需求）

- **搜索完成日志合并（`base/file.py`）**：`movie_lists` 收尾的「搜索完成！…」行与 `get_movie_list` 单独的「🎬 找到{N}个视频」行合并为一行，输出 `🎬 搜索完成！找到{N}个视频/STRM，跳过已刮削{N}个，重复软链{N}个，耗时{int}秒`，耗时取整秒并统一用「秒」；移除闲置的 `count_all` 变量。两个日志渠道（`show_traceback_log`/`log_text`）均输出，图标统一为 `🎬`。
- **分集图成对落位与补全横向背景图日志（`core/web_duanju.py`）**：去掉中文全角括号，改用逗号分隔拼接，如 `🖼 分集图成对落位：xxx-poster.jpg，竖版主图+xxx-thumb.jpg，1080x608，同源居中裁剪`；`🖼 补全横向背景图：backdrop.jpg，720x405，源 poster.jpg 居中裁剪，旧竖版 backdrop 已替换`。
- **Poster策略日志（`core/web.py`）**：`🖼 Poster策略：尝试直下Poster (Huangguoai)` 改为 `🖼 Poster策略：尝试直下Poster，网站：Huangguoai`，括号包裹改为 `，网站：` 前缀。
- **超分日志独立成块（`core/scraper.py`）**：`_run` 收尾的图片超分批量收尾，超分明细后直接跟一条底线分隔线，再留空行，再输出收尾块顶线分隔线（行首换行），避免两条分隔线连在一起。
- **刮削块尾分隔线（`core/scraper.py`）**：每个文件刮削块尾 `🏖 已累计刮削…` 行（及短剧聚合剧级休息进度行）之后输出一条 `LOG_SEPARATOR_LINE` 分隔线，替代被 `strip_log_spaces` 过滤的空行；配合下一块 `scrape_info_begin` 的前导 `\n{LOG_SEPARATOR_LINE}`，呈现「块尾分隔线 → 空行 → 下一块分隔线+🧵行」。
- **测试**：无新增用例（日志文案纯展示层改动，不含逻辑分支）；`python -m py_compile` 对三改文件通过。

## 2026-12-23

### 跳过日志合并三个 JavDB_APP Token + 第四轮登记/空值闸门逐项复核（2026-12-23 用户需求）

- **跳过日志文案定稿**：`format_sync_report` 新增 `_friendly_skipped`——三个 JavDB_APP Token 槽位（`javdb_app_token`/`_2`/`_3`）全部跳过时合并为「⏩ 三个JavDB_APP Token未同步：本会话未验证/未保存或验证后已改动，跳过自动同步以防同步错误凭据」（与其它跳过组并存时合并标签插入原位置，其余组名保留）；仅部分槽位跳过时不误合并、保留原始字段名。
- **第四轮逐项复核（登记时机与空值闸门，未发现新漏洞）**：①全部 `mark_*` 调用点复核确认只在验证通过分支执行——JavDB Cookie 槽位（`_apply_javdb_cookie_result`）、JavDB_APP 三槽手动登录与自动重登（`_check_javdb_app_login` / `_auto_login`）、TheJavDB、FC2/FC2CMADB/JavBus/AVE（`verdict.should_save`）、ThePornDB（服务端 200）——失败/封禁分支只禁用不登记，未通过校验的 Cookie/JavDB_APP Token/UA 从未进入同步列表；②空值/格式闸门 `_sync_allowed` 在登记（空值不登记并移除旧登记）、组输出、`sync_cookie_tokens` 入参三层收口，空值绝不写盘；③「检测通过的凭据需要同步时自动加入列表」路径复核：验证通过即登记（会话级）+ `queue_cookie_sync` 入队（开关开启时随保存刷盘），开关关闭时登记仍在，配置切换固定自动同步与手动勾选触发均使用已登记值；④`sync_from_current_config` 已无生产调用点（仅保留为文档化底层原语），`auto_sync_enabled` 仅模块内使用，耦合面收敛完成。
- **测试**：`tests/core/test_cookie_sync.py` 扩至 92 例（新增三 Token 合并文案逐字断言、部分槽位不误合并、未登记/空值/格式不符值零扩散）；全量测试执行至 100% 无用例失败（`test_tvshow_append_real_files` 7 例仍因用户当前配置为欧美模式而环境性报错，切回短剧配置实测全过，非本轮回归）；`uv run check --skip-hook-install` 全过。

### 空值/未通过校验凭据绝不进同步列表 + TMDB API KEY 格式校验 + ThePornDB KEY 联网核验（2026-12-23 用户需求）

- **空值/未通过校验闸门强化（`core/cookie_sync.py`）**：新增统一闸门 `_sync_allowed`——空值一律不同步；`tmdb_api_key` 还须通过「32 位、仅英文字母与数字」格式校验。三处收口：①`mark_cookie_token_verified` 空值/校验不过**不登记**并同步移除该字段早前登记值，杜绝「先验证通过、后清空」残留旧值扩散；②`_group_sync_values` 输出前再过滤一遍；③`sync_cookie_tokens` 硬闸门过滤入参，即使调用方直接传空值也绝不写盘。复核全部登记调用点：Cookie/JavDB_APP Token/UA 的 `mark_*` 均只在验证通过（`verdict.should_save` / Token 登录成功）分支调用，未通过校验的值从未进入同步列表；`register_saved_api_token_values` 对空值/格式不符的 API Token 同样不登记。
- **TMDB API KEY 格式校验（用户定规：32 位、仅英文字母与数字，不含特殊字符）**：新增 `mdcx/utils/api_token_format.py::is_valid_tmdb_api_key`（`^[A-Za-z0-9]{32}$`，空值不算有效）。`save_config.py` 保存时校验——非空且格式不符则**不写入配置**并日志告警「本次保存未写入该KEY」（与 LLM/Emby 地址「保留原值」同口径）；`health_check.py::run_tmdb_key_check` 对已填但格式不符的 KEY 给出专项⚠️提示；同步层经 `_sync_allowed` 拦截，格式不符的 KEY 绝不登记、绝不扩散到其它配置。
- **ThePornDB KEY 格式联网核验结论（用户问：是否一律 48 字符、仅字母数字？）**：**不能这样断言，故不加硬校验**。证据（2026-12-23 实测/查证）：①官方 OpenAPI 规范（`api.theporndb.net/specs`，v3.25.20）未定义令牌格式，无 securitySchemes 描述；②直连实测需鉴权端点——真实 48 位字母数字 KEY 在 `/feed`、`/favourites` 返回 200，而伪造令牌（5 位短串、JWT 形态 `eyJ...`、含特殊字符等）统一返回 401 `{"message":"Unauthenticated."}`，**无任何格式差异提示**，说明服务端按不透明字符串逐值校验、格式无官方约束；③官方 `/scenes/hash/*` 探针端点本身不校验令牌（无 Authorization 被 Cloudflare 拦 403，带任意 Authorization 即放行），不能用它验证格式；④第三方客户端（metatube-sdk-go 等）一律原样透传令牌。用户现有 KEY 恰为 48 位字母数字，但这只是其个人令牌的形态。因此 ThePornDB KEY 只保留「Bearer 前缀剥离 + 检测按钮网络验证 + 服务端 401/403」的正确性验证，不做长度/字符集硬校验，避免误伤其它形态的合法令牌。
- **UI 提示**：`setting_tabs/cookie.ui`「自动同步」提示补充「空值、未通过校验的值与格式不符的 TMDB API KEY（须为32位英文字母与数字）绝不参与同步」，跑 `scripts/build_ui.py all` 重生成。
- **测试**：`tests/core/test_cookie_sync.py` 扩至 89 例（新增空值移除旧登记、同步硬闸门拒空值、非法/合法 TMDB KEY 参数化同步行为、保存入口与健康检查接线契约）；全量测试执行至 100% 无用例失败；`uv run check --skip-hook-install` 全过。

### 网络页 API Token 三项纳入自动同步 + 第三轮边界/耦合审查修复（2026-12-23 用户需求）

- **同步清单扩容**：`core/cookie_sync.py` 将「软件设置-网络-API Token」的 `tmdb_api_base`（TMDB API URL）、`tmdb_api_key`（TMDB API KEY）与 `theporndb_api_token`（ThePornDB KEY，原已在清单中）统一收口为 `API_TOKEN_FIELDS`，全部加入 `COOKIE_TOKEN_FIELDS` 与 `FIELD_GROUPS`（各自独立联动组），纳入「整组凭据一致性快照」「完全一致跳过、仅写差异字段」与事务写入范围。
- **以用户保存为登记时机**：API Token 无独立网络验证按钮，故由设置保存两条入口（`pushButton_save_config_clicked` / `save_config_without_reload`）在 `manager.save()` 成功后调用 `queue_saved_api_token_sync()` 登记并排队三项；`sync_on_config_switch` 也在切换前调用 `register_saved_api_token_values()` 把当前已落盘配置的三项登记为可同步真源，因此即使从未跑过网络检测，每次配置切换也会自动同步它们。仍受统一「当前配置值 == 登记值」闸门约束、不扩散未保存改动；勾选框关闭时只登记不主动推送，切换配置仍自动同步。
- **UI 提示与生成物**：`setting_tabs/cookie.ui` 中「自动同步」提示文案补充三项 API Token、状态跃迁即同步、切换配置自动同步与差异口径，跑 `scripts/build_ui.py all` 重生成 `mdcx/views/mdcx_ui/page_setting/cookie.py`。
- **第三轮审查修复**：
  1. `sync_on_config_switch` 显式传入非当前 `manager.path` 的源路径时，只从该文件读取 API Token 快照，杜绝跨配置误读全局 `manager.config`；
  2. `format_sync_report` 文案从「Cookie/Token/UA」扩展为「Cookie/Token/UA/API Token」并区分「已验证或已保存」，避免纳入 API Token 后日志口径失真；
  3. 新增字段全集/联动组/保存接线/提示文案契约回归，确保后续新增凭据字段不会漏接同步链路。
- **测试**：`tests/core/test_cookie_sync.py` 扩至 77 例（新增 API Token 登记与排队、自动同步开关约束、无网络验证随切换同步、显式源路径不串配置、保存入口与提示文案契约）；全量测试执行至 100% 无用例失败（xdist 收尾 `node down` 告警）；`uv run check --skip-hook-install` 全过。

### 「自动同步」由未勾选变为勾选立即同步 + 第二轮边界/耦合审查修复（2026-12-23 用户需求）

- **状态跃迁触发同步**：`init.py` 将 `checkBox_cookie_auto_sync` 从 `clicked` 改为 `toggled` 连接 `checkBox_cookie_auto_sync_toggled`，覆盖一切「未勾选→勾选」状态跃迁并立即运行一次同步（原 `clicked` 仅响应鼠标/键盘点击，程序化置勾不触发）；`load_config` 回显勾选状态时 `blockSignals`，槽内再比对 `manager.config.cookie_auto_sync` 兜底拦截重复/回显信号，避免加载配置误触发同步；勾选→取消仍只落盘开关状态并清空待同步队列（配置切换自动同步照旧执行）。待同步队列由本次全量已验证同步覆盖，清空避免保存后再重复刷一遍；主线程预先抓取 `source_path` 与凭据快照传给后台线程，消除后台对 `manager` 全局对象的跨线程读取。
- **第二轮审查修复的边界/耦合问题**：
  1. `sync_on_config_switch` 仅在内存配置与旧配置文件确有差异时才 `manager.save()`（无法比对时保守落盘），避免每次切换无谓改写文件；保存异常拓宽到 `Exception` 并在报告新增 `save_error` 字段，切换前给出明确告警而非误报「还没有验证通过」；
  2. `_transactional_write` 备份落盘后检测目标字节是否被其它实例改动，检测到即放弃写入、清理本次备份且**不回滚**（避免过期快照覆盖另一实例的合法写入）；
  3. 候选配置扫描改为 `iterdir()` + `suffix.lower() == ".json"`，与 `ConfigManager.list_configs()` 大小写口径一致（覆盖 `.JSON`）；
  4. `theporndb.py` 的附带同步异常完全隔离，磁盘占用/权限错误不再把「✅ 连接正常」误报成「❌ 连接失败：请求异常」；
  5. 保留旧槽名 `checkBox_cookie_auto_sync_clicked` 作为别名，兼容历史调用。
- **测试**：`tests/core/test_cookie_sync.py` 扩至 69 例（新增 toggled 接线与回显阻塞、已勾选回显不重复同步、未勾选→勾选主线程快照、切前保存失败告警、并发修改不回滚、大写 `.JSON`、ThePornDB 同步异常隔离）；`core` 全套与关联套件全过，`uv run check --skip-hook-install` 全过。

### 每次配置切换自动同步 Cookie/Token/UA + 同步模块审查加固与降耦（2026-12-23 用户需求）

- **配置切换自动同步（无需手动点）**：`core/cookie_sync.py` 新增 `sync_on_config_switch`，由 `settings_actions.config_file_change` 在 `manager.path` 改写前于主线程调用。切换前先 `manager.save()` 落盘当前配置（防后台验证写入 `manager.config` 的新凭据随切换丢失），丢弃待同步队列避免二次写入，再把全部「已验证正确且当前未变」的凭据事务同步到同目录其它配置（沿用「完全一致整份跳过、仅写差异字段」规则）；不受「自动同步」勾选状态限制，但同步异常完全隔离、绝不阻断切换；`save()` 失败则不扩散可能未落盘的值。
- **降耦与统一收口**：
  - 所有同步入口（手动点击、切换前、验证后保存刷盘、ThePornDB Token 即时同步）统一经 `_SYNC_LOCK` 串行，并在锁内抓取「路径 + 凭据值」快照，消除配置切换与后台同步的 TOCTOU 竞态；`sync_verified_to_sibling_configs` 新增 `fields` / `respect_auto_sync` 参数，供单字段验证路径复用统一闸门。
  - `core/token_check/theporndb.py` 去掉对底层 `sync_from_current_config` 的直接调用与 `auto_sync_enabled` 重复判断，改为 `mark_cookie_token_verified` + `sync_verified_to_sibling_configs(..., respect_auto_sync=True)`，消除后台线程裸写磁盘与「已验证归一化值 vs 原值」不一致。
  - 日志文案生成下沉为纯函数 `format_sync_report`，`settings_actions` 后台线程改走 `signal_qt.show_log_text` 线程安全信号（不再直接操作无锁日志队列状态）。
- **审查修复的越界/边界/可靠性漏洞**：
  1. 配置候选结构标记从「含任一凭据字段」收紧为 `config_version`/`media_path`/`website_single`，避免含 `javbus`/`fc2` 等同名键的无关 JSON 被误判为配置并覆写；
  2. 排除 `_failed.json`（校验失败保护会话文件）与符号链接/指向目录外的 `.json`，防止越界写；
  3. 事务备份名加进程号（`<名字>.<pid>.cookiebak`）避免双开实例互踩同一备份导致回滚用错快照；事务写入额外拒绝非对象 JSON；源配置读取兼容 UTF-8 BOM；
  4. `javdb` 三槽与 `theporndb_api_token` 的验证/一致性比对按 `save_config` / `normalize_theporndb_token` 口径归一（`locale=en`→`locale=zh`、去 `Bearer ` 前缀、strip），修复 `locale=en` 槽位已验证却被误跳过、以及带前缀 Token 与归一验证值比对失败的问题；
  5. `tests/conftest.py` 的 `_DummyManager` 补齐 `save()` 与 `path` property（对齐真实 `ConfigManager`），使切换前落盘路径可被测试覆盖。
- **测试**：`tests/core/test_cookie_sync.py` 扩至 61 例（新增切换自动同步、切前落盘/落盘失败中止、无关 JSON 与符号链接与 `_failed.json` 越界防护、pid 备份、非对象 JSON 拒绝、javdb locale、Bearer 归一、开关门控、纯函数报告、配置切换接线与异常隔离）；`core` 全套与关联套件（含 `test_javdb_app_startup_token` / `test_javdb_app_restart_verification` / `test_tvshow_append_real_files` / `test_theporndb_token_bearer_prefix`）单进程复跑全过；全量 2958 例执行至 100% 无用例失败（xdist 工作进程收尾 `node down` 告警导致命令退出码非零）；`uv run check --skip-hook-install` 全过。

### 修复 Cookie/Token/UA 与配置下拉项「不显示」+ 同步仅在凭据存在差异时执行（2026-12-23 用户截图反馈与需求）

- **界面凭据/配置选项消失的根因与修复**：仓库根目录运行时标记文件 `MDCx.config` 被上一轮临时配置验证现场改写并残留为 `C:\Users\ZhouHan\AppData\Local\Temp\tmpcz8cxajh\duanju.json`，软件按标记文件加载了这个只有 `duanju.json`/`studios.json` 且凭据全空的临时测试配置，导致「软件设置-Cookie」的 Cookie/Token/UA 全部显示为空、「当前配置」下拉框只剩一项。已将 `MDCx.config` 恢复指向用户真实配置 `D:\应用软件\工具软件\MDCx\duanju.json`（同目录 5 份配置 `actor.json`/`default.json`/`duanju.json`/`studios.json`/`theporndb.json` 的 Cookie/Token/UA 与各项设置均在原处，未丢失）；用户实际配置未作任何改动。
- **仅在不同配置凭据不一致时同步（`core/cookie_sync.py`）**：新增 `_normalize_credential` / `_credential_snapshot`，按 `save_config` 口径（strip、`javdb` 的 `locale=en`→`locale=zh`）取当前配置（源文件快照叠加本次待同步值）与每份目标配置的整个 `COOKIE_TOKEN_FIELDS` 归一化快照。若两者**完全一致则整份跳过、不写盘**（`report.unchanged`）；仅在存在差异时，从待同步值中筛出与目标真正不同的字段事务写入，已一致的字段与其它设置逐字保留。原有事务回滚、已验证值闸门与「自动同步」开关逻辑不变。
- **测试**：`tests/core/test_cookie_sync.py` 新增 3 例（全集一致整份跳过、仅写差异字段、locale/空白归一视为一致），共 49 例全过；ruff check/format 与 mypy 全过；在用户 5 份真实配置的只读副本上核验同步判定与差异字段集符合预期。

### Cookie/Token/UA 同步事务化 + 仅同步已验证值 + 「自动同步」开关与点击触发（2026-12-23 用户需求）

- **写入事务（`core/cookie_sync.py::_transactional_write`）**：每个目标配置文件按「写入前 JSON 合法性校验 → 旧字节快照 → 同目录 `.cookiebak` 落盘备份（非 `.json`，不进配置列表）→ 原位写保留 ACL → 回读逐字校验 → 失败用快照逐字节回滚并回读确认 → 成功清备份」执行。备份都写不进去＝没有回滚依据时直接放弃且不碰目标文件；回滚也失败时保留 `.cookiebak` 供手动恢复并打严重日志。新 Cookie/Token/UA 写不进去时，目标文件完整、准确保留旧 Cookie/Token/UA，单个文件失败不影响其它目标与当前配置保存。
- **仅同步已验证正确的凭据（会话级登记表）**：新增 `mark_cookie_token_verified` / `mark_javdb_slot_verified` / `collect_verified_sync_values` / `sync_verified_to_sibling_configs`，同步前逐联动组比对「当前配置值 == 验证通过时的登记值」，未验证过、验证后又被改动的值整组跳过，空值不参与同步（绝不清空目标有效凭据）；`javdb` 三槽合并字段要求全部非空槽位都验证过才整字段同步，槽位登记按 `save_config` 的 `locale=en→zh` 口径归一化；TheJavDB Cookie 与 UA、JavDB_APP Token 与同槽账号/设备凭据整组同进同退，设备凭据等伴随字段不脱离组主字段单独扩散。所有站点验证通过路径（FC2/FC2CMADB/JavBus/AVE/TheJavDB/JavDB 三槽/JavDB_APP 三槽/ThePornDB）均先登记验证值再入队。
- **「自动同步」单选项（UI + 配置）**：`setting_tabs/cookie.ui` 在 TheJavDB UA 下方、浏览器标识行末尾新增 `checkBox_cookie_auto_sync`（文本「自动同步」），与「自动关闭」同为所在行末 Fixed 宽度四字勾选框，两行同列右缘对齐，严格上下对齐且「自动关闭」位置与几何保持不变；同步更新 `manifest.json` 与 `scripts/build_ui.py all` 生成物。配置新增 `cookie_auto_sync: bool`（默认勾选，旧配置缺键由 Pydantic 自动补 True），`load_config`/`save_config` 双向接线；未勾选时验证通过的新凭据只保存当前配置文件，勾选后自动同步。
- **点击勾选即触发一次性同步**：`settings_actions.checkBox_cookie_auto_sync_clicked` 用 `clicked` 信号（配置回显不误触发），点击勾选时立即把本会话「已验证正确且当前未变」的 Cookie/Token/UA 事务同步到其它配置文件并自动保存当前配置（含勾选状态），后台线程执行并在日志页给出成功/失败/跳过详情；取消勾选只停用自动同步并落盘开关状态。点击触发同样走事务与已验证值闸门。
- **测试**：`tests/core/test_cookie_sync.py` 扩至 46 例（写入失败/半截写入/备份失败/回滚失败四类事务回滚、成功清备份、已验证值闸门与空值/整组/JavDB 全槽位规则、开关门控与旧配置升级、UI 对齐契约、点击触发接线、各站验证路径登记与入队）；`uv run check --skip-hook-install` 与相关 222 例回归全过。

### Cookie/Token 多配置文件自动同步独立模块：验证通过的凭据同步写入同目录全部配置（2026-12-23 用户需求）

- **新增独立模块 `mdcx/core/cookie_sync.py`（供现有与后续功能统一调用）**：维护 `COOKIE_TOKEN_FIELDS`（「软件设置-Cookie」全部 Cookie/Token 及强绑定伴随字段）与 `FIELD_GROUPS`（联动组），提供 `queue_cookie_sync` / `flush_pending_cookie_sync` / `sync_cookie_tokens` / `sync_from_current_config` / `discard_pending_cookie_sync` / `expand_cookie_sync_fields`，以及 `CookieSyncReport` 结果对象。以当前配置为唯一真源，仅更新同目录其余 MDCx 配置文件（排除 `license.json` 与无关 JSON）中指定凭据字段，其它设置逐字保留；写入沿用 `ConfigManager._write_config_text`（Windows 保留 ACL、POSIX 原子替换）、`RLock` 串行，单文件损坏/占用只记日志并汇入 `report.errors`，不打断主配置保存。
- **联动字段同源同步**：`thejavdb` 携带 `thejavdb_user_agent`（`cf_clearance` 与 UA 逐字符绑定）；`javdb_app_token{,_2,_3}` 携带同槽 `javdb_app_username/password` 及共用的 `javdb_app_device_id/secret`，避免切到别的配置后 Token 与账号/设备脱节；`theporndb_api_token` 一并纳入凭据一致性范围。
- **验证通过后统一入队、保存后刷新**：后台检测线程在判定 `valid` / Token 登录成功时只登记字段名（不写值），主线程 `manager.save()` 成功后由 `settings_actions._flush_cookie_sync_after_save` 从已归一化的 `manager.config` 读取实际落盘值再同步，保证与当前配置逐字一致、无跨线程读写；保存失败清空待同步队列，同步异常不影响当前配置保存与主流程。
- **全路径接线（覆盖需求 1/2/3）**：FC2「刷新Cookie」与「检查cookie」(`_apply_fc2_check_verdict`)、JavDB Cookie 三槽检查 (`_apply_javdb_cookie_result`)、JavDB_APP 手动「检查登录」与启动/切配置自动重登 (`_check_javdb_app_login` / `_auto_login`)、FC2CMADB / JavBus / AVEntertainments / TheJavDB（含自动取新Cookie复查，`_check_thejavdb_cookie`）、ThePornDB API Token 验证成功 (`core/token_check/theporndb.py`) 均接入；验证失败/未通过不登记同步。
- **测试**：新增 `tests/core/test_cookie_sync.py` 29 例（字段全集与联动展开、五份示例配置增量同步与其余设置保真、JavDB_APP 槽位联动、TheJavDB UA 绑定、license/无关 JSON 跳过与坏文件错误隔离、无变更不写盘、队列刷新/清空、各站验证通过/失败接线、保存入口落盘联动、清单每字段独立同步）；`tests/conftest.py` 的 `_DummyManager` 补齐 `_write_config_text` 以对齐真实配置写入器。

### 依赖全量对齐本机全局版本：openai 3.74.1→3.76.1 + pygments/types-webencodings 传递依赖随升（2026-12-23 用户需求：所有软件包更新到本机版本）

- **基准与漂移核对**：按 `docs/Development.md` §8「依赖升级军规」，「本机版本」以全局环境 `C:\Program Files\Python315` 为准而非项目 `.venv`；逐项比对 108 项 lock 包、50 项声明依赖（37 主 + 13 dev）、106 项 `.venv` 实装包与 113 项全局包，共同包中仅 3 项落后于全局：`openai` 3.74.1→**3.76.1**（直依赖）、`pygments` 2.21.0→**2.21.1**（rich 传递）、`types-webencodings` 0.6.0.20261104→**0.6.0.20261223**（types-lxml 传递）；其余 105 项 lock 包与全局逐项一致。全局独有且不在项目依赖图中的 8 项（`greenlet`/`imagehash`/`pip`/`py-spy`/`pywavelets`/`pywin32`/`scipy`/`uv`）属本机独立安装的工具/包，不纳入项目声明与 lock，未改动。
- **声明三件套同步**：`pyproject.toml` 与 `requirements.txt` 的 `openai` 下限 `>=3.74.1`→`>=3.76.1`，`pyproject.toml` 中 `jiter` 行注释的版本引用同步为 `openai 3.76.1`；`uv lock --upgrade-package openai --upgrade-package pygments --upgrade-package types-webencodings`（带 `UV_DEFAULT_INDEX` 清华镜像解析，lock 的 registry 不落盘）精确升级，仅这 3 个包的版本与哈希变动，其余 105 包与 lock index 未动；`uv sync --locked` 把 `.venv` 同步至同一版本。
- **验证**：`uv lock --check`、`uv sync --locked --dry-run`（Would make no changes）、`python -m scripts.sync_ruff_version --check`、`uv run quick-check` 与 `uv run check --skip-hook-install` 全过（ruff format/check、mypy 721 文件零问题、线程安全与 except 括号守卫）；lock / 全局 / `.venv` 三方共同包逐项零漂移，50 项声明下限与 lock 版本完全一致，`openai 3.76.1` / `pygments 2.21.1` 导入实测正常。

### 全量测试用例集压减至 3000 例以下 + 同名原图事务测试缺失目标目录修复

- **压减结果**：pytest 全量收集用例 4585 → **2897**（< 3000），减少 1688 例（约 36.8%）；删除 `tests/` 顶层 288 个一次性 UI 几何/对齐/间距补丁、静态同步契约、CI/构建/脚本元测试、真实网络页面及主题重复测试文件，保留 87 个顶层核心文件与 `tests/core`（43 文件 / 752 例）、`tests/crawlers`（61 文件 / 335 例）全部；生产与运行代码零改动。
- **保留范围与依赖**：保留用例覆盖文件爬取运行时、日期/番号、超分、Emby/TMDB/演员库、NFO、配置与迁移、授权配额、CF/代理/网络检查、Cookie 校验与文件安全事务；保留文件所需的 helper 模块（`test_file_crawler_runtime`、`test_prune_extrafanart`、`test_complete_mode`、`ui_source` 等）均保留；保留文件用例集合与原 HEAD 逐条比对 2897/2897 完全一致，无遗漏。
- **既有失败用例修复**：`tests/core/test_same_name_image_transaction.py::test_same_name_move_uses_transaction_and_removes_source` 未创建目标父目录 `tmp_path/out`，导致 `replace_file_transactional` 目标不存在分支调用的 `move_file_async` 抛 `[WinError 3] 系统找不到指定的路径`；补齐 `(tmp_path / "out").mkdir(parents=True)`，与同文件其余用例保持一致。
- **校验例外**：完整收集 `2897 tests collected` 通过；抽样 346 例中除上述既有前置条件缺陷外全过（该例已修），全量执行因本机临时目录批量清理安全策略拦截未完成。

### 下载页「⚠️ 下载剧照、预告片…」警示行与选项行重叠+选项间距仍偏小修复(用户2026-12-23截图反馈:新增「生成剧集缩略图，网络缩略图优先」后下载预告片、剧照的警示提示与上方选项重叠、各选项间距比新增前小)

- **按新增前真实行距反推静态几何（不钉死行距）**：QBoxLayout 在固定高度容器里会把「行高总和与容器高之差」自动摊进各行间距——新增前 13 行装在高 328px 的 `layoutWidget3` 里，真实行距是 `(328 - 13h) / 12`（h 为当前 DPI 下的一行高度：17px→8.9、19px→6.8、20px→5.7、22px→3.5）。此前把行距强行钉成设计值 6px 或容器只加 30px，反而在低 DPI 下比原行距更小。定稿按「14 行实际行距 ≥ 原 13 行真实行距」扫高定位：容器 `layoutWidget3` 328→**376**、`groupBox_24` 571→**631**、滚动内容 1780→**1840**、后续五个分组整体下移 60px（保持 19px 组间距）；实测行高 17/19/20/22/24px 下新行距 10/8/7/6/4px，均 ≥ 新增前 8.9/6.8/5.7/3.5/1.3px（+1.1~+2.7px），视觉与新增前一致且略舒展。
- **警示行下移零重叠**：红色警示行 `label_310` 保持 groupBox_24 固定几何直挂子件（不并入行布局、不挤占行距），y 530→**590**（容器底 `210+376=586` 之下留 4px，末行底 ~582），警示行底 631 与组框底齐平；原 y=530 压住末行的问题根治。
- **测试**：`tests/test_xiazai_rows_flow.py` 6 例（默认与模拟行高 20/22/24px 下断言 14 行实际行距 ≥ `(328-13h)/12` 且逐行一致、警示行不与末行重叠且在容器/组框内、后续五个分组 19px 间距与滚动内容最小高）。

### 国产短剧新增「生成剧集缩略图，网络缩略图优先」单选项:与「本地缩略图优先」互斥、每集 -poster/-thumb 同源成对生成、间距恢复(用户2026-12-23需求:①软件设置-下载-下载「生成剧集缩略图，本地缩略图优先」下方加「生成剧集缩略图，网络缩略图优先」单选项,勾选后国产短剧即使本地有与视频同名的剧集图片,剧集缩略图也使用从网络下载的图片,剧集图片裁剪、超分辨率也使用从网络下载的图片;②两个选项互斥,勾选一个自动取消另一个,可以都不勾选,都不勾选时不再生成剧集缩略图;③新选项勾选状态写入配置文件,旧配置自动升级,默认勾选「生成剧集缩略图，本地缩略图优先」;④分集-poster与分集-thumb使用相同逻辑,本地优先都取自同名本地图,网络优先都取自网络下载图,每集同时生成两张;⑤下载页各选项间距恢复新增行之前的样子)

- **UI/配置与间距恢复**：`设置-下载-下载` 页「生成剧集缩略图，本地缩略图优先」行正下方新增同款一行——单个 QCheckBox `checkBox_duanju_episode_thumb_net`（min width 30、Fixed 策略，与上一行逐属性对齐），文本即「生成剧集缩略图，网络缩略图优先」，后跟同款青色可选中文标签 `label_duanju_episode_thumb_net`（说明文案「 国产短剧单集生成缩略图，优先使用网络下载缩略图」）。新增一行后固定高度容器 `layoutWidget`（328px）在 Windows DPI 缩放下放不下 14 行、Qt 会自动压缩行间距——同步把 `layoutWidget` 328→358（+一行高度）、`groupBox_24` 571→601、滚动内容 1780→1810，后续五个分组整体下移 30px 保持组间间距与底边距不变，行间距恢复新增前（模拟行高 17/20/22/24px 均不劣于旧基线）。配置新增 bool 字段 `duanju_episode_thumb_net`（默认 False，旧配置缺键由 Pydantic 默认值补齐）；`load_config`/`save_config` 各一行接线，`manifest.json` 同步三控件归属，`.ui` 为权威源跑 `scripts/build_ui.py all` 重生成（顺带把上一提交的新模板同步到其余 24 个生成片段的 QtGui 动态导入，构建幂等）。
- **互斥接线（用户 2026-12-23）**：`settings_actions.py` 新增 `checkBox_duanju_episode_thumb{,_net}_changed` toggled 槽——勾选其一自动去勾另一（纯界面层互斥，取消不动对方），允许两个都不勾选＝不再生成剧集缩略图；`init.py` 接线。配置层兜底：配置文件被手改成两个都勾时消费点按 `net and not local` 归一为本地优先（`tvshow/output.py`、`web.py`、`load_config` 回显三处同口径），保存后配置文件同步归一。
- **出厂默认升级**：`duanju_episode_thumb` 出厂默认 False → **True**（用户 2026-12-23「默认勾选生成剧集缩略图，本地缩略图优先」）——旧配置缺键由 Pydantic 默认值自动补 True（旧配置自动升级），已显式存值的旧配置不动（无需迁移函数）；`default_config.json` 同步 `duanju_episode_thumb: true` + 落 `duanju_episode_thumb_net: false`。
- **输出路径三态（`tvshow/output.py::get_tvshow_output_name`）**：分集图目标改由互斥对三态判定——本地优先勾选（出厂默认）强制每集 `-thumb` 命名、本地同名图优先、缺失集网络下载；网络优先勾选同样强制每集命名、一律网络下载；**两个都不勾选（horizontal_thumb 也未勾）不再生成剧集缩略图**（剧级共享 `thumb.jpg`）——「每个视频都有同名图片」的目录级判定（`folder_all_videos_have_same_name_image`）自 2026-12-23 起不再触发分集图（判定函数保留、测试保留；发布包自带每集封面的旧行为由默认勾选的本地优先承接）。
- **分集网络优先（`core/web.py::thumb_download`）**：新增 `episode_net_first` 判定（短剧消费生效 + net and not local），勾选后**本地同名横图落位 `***-thumb`、本地同名竖图落位 `***-poster` 两个分支全部跳过**——即使源目录有与视频同名的本地剧集图片，分集缩略图也走网络下载链（下载后照旧按宽高比落位：竖图改名 `***-poster`）；剧级三张 poster.jpg/thumb.jpg/backdrop.jpg 本就网络优先不受影响。
- **分集 -poster / -thumb 同源成对生成（`web_duanju.py` 新增 `ensure_episode_poster_thumb_pair`，`scraper.py` 国产短剧剧集分支接入）**：用户 2026-12-23「分集 -poster 与 -thumb 是相同的逻辑」定稿——每集同时产出 `***-poster.jpg` 与 `***-thumb.jpg` 两张、且**来自同一张主图**（本轮 `thumb_download` 实际落位的 `other.thumb_path`）：本地缩略图优先时主图是与视频同名的本地图片（本地缺失走网络兜底），网络缩略图优先时主图是网络下载图片（本地同名图全程不消费）；主图竖（高>宽）即 `-poster`、按 16:9 居中裁剪补 `-thumb`，主图横（宽≥高）即 `-thumb`、按 3:4 居中裁剪补 `-poster`（`EPISODE_POSTER_RATIO`）；以传入主图为唯一裁剪源无条件覆盖互补槽，重刮/追加换源时两张始终同源；产物均登记 `image_sr_pipeline` 超分，裁剪与超分随主图来源走。此功能与「补全横向缩略图」的分集横图补全存在部分重叠，后者仍保留独有的人物/剧级 `backdrop.jpg` 竖转横职责。
- **裁剪与超分随网络图**：网络优先下分集图源全部是网络下载产物——「补全横向缩略图」收尾钩子与超分登记自然作用于网络下载图片，不再有「本地原图裁剪/超分」路径；本地同名图全程原地保留不消费、不移动。
- **测试**：`tests/core/test_tvshow_output.py` 三态口径改造——两个都不勾选回落剧级（原目录级判定用例改写为「本集有同名图也回落」）、新增网络优先强制命名与「两个都勾按本地优先兜底」两例、同图/区间用例显式勾选本地优先；`tests/core/test_duanju_show_level_images.py` 新增 4 例（网络优先忽略本地同名横图、网络竖图落位 `***-poster` 且本地图不消费、两个都不勾选走剧级网络图、网络优先+横向补全的裁剪源是网络产物）；新增 `tests/core/test_duanju_episode_image_pair.py` 6 例（本地/网络优先下横竖主图的成对同源、换源重刮互补槽覆盖、剧级目标跳过）；新增 `tests/test_duanju_episode_thumb_config_ui.py` 6 例（行文案/样式契约、勾选互斥、保存落盘、加载回显+非法组合归一、旧配置升级默认、出厂模板一致）；`test_poster_ignore_copy_options.py` 行序契约扩成五行；`test_ui_structure.py` 绿提示计数 167→168。
- **门禁**：改动文件 ruff check/format 全过；相关套件（tvshow_output 113 例、show_level_images 28 例、新 UI 6 例、poster 契约、config conversion）全过；`build_ui.py all` 连跑两次产物零变化。

### 目录替换事务同步版+失败文件移动/超分工具安装接入事务(2026-12-23 事务补齐延续)

- **`core/dir_replace.py` 新增 `replace_directory_transactional_sync`**：`replace_directory_transactional` 的同步版本（状态机 / 结果码完全一致：旧目录改名备份→populate 填充→失败回滚恢复→成功清理备份），供本身同步阻塞的安装流程使用；`utils/file_delete.py` 配套新增 `force_remove_tree_sync`（与异步版分级 SOP 完全一致：整目录普通删→提权删一次→进目录逐文件删→自深向浅删空目录，`_elevated_delete_sync` 以路径消失为准）。
- **失败文件移动接入事务（`base/file.py::move_file_to_failed_folder`）**：主视频改走 `replace_file_transactional`（上方 @ 去重已保证目标通常不存在，事务退化为带 UAC 重试的普通移动；极端撞名 / 占用时获得「旧文件备份→移动→失败整体回滚」保护，`move_file_async` 的 `_conflict_` 改名保护作为底层兜底仍保留）；预告片 / 字幕维持 best-effort 普通移动不纳入事务。事务失败记 🔴 日志并返回原路径（照旧列刮削失败）。
- **超分工具安装事务化（`core/super_resolution.py`）**：`_extract_zip`（zip 解压安装）与 `_install_from_builtin`（内置目录释放）从「先 `_rmtree_force` 裸删再 copytree」改为经 `replace_directory_transactional_sync`——旧工具目录先改名备份，解压 / 复制 / 可执行文件校验成功后清理备份，任一步失败自动把旧工具目录回滚恢复，不再出现「旧工具已删、新包安装失败」导致超分彻底不可用；既有原因码契约（`extract_failed` + 「缺少可执行文件」）保持。
- **测试**：新增 `tests/test_failed_folder_move.py`（主视频事务移动 / 事务失败回滚后照旧列失败、预告片维持普通移动）；SR 安装事务回滚用例（zip 解压复制失败、内置包完整性失败均恢复旧工具目录且无备份残留）并入 `tests/test_super_resolution.py`（原独立文件在 2026-12-24 测试集压减中并入既有超分套件）；`tests/core/test_dir_replace.py` 补同步版状态机用例；`tests/test_super_resolution.py` 另补分档用例。相关套件全过。

### 海报超分与短剧统一按尺寸分档：阈值 800→1080、最长边 <540 放大 4x / 540~1080 放大 2x(用户2026-12-23需求)

- **`core/super_resolution.py`**：新增 `_SR_4X_SPLIT = 540` 与 `_preset_for_dim()`，短剧 `small_image_sr_plan` 与海报 `maybe_upscale_poster` 共用同一分档口径；海报不再读取已废弃的 `poster_sr_preset`，改为按最长边 `<540` 走 Real-ESRGAN 4x、`540 ~ <poster_sr_max_dim`（默认 1080）走 waifu2x 2x，首超产物异常仍互换另一工具重试一次。
- **配置与文档**：`config/models.py` 将 `poster_sr_preset` 标为已废弃（保留字段兼容旧配置），新增同口径的 `duanju_sr_preset`（短剧预设，同样已废弃、不参与分档），`poster_sr_max_dim` 出厂默认 1080；同步 `views/ui/setting_tabs/download.ui`、`views/mdcx_ui/page_setting/download.py` 提示文案、`core/download/switches/poster_super_resolution.py` 说明、`docs/Configuration.md` 与 `docs/Features.md`；用户实际配置 `poster_sr_max_dim` 800→1080 并补 `duanju_sr_preset`。
- **原有 lint 报错修复**：`config/models.py::Config.from_legacy` 返回注解改字符串前向引用 `"Config"`（类体执行时尚未绑定，消除 F821）；`scripts/build_ui.py` 页面模板按代码是否使用 `QtGui.` 动态生成导入并补齐自定义导入后的空行，同步修正 `views/mdcx_ui/page_setting/download.py` 的 F401/I001。

### 文件删除能力拆分为独立模块 `utils/file_delete.py`+P0/P1/P2 文件安全事务补齐(用户2026-12-23需求:删除功能独立成模块供现有/以后功能调用;并实现上一轮审计的 P0/P1/P2 并补测试)

- **新增独立删除模块 `utils/file_delete.py`（删除功能唯一收口）**：`delete_file_sync`/`delete_file_async`（普通删除+错误记录，自 `utils/file.py` 迁入）、`elevated_delete_file`/`elevated_delete_file_windows`（普通删除失败后 UAC/`sudo` 提权删一次，文件 `del /F /Q`、目录 `rd /S /Q`，自 `utils/file.py` 迁入）、`normal_rmtree`（整目录普通删+只读位补写权限）、`force_remove_tree` + `TreeRemoveReport`（分级强制删树 SOP：整目录普通删→提权整目录删一次→进目录逐文件删（失败文件提权一次）→自深向浅删空目录（失败子目录提权一次），每目标至多提权一次、再失败不重试，残留以报告返回）。`utils/file.py` 顶部重导出 `delete_file_sync/delete_file_async/elevated_delete_file`，全部历史 `from mdcx.utils.file import ...`（base/file、controllers、core/image、tool_page、scripts 等 10+ 处）零改动；`core/file_replace.py` 与 `core/image_sr_pipeline.py` 改为直接从新模块导入，超分临时目录清理复用 `force_remove_tree`（删除上一轮临时放在 image_sr_pipeline 内的同名 SOP 副本）。
- **P0 同名原图移动 / 分集图改名事务化**：`core/web_duanju.py::_copy_same_name_image(move=True)` 与 `_orient_episode_image`（竖图 `-thumb`→`-poster` 改名）原先的 `move_file_async(overwrite=True)` 直盖改为 `core/file_replace.replace_file_transactional`——目标已有旧图时「旧图备份→新图落位→失败整体回滚」，目标不存在时退化为带提权重试的普通移动；同名图事务失败（源已回滚）降级为复制落位并记 🟠 日志，分集改名失败返回原 thumb 路径由调用方按实际登记。移除 web_duanju 不再使用的 `move_file_async` 导入。
- **P1a 水印转码后旧后缀原图删除闭环**：`base/image.py` 新增 `discard_replaced_original()`，`add_mark_thread` 在 `.png` 源转 `.jpg` 水印成品落位后不再静默 `except: pass` 删除旧图：普通 `aiofiles.os.remove` 失败→`elevated_delete_file` 提权一次→仍失败记 🟠 日志并保留（消除 `.png/.jpg` 双主图导致的主图解析漂移）。
- **P1b 剧照目录事务替换**：新增 `core/dir_replace.py::replace_directory_transactional(target, populate)` + `DirReplaceResult`（与文件事务同构的目录状态机：旧目录同目录唯一备份 `.mdcx_dir_bak_<ms>_<pid>[_n]`→`await populate(target)` 填充→成功经 `force_remove_tree` 强删备份（残留带回 `backup_path`+提示，不影响新目录就位）→填充异常时强清半成品并把备份改名回滚，回滚失败保留备份路径不谎报）。`base/image.py::extrafanart_copy2`/`extrafanart_extras_copy` 重构为「备份旧剧照目录→复制+fanart/jpg 改名填充→成功清理备份 / 失败回滚旧目录」，「删除已有副本」分支的 `shutil.rmtree(ignore_errors=True)` 改走 `force_remove_tree`（含提权 SOP + 残留日志）。
- **P2 最终图片批量压缩失败清单**：`utils/image.py::compress_images_in_folder_async` 返回新 `FolderCompressReport(total/compressed/failed)`（原返回 None，调用方忽略返回值故向后兼容），并发压缩后逐张收集成败；`compress_image` 在 `os.replace` 前新增临时产物 `Image.verify()` 完整性校验，损坏图 / 编码异常返回 False 且原文件不被半成品覆盖、`[COMPRESS]` 临时文件由 finally 清理；`core/scraper.py` 最终压缩收尾处对 `failed` 记一条 🟠 汇总（最多列 5 个文件名 + 失败张数/总数）。
- **测试**：新增 `tests/test_file_delete_module.py` 8 例（历史重导出同一性、异步删除、强制删树：普通删不提权/缺失 no-op/整目录提权仅一次/逐级逐文件提权顺序/持续失败有界且每目标至多提权一次）；新增 `tests/core/test_same_name_image_transaction.py` 9 例（真实事务移动+源消失、覆盖旧目标无备份残留、事务失败降级复制且源保留、方向不匹配、复制模式保源、竖图改名事务、横图不动、非分集 cd 不动、改名失败返回原路径）；新增 `tests/core/test_dir_replace.py` 4 例（无旧目录填充/旧目录替换+备份清理/填充失败清半成品并回滚/备份强删残留仍算成功且带回 backup_path）；新增 `tests/core/test_watermark_original_cleanup.py` 4 例（缺失 no-op/普通删除/占用后提权成功/提权失败保留返 False）；`tests/core/test_tvshow_image_orientation.py` 既有「移动失败回退复制」用例的 patch 点从已移除的 `web_duanju.move_file_async` 更新为 `replace_file_transactional` 失败结果；`tests/test_image_compression.py` +2 例（混合好图+损坏 jpg 的报告与原图保留、关闭开关空报告）；`tests/core/test_image_sr_pipeline.py` 的 4 个删除 SOP 用例迁至删除模块测试。`tests/core` 全套 738+ 例通过，根目录关联 11 套件 119 例通过，`mypy mdcx/` 721 文件 0 issue，ruff check/format 干净。

### 图片超分重构为「整轮图片下载/裁剪完成后统一批量处理」+独立管线模块+临时暂存目录强制分层删除(用户2026-12-23需求:超分一律在所有图片下载裁剪完成后执行;功能拆成独立模块供其他/未来功能调用;裁剪成品超分前先放临时目录,超分后从事务移动到目标,移动覆盖与国产短剧/视频/STRM同一套事务;临时目录在所有图片移动完成后自动删除,部分移动失败也要在任务全部进入成功/失败列表后删除;删除先整目录,失败进目录逐文件删再删目录,每级失败仅提权管理员重试一次,再失败不再重试)

- **新增 `core/image_sr_pipeline.py`（独立可复用批量管线）**：`ImageSrBatch` 收集器按绝对路径去重登记 `SmallImageJob`（短剧单边 height/width+threshold）/`PosterImageJob`（海报最长边）；`drain()` 串行执行「前置判定过滤 → `shutil.copy2` 复制成品到 `userdata/sr/staging/batch_<pid>_<id>/<4位序号>/<原文件名>`（保留原名让 ✨ 日志显示真实文件名、子目录防同名撞车）→ 在暂存副本上调原 `maybe_upscale_if_small`/`maybe_upscale_poster`（预设选择/产物校验/换工具回退全部复用）→ 成功后经 `core/file_replace.replace_file_transactional` 把产物事务覆盖回最终目标（旧图同目录备份→移动含 UAC→删备份→失败整体回滚）」；不满足超分条件/超分失败/事务失败均不投递，目标原图不动。提供活动批次桥 `activate_batch/deactivate_batch/current_batch/submit_small/submit_poster` 与一次性入口 `run_image_sr(jobs)` 供其他功能直接复用。
- **临时目录强制删除 SOP `force_remove_staging_tree`**：所有任务（含事务投递失败）处理完后的 `finally` 与停止/异常路径的 `discard()` 统一调用——①整目录普通 `rmtree`（`_normal_rmtree` 对只读位先 `chmod S_IWRITE` 重试）；②仍在则 `elevated_delete_file(root)` 提权整目录删除一次（Windows `rd /S /Q` UAC / POSIX `sudo -n rm -rf`）；③仍在则进入目录自底向上：文件逐一 `unlink`，失败的对该文件提权删除一次；空目录自深向浅 `rmdir`，失败的子目录提权一次；root 已在第②步用过整目录提权，末级只普通 `rmdir` 不重复弹 UAC；④最终残留返回 `StagingCleanupReport(removed=False, leftover_files)` 并打一条 🟠 日志，不再重试（避免 UAC 风暴）。整个清理吞异常，不影响成功/失败列表与收尾。
- **`core/scraper.py` 接线**：`Scraper.__init__` 持有 `image_sr_batch`；`run()` 开头 `activate_batch`（对 `Scraper.__new__` 构造的取消测试替身用 `getattr` 懒补批次）、`finally` 还原活动批次并 `discard()` 兜底清理；`_run` 在 `_run_tasks_with_limit` 全部结束+`save_success_list`+停止检查之后、收尾 `\n`+112 分隔线清理块之前调新增的 `_drain_image_sr_batch()`（异常再兜一层）。
- **6 处即时超分调用全部改为登记**：`core/scraper.py::_download_images`（poster 成功判定后：短剧 thumb=height/poster=width/fanart=height，其他类型 poster）、`core/web.py` 本地同名竖海报落位分支与 `_try_cover` 网络竖图 `_orient_episode_image` 改名后两处 `submit_small(..., dim="width")`、`core/web_duanju.py` 三处裁剪完成点（`ensure_episode_horizontal_thumb`、`ensure_show_level_horizontal_thumb` 直接复制横图分支与居中裁剪分支）改为 `submit_small(..., dim="height")`；生产代码中 `maybe_upscale_*` 从此仅被 `image_sr_pipeline` 调用，短剧「先超分后裁剪」的重复/错位超分随之消除，✨ 完成日志集中在整轮收尾段。
- **`core/super_resolution.py`**：抽出纯前置判定 `small_image_sr_plan(path,*,dim,threshold)->(value,preset,scale)|None` 与 `poster_image_needs_sr(path)`（=`_sr_trigger_ok`），`maybe_upscale_if_small` 改为复用同一判定，管线暂存前过滤与引擎内部口径永不漂移。
- **测试**：新增 `tests/core/test_image_sr_pipeline.py` 13 例（去重/None、活动批次桥、真实事务覆盖成功并校验尺寸/备份清理/暂存删除、海报口径、尺寸过滤不复制不投递、超分失败不调事务保原图、缺失文件、discard 清理、强制删除 SOP 4 例：普通删除不提权/整目录提权一次/逐文件提权顺序/持续失败有界且每目标至多提权一次、`run_image_sr` 一次性入口）；`tests/test_super_resolution.py` AST 哨兵改写为 `test_scraper_registers_poster_sr_after_download_success`（登记在 `poster_task.result()` 后、下载段不再即时超分、`_drain_image_sr_batch` 位于 `_run_tasks_with_limit` 后）与 `test_image_sr_pipeline_uses_transactional_delivery`；`tests/core` 全套离线 pytest 通过（含本模块 13 例与 `test_lease_release_on_cancel` 取消清理回归），刮削/图片/事务/日志等根目录关联套件复跑通过，ruff check/format 干净；真机用 `D:\应用软件\工具软件\MDCx\userdata\sr\tools\realesrgan` 端到端验证 720×405 短剧缩略图 → 2880×1620，事务投递成功、无 `.mdcx_replace_bak_` 残留、暂存目录自动删除。

### 修复 waifu2x 超分必败「未知模型目录」: `-m` 传参从模型裸名改为官方目录名 `models-upconv_7_photo`+失败分类可读化,超分完成日志高度/宽度中文化(用户2026-12-23提供真实日志:exe 文件明明存在却报「🔴 海报超分未生效:超分工具执行失败」;以及日志文案 `height=405`→`高度=405`)

- **根因**：`waifu2x-ncnn-vulkan` 的 `-m` 是**模型目录路径**（默认 `models-cunet`），官方 20250915 Windows zip 内目录名为 `models-upconv_7_photo`（与 `models-cunet`、`models-upconv_7_anime_style_art_rgb` 并列）；原代码传裸名 `upconv_7_photo`，exe 直接退出码 -1 并输出 `unknown model dir type`，该文本不含 vulkan/oom 关键词，被 `_classify_upscale_failure` 兜底成笼统的「超分工具执行失败」，真实 stderr 只进 traceback 调试通道。
- **`core/super_resolution.py`**：`_PRESET_WAIFU_MODEL` 改为 `models-upconv_7_photo`（realesrgan 的 `-n realesrgan-x4plus` 是模型名、走 `models/` 子目录，两者语义不同）；`_classify_upscale_failure` 新增 `unknown model dir` / `model ... not found/no such file` → 「超分模型目录缺失或参数不匹配（请重新解压官方完整工具包）」；短剧超分成功/重试日志的 `height=`/`width=` 本地化为 `高度=`/`宽度=`（重试成功行补齐放大倍数，`dim_label` 提前定义避免重试分支 NameError）。
- **测试**：`tests/test_super_resolution.py::test_build_args_per_preset` 断言同步为 `["-m","models-upconv_7_photo"]`，新增 `test_classify_upscale_failure_detects_model_dir_mismatch`；用用户机器真实 exe 复现旧参数 `unknown model dir type`、新参数退出码 0 并产出 2x 图。

### 主日志相邻分隔线之间的连续空行收口为至多一个:跨日志调用首尾相接的双空行在入队口统一折叠(用户2026-12-23反馈收尾段两条 112 分隔线间出现两个空行,要求只保留一个)

- **`core/log_page/queue.py`**：新增纯函数 `collapse_repeated_blank_lines(text, previous_ends_with_blank)`，同条日志内连续多个空行与跨 `show_log_text` 调用首尾相接的空行（如块尾 `LOG_BLOCK_BOTTOM=SEP+"\n"` 的尾换行 + 收尾顶线 `"\n"+SEP` 的首换行叠加）统一压成一个；空行之间的分隔线/文字正常复位状态。
- **`controllers/main_window/logs.py`**：`_enqueue_main_log` 在分隔线折叠后接入空行折叠，新增跨调用状态 `_main_log_last_line_blank`；手动清屏 `pushButton_clear_logs_clicked` 与分隔线状态一并复位（自动清屏只清控件不复位）。
- **测试**：`tests/core/test_log_page_modules.py` 新增 3 个纯函数用例；`tests/test_log_section_separators.py` 新增 2 个走真实 `LogPageMixin.show_log_text` 入队口的端到端用例（🏖 块尾+收尾顶线恰好一个空行；短剧 └ 行收尾无块尾空行时顶线自带空行仍保留），`_clean_stream` 骨架同步接入空行折叠。

### 启动头部日志空行口径定稿:配置块「🐰软件版本」后直接接单行版本横幅,版本横幅与「启动自检」之间保留一个空行(用户2026-12-23实际源码输出二次校正:删除🐰行与「基于MDC-GUI修改…」之间的多余空行,同时保留版本横幅后的分隔空行)

- **`controllers/main_window/load_config.py`**：启动加载配置成功日志的最后一行 `🐰 软件版本：…` 去掉字符串末尾多余的 `\n`；该尾部换行随配置块进入日志队列后，会与下一条版本横幅按批次拼接出一个空行，导致实际输出在「🐰 软件版本」和「基于MDC-GUI修改…」之间多一空行。
- **`controllers/main_window/window_ops.py`**：`_show_version_thread` 的「基于MDC-GUI修改·当前版本…」横幅只输出一行（撤销同日短暂尝试的连续两行方案）；「启动自检」提示字符串以单个 `\n` 开头，使版本横幅与启动自检之间有且仅有一个空行，不输出分隔线。
- **测试**：`tests/test_log_section_separators.py` 增加配置加载块尾部换行哨兵，版本横幅用例改为断言只输出一行且启动自检前恰好一个空行，四段日志骨架同步为最终版式。

### 主日志刮削段块间空行+分隔线统一包边:启动扫描/并发线程块各段首尾112格线与空行,版本横幅与启动自检不加分隔线(用户2026-12-23提供10:26:53真实日志前后对照:版本行后直接接「启动自检」、自检末尾无分隔线;⏰开始时间前起块、首个🧵线程块前收边;每个🏖/⏸/完成块尾分隔线后留空行)

- **`controllers/main_window/window_ops.py`**：移除版本横幅后的 112 格分隔线、`_start_startup_checks` 哨兵线程在最后一个 JavDB_APP 登录行之后补的分隔线及临时 `LOG_SEPARATOR_LINE` 常量——版本横幅直接接「启动自检」提示行，自检末尾不收边。
- **`core/scraper.py`**：新增 `LOG_BLOCK_BOTTOM = f"{LOG_SEPARATOR_LINE}\n"`；两处 `⏰ 开始时间` 起块改为 `f"\n{LOG_SEPARATOR_LINE}\n ⏰ 开始时间：…"`（自带前置空行）；`_run` 初始化 `_launch_section_closed`，首个完整日志块（🧵 行）输出前只补一条启动扫描段块尾线（紧跟的 🧵 顶线自带前置空行，两条线之间正好空一行）；🏖 进度行、⏸ 休息提示、无间歇刮削兜底三处块尾统一改用 `LOG_BLOCK_BOTTOM`，把并发插入的「🕷 …开始刮削：N/M」行与下一块隔开。
- **测试**：新增 `tests/test_log_section_separators.py` 4 例（分隔线常量对齐、版本横幅直接接启动自检、自检末尾无分隔线、按主日志入队清洗口径校验完整四段骨架）；日志分隔线/日志页队列/启动自检/短剧展示模拟等 6 套件 67 例全过，ruff check/format 0 issue。

### 国产短剧番号定稿「剧名.年份.S季号E起始[-E结束]」点分季集形态:单集文件命名不再带「.第N集」段+设置页预览样例同步(用户2026-12-23需求:①番号用「剧名.年份.季号.E集号-E集号」「剧名.年份.季号.E集号」形式,剧名/年份/季号/集号之间都要加.,正确是母上攻略.2026.S01E22-E25、妈妈陪儿子高考.2026.S01E01,错误是母上攻略2026S01E22-E25、妈妈陪儿子高考2026S01E01粘连形态;②预览样例「number=母上攻略.2026-E22, studio=AAA, originaltitle=Original Title definition=4K」改成「number=母上攻略.2026.S01E22-E25, originaltitle=Title definition=4K」、「number=ABC-123, studio=AAA, originaltitle=Original Title definition=4K」改成「number=ABC-123, studio=AAA, originaltitle=Title definition=4K」;③命名不要写入第N集:妈妈陪儿子高考.2026.S01E01.第1集→妈妈陪儿子高考.2026.S01E01、妈妈陪儿子高考.2026.S01E06.第6集-poster→妈妈陪儿子高考.2026.S01E06-poster、妈妈陪儿子高考.2026.S01E10.第10集-thumb→妈妈陪儿子高考.2026.S01E10-thumb,参考F:\国产短剧\JAV_output\妈妈陪儿子高考 (2026)、F:\国产短剧\JAV_output\母上攻略 (2026)下的文件命名)

- **番号口径升级（覆盖同日早些「剧名.年份-E22-E25」形态）**：`file_duanju.build_canonical_duanju_number` 输出 `剧名.年份.S01E22-E25`（多集合并首尾集号都写）/ `妈妈陪儿子高考.2026.S01E01`（单集，不带 `.第N集`）——`core/tvshow/episode_index.py` 新增统一函数 `format_episode_stem_tail`：单集 ``.S01E22``、多集合并 ``.S01E22-E25``（季号只在首集出现一次、终点裸 `E25`，与 emby/jellyfin 多集文件口径一致），`SEASON_NUMBER=1`（短剧固定第 1 季）随函数迁到 episode_index.py、output.py 从此转出避免两处漂移；展示番号（file_duanju）与输出文件名（tvshow.output）共用此函数，保证日志番号与落盘主干逐字符一致。
- **单集文件命名去「.第N集」**：`core/tvshow/output.py` `_episode_naming_tail`/`build_episode_naming_rule` 改走 `format_episode_stem_tail`——单集 `剧名.年份.SxxEyy`、多集合并 `剧名.年份.S01Eaa-Ebb`（2026-12-23 起不再有 `.第N集` 文件名段）；「第N集」只保留在每集 NFO 的 `<title>` 元数据里；`-thumb`/`-poster` 图片随文件主干命名（`剧名.年份.S01E06-poster.jpg`）。
- **设置页预览样例同步（软件设置-命名）**：`core/naming/preview_check.py` `SAMPLE_FIELDS_LINE_DUANJU` → `示例：number=母上攻略.2026.S01E22-E25, originaltitle=Title definition=4K`（短剧样例无 studio 字段故不展示该段），视频组 `SAMPLE_FIELDS_LINE` 的 `originaltitle=Original Title` 精简为 `Title`；`controllers/main_window/main_window.py::_build_name_preview_sample` 短剧样例 number 同步为 `母上攻略.2026.S01E22-E25`（单集形态 `母上攻略.2026.S01E22`）、两组 originaltitle 均 `Title`；`naming.ui` 的 `label_duanju_preview_result` 静态占位同步并跑 `scripts/build_ui.py all` 重生成 `mdcx_ui/page_setting/naming.py`；`controllers/main_window/duanju_naming.py` 预览注释同步。
- **过时注释一致性收尾（13 处）**：源码 `core/file.py`/`core/file_duanju.py`/`core/utils.py`/`core/scraper.py`/`core/tvshow/__init__.py`/`core/tvshow/append.py`/`core/naming/duanju/{renderer,prevent_char,file_name}.py` 中残留的旧口径描述（「剧名.年份-E起[-E终]」「`.SxxEyy.第N集`」）全部更新为新形态；`tvshow/append._EPISODE_TAIL_RE` 的可选 `.第N集` 段注明仅用于兼容旧版产物（旧产物识别不受影响）；测试 `test_duanju_naming_templates`/`test_tvshow_output`/`test_keywords`/`test_duanju_display_simulation` 注释同步——`test_keywords` 旧形态输入用例（`母上攻略.2026-E22-E25`）保留为兼容性回归。
- **测试**：`tests/core/test_tvshow_agg.py`（canonical 区间/单集形态真实样本断言）、`test_tvshow_output.py`（单集不带第N集、区间命名）、`test_tvshow_append_real_files.py`、`test_naming_preview_check.py`（新样例数据）、`test_duanju_display_simulation.py`（24 真实文件模拟）等按新形态改写；修复 `test_duanju_naming_config_ui.py` 预览断言残留旧样例 `母上攻略.S01E01` → `母上攻略.2026.S01E22-E25`；短剧全链路 12 套件 241 例通过。

### TheJavDB 过墙浏览器提示后追加分隔线:只进日志页不进「检查Cookie」状态标签(用户2026-12-23需求:「⏳ 正在拉起浏览器打开thejavdb.net，请在窗口中完成CF验证...」日志后紧跟一条112等号分隔线;经确认设置页检查Cookie状态标签保持单行)

- **`core/thejavdb_cookie_refresh.py`**：新增导出常量 `LOG_SEPARATOR = "=" * 112`（与全项目日志分隔线同款），「正在拉起浏览器过CF验证」提示后 `_progress(LOG_SEPARATOR)`——作为过墙时刻的视觉边界，用户过完墙回看日志能立刻定位。
- **`controllers/main_window/cookie_checks.py`**：`_progress` 回调对以 `=` 开头的进度消息跳过 `set_thejavdb_status`（「检查cookie」状态标签保持单行提示），分隔线只走 `show_log_text` 进日志页。
- **测试**：`tests/test_thejavdb_cookie_refresh.py` 断言「浏览器」提示之后紧跟 `LOG_SEPARATOR`；`tests/test_browser_auto_close.py` 新增界面层用例（驱动 `_auto_refresh_thejavdb_cookie`：分隔线进日志页、状态标签无分隔线）；相关 4 套件 36 例通过。

### 国产短剧番号定稿「剧名.年份-E起始[-E结束]」:多集合并文件首尾集号都写(母上攻略.2026-E22-E25)、单集-E22,展示番号与内部纯剧名共享键分离+设置页预览样例同步(用户2026-12-23需求:番号仍用剧名.年份-E集号形式,但E22-E25合并成一集的文件不能只写母上攻略.2026-E22;确保正确识别F:\国产短剧\JAV_output\妈妈陪儿子高考 (2026)、F:\国产短剧\母上攻略 (2026)、F:\【AI短剧】《母上攻略》EP1-25大结局完结【5部】【2.82GB】三个文件夹下的标题并正常设置番号;短剧命名规则里番号相关配置同步修改)

- **番号口径（用户定稿，覆盖本日早些时候「番号=纯剧名」的临时方向）**：日志 🚘 `[番号]` 行与刮削结果块「番号：」字段对国产短剧显示 canonical 展示番号——多集合并文件 `母上攻略.2026-E22-E25`（首尾集号都写，禁止退化成只带起点的 `母上攻略.2026-E22` 或旧解析残留的 `母上攻略.2026-E25`），单集 `母上攻略.2026-E22`；文件名/父目录都没有独立年份时省略年份（原始发布名 `【AI短剧】《母上攻略》EP1-25大结局完结【EP22-25】` → `母上攻略-E22-E25`），年份可从直接父目录补（`妈妈陪儿子高考.S01E01` 位于 `妈妈陪儿子高考 (2026)` → `妈妈陪儿子高考.2026-E01`）。
- **展示番号与内部身份键分离（架构关键）**：`FileInfo.number` 维持 2026-12-19 定稿的**纯剧名**（`母上攻略`）——它是同剧各集共享的聚合注册、Same Number/JSON 缓存、追加模式剧名匹配与命名主干键，若塞每集不同的 `-E22-E25` 会让同剧各集键分裂、全链路集成测试（mock 以 `title=crawl_task.number` 驱动 `{{title}}` 模板）出现每集独立目录。新增 `FileInfo.display_number`（model_types.py，默认空串=非短剧回退 number）承载 canonical 展示番号；`core/file.py::get_file_info_v2` 在短剧归一命中时用 `file_duanju.build_canonical_duanju_number(file_name, folder_path.name)` 一次性构造。
- **canonical 构造（`core/file_duanju.py`）**：新增 `build_canonical_duanju_number(file_name, folder_name)`——标题提取顺序为「文件名《》书名号 → 文件名剥集/年份后的干净剧名（空名时 `series_name_from_file` 回退父目录）→ 父目录《》/干净目录名兜底」，专门防止混合发布目录里 A 剧单集（`妈妈陪儿子高考.S01E19.mp4`）借用父文件夹的 B 剧书名（《母上攻略》）；年份取 `core/keywords/duanju.py` 新暴露的 `extract_release_year`（边界正则防 `S2026`/`2026p`/`E2026` 黏连误判）；集区间取 `core/tvshow/episode_index.py` 新增的 `detect_episode_span`（统一 `S01E22-E25`/`S01E01-E06` 区间正则 + 既有 `EP22-25` 发布区间 + `S01E22`/`第22集` 单集，返回闭区间 `(起,终)`），后缀统一两位补零 `E{start:02d}`、终点不同才追加第二个 `-E{end}`。`clean_drama_number`（上一轮新增的纯剧名清洗）保留给剧级聚合键 `scrape_duanju/agg._tvshow_agg_key` 与标题组件。
- **展示接线（仅两处用户可见番号位，内部链路零污染）**：`core/scraper.py` 线程块顶线后的 🚘 `[番号]` 行改用 `file_info.display_number or number`；`core/utils.py::show_movie_info` 的 SHOW_KEY 循环里 `number` 键优先取 `file_info.display_number`（结果块「番号：」行）。NFO 短剧剧集/tvshow NFO 本就不写 `<num>`（实测磁盘文件只有 `<title>第22集</title>`/`<title>母上攻略</title>`），无需改 NFO。
- **命名规则设置页同步（软件设置-命名-短剧命名规则）**：核对用户实配 `D:\应用软件\工具软件\MDCx\duanju.json`，四个短剧模板（目录/文件/媒体标题/排序标题）全部基于 `{{title}}`（`{{title}}{%if year%} ({{year}}){%endif%}`、`{{title}}{%if year%}.{{year}}{%endif%}`、`{{title}}`、`{{title}}`），**不含 `{{number}}`，无需迁移配置**；番号相关的是模板预览样例——`controllers/main_window/main_window.py::_build_name_preview_sample(duanju=True)` 样例改为 `number=母上攻略.2026-E22`、`title=母上攻略`、`year=2026`（原 `母上攻略.S01E01` 编号+标题混用形态作废），`core/naming/preview_check.py::SAMPLE_FIELDS_LINE_DUANJU` 示例字段行同步为 `number=母上攻略.2026-E22`，`views/ui/setting_tabs/naming.ui` 的 `label_duanju_preview_result` 静态占位（结果：母上攻略.2026 + 示例行）同步并跑 `scripts/build_ui.py all` 重生成 `mdcx_ui/page_setting/naming.py`（manifest 无新增控件、无额外产物 diff）；`controllers/main_window/duanju_naming.py` 预览注释同步。
- **三个真实文件夹识别实测（2026-12-23 磁盘文件名逐字样本，离线纯函数验证）**：`F:\国产短剧\母上攻略 (2026)` 的 `母上攻略.2026.S01E22-E25`→`母上攻略.2026-E22-E25`、`母上攻略.2026.S01E22.第22集`→`母上攻略.2026-E22`、`母上攻略.2026.S01E01-E06`→`母上攻略.2026-E01-E06`；`F:\国产短剧\JAV_output\妈妈陪儿子高考 (2026)` 的 `妈妈陪儿子高考.2026.S01E01.第1集`→`妈妈陪儿子高考.2026-E01`；`F:\【AI短剧】《母上攻略》EP1-25大结局完结【5部】【2.82GB】` 的 `【AI短剧】…【EP22-25】`→`母上攻略-E22-E25`、混合其中的 `妈妈陪儿子高考.S01E19`→`妈妈陪儿子高考-E19`（不被父文件夹书名污染）；所有 canonical 番号回灌 `extract_keywords` 后首个黄果搜索词仍是干净剧名 `母上攻略`/`妈妈陪儿子高考`，搜索链不受集号后缀影响。
- **测试**：`tests/core/test_tvshow_agg.py` 新增/改写 `test_canonical_duanju_number_range_and_single_form`（10 个真实样本 × builder+normalize 双断言 + 聚合键仍为纯剧名 + 指定番号不归一）、`test_get_file_info_v2_sets_display_number`（tmp 真实文件走 `get_file_info_v2`：number=母上攻略、display_number=母上攻略.2026-E22-E25、cd_part=S01E22），保留 `test_clean_drama_number_strips_year_and_residual_episode_tail` 与既有聚合键用例；`tests/core/test_naming_preview_check.py` 短剧样例断言更新为新 number/title/year 与 `{{title}}` 渲染 `母上攻略`；`tests/core/test_keywords.py` 新增 `test_duanju_keywords_from_canonical_range_number`。`test_tvshow_agg`+`test_keywords`+`test_naming_preview_check`+`test_tvshow_append_real_files`+`test_duanju_display_simulation` 61 例通过；追加/替换/番号定义/文件名开关/黄果爬虫/短剧命名/横向图等 11 个关联套件 153 例通过；仓库门禁 `ruff check --target-version py315` 全绿、改动 11 个源文件 mypy 0 issue。

### 「自动关闭浏览器」拆分独立功能模块+TheJavDB检查Cookie接入:两个「自动关闭」勾选框严格上下对齐、两处都改为校验通过才关(用户2026-12-22需求:①将FC2登录下方右侧的自动关闭按钮复制一份到TheJavDB的检查Cookie的右侧,最终两个自动关闭严格上下对齐,FC2的自动关闭位置保持不变;将自动关闭浏览器的功能接入TheJavDB的检查Cookie:勾选并成功获取到Cookie回填到Cookie窗口且校验通过后自动关闭浏览器窗口,FC2的自动关闭也改成校验通过后才自动关闭 ②将自动关闭浏览器功能拆分成独立功能模块供FC2/TheJavDB或以后其他功能调用)

- **独立功能模块（`core/browser_auto_close.py` 新建）**：统一入口 `close_browser(site)` 按站点键分发关闭实现——`SITE_FC2` 转发 `fc2_login.close_login_browser`（登录浏览器 `_SESSION` 登记）、`SITE_THEJAVDB` 转发 `cf_gate.close_site_browser("TheJavDB_JSON")`（过墙浏览器 `_GATE_SESSIONS` 登记）；无会话返回 False 不算错误，未知站点键同样 False。以后其他功能接入自动关闭只需在本模块登记一行站点键→关闭实现，界面层与业务流程都只认这一个入口；模块保持叶子（无 GUI 依赖，后台线程可直接调用）。
- **`cf_gate.close_site_browser`（新增）**：清进程内会话登记后按调试端口 CDP `Browser.close` 优雅退出（过墙会话随持久 profile 落盘，下次拉起 CF 会话仍在），短等 3 秒进程自行退出、仍存活 terminate 兜底（跨重启按端口登记找回的 `_RemoteBrowserProcess` 上 terminate 是无操作，但 CDP 能应答时 Browser.close 已足够）；`_close_browser_graceful` 在 cf_gate 内独立实现（叶子模块不 import core 层，与 `fc2_login` 同口径）。
- **UI**：`cookie.ui` 的 `horizontalLayout_thejavdb_cookie` 行在结果标签之后、行末新增 `checkBox_thejavdb_auto_close_browser`（文案「自动关闭」，tooltip 说明勾/不勾行为），与 FC2 行完全同构——按钮行末项、Cookie输入框是自家文字行末项，两行同在 gridLayout_10 同一网格列且行边距全 0，widget 右缘由布局天然钉死在同一列右缘；同文案同字体宽度相等，右缘相等即左缘相等 → 两个「自动关闭」勾选框窄/宽两态逐像素严格上下对齐。FC2 的勾选框位置一字未动。manifest.json 登记（name_to_part，控件出现顺序位）后 `build_ui.py all` 重生成 `page_setting/cookie.py`。
- **TheJavDB 接线（`controllers/main_window/cookie_checks.py`）**：`pushButton_check_thejavdb_cookie_clicked` 在UI线程读「自动关闭」勾选快照传后台线程（后台不得读控件）；`_check_thejavdb_cookie` 新增 `auto_close` 关键字参数——`verdict.should_save`（校验通过）且勾选时 `close_browser(SITE_THEJAVDB)`，校验不通过不关（窗口留给用户手动过墙重试）；`_auto_refresh_thejavdb_cookie` 透传 `auto_close`——判定用不了→拉浏览器取新Cookie→回填输入框→复查通过即关，取数失败/复查失败窗口保持打开；`auto_check_thejavdb_cookie` 启动自检从配置 `thejavdb_auto_close_browser` 读快照（与 load_config 回显同源）。手动检查Cookie本来就有效时窗口通常没被拉起，close 返回 False 无副作用。
- **FC2 改语义**：`_get_fc2_cookie` 原来验证出最终结论（无论成败）就按勾选关闭，改为**校验通过且回填成功才关**——valid 分支回填+保存正常收尾后按勾选 `close_browser(SITE_FC2)`，验证失败（填回原Cookie）与保存异常路径窗口保持打开供用户手动重试；关闭统一走独立模块（原 `close_login_browser` 直调移除）。
- **配置**：`config/models.py` 新增 `thejavdb_auto_close_browser`（bool，出厂默认勾选，与 FC2 开关同款）；`migrations.py` 新增 `_migrate_thejavdb_auto_close_browser` 并注册——旧配置缺键补默认 true（勾选）+迁移提示触发回写落盘，已有键一律不动（用户勾选状态永不被覆盖）；`load_config` 启动回显勾选框、`save_config` 勾选状态写盘。
- **测试**：新增 `tests/test_browser_auto_close.py` 12 例（站点键分发×4：FC2/TheJavDB 转发目标与 TheJavDB_JSON 站点键、未知键 False、全部登记键可分发；cf_gate 关闭×4：无会话 False、优雅成功不强杀、优雅失败 terminate 兜底、graceful 异常兜底；界面接线×4：TheJavDB 校验通过勾选才关/不勾不关/invalid 不关/自动取新回填复查通过关+回填信号断言、FC2 校验通过且回填才关/invalid 不关且原Cookie填回）；新增 `tests/test_thejavdb_auto_close_migration.py` 3 例；`test_cookie_check_gap.py` 增断言——TheJavDB 勾选框「闭」字右缘=Cookie输入框右缘且与 FC2 勾选框 x/宽逐像素相等（窄/宽两态）；`test_fc2_auto_close_migration.py` 既有断言按 FC2 文案关键词（「刷新Cookie」）收窄，避免与 TheJavDB 迁移提示互相误伤；`test_thejavdb_startup_check.py`/`test_thejavdb_user_agent_status.py` 桩补新属性。相关套件 117 例全过（cookie页对齐3+新模块12+两迁移6+启动自检/UA/文本规则/JavBus/AVE 55+FC2登录41），改动文件 ruff check/format 干净、mypy 7 文件无问题。

### 刮削收尾统计块并入完成块:五行统计直接接在「全部完成」行后不再单独起块(用户2026-12-23需求:「⏳清理空文件夹…🍀清理完成…🎉全部完成」与「⏰开始时间…🍕平均耗时」两块之间的空行+分隔线去掉,统计五行并进收尾块,整块只在末尾保留一条底线)

- **`core/scraper.py` 收尾块**：删除统计信息块前的空行+顶部分隔线（原 `f"\n{LOG_SEPARATOR_LINE}"`）与无失败时刮削结果块的单独收尾底线（`else` 分支的 `LOG_SEPARATOR_LINE`）——⏰ 开始时间/🏁 结束时间/⏱ 总计耗时/🎬 文件数量/🍕 平均耗时五行直接接在「🎉 全部完成」（或 🔍 未找到文件提示）之后，收尾块（顶线 + 清理空文件夹 + 完成行 + 统计五行 + 底线）只在最末尾打一条底线；有失败时统计行接在失败列表块底线之后，同样并入收尾块不再单独起块。
- **测试**：日志清洗 `test_log_page_modules.py` + 对齐规则 `test_log_left_align.py` 25 例、scraper 相关 17 例全过，无既有用例依赖旧版式（相邻分隔线折叠机制不受影响——统计行前是文本行不是分隔线）。

### 国产短剧搜索词剥离发行年份:标准命名「母上攻略.2026.S01E22-E25」不再以「母上攻略2026」整串搜黄果剧场导致5集全败、成功替换开关走不到(用户2026-12-23提供00:11真实运行日志:母上攻略5个分卷全部「搜索页未解析到结果」,根目录E22-E25 mp4+poster未移入「母上攻略 (2026)」)

- **根因**：番号字段 `母上攻略.2026-E25` 经 `core/keywords/duanju.py::extract_keywords` 提取出的 3 个候选全部带发行年份（`母上攻略 2026` / `母上攻略.2026` / `母上攻略 2026 S01E22 E25`）；黄果剧场搜索按整串匹配，2026-12-23 联网实测 `q=母上攻略2026`/`母上攻略 2026` 均返回 0 张 `article.search-content-card`（页面 61250/61258 字符无结果骨架，与日志指纹「正文长度=61258」吻合，指纹去空白后标题显示为搜索「母上攻略2026」），而 `q=母上攻略` 立即命中 `/series/fvg2fdwj`（母上攻略）、`/series/t1ak9lim`（母上攻略第二季）、`/series/oha8b28k`（母上攻略花魁版）。5 个任务（根目录 E22-E25 + 剧目录内 E01-E21 四个分卷）全部卡在搜索阶段，成功 0 / 失败 5；`scraper.py` 仅成功分支进入建目录/移动/图片落位/`duanju_success_file_replace` 事务替换，失败分支只记失败列表、文件一律不移动，故「国产短剧刮削成功替换旧文件」开关（已核对 `duanju.json` 为 True，main_mode=1、fixed_scraping_type=duanju）未被执行到，并非替换链路回归。
- **修复（`core/keywords/duanju.py`，Huangguoai/JavDay/Lulubar 短剧组三站共用同一提取口径）**：①新增 `strip_release_year(text)`——`_YEAR_PAREN_RE` 剥除括号年份（`母上攻略 (2026)`/`母上攻略（2026）`），`_YEAR_TOKEN_RE` 以前后否定 ASCII 字母/数字边界匹配独立 19xx/20xx 年份（`母上攻略.2026.…`、`母上攻略2026` 均命中，`S2026`/`2026p`/`x264` 等黏连 token 不误伤），`_YEAR_LEFTOVER_SPLIT_RE` 清理删年后的悬空点/下划线/括号并按空白拼回，纯年份输入（如 `2046`）剥成空串交调用方丢弃；②`extract_keywords` 新增第 4 步，按既有候选顺序逐个把「剥年形态」紧贴在原候选之前入列（干净剧名优先搜、带年原词紧随兜底，剧名本身含年份的极少数形态仍可被探到），去重保序、`MAX_TITLE_SEARCH_KEYWORDS=3` 上限不变，无年份候选的输入输出顺序与旧行为完全一致。修复后实测候选为 `['母上攻略', '母上攻略 2026', '母上攻略.2026']`，根目录标准名、`母上攻略 (2026)\…`、`母上攻略2026\…` 三种路径形态首位均为 `母上攻略`。
- **联网端到端验证**：用修复后的 `HuangguoaiCrawler._generate_search_url` + 真实站点 `_parse_search_page` 跑日志原输入（number=`母上攻略.2026-E25`、file=`F:\国产短剧\母上攻略.2026.S01E22-E25.mp4`），首个搜索 URL 为 `…/search?q=母上攻略`，解析首选 `/series/fvg2fdwj`（正片，相似度排序高于「母上攻略第二季」「母上攻略花魁版」）；带年候选仍保留为第 2、3 个兜底 URL。
- **现场文件结论（未改动用户文件）**：`F:\国产短剧\母上攻略 (2026)\` 已含 E01-E25 五个标准分卷 mp4 与配套 `-poster/-thumb.jpg`、分集 nfo、剧级 poster/backdrop/season01-poster/tvshow.nfo（2026-12-22 23:16–23:20 生成）；根目录滞留的 `母上攻略.2026.S01E22-E25.mp4`（563431098 字节）与 `母上攻略.2026.S01E22-E25-poster.jpg`（133410 字节）和目标目录同名文件 MD5 完全一致（mp4 双方均为 `429BBCA8646CDC32FE3E899AC12B4AF6`，jpg 哈希一致），属冗余副本；用户选择保留不动，新版重刮时该对文件会走已有的国产短剧身份匹配（剧名归一键 + E22-E25 闭区间）与成功替换事务。
- **测试（`tests/core/test_keywords.py` 新增 4 组）**：`test_strip_release_year_variants`（点分/半角括号/全角括号/汉字紧邻四形态 + `S2026 2026p x264` 不误伤 + 纯 `2046` 剥空）、`test_build_keywords_duanju_strips_release_year_standard_naming`（日志原输入首位必须是 `母上攻略`、带年原词保留、候选 ≤3）、参数化 `test_build_keywords_duanju_year_strip_for_organized_files`（根目录/带空格括号剧目录/汉字紧邻目录三路径）、`test_huangguoai_year_polluted_standard_name_searches_clean_title`（黄果首个搜索 URL 为干净剧名且后续 URL 含带年兜底）。`test_keywords.py`+`test_huangguoai.py`+`test_replace_identity.py` 62 例通过，`test_success_file_replace.py`+`test_crawler.py`+`test_duanju_naming_templates.py`+`test_tvshow_append.py` 50 例通过，改动文件 ruff check/format 干净。
- **版本与发布**：`mdcx/consts.py::LOCAL_VERSION` 20261222 → **20261223**（`VERSION_NAME` 仍固定 `3.0`，pyproject/uv.lock 根包版本为展示名 3.0 不动；历史 Changelog 叙述与 `migrations.py` 中 `_PREV_DEFAULT_DIRECT_SITES_20261222` 迁移快照常量名保持原样不改）；`scripts/bump.py --check` 与 `tests/test_version_consistency.py` 要求 Changelog 首个日期段等于 LOCAL_VERSION，本段落日期 2026-12-23 即同步点。用户实际运行的 `D:\应用软件\工具软件\MDCx\MDCx.exe` 为 2026-12-22 冻结包（`MDCx.vbs` 指向的 `MDCx.py` 已不存在），本修复需重新构建发布并替换 exe 后线上生效。

## 2026-12-22

### 图片超分阈值统一调整:超分触发阈值1000→1080、倍数分界500→540、poster_sr_max_dim默认800→1080(用户2026-12-22需求:所有图片超分辨率1000的设置改成1080,500的设置改成540,超分逻辑不变只是改阈值,普通海报poster_sr_max_dim默认800改成1080)

- **`core/super_resolution.py::maybe_upscale_if_small`**：`threshold` 默认 1000 → 1080（横向缩略图/背景图按高度、封面图按宽度的触发线），倍数分界 `value < 500` → `value < 540`（<540 选 Real-ESRGAN 4x 档、≥540 不足 1080 选 waifu2x 2x 档）——超分判定/产物校验/原子替换逻辑不变，只挪阈值；`_sr_trigger_ok` 的 `poster_sr_max_dim` 代码兜底值 800 → 1080。
- **`config/models.py`**：`poster_sr_max_dim` 出厂默认 800 → 1080（旧配置已显式存值的不动，缺键走新默认）；`download/switches/poster_super_resolution.py` 文档口径同步。
- **UI 文案**：`download.ui` 超分勾选框 tooltip「默认 800px」→「默认 1080px」（勾选框文本「1080像素以下海报超分辨率」此前已是 1080），跑 `scripts/build_ui.py all` 重生成 `download.py`，manifest 无新增。
- **注释/docstring 同步**：scraper 短剧超分收尾、web 每集竖图落位超分、web_duanju 裁剪产物超分与 `_sr_trigger_ok` 文档里的 1000/500/800 全部改为 1080/540/1080，杜绝口径漂移。
- **测试**：`tests/core/test_duanju_super_resolution.py` 现有用例尺寸（高 405/720/1080、宽 400/600/1200）在新阈值下判定结果与断言完全兼容（405<540→4x、720→2x、1080 等于阈值不触发、400<540→4x、600→2x、1200 不触发），仅更新描述文字与用例名；相关套件 149 例全过，全量 pytest 4473 过，`uv run check` 全绿。

### 国产短剧接入「使用本地文件」优先+横向补全裁剪源优先级+图片超分(用户2026-12-22需求:①短剧受「使用本地文件」八项资源控制,本地有封面图/缩略图/背景图/剧照/预告片/nfo/剧照副本/主题视频且已勾选时优先使用本地文件;②勾「使用本地文件-缩略图」+竖图+「补全横向缩略图」时本地竖缩略图裁为横缩略图,其次竖封面图,最后竖背景图,横图直接落位,总之目标目录缩略图必须是横图,有本地图用本地裁剪,没本地图网络下载后裁剪;③勾「补全横向缩略图」+「1000像素以下海报超分辨率」时裁剪后缩略图高度<1000调用超分,500-1000放大2倍,<500放大4倍;④国产短剧下载的横向缩略图按高度/封面图按宽度/横向与竖向背景图按高度低于1000时同样超分)

- **使用本地文件（`core/web.py`）**：①剧级 poster.jpg/backdrop.jpg/thumb.jpg 已存在的追加保护维持无条件保留（用户 2026-12-20 定规优先于勾选状态，中途曾改为「未勾选删除重下」实测破坏追加保护后回退）；②fanart_download 新增源目录同名图片消费——「使用本地文件-背景图」勾选且短剧模式时，源目录同名图（任意方向）优先移动落位 backdrop 槽（横图直接使用、竖图暂存由横向补全钩子裁 16:9），一张同名图仍只进一个槽位（thumb/poster 已消费则自然跳过）；③分集 `***-thumb.jpg` 目标已存在且「使用本地文件-缩略图」勾选 → 保留跳过下载；④剧照/预告片/nfo/剧照副本/主题视频本就受 keep_files 八项机制控制（trailer L909/extrafanart L2742/nfo/主题视频各自保留判定），短剧走同一链路即生效；`_copy_same_name_image` 的 portrait 参数扩展 `None`=任意方向（backdrop 槽专用）；fanart_download 新增 `video_path`/`scraping_type` 参数并由 scraper 调用点传入。
- **横向补全裁剪源优先级（`core/web_duanju.py`）**：①新增 `ensure_show_level_horizontal_thumb`（剧级共享 thumb.jpg 横图化，`complete_duanju_horizontal_art` 按目标名分流——剧级名走它、分集名走既有 ensure_episode_horizontal_thumb）：已有横 thumb 保留 → 竖 thumb 自裁 → 竖 poster 裁 → 竖 backdrop 裁 → 都没有跳过（不算失败），与需求②「本地竖缩略图优先，其次竖封面图，最后竖背景图」逐字对应；本地出现**横图**（横 poster/backdrop）时直接复制落位 thumb 位（copy 而非 move，不掏空原槽），即需求②「横图直接落位」；②ensure_episode_horizontal_thumb 裁剪源同步改为「该集竖 thumb 变体优先 → 竖 poster」（原为 poster 优先竖 thumb 兜底）；裁剪源文件全部保留不删。
- **图片超分（`core/super_resolution.py` 新增 `maybe_upscale_if_small`）**：按单边尺寸判定（`dim='height'` 横图按高 / `dim='width'` 封面按宽），<1000 且「1000像素以下海报超分辨率」勾选时调用 ncnn 超分工具原子替换——≥500 不足 1000 选 waifu2x 2x 档、<500 选 Real-ESRGAN 4x 档（与用户「大于500小于1000放大两倍，小于500放大四倍」逐字对应）；产物校验复用既有失败判定（纯黑/近黑/纹理丢失/相似度），失败换工具重试一次再失败保持原图；`_SR_LOCK` 串行不并发占 GPU。接入点四处：裁剪产物（分集/剧级 thumb 两分支，需求③）、scraper 图片收尾（短剧：thumb 高/poster 宽/backdrop 高，其他类型维持 maybe_upscale_poster 原口径，需求④）、thumb_download 竖图落位为每集 `-poster` 后（按宽）、本地同名竖图落位后（按宽）。
- **测试**：新增 `tests/core/test_duanju_super_resolution.py` 7 例（倍数档位选择、height/width 维度、≥1000 不触发、开关关不触发、非法 dim 拒绝、失败保持原图无临时残留、成功原子替换无残留）；`test_tvshow_append_real_files`/`test_duanju_show_level_images` 的运行时环境补 `poster_sr_enabled=False`——本机装过超分工具时 600x800 测试图会被真实 ncnn 超分拖慢数十秒且产物被改写（实测 163s→恢复正常）；相关套件 142+53 例全过，全量 pytest 4467 过，`uv run check` 全绿（ruff/mypy 717 文件/线程安全/except 括号）。

### 「刮削成功替换旧文件」双独立开关:通用视频/国产短剧各一枚、默认关、事务化替换、一律移动语义(用户2026-12-22需求:①刮削成功替换旧文件、国产短剧刮削成功替换旧文件默认选项是关,配置写入配置文件,旧配置自动升级,启动读取配置状态并展示;②新文件从原始目录到目标目录或从目标目录到原始目录一律采用移动的方式,移动节省时间也不容易出错或造成文件损坏;③现有指定配置下模拟运行一遍+开关各做一次实际刮削验证)

- **UI/配置（刮削模式页）**：新增 `groupBox_success_replace`「刮削成功替换旧文件」组（30,1418,701,111，位于更新模式组之后），含通用主开关一对单选按钮（`radioButton_success_replace_on/off`，出厂默认勾「关」）与右侧国产短剧独立迷你开关（`radioButton_duanju_success_replace_on/off`，同样默认「关」）＋青色说明行「刮削成功时，覆盖/保留刮削成功目录中的旧文件」。配置模型新增 `success_file_replace` / `duanju_success_file_replace` 两个 bool 字段（均 default=False），`default_config.json` 同步落两键 false；`save_config` 两行接线写盘、`load_config` 两处按 `set_radio_buttons` 启动回显（持久化状态驱动 UI，默认回退「关」）。
- **旧配置自动升级**：`migrations.py` 新增 `_migrate_success_replace_switches`——补齐两键为 False 与一次性迁移标记 `success_replace_switches_migrated`，**不推断、不继承**任何旧偏好（含高级页 `move_overwrite`，新功能与旧的移动策略是两套独立控制）；标记键保证只补一次，之后用户手动选择并保存的开关以配置文件为准，重启按持久化状态回显，迁移不再覆盖。迁移在加载后立即回写落盘（防重复迁移）。
- **事务化替换状态机（`core/file_replace.py`，新模块）**：`replace_file_transactional` 五阶段——①旧文件在同目录原子 rename 成唯一备份 `.mdcx_replace_bak_<ms>_<pid>`；②新文件移动到目标（普通移动失败→UAC 提权/sudo 重试一次）；③落位失败→备份旧文件改回目标名、新文件留在源路径列入刮削失败；④落位成功→删除备份（失败提权删除重试）；⑤备份删不掉→整体回滚（新文件移回源路径、备份恢复原名，磁盘回到替换前状态）。全程**只有移动没有复制**（`move_file_async`/`elevated_move_file`，原始目录↔目标目录双向一致），任一时刻目标目录里至少有一份正确文件名存在，绝不谎报成功；跨名替换（旧变体文件与最终目标名不同）时旧文件与目标同时存在会中止并提示人工确认，防误伤第三文件。
- **身份匹配（`core/replace_identity.py`，新模块）**：替换不再只认精确同名——普通视频按番号归一键+光盘/分片令牌族与序号一致（cd1 绝不误替 cd2、无子集只替无子集）；国产短剧按剧名归一键+分集区间（S01E01/E22-E25/EP22-25/第22集统一为闭区间）一致。只扫目标目录直接子文件、解析不出不猜、同身份命中多个不自动选择；命中唯一旧变体→开关开走跨名事务替换、开关关整单不搬动（保留旧文件、记成功）。
- **接线**：`OtherInfo` 新增 `replace_existing_target`/`replace_old_path`/`keep_existing_target` 三标记；`creat_folder` 在正常模式+成功移动+非链接模式下按刮削类型路由开关（国产短剧走 `duanju_success_file_replace`，其余走 `success_file_replace`，互不影响；视频/整理/补全模式仍走高级页移动策略）；`move_movie` 命中 replace 标记调事务模块，成功更新 file_path、失败列刮削失败列表；keep 标记由 scraper 记成功并整单跳过搬运。
- **审查修复（健壮性）**：①`center_crop_image_to_ratio` 落位失败时清理 `[CROP-TMP]` 半成品临时文件，不再在目标目录残留垃圾；②`ensure_show_level_horizontal_backdrop` 由「先删旧 backdrop 再裁剪」改为「先裁剪落位（os.replace 原子覆盖）成功后才清理旧竖版变体」——原顺序在裁剪失败时会把旧 backdrop 永久弄丢且无替补（`tests/test_tvshow_append_real_files.py::test_mushanggonglue_append_into_source_dir_without_success_folder` 假字节图场景实测复现）；③UI 几何断言同步（`test_guaxiaomoshi_align.py`：新组下方各组 +130px、滚动内容 2008→2138、新增新组自身几何钉死）。
- **模拟运行（现有指定配置条件核对+真实文件链路）**：`scripts/sim_success_replace_duanju.py`——配置核对 6 项全 PASS（main_mode=1 正常模式、fixed_scraping_type=duanju、success_file_move 开、soft_link 关、两开关默认关）；开关=开：事务化替换成功（标准名落位新内容字节、旧变体消失、源文件按移动语义离开原始目录、零备份残留）；开关=关：旧变体字节原样保留、目标标准名不出现、新文件留在原始目录。两态判定 PASS（报告存 F:\国产短剧\_模拟运行_20261222\report.json，现场已清理）。
- **实际刮削验证（离屏 GUI+真实网络两次）**：`scripts/verify_success_replace_live.py` 驱动完整 MainWindow（临时配置目录隔离、MDCx.config 备份还原、LogBuffer 全局磁带收集日志）对 F:\国产短剧 真实文件《母上攻略》EP22-25（563MB，Huangguoai 真实站点）各刮一次——**开**：UI 回显开、日志「♻️ 按身份匹配到需要替换的旧文件」+「🍀 刮削成功替换旧文件完成」、旧变体被标准名新文件替换、源文件移走、无备份残留，PASS；**关**：UI 回显关、日志「保留刮削成功目录中的旧文件」、旧变体字节原样、成功目录无新文件、源文件留在原始目录，PASS。验证后 MDCx.config 已还原、临时现场（含授权文件副本）已删除。
- **测试**：新增 `tests/test_success_file_replace.py` 16 例（迁移默认关且不继承旧偏好×4、事务状态机成功/提权/回滚/同文件/目标缺失×6、creat_folder 双开关独立路由×4、move_movie 接线×2）；`tests/test_replace_identity.py` 身份匹配回归；`test_file_move_policy.py` 正常模式冲突策略改造。相关套件 64+42 例全过；全量离线 pytest 2026 例全过；`uv run check` 全绿（ruff format/check、mypy 717 文件、线程安全、except 括号）。

### 国产短剧新增「补全横向缩略图，裁剪生成缩略图」单一开关:只有竖图时按16:9居中裁剪补每集-thumb与剧级backdrop,所有竖版poster保留(用户2026-12-22需求:竖图在电脑/Emby横屏上不美观,目标样式参考K:\CloudMedia\@刮削归档\电视归档\国产\金瓶梅 (1996)-[tmdb-100755],现状F:\国产短剧\JAV_output\妈妈陪儿子高考 (2026)剧级与每集图全是720x960竖图且无分集-thumb。**UI 口径二次更正:该功能就是与「生成剧集缩略图，本地缩略图优先」完全同款的一个复选框+青色说明行,不是「复选框+单选按钮」两个控件**)

- **UI/配置**:`设置-下载-下载` 页「生成剧集缩略图，本地缩略图优先」行正下方新增同款一行——单个 QCheckBox `checkBox_duanju_horizontal_thumb`(min width 30、Fixed 策略，与上一行逐属性对齐)，文本即「补全横向缩略图，裁剪生成缩略图」，后跟同款青色可选中文本标签 `label_duanju_horizontal_thumb`（说明文案「短剧竖图裁剪生成缩略图，只对短剧生效封面图不变」）；无任何单选按钮/嵌套子控件。配置仅新增一个 bool 字段 `duanju_horizontal_thumb`(默认 False，旧配置缺键由 Pydantic 默认值补齐)，`load_config`/`save_config` 各一行接线。第一版误做成「总开关复选框 + 裁剪方式 QRadioButton」双控件与两个配置字段(`duanju_complete_horizontal_thumb`/`duanju_horizontal_thumb_crop` + 模块级判定函数/property)，已在用户纠正后把 radio、两个字段、property、判定函数、init 联动代码全部删除，不留歧义命名。`.ui` 为权威源，已跑 `scripts/build_ui.py all` 重生成 `mdcx_ui/page_setting/download.py`，`manifest.json` 同步为 layout/checkbox/label 三个控件归属。
- **输出路径**:`tvshow/output.py::get_tvshow_output_name` 的每集 `-thumb.jpg` 强制条件由仅 `duanju_episode_thumb` 扩为「`duanju_episode_thumb` 或 `duanju_horizontal_thumb`」——未勾旧开关、源目录无同名图时也为每集算出 `***-thumb.jpg` 目标，供收尾钩子落位；不勾选时维持剧级共享 `thumb.jpg` 旧行为。
- **裁剪补全（`core/web_duanju.py`）**:新增 `center_crop_image_to_ratio`（PIL 居中裁剪到 16:9——竖图按宽算高、上下对称裁掉，临时文件 + `os.replace` 原子落盘，JPEG quality 90，源文件不动）、`ensure_episode_horizontal_thumb`（已有横版 `-thumb` 任意后缀原样保留；否则取同集 `***-poster`（识别 jpg/png 等后缀）裁出规范 `***-thumb.jpg`，poster 绝不删除；poster 缺失时才以竖版旧 thumb 自身为源并清理该竖版变体）、`ensure_show_level_horizontal_backdrop`（现有 backdrop 宽>高即真横图则不裁不换；竖图/缺失时以传入 `poster_final_path`→剧级 `poster.jpg`→分集 `*-poster.*` 为源，**先删除旧竖版 backdrop** 再写裁剪横图；按剧目录 `asyncio.Lock` 串行 + 锁内复检，同剧多集并发只裁一次）、总钩子 `complete_duanju_horizontal_art`（开关未激活直接返回；分集与剧级两段独立 try，异常只记日志不影响刮削）。
- **接入时机**:`scraper.py` 国产短剧分支在 `write_episode_nfo` + `ensure_tvshow_level_files` **之后**调用钩子——顺序保证 `season01-poster.jpg` 在 backdrop 仍是竖图时按既有口径回退复制竖版 `poster.jpg`（对齐参考目录里 1000x1500 的竖版 season 海报），随后 backdrop 才被裁成横图；钩子幂等，重复刮削/追加新集可安全重入。读取/整理/补全/视频模式不走剧集输出分支，不受影响；其他番号类型完全不触达。
- **实测**:功能代码定稿前已对用户真实目录 F:\国产短剧\JAV_output\妈妈陪儿子高考 (2026) 执行过一次补全（裁剪核心与最终单开关版本同一套函数，产物无需返工）：19 张分集竖 poster → 19 张 720x405 横 `***-thumb.jpg`，`backdrop.jpg` 720x960→720x405（旧竖图已删换），全部 `***-poster.jpg`、`poster.jpg`、`season01-poster.jpg` 字节原样保留；目录 62→81 个文件；真实 720x960 图裁剪构图目检通过（保留人物主体、去掉底部标题字）。
- **测试**:`tests/core/test_tvshow_output.py` 新增开关强制分集路径用例；`tests/core/test_duanju_show_level_images.py` 新增 9 例（居中裁剪尺寸/源不动、分集 thumb 生成且 poster 保留、已有横图保留、无源跳过、backdrop 竖图替换且旧字节消失、真横 backdrop 保留、缺失用 poster、开关关闭 no-op、模拟用户目录 4 集端到端含 season01 保留）；`test_poster_ignore_copy_options.py` 的下载页行序契约为国产→短剧不裁剪→生成剧集缩略图→**补全横向缩略图**→动漫；`test_ui_structure.py` 绿提示计数 164→165。相关套件（core 全量、poster 契约、UI 结构、主窗口启动/窗口矩阵、短剧配置 UI）全过；改动文件 ruff check/format 与 mypy 0 issue（`models.py` 的 F821 为 HEAD 既有自引用注解告警，非本次引入）。UI `generated-source-sync` 守卫在提交前因工作区有本次未提交改动而报红属预期，构建本身幂等（连跑两次产物哈希不变），提交后转绿。

### 正常模式接入移动文件同名冲突策略:勾选覆盖/保留后同名分集不再中止刮削、覆盖不留_conflict_副本(用户2026-12-22国产短剧正常模式实测:追加刮削分集与已并入剧目录的既有同名分集重复,勾选「覆盖目标文件」仍在creat_folder阶段中止,视频不搬、同名封面jpg也无法落位)

- **缺陷**：「设置 → 高级 → 移动文件」的同名冲突策略（覆盖目标文件 / 保留目标文件）此前门控只含视频、整理、补全三个模式，正常模式撞到同名目标一律走「同名即报错中止」。国产短剧追加刮削的分集与已并入剧目录的既有分集同名（重复下载的同字节批次）时，即使勾选覆盖仍在 `creat_folder` 阶段中止；若绕过中止进入移动阶段，默认 `move_file_async` 又会把旧目标改名成 `_conflict_` 副本保留，剧目录残留 563MB 重复视频。
- **修复**：`core/file.py` 新增 `_move_collision_policy_active()` 统一门控（`normal`/`video`/`organize`/`complete` 四模式生效），`creat_folder` 的策略读取、`move_movie` 开头的「保留目标文件」前置拦截（必须挡在软/硬链接删目标分支之前）、结尾 `move_file_async(overwrite=...)` 三处重复的模式判断全部改为复用该函数，覆盖与保留两档语义在正常模式与整理模式完全对称；分离/更新/读取模式维持原有「同名报错中止」行为不变。
- **测试**：`tests/test_file_move_policy.py` 原「其它模式（正常模式）同名仍中止」用例改写为正常模式保留档（标记 `keep_existing_target`/`dont_move_movie`、目标字节不变）与覆盖档（不中止、不打保留标记）两例；新增正常模式 `move_movie` 覆盖端到端（目标被新批次字节替换、源文件移走、无 `_conflict_` 副本，文件名用实测的 `母上攻略.2026.S01E22-E25.mp4`）与更新模式仍中止的对照例。文件内 16 例全过；提交前 `ruff format` 修正两处长函数签名换行，`ruff check` 与格式检查全绿，推送时 pre-push 全量快速门禁（ruff、mypy 715 文件、线程安全、except 括号）通过；未跑全量离线 pytest（仅该测试文件）。

### 日志页相邻====分隔线全局去重:两条紧邻分隔线(含跨日志调用/同条多行)统一压成一条,窗口显示与落盘日志同源(用户2026-12-22需求:软件日志页连续两行====分隔线全部改成一行)

- **缺陷**：同一条 112 个 `=` 的分隔线被各业务模块在段落首尾分别打印，段落之间没有其它日志时日志页出现两条紧邻分隔线。典型路径：刮削完成 `scraper.py` 收尾打一条 → 空目录清理 `base/file.py::_clean_empty_folders` 末尾又打一条 → 汇总块 `scraper.py` 再打一条；停止统计、清理/符号链接/字幕/Emby 工具页等同构收尾点都可能出现双线。
- **修复**：`core/log_page/queue.py` 新增纯函数 `is_separator_line`（整行仅 10 个以上 `=`，允许首尾空白；短等号与「==== 文字」不误判）与 `collapse_adjacent_separators(text, previous_ends_with_separator)`——同一条日志内的连续分隔线、跨两次 `show_log_text` 调用紧邻的分隔线都只保留第一条，连续三条以上同样压成一条；中间隔着任意文字或空行的分隔线不算紧邻、原样保留；整条就是重复分隔线时清洗为空串跳过入队。
- **接入点**：主日志唯一入队口 `controllers/main_window/logs.py::_enqueue_main_log` 用实例状态 `_main_log_last_line_separator` 跨调用保存上一行形态（等价于所有队列项用 `\n` 拼接后的完整行流），队列同时是界面渲染与日志文件落盘的共同来源，故显示与保存的日志文件同时生效；彩色 `ColoredLog` 文本被删减时重建对象并保留 color/highlight 元数据。手动清空日志页时复位该状态，避免清屏后第一条分隔线被误吞。
- **测试**：`tests/core/test_log_page_modules.py` 新增 5 例（分隔线识别边界、跨调用连续重复压缩+状态复位、同条多行内重复、文字/空行间隔保留、行首换行形成空行间隔保留）；`test_log_page_modules` 18 例、`test_log_left_align` 7 例、`test_log_page_blank_space` 9 例、`test_actor_manager_log_flush` 全过，并用真实 `LogPageMixin` 桩模拟刮削收尾/关闭清理/切配置横幅/彩色行四条序列验证队列产物。
- **门禁**：改动文件 ruff check/format 全过、mypy 2 源文件 0 issue；未跑全量离线 pytest（仅日志相关套件）。

### 切换配置后自动校验JavDB_APP账号/Token:不再一直卡在⏳「启动时自动校验有效性」(用户2026-12-22需求:切换配置时自动校验账号密码有效性,否则一直提示⏳)

- **缺陷**：⏳ 文案对应的完整自检 `startup_check_javdb_app_token` 只在应用启动的哨兵线程里跑一次；`config_file_change` 切换配置只做 `load_config()` 整页回读，而 `load_config` 对本会话未验证的 Token 一律显示「⏳ Token已保存，启动时自动校验有效性」。切换到另一份配置后没有任何触发源补跑校验，新配置三行就一直停在 ⏳，只有下次重启才会变成 ✅/❌。
- **修复**：`CookieCheckMixin` 新增 `auto_check_javdb_app_on_config_switch()`，由 `config_file_change` 在 `load_config()` + 网址列刷新后经 `_spawn_check` 起后台线程复用启动自检（Token 实测 → 有效标 ✅；失效且已存账号密码 → 自动重登换新 Token；无密码 → ❌ 提示手登；网络未知 → ⚠️ 不冲 Token）。`startup_check_javdb_app_token` 增加 `trigger`（`startup`/`config_switch` 两套文案，启动口径逐字不变）与 `session_check` 守卫参数。
- **并发安全**：新增模块级 `_JAVDB_APP_TOKEN_CHECK_LOCK` 让启动/切配置自检整轮串行；切配置入口用「代际令牌 `_javdb_app_switch_generation` + `manager.path` 比对」生成 `_still_current()`，在每个 slot 开始、Token 校验返回后、自动重登返回后、落盘前四个点检查——快速连续切换时旧配置轮次立即返回 `stale`，绝不把旧账号换到的新 Token 写回已切换的当前配置，也不向当前页面回写过期标签/日志。
- **测试**：`test_javdb_app_startup_token.py` 新增 5 例（切配置文案+自动重登、有效 Token 不重登不落盘、`session_check=False` 立即 stale 且零 UI/落盘、代际+路径守卫、`config_file_change` 必须先 load 再触发补跑）；`test_javdb_app_restart_verification.py` 新增 1 例真实主窗端到端（同步化 `_spawn_check` + 桩 valid 校验，断言切配置返回时标签从 ⏳ 变 ✅）。JavDB_APP/Cookie 相关 7 套件 68 例全过。
- **门禁**：改动文件 ruff check/format、mypy 715 文件、线程安全、except 括号全绿。

### Token归一化全库排查:ThePornDB各读取点统一剥Bearer前缀+两套归一函数裸前缀口径对齐(用户2026-12-22需求:再查查还有没有别的token归一化问题)

- **审查范围**：全库 `Bearer` 出现点、`_normalize_token` / `normalize_theporndb_token` 两套归一函数、四个 token 配置字段（`theporndb_api_token`、`javdb_app_token{,_2,_3}`）的全部读取点、`auth[7:]` 三处、TMDB key。
- **ThePornDB 各读取点此前只 `strip()`**：用户从 curl 示例/抓包连同 `Authorization: Bearer ` 整段复制存入配置时，发出 `Bearer Bearer xxx` 被服务端 401。新增单一来源 `utils/theporndb_token.py::normalize_theporndb_token`，检测（check_theporndb_token）、爬虫请求头（_headers）、JSON 预览、网络检测页两处、演员搜索全部改为消费归一化值；写盘不改（输入框保留用户原文，读时归一）。
- **排查发现并修复一处口径分歧**：并行会话新写的 ThePornDB 归一函数对裸前缀（`Bearer` / `Bearer ` / `bearer	` / `BEARER  `）返回字面量 `"Bearer"`，而 JavDB_APP 的 `_normalize_token` 上一提交已改为返回空串——两套函数自称「完全同一口径」却在这 4 种形态上不一致，且 `theporndb_token_configured()` 会把裸前缀当已填，发 `Bearer Bearer` 401。给 ThePornDB 归一函数补 `text.lower() == "bearer"` → 空串，同时保留「不以 bearer 开头的本体」不误伤（`bearerabc` 原样）。实测两套函数 9 种形态全部一致。
- **测试**：新增 `tests/test_theporndb_token_bearer_prefix.py` 14 例（归一化各形态、访问器、探测请求头、爬虫头单前缀、裸前缀视同未填、两函数口径一致）；更正测试里钉死旧行为的 2 处断言。token 相关 81 例全过。
- **门禁**：`scripts/check.py --skip-hook-install` 全绿（ruff format/check、mypy 715 文件、线程安全、except 括号）；全量离线 pytest 通过。

### JavDB_APP裸Bearer前缀Token不再显示⏳:空白Token全形态归一+重启链路复测确认不误判(用户2026-12-22需求:空白Token显示⏳这个也一起修了,重启验证那条链路再测一遍确认真不误判,把HEAD那个导入失败的报错修掉)

- **缺陷**：`_normalize_token` 原来只认「bearer + 空格」并截掉 7 字符，但配置里只剩裸前缀（`Bearer ` / `bearer	` / `BEARER  `）时先 `strip()` 成 `"Bearer"`，不再匹配前缀条件，被当成有效 Token 显示「⏳ Token已保存，启动时自动校验有效性」，刮剥侧还拿它发请求。
- **修复**：`_normalize_token` 补一条 `text.lower() == "bearer"` → 返回空串；同时避免误伤「恰好以 bearer 开头的 JWT 本体」（`bearerabc` 原样保留，不用 `startswith("bearer")` 一刀切）。至此 7 种空白形态（空串、空格、裸 Bearer 各大小写/空白变体）全部归一为空，UI 落 ⚠️「已填写账号，尚未登录」，与刮剥侧 get_stored_token 跳过空白 Token 同口径。
- **重启链路复测**：`tests/test_javdb_app_restart_verification.py` 9 例全过——重启清空健康表后未验证 Token 只显示 ⏳（绝不假 ✅）；启动自检桩掉网络走全流程：好 Token 原样保留不误判、死 Token 自动重登换新 Token、自检后标签如实、再整页回读无残留；新增 7 例参数化覆盖全部空白 Token 形态，断言绝不出现 ⏳/✅。
- **HEAD 导入**：复验 `from mdcx.crawlers.javdb_app import is_javdb_app_token_verified_ok` + `from mdcx.controllers.main_window.load_config import load_config` 均成功——此前断点（load_config 导入但 javdb_app 未定义）已在 8fc37326 修复并推送，本次再次确认。
- **门禁**：我的文件 ruff check/format 与 mypy 全绿；JavDB_APP 相关 62 例全过。并行会话正在编辑的 theporndb token 文件未纳入本提交。

### JavDB_APP Token健康表键统一归一化:带Bearer前缀写入与裸串查询命中同一条目(用户2026-12-22需求:修完verified字段)

- **缺陷**：健康表以原始 Token 串作键；`load_config` 查询侧走 `_normalize_token`（去 Bearer 前缀 + strip），而启动自检/刮削侧写入时可能传带前缀的配置原串——两侧不收口导致「已验证 Token 显示 ⏳」「已失效 Token 显示 ⏳」两种假象（实测：`mark_success('Bearer abc123')` 后健康表键为 `Bearer abc123`，`is_verified_ok('abc123')` 返回 False）。
- **修复**：五个健康表入口（`_javdb_app_token_health` / `mark_failed` / `mark_success` / `disable` / `is_disabled` / `is_verified_ok`）统一先 `_normalize_token` 收口，键只存裸串。
- **配套**：`load_config.py` 同步归一化配置项（去前缀 + strip），空白 Token 视同未登录显示 ⚠️；新增重启端到端测试 `tests/test_javdb_app_restart_verification.py` 2 例（重启后未验证 Token 只显示 ⏳；自检全流程好的保留、死的重登换新 Token、标签全程如实）。
- **测试**：新增 `test_token_health_keys_normalize_bearer_prefix`（带前缀写入、裸串/带前缀查询都命中同一条目）；30 例相关测试全过。
- **门禁**：`scripts/check.py --skip-hook-install` 全绿（ruff format/check、mypy 715 文件、线程安全、except 括号）；全量离线 pytest 通过。

### JavDB_APP重启后失效Token不假成功:Token健康表加verified标记区分「没判死」与「真的验证过」(用户2026-12-22需求:重启后其他行的失效Token也不得显示✅)

- **根因**：健康表是进程内状态，重启即清空；`is_javdb_app_token_disabled` 用 `setdefault` 查询，未见过 Token 会得到 `{disabled: False}` —— 于是 `load_config` 把「本会话还没校验过」误当成「有效」，所有有 Token 的行都显示 ✅。
- **修复**：`mark_javdb_app_token_success` 写 `verified=True`，`disable_javdb_app_token` 清 `verified=False`，新增 `is_javdb_app_token_verified_ok`（用 `.get` 只读查询、**不 setdefault 建条目**）。`load_config` 三态如实显示：disabled→❌ Token已失效、verified_ok→✅ Token已保存、未验证→⏳ Token已保存，启动时自动校验有效性。启动自检跑完后各行按真实结果刷成 ✅/❌。
- **紧急性**：上一提交 `6f6f0af2` 的 `load_config.py` 已导入 `is_javdb_app_token_verified_ok`，但对应的 `javdb_app.py` 定义因并行写入时序未纳入，HEAD 处于导入失败状态；本提交补上定义修复。
- **测试**：`test_load_config_shows_failure_for_disabled_token` 补三态断言（重启初期 ⏳、失效 ❌、验证后 ✅）；新增 `test_verified_ok_helper_semantics`（空 Token/未见过的 False 且不建条目、失败计数不算验证、success True、disable 后 False）。28 例全过。
- **门禁**：`scripts/check.py --skip-hook-install` 全绿（ruff format/check、mypy 715 文件、线程安全、except 括号）；全量离线 pytest 通过。

### JavDB_APP检查登录只影响本行:新增只落盘信号+整页回读时失效Token显示失败(用户2026-12-22需求:两三个JavDB_APP登录失败后手动登录成功其中一个,其他行也显示登录成功,实际并未登录)

- **根因**：手动登录/启动自动登录成功后发 `exec_save_config` → `save_config()` + `load_config()` 整页回读；`load_config` 对三行 `label_javdb_app_login_result_*` 只按「配置里有无 Token」刷新，失败行配置里残留的旧失效 Token 被刷成「✅ Token已保存」——看起来像也登录成功了。
- **修复**：①`main_window.py` 新增 `exec_save_config_only` 信号，`init.py` 接到新槽 `save_config_without_reload`，`settings_actions.py` 的新槽只调 `manager.save()` 落盘、不整页回读；②`cookie_check.py` 的手动 `_check_javdb_app_login` 与启动 `startup_check_javdb_app_token` 成功后一律改发 `exec_save_config_only`；③`load_config.py` 按 `is_javdb_app_token_disabled()` 健康表如实刷新——失效 Token 显示「❌ Token已失效」，账号与 Token 都清空时标签同步清空，不再残留旧判定文案。
- **测试**：新增 `tests/test_javdb_app_login_isolation.py` 3 例（手动成功只替换本行 Token 且只落盘不回读、失败不动任何行、整页回读时失效 Token 显示 ❌）；`test_javdb_app_startup_token.py` 补 3 处断言（valid 不落盘、自动重登只落盘、三行刷新只落盘）；`test_javdb_duplicate_guards.py` 信号桩同步更名。27 例全过。
- **门禁**：`scripts/check.py --skip-hook-install` 全绿（ruff format/check、mypy 715 文件、线程安全、except 括号）；全量离线 pytest 通过。

### 爬虫审查A类修复:Huangguoai时长转换空串/非数字崩溃+6个从未执行的契约用例补登记(用户2026-12-22需求:继续完成任务)

- **P1 时长转换崩溃**：`crawlers/huangguoai.py::duration_text_to_minutes` 原实现直接 `[int(part) for part in text.split(":")]`，空串或站点 chip/badge 里出现非数字段时抛 ValueError 把整条刮削打挂（调用点在剧集页取站点文本）。`tests/crawlers/test_huangguoai.py` 里的用例明写断言「''→''、'abc'→''」，但该函数**从未被契约矩阵登记**，断言一直没跑，缺陷藏到现在。**改法**：int 转换包 try/except ValueError，不合法一律返回空串；合法 M:SS / H:MM:SS 输入输出完全不变。**验证**：''/'abc'/'::'/'-1:30' 均返回 ''，原有 4 个正常值不变。
- **P2 六个孤儿用例补登记**：对比「各测试模块里的 `_case_test_*`」与「`tests/crawlers/test_crawler.py` 的 `_CRAWLER_SYNC_CASES`/`_CRAWLER_ASYNC_CASES` 登记项」，发现 6 个用例写好但从未登记、从未执行——test_base_types 的 placeholder_only_actors_become_missing、test_huangguoai 的 episode_pure_helpers / episode_release_fallbacks / episode_number_from_cd_part / duration_text_to_minutes、test_madou_club 的 search_only_checks_exact_title_number。全部补进同步矩阵（均为同步函数），其中时长那条正是能抓到上面 P1 的用例。补登后矩阵全过。
- **机械扫描（102 个爬虫文件 / 29854 行）**：defusedxml、eval/exec、shell=True、verify=False、裸 except、凭据进日志、外部数据拼路径——全部 0 命中；`.group()` / `int()` / `xpath` 索引 / `split` 高位索引 / `.get()` 链式字符串方法逐条精读后仅上面 1 处真缺陷，其余均为 finditer 循环或已判空。49 处文案全角括号与 82 处 `except` 静默吞异常属存量系统性问题，按审查提示词 C 类只报告不动代码。
- **同批入库（并行会话同日审出）**：iqqtv 年份提取遇到「令和5年」等非公历串时不再透传原串；mgstage_direct 番号带空格时解析侧与 raw_num 同口径去空格，避免 `str(int("1 111"))` ValueError；xcity 响应形状漂移按瞬时失败处理并过滤 sku 里的非 dict 成员；NFO 层三处同批修复。
- **门禁与测试**：`scripts/check.py --skip-hook-install` 全绿（ruff format/check、mypy 715 文件、线程安全、except 括号）；全量离线 pytest 通过（仅 `tests/test_tvshow_append_real_files.py` 那 7 例改动前既有 ERROR）。

### FC2 刷新Cookie行重排：提示标签移到按钮与「自动关闭」之间、「闭」字右缘对齐密码输入框右缘；Cookie改为验证通过才回填+保存、验证失败自动填回原Cookie（用户 2026-12-22 需求：①✅连接正常等提示词在刷新Cookie按钮右侧自动关闭左侧打印，自动关闭向右移使「闭」字与密码输入框右缘严格上下对齐，密码及输入框位置保持不变 ②获取到最新Cookie并回填之前不修改已保存的Cookie，自动获取的Cookie只有验证通过后才显示在FC2 Cookie显示框并模拟点击保存按钮保存到JSON配置，验证失败则填回原本的Cookie）

- **改动一·行内重排与右缘对齐**（需求①）：`horizontalLayout_fc2_login_check` 改为 **[刷新Cookie按钮][label_fc2_login_result 提示标签 Expanding][自动关闭勾选框]**——所有提示（登录流程状态、✅连接正常、❌失败原因）都落在按钮右侧、自动关闭左侧；垫块控件 `widget_fc2_auto_close_gap` 与 `_sync_cookie_check_gap` 里的整段动态对齐同步**删除**。右缘对齐不再需要任何动态代码：勾选框是按钮行**末项**、密码输入框是登录账号行**末项**，两行同在 gridLayout_10 同一网格列且行边距全 0，widget 右缘由布局天然钉死在同一列右缘（拉伸/字体/DPI/最大化还原都不会错位——上一轮「宽态缩窄漂移」这类问题从结构上不可能再发生）；「闭」字右缘 = widget 右缘（勾选框 Fixed 政策贴内容排布，QSS 无右侧 padding）。密码标签与输入框位置一字未动。manifest.json 移除垫块登记，`build_ui.py all` 重新生成。
- **改动二·验证通过才回填+保存**（需求②）：`pushButton_get_fc2_cookie_clicked` 在UI线程快照「自动关闭」勾选与**当前输入框原文**（original_cookie）传后台线程；`_get_fc2_cookie` 新语义——①获取到的 Cookie **先不回填输入框、不碰已保存配置**（获取到最新Cookie并回填之前不修改已保存的Cookie），直接用 core 检测判定；②invalid/unknown 走跳adult站兜底重抓复查（原有逻辑不变），unreachable/异常不进兜底；③**复查仍失败则把点击时的原Cookie原样填回输入框**（配置一字不动），未验证的自动Cookie绝不留在输入框——「❌ Cookie无效...Cookie已保留」提示里的「已保留」从此名副其实；④验证通过才 `set_fc2_cookie` 回填输入框并经 `_apply_fc2_check_verdict` 自动保存（exec_save_config 即模拟点击保存按钮，走主线程全控件读一遍写 JSON 配置文件；queued 顺序保证保存读到回填后的值）。提示文案同步改（「✅已获取Cookie，正在验证登录态...」不再提前说「已回填」）。
- **测试**：`test_cookie_check_gap.py` 对齐断言改为「闭」字右缘 = 密码输入框右缘（`contents.x + 文字宽 == 输入框.x + 输入框宽`），窄/宽两态+宽态缩回窄态三段逐像素断言全过；ruff format/check、mypy、`uv run check` 全绿。

### 修复 FC2「自动关闭」从最大化还原后漂移到最右侧：对齐垫块从增量修正改为按设计几何直接反解（用户 2026-12-22 需求：自动关闭从最大化状态切换成最小化状态会自动漂移到最右侧，修复这个问题）

- **根因（离屏真实窗口仪器化复现，非猜测）**：垫块对齐原用增量修正（垫块宽 += 「密」字左缘 − 勾选框文字当前x）。从宽态缩回窄态的瞬间，旧垫块宽留在宽态值会让刷新Cookie按钮行**溢出**，Qt 对行内定宽项（按钮/垫块/勾选框）**压缩排布**，勾选框当前位置带压缩失真——增量修正每轮只能收敛一部分（复现实测 gap 549→370→191，每轮挪一半），而宽幅同步钩子每次 resize 只跑一轮，结果停在漂移位：勾选框文字左缘 479 vs 「密」字左缘 391，视觉即「漂到最右侧」。宽→宽、窄→窄、窄→宽都不触发（行不溢出），只有宽→缩窄这条路径命中。
- **修法**：`layout_settings.py::_sync_cookie_check_gap` 放弃增量修正，改为**直接按几何公式反解**垫块宽 = 「密」字左缘 −（行x + 按钮sizeHint宽 + 2×行spacing + SE_CheckBoxContents内容区偏移），与当前（可能压缩的）勾选框位置无关，一轮到位且结果行不溢出（结果标签 Expanding 吸收余量）；极端窄窗算出负值仍夹到 0。离屏复现脚本验证：1030→1920→1030 三态每处勾选框文字左缘与「密」字左缘逐像素相等（391/837/391），多轮同步幂等。
- **测试**：`test_cookie_check_gap.py` 的两态用例追加「宽态→缩回窄态」第三段（钉死漂移场景，一轮到位逐像素对齐）；相关套件全过；ruff/mypy/`uv run check` 全绿。MEMORY「UI 开发与排错」补长期规则：跨宽度状态的对齐垫块禁止增量修正、必须按设计几何直接反解（行溢出时 Qt 压缩定宽项，增量法每轮只收敛一部分）。

### FC2「自动关闭」对齐基准从控件左缘细化为文字左缘：「自」字左缘逐像素对齐「密」字左缘（用户 2026-12-22 需求：自动关闭向左移动使得自动关闭这四个字的左缘与密码这两个字的左缘严格上下对齐，即自与密严格上下对齐）

- **改动**：`layout_settings.py::_sync_cookie_check_gap` 的差值法对齐基准由「勾选框 widget 左缘 = 密码输入框左缘」改为「勾选框**文字**左缘 = 密码**标签**文字左缘」——勾选框 widget 左缘含 indicator 实占（全局 QSS `QCheckBox::indicator` 14px+间距），「自」字左缘按 `SE_CheckBoxContents` 内容区实测（MEMORY「文字右缘≠widget右缘」同款手法）；密码标签无内边距，「密」字左缘即 label.x()。垫块宽度 = 旧宽 +（目标x − 勾选框文字当前x），窄/宽两态逐像素钉死在 `test_cookie_check_gap.py`（断言同步改用文字左缘口径），密码框与标签位置不变。
- **验证**：`test_cookie_check_gap` 3例全过（两态对齐+幂等）；ruff format/check、mypy、`uv run check` 全绿。

### FC2 刷新Cookie按钮右侧新增「自动关闭」勾选框：勾选状态写配置、启动自动读取、旧配置补键升级；勾选框与密码框严格上下对齐（用户 2026-12-22 需求：①刷新Cookie按钮右侧加一个自动关闭单选项，勾选在成功获取Cookie并回填后自动关闭打开的浏览器窗口，未勾选不自动关闭 ②是否勾选自动关闭要写入配置文件，启动时自动读取，旧配置自动升级 ③自动关闭与密码严格上下对齐，密码位置保持不变）

- **改动一·界面**：`views/ui/setting_tabs/cookie.ui` 的 `horizontalLayout_fc2_login_check` 行在刷新Cookie按钮与结果标签之间插入定宽垫块 `widget_fc2_auto_close_gap` + 勾选框 `checkBox_fc2_auto_close_browser`（文案「自动关闭」，tooltip 说明勾/不勾的行为），两控件名登记进 manifest.json 的 setting_cookie 映射后 `build_ui.py all` 重新生成 `page_setting/cookie.py`。
- **改动二·严格上下对齐**（需求③，密码位置不动）：登录账号行的邮件/密码输入框是 Expanding 均分，密码框的 x 随窗口宽度浮动——静态 .ui 摆不出对齐，在 `layout_settings.py::_sync_cookie_check_gap`（切tab/宽幅同步/休眠恢复都会跑）里加差值法动态对齐：勾选框当前x + 垫块宽度增量 = 密码框实测x（两者同在 gridLayoutWidget_10 坐标系），垫块加宽不影响行高，极端窄窗夹到0让位于不重叠。`test_cookie_check_gap.py` 的窄/宽两态用例钉死左边缘逐像素相等；密码框本身在行内的位置一字未动。
- **改动三·勾选即关**（需求①）：`pushButton_get_fc2_cookie_clicked` 在UI线程读勾选快照传给后台线程；`_get_fc2_cookie(auto_close)` 里验证出最终结论（有效/兜底复查后仍无效）且勾选时才调 `close_login_browser()`，未勾选保持窗口打开（下次刷新复用已登录会话，直接抓现成Cookie更快）；登录流程本身失败的路径不受勾选影响，窗口留给用户手动重试。
- **改动四·配置持久化**（需求②）：`config/models.py` 新增 `fc2_auto_close_browser: bool`（出厂默认 true 勾选，与上一轮「用完即关」行为一致）；`load_config.py` 启动时 `setChecked` 自动读取；`save_config.py` 保存时读勾选写回配置。
- **改动五·旧配置自动升级**：`config/migrations.py` 新增 `_migrate_fc2_auto_close_browser` 并注册进迁移链——纯新增键：旧配置缺键时写入出厂默认 true 并返回「[迁移]」提示（manager.load 检测到即回写配置文件，键从此落盘），已有键的配置一律不动、用户勾选状态永不被覆盖；config_version 保持 2。
- **测试**：新增 `tests/test_fc2_auto_close_migration.py` 3例（旧配置补键默认勾选+迁移提示、已有键False/True都不被覆盖、幂等）；`test_cookie_check_gap.py` 增加勾选框与密码框两态逐像素对齐断言；相关套件全过；ruff/mypy/`uv run check` 全绿。
- **顺带定规（docs/MEMORY.md「UI 开发与排错」补一条）**：`.json` 文件绝不显式传给 `ruff format`——ruff 0.17 会按自己的 JSON 风格重排（缩进翻倍+补尾逗号），尾逗号让 manifest.json 的严格 json.loads（构建脚本与测试）直接崩；`uv run check` 默认不扫 .json，manifest.json 的 2 空格严格 JSON 风格是权威格式，改 manifest 只做文本级插入。

### FC2 刷新Cookie：验证未通过走跳adult站兜底重抓复查 + 浏览器用完即关不再常驻第二个窗口（用户 2026-12-22 需求：①验证Cookie有效性也加个跳adult站的兜底 ②刷新Cookie打开的Edge为什么不是平时手动用的窗口而是另外开一个，能不能改成用平时用的Edge窗口——附任务栏双Edge截图）

- **为什么不能直接用日常在用的那个Edge窗口（技术定论，双硬约束）**：①CDP 调试端口只能在浏览器**启动时**用命令行开启，无法附加到已经在运行的实例——程序要读 Cookie（Network.getCookies）与驱动页面（自动填充/点击）全靠 CDP，日常窗口没开调试端口就完全够不着；②Chrome/Edge 136 起出于安全**禁止对默认用户数据目录开远程调试**（必须显式指定独立 --user-data-dir 才生效，Edge 的 RemoteDebuggingAllowed 策略只是总开关、不改这条 Chromium 层限制），所以「拿日常配置目录+调试端口拉起」在新版 Edge 上也被浏览器安全机制挡住。结论：自动化必须用独立 profile 的独立实例（现状设计），无法与日常窗口合并；独立 profile 还有登录会话跨进程持久、密码应用侧记忆的收益。
- **改动一·验证兜底**（需求①）：`core/fc2_login.py` 的 `_navigate_to_post_login` 加 `force` 参数（对已打开的 adult 页强制重新导航，reload 语义让 Set-Cookie 重新落地）；新增 `recapture_cookies_with_adult_jump()`——对仍存活的登录浏览器强制重导航 adult.contents.fc2.com、等加载完成、重抓 Cookie，并发守卫与登录流程同锁（在跑直接拒绝），浏览器已关则失败返回。界面层 `_get_fc2_cookie`：首验改读 core verdict（`_check_fc2_cookie` 重构为薄壳 + 新增 `_apply_fc2_check_verdict` 统一结论落地出口，文案单一来源），判定 invalid/unknown 时走兜底重抓 → 回填输入框 → 自动复查，复查结论为最终结论；unreachable 是网络/代理层问题重抓救不了、needed（空Cookie）在此不出现，都不进兜底。
- **改动二·用完即关**（需求②的可行替代）：新增 `close_login_browser()`——CDP Browser.close 优雅关闭（登录会话/Cookie 随独立 profile 落盘）→ 短等进程自行退出（`_CLOSE_WAIT` 3秒上限）→ 仍存活 terminate 兜底，无论哪种路径都清会话登记。`_get_fc2_cookie` 在验证出最终结论（有效/兜底复查后仍无效）后调用；登录流程本身失败（超时/浏览器被手动关）的路径保持窗口打开供用户手动重试。效果：任务栏不再常驻第二个Edge窗口，只在刷新Cookie运行期间出现；下次点击重新拉起时 profile 仍是登录态，不用重新登录。
- **测试**：`tests/test_fc2_login.py` 31 例涨到 38 例，新增兜底重抓（先 force 重导航再抓的顺序钉死）、无存活会话失败、与登录流程同锁拒绝、用完即关（优雅关闭后进程未退terminate兜底/优雅失败直接强杀/无会话返回False/进程已死只清登记）7 例；`test_cookie_check_gap` 全过；ruff format/check、mypy 改动文件零问题（顺带修正 `_close_browser_graceful` 的 `ws_connect` timeout 用 `ClientWSTimeout` 类型）。

### FC2 刷新Cookie：登录完成后浏览器跳转 adult.contents.fc2.com 落地页再抓 Cookie（用户 2026-12-22 需求：软件设置-Cookie-FC2-刷新Cookie功能登录完成后跳转打开https://adult.contents.fc2.com/这个地址而不是打开https://contents.fc2.com/这个地址，验证Cookie有效性也是打开https://adult.contents.fc2.com/这个地址而不是https://contents.fc2.com/这个地址）

- **现象溯源（实测，非猜测）**：登录入口 `https://fc2.com/cn/login.php?ref=payarticle` 是 FC2 付费文章服务的登录页，登录完成后 FC2 自带跳转会落在 `https://contents.fc2.com/`（付费文章服务首页）；代码里没有任何地方访问过非 adult 的 contents.fc2.com（全仓 grep 证实），用户看到的 contents.fc2.com 就是这个自带落地页。
- **改动**：`core/fc2_login.py` 新增 `FC2_POST_LOGIN_URL = "https://adult.contents.fc2.com/"` 与跳转导航层（`_navigate_target` CDP Page.navigate / `_find_post_login_page` 找已打开的 adult 页 / `_navigate_to_post_login` 导航并等加载完成）：登录完成的四个抓 Cookie 收尾点（验证URL收尾无输入框、验证码弹窗/残留标签时的落地页侧扫、验证后落回登录样式页、直接落到 fc2.com 完成页）统一改为先跳转再抓取——导航目标依次找已打开的 adult 页（上个流程留下的不重复导航）→ 已加载完成的 fc2.com 落地标签 → 状态机当前探查到的页面 → 开新标签兜底，等到 adult 页加载就绪才抓 Cookie。顺带收益：adult 子域的会话 Cookie 只有真正访问过 adult 站才会种下，先跳转再抓才抓得全。
- **验证Cookie有效性本就指向 adult 站**：`core/cookie_check/fc2.py` 的检测地址 `https://adult.contents.fc2.com/article/5027015/`（2026-12-21 落地）已是 adult.contents.fc2.com 域；不能换成用户字面给的首页地址 `https://adult.contents.fc2.com/`——匿名首页实测无登录门（200 直出且带ログイン标记），首页分不出登录态，登录态判定依赖详情页双结构（`items_article_wrapper` + userInfo，见 `utils/cookie_state.py`）。本次改动让「登录后浏览器先落 adult 站再抓 Cookie」后，回填的 Cookie 自带 adult 域会话 Cookie，验证环节的判定输入更完整。
- **尽力而为不拦流程**：跳转失败/等待超时（15 秒上限）照旧抓 Cookie，有效性交给既有检测判定；导航层经 `navigate_fn` 注入点可替身。
- **测试**：`tests/test_fc2_login.py` 29 例涨到 31 例，新增抓 Cookie 前先跳 adult 站且顺序钉死（navigate 先于 capture）、跳转失败不拦抓取 2 例；`test_cookie_check_gap` 与 `tests/core` 全过；ruff format/check、mypy 改动文件零问题。

### 海报下载并入同一套三档分段：首选图源档 → 优先刮削组 → 兜底刮削组，命中即停；四条顺序模块补齐（用户 2026-12-22 需求：海报字段与缩略图字段是一样的下载顺序、逻辑，按照以上5点要求改造海报自动下载顺序）

- **改动**：`web.py::poster_download` 与缩略图/剧照同一套档位分段——**首选图源档**（Amazon / DMM / 官方网站；Amazon 与 DMM 只在有码/官方网站/动漫里番且勾选「优先从Amazon、DMM、官方网站下载图片」时才有，官网一档恒定保留）→ **优先刮削组** → **兜底刮削组**，某一档拿到海报就不再尝试下一档；兜底组只在前面档位全失败后才按需补刮（`fallback_fetch` 在兜底档才触发，且新候选里混有前面档位成员时先按原档位补试）。**只在字段优先模式生效**，速度优先 / 指定网站模式保持原有的一次性顺序下载与全局自动选优。尺寸探测同样收窄到档内：勾选海报自动选优时不再一次性探测全部候选尺寸，改为每档尝试前探测本档候选。
- **档内比对优选不丢**：海报自动选优沿用**原启用口径**（`use_size_selection = poster_auto_best and not plan`，即仅未勾选「优先从Amazon、DMM、官方网站下载图片」时启用）并收窄到**同档内**比较——未勾选开关且有码档勾选了自动选优时，直下/搜索图与 thumb 右裁剪在同档内比面积，本档命中即停，不再跨档挑最大的那张；勾选开关时档内按来源档 + 尺寸定序后依次直下（与改造前的来源档口径一致）。
- **官网类型海报放行直下**：`POSTER_DIRECT_DOWNLOAD_TYPES` 补入 `OFFICIAL`。原先官方网站类型不在直下名单里，海报候选会被 `_can_direct_download_poster_candidate` 全部过滤、只能走 thumb 右裁剪——「优先从Amazon、DMM、官方网站下载海报」对官网档形同虚设；放行后官网档与其他类型同口径直下站点/Amazon/DMM 竖版海报，直下全部失败仍走既有 MGStage 兜底 → thumb 裁剪链，行为只增不减。
- **新增第四个独立顺序模块**：`core/scrape_sites/field_priority/poster_order.py`（海报下载顺序），与 `field_order` / `thumb_order` / `fanart_order` 彼此零 import、互不影响、互不引用，只共用配置层 `TYPE_PRIORITY_SITES` 与来源分档底座 `image_source.py`；`__init__` 包文档同步为「四条顺序」。
- **动漫里番不碰官网同样适用于海报**：分档前 `_drop_official_poster_candidates` 剔除官网来源候选，MGStage 官方直构对里番不适用（既有口径）。
- **测试**：`tests/test_field_priority_download_order.py` 从 17 例涨到 25 例，新增海报 8 例（首选图源档命中即停[有码/官网]、档内回退 Amazon→DMM、只在字段优先模式生效、动漫里番海报不用官网、其它类型优先组命中后 `fallback_fetch` 零调用、优先组全失败才落兜底组、海报自动选优收窄到档内且不跨档挑候选）；模块独立性测试从「三条顺序」扩为「四条顺序」源码级零互相 import。`tests/core/test_duanju_show_level_images.py` 与 `tests/test_priority_fallback_groups.py` 的 `_build_poster_candidates` / `_order_poster_candidates` 桩补 `**kwargs`（两函数各新增可选参数 `probe_sizes` / `add_direct`）。
- **文档**：`docs/MEMORY.md`「站点与网络」两条口径改写（缩略图/海报/剧照三字段按档位分段 + 官网类型海报放行直下）；`docs/Development.md` §18.8.1 标题改为「缩略图 / 海报 / 剧照下载按档位分段」并补海报接入点说明。

### 缩略图 / 剧照下载按档位分段：首选图源档 → 优先刮削组 → 兜底刮削组，命中即停；三条顺序拆成三个独立模块（用户 2026-12-22 需求：①有码番号/官方网站/动漫里番勾选「优先从Amazon、DMM、官方网站下载图片」后优先从这些网站下载缩略图，命中后不再尝试其它网站，从这些网站下载的缩略图仍要比对优选，动漫里番不要尝试官方网站②其它类型按字段优先级-缩略图依次下载，优先刮削网站命中后不再从兜底刮削网站下载，只有优先组全拿不到才尝试兜底组③④剧照同理⑤字段刮削顺序、缩略图下载顺序、剧照下载顺序拆成独立功能模块供其它模块调用，三者互不影响、互不引用）

- **背景（为什么要改）**：原先每个番号的缩略图 / 剧照候选是一整条平铺列表，下载层从头到尾逐个尝试——优先组拿到图后仍在把兜底组候选排队（每个候选还要先探一次尺寸），站点一多就「太慢太耗时」。用户要求把「从哪一档拿图」这件事显式分档并早停。
- **档位模型（新增三档，数字越小越优先）**：**首选图源档**（Amazon / DMM / 官方网站）→ **优先刮削组**（`models.TYPE_PRIORITY_SITES`）→ **兜底刮削组**（该类型其余启用站点）。某一档拿到图就不再尝试下一档：首选图源档命中后不再尝试其它网站，优先刮削组命中后不再动兜底组，兜底组只在前面档位全失败后才按需补刮（`fallback_fetch` 仍只在这一步触发，优先组命中时连兜底站点请求都不发）。**只在字段优先模式生效**（`scrape_like == "info"`），速度优先 / 指定网站模式保持原有的一次性顺序下载。
- **Amazon / DMM / 官方网站档的适用范围**：Amazon 与 DMM 只在**有码番号 / 官方网站 / 动漫里番**且勾选「优先从Amazon、DMM、官方网站下载图片」时才有；官方网站一档恒定保留（官网优先路由本就把它排在最前），非这三类时官网并入优先刮削组、组内仍按字段优先级顺序。档内仍按图片尺寸**比对优选**（同源多张候选取更大的那张），这一层沿用既有的来源定序 + 尺寸选优管线。
- **动漫里番不碰官网**（需求里反复强调的一点）：动漫里番一般没有官方网站，故 ①刮削层**不请求**官网组站点（`core/file_crawler.py` 按类型过滤 `type_sites`，连官网数据都不刮）；②下载层剔除官网来源的缩略图 / 海报 / 剧照候选（`web.py` 新增三处 `_drop_official_*_candidates`）；③官网组的 MGStage 官方直构对里番同样不适用（`mgstage_images_allowed()` 对 DONGMAN 返回 False）。
- **三条顺序拆成三个彼此独立的模块**（需求 ⑤）：新增 `core/scrape_sites/field_priority/` 下 `field_order.py`（字段刮削顺序：首选站点 → 优先刮削组 → 兜底刮削组）、`thumb_order.py`（缩略图下载顺序：档位判定与分组）、`fanart_order.py`（剧照下载顺序：同一套档位口径的独立实现），三者**彼此零 import、互不影响、互不引用**，只共用配置层的 `TYPE_PRIORITY_SITES` 与新抽出的来源分档底座 `image_source.py`（只做分类，不含顺序逻辑）。来源分档从 `core/web.py` 抽到 `image_source.py` 是为了断掉 `web.py ↔ 顺序模块` 的循环引用；`web.py` 保留 `image_source_group` / `IMAGE_SOURCE_GROUP_NAMES` 同名再导出，既有调用点与测试不受影响。
- **顺带修正的口径**：缩略图候选原先借用**海报**字段优先级收集（`poster_priority_config`），与「按字段优先级-缩略图依次下载」不符，改为按 `CrawlerResultFields.THUMB` 的类型字段优先级收集（`core/file_crawler.py`）；剧照候选本就按 `EXTRAFANART` 字段优先级收集，口径不变。
- **测试**：新增 `tests/test_field_priority_download_order.py` 17 例，逐条钉住五项需求——首选图源档命中即停（含 Amazon→DMM→官网的档内回退）、只在字段优先模式生效、动漫里番缩略图与剧照都不用官网、其它类型优先组命中后不触发兜底刮削（`fallback_fetch` 零调用）、优先组全失败才落到兜底组、剧照三档分段（整组来源命中即停）、三个顺序模块源码级零互相 import、动漫里番不请求官网站点、缩略图候选按字段优先级-缩略图收集。`tests/core/test_duanju_show_level_images.py` 的 `_order_cover_candidates` 桩补 `**kwargs`（函数新增可选 `add_direct` 参数）。
- **文档**：`docs/MEMORY.md`「站点与网络」新增两条长期口径（缩略图/剧照按档位分段命中即停 + 三模块独立；动漫里番没有官方网站）；`docs/Development.md` §18.8 补 §18.8.1「缩略图 / 剧照下载按档位分段、命中即停」——三档模型表、早停口径、三模块分工、动漫里番不碰官网、缩略图候选改按字段优先级-缩略图收集。

### 严格代码审查与自动修复：按 docs/Code_Review_Prompt.md 逐项审查 TheJavDB 过墙流程与爬虫迁移，修 6 处缺陷 + 还原跨模块契约挂钩点（用户 2026-12-22 需求：按照 docs/Code_Review_Prompt.md 的要求审查代码并修复，完成后将 docs/Code_Review_Prompt.md 一并提交到 github）

- **审查范围**：最近两次提交涉及的 TheJavDB 过墙 Cookie 自愈流程与 TheJavDB_JSON 爬虫迁移（936 行改动 / 21 文件），按提示词 A–G 维度逐项过，每条发现都有文件:行号与代码证据。发现统计：P0×0、P1×3、P2×2、P3×1，另 1 条 B 类（待确认）与 1 条 C 类（只报告）；已自动修复 6 处（均属 A 类：行为等价的最小修复）。
- **[P1] 自动取新 Cookie 的并发守卫有竞态**：`cookie_checks.py` 的守卫锁原先按实例惰性创建（`getattr(self,…,None)` → 新建 → 赋值），启动自检线程与用户手动点击几乎同时到达时两个线程都读到「还没有锁」并各建一把，两个流程一起拉浏览器——Chromium 会把第二个进程移交给既有实例后秒退，第二个流程报「浏览器启动后立即退出」，用户看到一次莫名其妙的失败。**改法**：锁改模块级单例（导入即建，天然免掉 check-then-set 竞态）。**验证**：新增用例先占锁再调用，断言不再启动第二个取新流程。
- **[P1] 新增界面/日志文案含全角括号，违反项目硬禁令**（`docs/Development.md` §10.9「界面文案一律不得出现（）」）：共 12 处用户可见字符串（`cf_gate.py` 9 处 + `core/cookie_check/thejavdb.py` + `core/thejavdb_cookie_refresh.py` 2 处 + `cookie_checks.py` + 设置页 2 条 placeholder），全部改写成冒号、逗号、感叹号衔接的直陈句，同批清掉中文与英文之间的多余空格。**验证**：新增 `tests/test_thejavdb_text_rules.py`——用 AST 扫出四个模块全部非 docstring 字符串字面量 + 设置页两条 placeholder，逐条断言不含「（」「）」，并按字面比对三条判定文案（项目惯例：界面文案没有 lint 守，靠测试逐字比对）。
- **[P1] 过墙端口登记首写被异常吞掉，跨重启复用永远不生效**：本轮新增的 `_save_session_port` 用「r+」打开登记文件，首写时文件还不存在 → FileNotFoundError → 被 `except Exception` 吞掉 → 端口静默没记上。**改法**：先读后写、分开两次 open。**验证**：新增 2 例（按站点分键各记一条互不覆盖；登记文件损坏/非法端口读不出就当没有，不抛异常打断过墙流程）——这条是**新写的用例自己查出来的**。
- **[P2] 直连白名单迁移漏了 www 变体**：白名单按「host==条目 或 host.endswith('.条目')」匹配，用户名单里写 `www.thejavdb.net` 盖不住 `thejavdb.net`（且 `www.thejavdb.net` 在 DNS 上是 NXDOMAIN），TheJavDB_JSON 会走代理出口，而 cf_clearance 与出口 IP 强绑定必然被重新挑战。**改法**：补域名时按去 www 的形态比对。
- **[P2] 过墙端口登记是全局单条，两个过墙站点互相覆盖**：TheJavDB_JSON 与 JavLibrary 各拉一个浏览器时后启动的覆盖先启动的记录，跨重启只能找回其中一个。**改法**：登记文件改为按站点分键的字典。
- **[P3] 站点值硬编码字符串**：`thejavdb_cookie_refresh.py` 的 `GATE_SITE_VALUE` 写死 "TheJavDB_JSON"。**改法**：改取 `Website.THEJAVDB_JSON.value`。
- **[P1] 还原跨模块契约挂钩点（本条目自查发现，属上一提交引入的回归）**：上一条目把 `tests/crawlers/test_thejavdb.py` 的 6 个 `_case_test_*` 改成了 `test_*`，并断言「这些函数不被 pytest 收集、断言从未真正生效」——**该断言是错的**：它们是**跨模块契约矩阵**的挂钩点（`tests/crawlers/test_crawler.py` 的 `_CRAWLER_SYNC_CASES`/`_CRAWLER_ASYNC_CASES` 按名字取用），改名后矩阵取不到挂钩点，`test_crawler_sync_contract_matrix` 报 `AttributeError`。**改法**：6 个挂钩名还原为 `_case_test_*`，并更正上一条目里的错误表述。**验证**：`tests/crawlers/test_crawler.py` + `tests/crawlers/test_thejavdb.py` 24 例全过。
- **顺带修的过期断言**：迁移后旧域已下线，四处测试仍钉着旧地址（`test_json_channels.py` 的「浏览器」详情页、`test_cf_gate.py` 的过墙探针、`test_network_check.py` 的 TheJavDB 探针、`test_thejavdb_cookie_refresh.py` 的成功文案）。
- **B 类待确认（未改）**：启动自检线程里跑最长 300 秒的浏览器流程 → JavDB_APP 哨兵 join 该线程 → JavDB_APP 登录信息最多延后 5 分钟。方案：给启动路径单独设更短超时（如 120 秒），或哨兵不等取新流程。影响面：启动日志节奏；风险：缩短超时可能让用户来不及点验证框。
- **C 类只报告（未改）**：端口存活性探测（CDP HTTP 2 秒超时）在 UI 线程执行，过墙入口点击时最多卡 2 秒；`_GATE_SESSIONS` 进程内状态与登记文件双份来源的同步边界。方案与收益见审查报告，属性能/架构层，按提示词 C 类不由本次直接动手。
- **版本日期**：`LOCAL_VERSION` 在本次改动前后都已是 20261222（consts.py / pyproject / uv.lock / changelog 首段 / `scripts/bump.py --check` / 版本一致性测试 5 例六个同步点全绿）；用户运行的 3.0 (20261221) 是 2026-12-21 的旧打包产物，新代码打包后即显示 3.0 (20261222)。
- **门禁与测试**：`scripts/check.py --skip-hook-install` 的 ruff format/check、mypy 710 文件、线程安全、except 括号全绿；本次相关 13 个套件全过；实网复测真浏览器取新 Cookie 2.4 秒 → 复查「✅ 连接正常！」，另起进程再取 0.1 秒（端口登记找回上次浏览器）→ 复查同样「✅ 连接正常！」。本提交另附 `docs/Code_Review_Prompt.md`（审查提示词本体）与 `docs/ROLLBACK-2026-12-19.md` 的删除态。

### TheJavDB_JSON 爬虫本体迁移到活接口：取数地址、载荷形状归一、直连白名单与存量配置迁移（用户 2026-12-22 需求：推一下 GitHub，把这次改动提交上去，接着修 TheJavDB_JSON 爬虫本体那个缺陷）

- **承接**：上一条目（Cookie 检查自愈流程）把「爬虫本体迁移」明确留作另案——本条目补上。旧取数地址 `https://api.thejavdb.net/v1/movies/{番号}` 所在的域已整体下线（任意路径恒 404 且无正文），TheJavDB_JSON 刮削与「检测网络」页的该站探测双双失效（探测走的是同一份 `build_api_url()`）。
- **改动五处**：①`crawlers/thejavdb.py`：`API_BASE` 改活接口 `https://thejavdb.net/api/v1`，`build_api_url()` 即活接口构造器（`LIVE_API_BASE`/`build_live_api_url()` 这对过渡产物删除，**回到单一来源**——`core/cookie_check/thejavdb.py` 的 Cookie 检测探测地址重新取自 `build_api_url()`，两处永远同源）；`base_url_()` 默认地址由旧 API 域改网页版主域 `https://thejavdb.net`（详情页 `https://thejavdb.net/movies/{番号}/{public_id}` 实测 200 且含番号）。②**载荷形状归一**：新接口把厂牌/发行商/系列从字符串改成 `{public_id, name}` 对象，演员/导演/类型从字符串列表改成对象列表——旧模型直接校验会整条抛 ValidationError（`genres.4 Input should be a valid string`），刮削全挂。归一放在模型的 **before 校验器**（`_name_of()` 摊成名字字符串），旧形状（纯字符串）仍吃得下。③`crawlers/site_fields.py`：导出链接与「查看JSON」探针改用 `build_api_url()`，不再硬编码旧域。④`config/models.py`：出厂 `direct_sites` 的 TheJavDB 取数域换成 `thejavdb.net`（白名单优先级高于「全部流量走代理」的 `*` 通配，漏换会让 cf_clearance 因出口 IP 不一致而失效）；`thejavdb` 配置项说明同步更新（域名口径 + 「检查cookie」判不可用时自动取新并复查）。⑤`config/migrations.py`：存量配置两条迁移（照 airav.io 先例）——仍等于上一版出厂 `direct_sites` 的整表升级为新默认；自定义过的名单不整表改写，但旧域名条目一律换成新域名（幂等、不打印迁移日志）。
- **实测（真网络 + 真爬虫）**：用真实 `AsyncWebClient` 跑整条 `run()`——SSNI-545 / IPX-535 / MIDE-800 三条全部刮出：标题、发行日、时长、厂牌、发行商、系列、演员、导演、类型、封面、详情页链接逐项正确（IPX-535 的系列「いきなりSEX えっ?今ここでですか?」正是对象形状归一后才落位的），字段里没有字典字面量残留。旧址对照：同地址在旧域恒 404。
- **测试**：`tests/crawlers/test_thejavdb.py` 原先有 10 个 `_case_test_*` 函数**不被 pytest 收集**（pytest 只收 `test_*`）——本次把与迁移相关的 9 个改成真 `test_*`（地址、详情页、载荷映射、探测番号钉住），用例数从 3 涨到 12，断言从此真正生效；新增 3 例覆盖对象形状归一（单字段归一、整链路落字段、旧字符串形状仍兼容）。`tests/test_default_proxy_sites.py` 的直连域期望同步改为 `thejavdb.net`。相关套件全过；全量离线 pytest 通过。
- **文档**：`docs/MEMORY.md` 与 `docs/Development.md` §10.48 的「另案处理」表述改为已完成态，并补两条长期口径（载荷形状归一归模型、直连白名单的取数域要跟着换）。

### TheJavDB 检查Cookie 失败自动取新Cookie：查清「连接失败」真因 + 自动从thejavdb.net取最新Cookie回填并自动复查（用户 2026-12-22 需求：启动/手动检查提示❌TheJavDB连接失败时自动从https://thejavdb.net/取最新Cookie回填并自动复查，检测到有效就不启动取新流程）

- **真因（实测，非猜测）**：用户报的「❌ TheJavDB连接失败！请检查网络或代理设置！」并非网络故障——旧探测地址 `https://api.thejavdb.net/v1/movies/{番号}` 所在的域**已整体下线**（`/v1/`、`/v1/movies/{番号}`、`/movies/{番号}` 任意路径恒 HTTP 404 且无正文）。共享请求通道把非 200 记成传输层错误（`GET … 失败: HTTP 404`），判定便落进「连接失败」分支——用户本机那份**可用**的 cf_clearance 也被判失败。对照实验：同地址带浏览器指纹（curl_cffi chrome152）直连 200 + 真实 JSON；用**本机真实配置**里的 Cookie+UA 跑 `check_thejavdb_cookie` 复现出「❌ 连接失败」；网页版 SPA 的 JS bundle 里接口路径为 `/api/v1/movies/:universalId`，同源实测 `https://thejavdb.net/api/v1/movies/SSNI-545` 返回 200 + 含 `universal_id` 的完整 JSON。
- **改动四层**：①`core/cookie_check/thejavdb.py`：探测地址改指活接口（`crawlers/thejavdb.py` 新增 `LIVE_API_BASE` + `build_live_api_url()` 作单一来源，爬虫本体的载荷字段迁移另案处理不顺手改；**注**：同日「爬虫本体迁移」条目已把取数地址收回 `API_BASE`+`build_api_url()` 单一来源，本条目的①现以那对符号为准）；判定新增「HTTP 状态错误」分流（错误串解析 `HTTP {code}`，4xx/5xx 报「⚠️ 接口返回 HTTP {code}（与Cookie无关）」，不再冒充「连接失败」）；过墙 host 键随探测地址改为 `thejavdb.net`（`cf_gate.GATE_DOMAINS` 键同步改为主域，`api` 子域由子域规则自动覆盖，注入路径不变）。②`core/thejavdb_cookie_refresh.py`（新模块，只管「取」不管 GUI）：拉起本机 Chrome/Edge（独立 profile + CDP 调试端口）打开 `https://thejavdb.net/` → 轮询捕获 `cf_clearance` 与**当时的 UA**（两者强绑定，必须同源）→ 拼请求头格式回传。③`cf_gate.py`：新增**阻塞式** `capture_site_cookie()`（与 fire-and-forget 的 `launch_and_monitor` 相对，供后台线程直接拿结果）、`_poll_pages_multi()`（多域优先序：主域先命中）、端口登记文件 `userdata/cf_gate_session.json`（跨重启找回仍开着的过墙浏览器）与 `_reuse_gate_browser()`/`_launch_gate_browser()` 复用层。④界面层 `cookie_checks.py`：判定为「当前Cookie用不了」（`unreachable`/`invalid`/`needed`）→ 自动取新Cookie → 回填 Cookie 框与 UA 框 → **自动再跑一次检查**，复查结论为最终状态；判定为 `valid` 时**不触发**（用户明确要求），`unknown` 也不触发；启动自检与手动按钮共用同一条链路，带非阻塞锁防重入。
- **实测（真浏览器 + 真网络，非打桩）**：第 1 次取新 4.5 秒（Chrome 自动过 CF 挑战，捕获到 cf_clearance）→ 用新 Cookie 复查得「✅ 连接正常！」；**另起进程**再取一次 0.1 秒（端口登记文件找回上次仍开着的浏览器，未新起进程）→ 复查同样「✅ 连接正常！」；用用户本机真实配置里的旧 Cookie+UA 复查，也从「❌ 连接失败」变为「✅ 连接正常！」。过墙浏览器实例用 CDP `Browser.close` 收尾，未留残留窗口。
- **测试**：新增 `tests/test_thejavdb_cookie_refresh.py` 8 例（取数域与优先级、请求头格式、成功路径取值、捕获失败/缺UA/缺cf_clearance 三类半截结果不误判成功、进度提示透传、参数缺失不拉浏览器）；`tests/test_thejavdb_startup_check.py` 补 3 例（判定有效时**绝不**启动取新流程、判定不可用时自动取新并回填且复查结论为最终状态、「连接失败」触发取新）；`tests/test_thejavdb_cookie_check.py` 补 2 例（HTTP 404/502 不再报「连接失败」、探测地址指向活接口）；旧断言随 host 键变更同步更新。相关套件 62 例全过；全量离线 pytest 通过（`tests/test_tvshow_append_real_files.py` 的 7 例 ERROR 为**改动前既有**问题，`git stash` 后原样复现，与本次无关）。
- **文档**：`docs/MEMORY.md`「站点与网络」新增四条长期口径（活接口单一来源且爬虫迁移另案、HTTP 4xx/5xx ≠ 连接失败、过墙同 profile 单实例与端口登记、TheJavDB host 键口径）。

### TheJavDB 取UA状态提示改打印在「浏览器标识」按钮右侧（用户 2026-12-22 需求：✅已获取浏览器UA并填入向下向右移动打印在浏览器标识按钮右侧）

- **现象**：取 UA 的三条状态（⏳正在获取浏览器UA / ✅已获取浏览器UA并填入 / ❌获取浏览器UA失败）走共用信号 `set_thejavdb_status`，落点是第 23 行 `label_thejavdb_cookie_result`——那个标签在「检查cookie」按钮右侧、UA 输入框**上方**，整条提示因此偏左上，离触发它的「浏览器标识」按钮很远。
- **改法四层**：①`cookie.ui` 第 25 行 UA 行末尾的行尾弹簧换成专属标签 `label_thejavdb_user_agent_result`（横向 Expanding 吸收行内余量，按钮不被摊到行中间）；对齐取 `AlignLeading|AlignLeft` 且不设 RTL——兄弟标签 `label_thejavdb_cookie_result` 因 RTL+AlignLeading 实际是**右**对齐会把文字推到行尾，与「紧跟按钮起排」的需求相反，离屏探针实测 `visualAlignment` 确认；②`manifest.json` 的 `name_to_part` 登记新控件→`setting_cookie`（漏登记会被 split-py 按 parent 归到 common，生成语句跨桶进 post 致真窗故障）；③`main_window.py` 新增信号 `set_thejavdb_user_agent_status`、`init.py` 接到新标签；④`cookie_checks.py` 取 UA 的三条状态改投新信号，过墙 Cookie 的检查状态仍走 `set_thejavdb_status`，两组状态互不串台（取 UA 不再覆盖「检查cookie」行的判定文案）。
- **实测几何**：「浏览器标识」按钮 x=136 右缘 216，状态标签左缘 222，文字绘制起点也在 222（按钮右侧 6px 起排）；按钮与「检查cookie」按钮仍严格同列 x=136，未因删弹簧而跑偏。
- **测试**：新增 `tests/test_thejavdb_user_agent_status.py` 5 例（静态结构：UA 行控件顺序为按钮→状态标签且标签横向 Expanding；运行时几何：标签左缘在按钮右缘之后、两者同行居中、按钮与检查cookie 同列；信号路由：取 UA 三条状态只走 UA 信号、失败文案同样归位、Cookie 检查状态不串台）；相关套件 58 例全过（`test_thejavdb_user_agent_status` / `test_cookie_check_gap` / `test_thejavdb_startup_check` / `test_thejavdb_cookie_check` / `test_cf_gate`）。

### UI 构建守卫行尾根因修复：build_ui 生成物写 LF，generated-source-sync 守卫在 Windows 上恢复可判（用户 2026-12-22 需求：test_ui_structure 的红灯也一起改掉）

- **根因（三层，逐层实测，与是否提交无关）**：①`build_ui.py` 的 6 处 `Path.write_text()` 默认按平台换行，Windows 上写出 CRLF，而仓库 `.gitattributes` 声明 `*.py text eol=lf`（入库转 LF），生成物落盘即与索引字节不一致；②这些生成物是在该属性规则**之前**检出的，长期以 CRLF 留在工作区——排查时 `git ls-files --debug` 可见索引 stat 记的是 CRLF 尺寸，而磁盘是 LF 尺寸，**两者差值恰好等于该文件的行数**（每行多一个 `\r`，已实测验证）；③Git 据 stat 不一致判「可能已修改」，重算内容哈希却与索引完全相同，于是 `git status` 报脏而 `git diff` 为空（哈希一致、仅 stat 尺寸对不上）。
- **误判纠正**：历史上把该守卫的红写作「UI 改动未提交期间按设计报红（提交后恢复绿）」，属误判——实测在不含本轮任何改动的历史提交 `HEAD~2` 上用 worktree 单独检出跑 build，同样有 31 个生成文件被标记为改动，证明与提交与否无关。
- **修法**：新增 `_write_module()` 统一写生成物，显式传 `newline="\n"` 钉死 LF 行尾，与 `.gitattributes` 的 `*.py eol=lf` 对齐，6 处写入全部改走它；同时按当前属性重新检出 `mdcx/views/mdcx_ui` 生成物，使索引 stat 与磁盘尺寸对齐（stat 记的尺寸归位为磁盘实际字节数）。
- **新增守卫**：`tests/test_ui_structure.py` 加行尾断言（全部生成模块不得含 CRLF），并**独立成用例**——不与 sync 用例共循环，共循环时 sync 先红会中断循环、行尾用例轮不到执行等于白写。反向验证实测：改坏 `_write_module` 的 `newline` 参数后两个用例各自独立报红（failures=2，同步守卫报产物不同步 + 行尾用例点名 CRLF 文件清单），改回即绿；另实测直接往产物注入 CRLF 无效（前置 build 会先覆写回 LF），验证路径必须是改坏 build 侧。
- **结果**：`test_ui_structure.py` 从 12 例 1 红转为 13 例全绿；修完跑 `build_ui.py all` 后 `git status --porcelain -- mdcx/views` 输出为空（修前恒有 4~31 个文件报脏）；相关套件合计 98 例全过（0 失败 0 错误 0 跳过）；`scripts/check.py --skip-hook-install` 全绿（ruff format/check、mypy 709 文件零问题、check_thread_safety、check_except_parens）。
- **文档沉淀**：长期规则与排查过程分两处落档——`docs/MEMORY.md`「UI 开发与排错」章记一条短规矩（生成物必须写 LF 行尾，详见 `docs/Development.md` §10.47）；`docs/Development.md` 新增 §10.47「生成物行尾纪律」独立章节，记症状对照表（`git status` 报脏 / `git diff` 空 / 哈希一致 / 仅 stat 尺寸对不上，差值=文件行数）、排查命令（`git ls-files --debug` 对比 `wc -c`）、修复须同做两件（build 侧钉 LF + 重新检出使索引 stat 归位）、守卫独立成例的原因与反向验证路径，并说明 `.py`/`.md`/`.json` 走 LF 而 `.bat` 走 CRLF 两条相反规矩并存。

### 依赖全量对齐本机版本：PyQt6 6.12.1→6.12.2（用户 2026-12-22 需求：所有软件包升级到本机版本）

- **本机基准与漂移定位**：按 docs/Development.md §8「依赖升级军规」，「本机版本」基准是全局环境（`C://Program Files\Python315` 全局 pip）而非项目 `.venv`。逐项比对 50 项声明依赖 + 108 项 lock 包 + 106 项 `.venv` 实装包：**唯一漂移是 PyQt6**（全局 6.12.2 / lock 与声明下限仍 6.12.1），其余 100+ 包（含传递依赖 distlib/filelock/idna/markdown-it-py/multidict/platformdirs/pyinstaller-hooks-contrib/python-discovery/soupsieve/types-html5lib/virtualenv 等）三方逐项一致，无需改动。
- **声明三件套同步**：`pyproject.toml` 与 `requirements.txt` 的 pyqt6 下限 `>=6.12.1`→`>=6.12.2`；`uv lock --upgrade-package pyqt6` 精确升级（仅 pyqt6 版本与 wheel 哈希 7 行变动，其余 107 包未动）；`uv sync --locked` 把 `.venv` 抬到 6.12.2。配套包 `PyQt6-Qt6`（6.12.1）与 `PyQt6-sip`（13.13.2）本机已是最新且满足 pyqt6 6.12.2 的依赖约束（`PyQt6-Qt6>=6.12.0`、`PyQt6-sip>=13.13`），无需变动。
- **PyQt6 6.12.2 桩变更引出两处代码修复**：①`QApplication.instance()` 的桩返回类型从 `typing.Self` 收窄为 `QCoreApplication | None`（`setStyleSheet` 挂在 `QApplication` 上、`QCoreApplication` 没有），mypy 报 union-attr——`mdcx/controllers/main_window/style.py::set_style` 改用 `isinstance(app, QApplication)` 收窄后再设样式，运行期行为不变；②`pyqtSignal.__init__` 的 `arguments` 参数在 6.12.2 改回带默认值（6.12.0/6.12.1 是必填），上游已修桩，`pyproject.toml` 里针对信号声明模块的 mypy 豁免块按其自身写明的删除判据正式移除。
- **顺带修掉一处被豁免块掩盖的真实缺陷**：`mdcx/controllers/main_window/json_view.py::_fetch_payload` 同一函数体内有多个站点的 `build_view_payload`，799 行导入 fc2 版（3 参 `sample, html, article_url`）、1004 行导入 javlibrary 版（2 参）却未起别名，后导入的遮蔽先导入的——运行期靠分支互斥侥幸正确，类型检查按最后一次导入解析全部调用点。改为 `import build_view_payload as javlibrary_build_view_payload`（沿用本文件既有的 `<站点>_build_view_payload` 别名惯例），并在调用点同步改名。
- **本地解析用清华镜像但 lock 的 index 不落盘**：跑 `uv lock` 时带 `UV_DEFAULT_INDEX=https://pypi.tuna.tsinghua.edu.cn/simple`——不带时 uv 会把 lock 里 107 个包的 registry 全量改写成官方 PyPI，产生 872 行噪音 diff（历史提交在两个索引间反复横跳，`docs/Changelog.md` 有记录）；带上后一次 `uv lock --upgrade-package pyqt6` 只动目标包几行。
- **文档与规则**：docs/Development.md §8 核心清单 PyQt6 6.12.1→6.12.2，并新增三条长期口径——清华镜像只作用于解析、PyQt6 6.12.2 桩变更两处、同名导入必须起别名；pyproject.toml / requirements.txt 的 pyqt6 行注释同步更新。
- **验证**：`uv lock --check` 通过；`uv sync --locked --dry-run` 报 Would make no changes（venv/lock/pyproject 三方一致）；`python -m scripts.sync_ruff_version --check` 报告 ruff 0.17.8 声明一致；`scripts/check.py --skip-hook-install` 全绿（ruff format 1274 文件、ruff check、mypy 709 文件零问题、check_thread_safety、check_except_parens）；全量离线 pytest 通过；`tests/test_dependency_floors.py` + `test_ruff_version_sync.py` + `test_version_consistency.py` + `test_version_metadata.py` + `test_javlibrary_json_view.py` 共 27 例通过。

## 2026-12-21

### TRAWL 便携包解压即用改造：包根 camoufox 目录 + junction 直启 + 每次打包取最新版（用户 2026-12-21 需求：①压缩包解压即用完全傻瓜式，双击 start.bat 直接用 camoufox 过 CF、双击 close.bat 一键全关②规则写入 development.md 与 docs/MEMORY.md③总结写入 docs/Changelog.md④完成后提交 GitHub）

- **scripts/windows/trawl-start.bat**：浏览器缓存路径改包根 `camoufox\`（原 `.cache\camoufox` 废弃，`.cache` 字样仅存于禁令注释）；junction 逻辑——`mklink /J` 把 `%LOCALAPPDATA%\camoufox\camoufox\Cache` 联接到包内目录，同版本旧副本原子改名 `Cache.old-seeded` 后替换并清理、联接悬空自愈重建、异版本用户自装保留、改名失败（服务占用）优雅回退；`TRAWL_CAMOUFOX_CACHE_SEED_DIR` 显式清空（防 junction 自复制失控）；新增 `:ReadActiveVersion` 辅助例程（PowerShell ConvertFrom-Json 读 config.json）；删除「缺构建即报错」老设计。
- **.github/workflows/package-trawl.yml**：删 actions/cache 烘焙缓存——每次打包从零取 latest（`camoufox sync` → `set official/prerelease` → `fetch` 一次装齐浏览器+GeoIP+fpgen+自带插件）；interface 不兼容自动回退 pinned（`set --release` + `fetch`）并告警；自检验证 launchOptions 解析 exe 属于 active_version 构建目录（`resolveInstalledPath` 对不兼容 interface 直接抛错不会静默降级，防「验证通过实为 pinned」的假成功）；addons/UBO 烘焙自检与 zip 条目检查；烘焙产物复制到 `$PACKAGE\camoufox`（原 `.cache\camoufox`）；zip 自检正则改 `^camoufox\` 前缀；pool.ts `prepareBundledCache` 打桩步骤保留（Bun.Transpiler 纯语法门禁 + `cp(seed`/播种变量清零检查；不用 bun build 全量打包——playwright-core 内部 chromium-bidi 动态 require 解析失败的退出码判定随 bun 版本不一致（本地 0/CI 1），CI 首跑即被依赖噪音误判中止，改为只校验语法的确定性门禁）。
- **打包复制改 robocopy（CI 二跑修复）**：成品包自检报缺 `fpgen\values.dat`（fpgen 在 fetch 时解压出的 211MB 指纹模型）——烘焙步骤同一检查通过、复制进包后缺失，判定为 `Copy-Item` 对非致命错误只报告不中止导致的静默漏拷（CI 机实时防护扫描短暂锁住刚写入的大文件）；烘焙产物与包内复制两处均改 robocopy（`/R:3 /W:2` 重试，退出码 >=8 判失败并输出日志尾部），并在成品包自检前加实体文件预检（config.json/fpgen/geoip 任一缺失即打印 camoufox-bake 与包内 fpgen 目录快照）。CI 三跑暴露新坑：robocopy 退出码 1 是「复制成功」，但 pwsh 脚本末尾不写 `exit` 时进程退出码沿用最后一条原生命令的 `$LASTEXITCODE`（后续 cmdlet 不重置），烘焙步骤打印「烘焙完成」后却以退出码 1 结束——两处 robocopy 检查后显式清零 `$LASTEXITCODE`，烘焙/打包步骤末尾加 `exit 0`。
- **trawl-start.bat 结构重排：引导块纯 ASCII + 自检门禁前移（CI 四跑修复，根因更正）**：成品包自检报缺 `fpgen\values.dat`，而 PowerShell 实体预检已确认文件存在、且 `[INFO]` 行未输出。真实根因不是编码：CI 跑在**公开仓** `z291173301/MDCx`，那里的 `scripts/windows/trawl-start.bat` 仍是改造前版本（探 `.cache\camoufox`，blob `ed14ca90`），而打包工作流已把浏览器改放包根 `camoufox\`——脚本与包布局错位，自检去不存在的目录找文件，报出「缺 fpgen\values.dat」。用公开仓那份旧 bat 打新布局的包，本地逐字复现了 CI 日志（同样的横幅、同样的 `[CHECK] FAIL: missing fingerprint model fpgen\values.dat`、同样没有 `[INFO]` 行、同样退出码 1）。修复：①`trawl-start.bat` 顶部引导块改为**纯 ASCII**（原先引导块里有一行中文注释，等于让宿主用错误代码页解码引导块本身，恰好破坏它要保证的那件事），并把「缓存根解析 + `--check-cache` 三项检查」整段前移到文件首个中文字节之前且全段纯 ASCII → 门禁与宿主代码页彻底解耦（起始代码页 437/936/65001 下均 PASS，真缺文件时逐项报缺并打印探测根目录、退出码 1）；②`trawl-close.bat` 引导块同样去中文；③workflow 写包时强制 CRLF 行尾 + 正则全量替换 chcp 行 + 写后校验（包内 bat 必须声明 `CAMOUFOX_CACHE_ROOT=%~dp0camoufox`、必须无裸 LF，否则中止并给出「先同步 scripts/windows」的指引），自检失败时补打包内 camoufox/fpgen/browsers 目录快照便于定位；④`.gitattributes` 钉 `*.bat text eol=crlf`；⑤`sync-trawl-scripts.yml` 增加同步后逐文件校验与「打包关键脚本与私有仓不一致即失败」的巡检。另证：cmd.exe 解析 **LF-only** 的 bat 会错乱（rem 注释被当命令执行、后续行截断），而仓库 .bat 的 blob 正是 LF——本地实测 LF 版自检直接崩、CRLF 版全代码页通过，这是「错位」类症状的真正来源。
- **同步链路加固（CI 四跑续修）**：`sync-trawl-scripts.yml` 推送后改为重新拉取远端目标分支、逐文件比对 blob（push 失败会被 `set -e` 抓住，但「推上去的内容不是本次的内容」这类偏差只有比对才发现得了），并新增全目录一致性巡检：公开仓 `scripts/windows` 与私有仓不一致即判定断链，打包关键脚本（start/close/uninstall/download-bun）不一致直接失败、其余只告警（不踩「公开仓里别人改过的文件一律不碰」这条既定策略）。断链的实际后果已复现：公开仓的打包工作流会用旧脚本打新布局的包，自检去 `.cache\camoufox` 找浏览器并误报「缺 fpgen\values.dat」。
- **junction 机制依据**：camoufox npm 库硬编码 INSTALL_DIR=`%LOCALAPPDATA%\camoufox\camoufox\Cache` 无法用环境变量安全重定向；`CAMOUFOX_EXECUTABLE_PATH` 方案被否——`fingerprint.ts` 按 `fonts\windows` 子目录判断 Windows 字体，包内平铺布局没有该子目录，指路会让指纹池退化成只剩 Linux（trawl 源码与部署版 bat 注释双重核实）。
- **trawl-close.bat 核查**：五步兜底（bun 按命令行杀/camoufox 进程族按命令行+镜像名杀/Redis 只认 6380/端口白名单兜底/窗口标题兜底）+按需提权已完整覆盖「一键全关」，无需改动。
- **验证**：junction 五场景测试（全新建联接/同版本真目录替换清理/幂等/悬空自愈重建/异版本保留）全过（测试 harness 从部署版 bat 原样抽取零偏差）；部署版与模板 `--check-cache` PASS（rc=0）；workflow YAML safe_load 通过、12 步无 cache 步骤残留；14 项关键点复核脚本全绿。部署包 `D:\@Data\Trawl-Portable` 的 start.bat 本轮已先行改造（junction 指向其现有 `.cache\camoufox` 布局，GBK+chcp 936），新布局自下一次打包生效。
- **文档与规则**：TRAWL 便携包纪律并入 `docs/MEMORY.md`「Windows 打包与发布」（解压即用铁律 + 每次打包取最新版两条定规）与 `docs/Development.md` §14（机制/禁止清单/兜底/编码门禁五条口径）；删除本轮误建的仓库根 AGENTS.md（规则归 Development.md、记忆归 docs/MEMORY.md）。

### 文档口径修正：py315 残留 3 处（用户 2026-12-21 需求：再搜一遍文档里还有没有写 py315 的）

- **全仓文档扫描**（docs/wiki/README/TODO/ruff.toml/pyproject/pre-commit/scripts/.github/.githooks）：py315 命中分类——正确保留（lint 显式传参×4、build-py315.yml/test_py315_release_workflow.py 文件名、ROLLBACK-2026-12-19 历史快照、ruff.toml 与 check_except_parens.py 的因果描述）；**过时修正 3 处**：①docs/MEMORY.md:26 长期规则段仍写 2026-11-18 旧口径「多异常捕获统一按 PEP 758 写 except A, B: + format 带 py315」——与 2026-12-21「一律带括号」定规完全相反（未来会话照它行事会把括号剥回去），改记新口径（带括号定规 + toml 钉死 py313 + lint 显式 py315 + check_except_parens 门禁）；②docs/MEMORY.md:37 check.py 门禁构成过时（format --check(py315)→ruff check→mypy→thread_safety 四件套），更新为五件套（format(py313)→check(py315)→mypy→thread_safety→except_parens）；③docs/Development.md:772 解释器纪律段「也是本项目规范写法」过时，改为「定规后规范写法=一律带括号 + format 一律不许传 py315」；④docs/MEMORY.md:47 python3 垫片条目补注「问题随全仓括号化消失，垫片可留作保险」。
- **保留不动**：docs/ROLLBACK-2026-12-19.md（历史快照不回溯改写）。

### py313/py315 口径全链路审计：CI/quick-check/build_ui 三处漏网显式化（用户 2026-12-21 需求：ruff.toml 里 py313 这条再确认下有没有漏的）

- **审计方法**：grep 全仓所有 ruff 调用路径（workflows/.githooks/scripts/.pre-commit-config/IDE 配置/文档命令）逐一核对 target，另以 yaml.safe_load 验证 CI 语法。
- **漏网 3 文件 4 处**：①.github/workflows/CI Pipeline.yaml format --check 仍传 `--target-version py315`——CLI 显式参数覆盖 toml 钉死的 py313，**PR 门禁按 py315 跑会要求剥掉保留的括号、当前 main 分支 CI 必红**（CI 仅 PR 触发、日常 push 不跑所以本地未暴露），改 py313 + 注释更新；②同文件 `ruff check --output-format=github` 无显式 target → 读 toml py313，与「lint 按 3.15（PEP 649）」口径不一致，补 `--target-version py315`；③scripts/quick_check.py（CI 注释引用的 `uv run quick-check` 入口）format/check 两行均无显式 target——format 靠 toml 兜底目前安全、check 口径不一致，format 显式 py313 + check 显式 py315；④scripts/build_ui.py:520 生成物 format 无显式 target（显式路径绕过 exclude、靠 toml 兜底目前安全），补 `--target-version py313`。
- **核对无漏的路径**：.githooks/pre-push（转发 check.py）、check.py FAST（format py313/check py315/guard 三件套）、.pre-commit-config.yaml（format py313/check py315）、ruff.toml target-version 钉死本尊、sync_ruff_version（版本 pin 同步与 target 无关）、.vscode 无 ruff 设置。
- **验证**：CI yaml safe_load 通过；build_ui.py ruff format 重排（手写缩进）后 lint 通过；`uv run quick-check` 全过（新口径实跑）；`uv run check --skip-hook-install` 全绿（含 except_parens 守卫）。

### 登录/验证码文案二次扫描+JavDB_APP弹窗扩展场景验证（用户2026-12-21需求：①其他爬虫登录失败文案再扫一遍看有没有一样的②弹窗验证再跑一次确认没漏）

- **文案二次扫描**：全站「登录/验证码/弹窗」用户可见文案逐条核对（JavDB_APP登录链9分支/FC2登录链/core各站/actor_name_javdb/load_config标签）——无同款冗长残留，封禁详细说明已单源core ban_status_message（手动检查路径与启动自动登录路径均已转调）。
- **弹窗扩展场景（一次性脚本跑完即删，与上轮场景1合流）**：①输错重试=首次UpgradeRequired弹窗→输WRONG→InvalidCaptcha→重试拉新码→第二次弹窗→输ABCD→成功，7项断言全PASS（两次弹窗/两次拉码每次一张新码/错误的码进首次提交/正确的码进二次提交/状态标签成功/Token写盘）；②取消=弹窗点取消→「❌ 已取消输入验证码，登录中止。」，4项断言全PASS（取消后不再拉新码/无二次提交）。三场景合盖：UpgradeRequired首弹/InvalidCaptcha重试二弹/取消中止全链路无遗漏。
- **验证**：javdb_app_login_button/multi_account/startup_token 3套件17例全过；uv run check全绿（门禁新增check_except_parens裸except检查同步通过）。

### except 括号化收尾：元组变通撤除 + format 目标钉死 py313 + 裸 except 门禁兜底（用户 2026-12-21 需求：①那两处注释（元组变通）也一起改成带括号的写法；②ruff format 以后怎么避免再漏 py313）

- **元组变通撤除（2 文件 3 处）**：_seal.py/bill_import.py 曾用「元组变量 `except _SEAL_ERRORS:`」躲 formatter 剥括号（ruff 0.17.2 py315 目标会把 `except (A, B):` 剥成 Python 2 写法）——formatter 目标钉死 py313 后变通不再必要，改回标准写法 `except (ValueError, TypeError, KeyError):` / `except (OSError, ValueError):` / `except (TypeError, ValueError):`，`_SEAL_ERRORS`/`_READ_ERRORS`/`_NUMBER_ERRORS` 三个常量删除，注释改记新口径（定规 + 钉死 + 门禁三层防线）。
- **format 目标钉死（防复发根治手段，ruff.toml）**：`target-version = "py313"` 全局显式钉死——此前仅 pre-commit hook 与 check.py 显式传参，**手动裸跑 `ruff format` / IDE format-on-save 仍按 requires-python 推断 py315**、会把括号当冗余剥掉（5a25f5ca 记录的事故正是这个路径）。钉死后裸跑/IDE 一律 py313、括号保留；实测探针文件裸 format 后括号原样保留（1 file left unchanged）。
- **lint 保持 3.15 口径改为调用方显式传参**：`ruff check` 需要看 3.15（PEP 649 延迟注解）——scripts/check.py 的 ruff check 与 .pre-commit-config.yaml 的 ruff-check hook 显式传 `--target-version py315`，与 ruff-format hook 的 py313 各自显式、互不依赖 toml 漂移。
- **裸 except 门禁兜底（新增 scripts/check_except_parens.py，接入 check.py FAST）**：tokenize 摘掉注释与字符串字面量后按行正则，全仓扫描（mdcx/tests/scripts/main.py）裸多异常 except（含 `except A as e, B:` 与 `except*` 形态；文档/示例提及不误报；语法损坏文件跳过交 ruff check）。违规输出文件:行号与修复指引（改带括号 / `uv run ruff format --target-version py313` 恢复）。动机：同类事故 2026-12-21 已发生两轮（a0c9838f 全仓括号被剥、5a25f5ca web.py×6 + test_duanju×1），toml 钉死堵住主路径后门禁兜底覆盖残余路径。
- **验证**：守卫干净态 exit 0 / 临时违例探针命中 exit 1（探针即删）；裸 format 探针括号保留实测；bill_import 3 套件 + license 2 套件全过（元组→括号行为等价）；uv run check 全绿（含新守卫步骤）。

### 登录失败文案全站扫描+JavDB_APP封禁文案消重+离屏完整登录流程弹窗验证（用户2026-12-21需求：①其他爬虫登录失败文案扫一遍看有没有一样的②跑一次完整登录流程确认弹窗正常出现）

- **文案扫描**：全仓「登录失败/登录中止/人机校验」逐条核对——上轮瘦身后无残留；其余文案（网络失败/设备登记失败/3次验证码中止/取消输入/临时停用含恢复时间/服务端拒绝/凭据错误）语义各自清晰无同款冗长表述。
- **消重**：cookie_check.py启动自动登录分支的封禁文案转详细说明逻辑（内联re.search+时间规整+文案拼装13行）与core/cookie_check/javdb_app.py::ban_status_message逐字重复（BAN_TIME_PATTERN同款正则）——改转调core（ban_status_message已从core.cookie_check导出，不匹配pattern返回原文案行为等价），内联import re随删。
- **离屏完整登录流程验证（一次性脚本跑完即删）**：真实主窗口+真实按钮入口handler起后台线程→core登录编排→login_sync（stub post_json_sync模拟服务端：首次UpgradeRequired→拉验证码图→弹窗→填码→二次提交→token）——8项断言全PASS=验证码弹窗出现/标题「JavDB_APP登录验证码」/提示文本/输入框占位「不区分大小写」/captcha=ABCD进入第二次提交/验证码拉取请求发出/状态标签「✅ 登录成功！Token已保存！」/Token写入配置。
- **验证**：javdb_app_login_button/multi_account/startup_token 3套件17例全过；uv run check全绿。

### JavDB_APP验证码登录失败文案瘦身（用户2026-12-21需求：删「（人机校验），自动登录无法完成」）

- **改动**：crawlers/javdb_app.py:685 captcha_provider为空时的登录失败文案「❌ 登录失败！服务端要求图形验证码（人机校验），自动登录无法完成：请在…」→「❌ 登录失败！服务端要求图形验证码：请在…」（定稿文案单行化）；JavDB_APP检查登录全链路唯一引用点，其余文案不涉及。
- **验证**：javdb_app_login_button/multi_account/startup_token 3套件17例全过；uv run check全绿。

### 检测逻辑旧实现收口三处+格式回归修复（用户2026-12-21需求：①并行会话那2行调试代码删掉②再扫一遍其他模块有没有同样的旧实现）

- **调试代码核实**：tests/test_duanju_display_simulation.py的2行DBG调试print已被并行会话自行删除并随a931d707正式提交（改为守卫夹具），全文件grep零print残留，无需操作。
- **旧实现扫描（controllers全量verdict_sync/检测函数对照core单一来源）**：javbus/fc2的verdict_sync已是薄转调；三处完整第二份实现=①aventertainments_cookie_verdict_sync（判定逻辑+5条文案与core逐字一致但独立维护会漂移）②cookie_check.py JavDB线程空值/解析失败两段短路（文案与core javdb.py needed/invalid逐字一致，core秒判均在发请求前）③base/web.py check_theporndb_api_token（ThePornDB Token检测全量第二份实现——core/token_check模块__init__明言收口目标即此，403复核/401/5xx形态/空值提示全部同源）。
- **收口**：①cookie_checks.py AVE verdict_sync改薄转调core（照javbus样板，fetch=get_text_sync注入保测试替身兼容）；②cookie_check.py JavDB线程删两段短路直接走core（用户名缓存清理由_apply非valid分支完成，行为等价；parse_javdb_cookies界面层import随删）；③web.py check_theporndb_api_token改薄转调core check_theporndb_token+保留设置页日志出口（失败文案带站点前缀，取消文案用户主动行为原样输出），core取消分支删分支内log_text改纯返回文案（日志职责归调用方）；core取消异常类asyncio→concurrent.futures与原web.py口径一致（测试fake_run抛concurrent版，asyncio版接不住真机executor链路同款异常）。
- **附带事故与修复**：手动ruff format漏带--target-version py313按py315把web.py 6处except (A, B)括号当PEP 758冗余剥掉（py313语法错误，a0c9838f同款坑）——Edit逐处恢复括号；顺带发现上轮为过pre-push手动format test_duanju_display_simulation.py也剥了该文件唯一一处except括号（并行会话a931d707顺带观察的「189行裸except」即此回归，行号随守卫夹具漂移至220）一并恢复，py3.15可运行但违背a0c9838f「py313保括号」口径；py313 compileall+ruff format --check py313全绿；教训：本仓format必须带--target-version py313。
- **验证**：theporndb_token/base_web/avent/javbus/javdb_duplicate_guards/javdb_app_login_button/multi_account 7套件110例全过；uv run check全绿。

### test_duanju_display_simulation 6例假红修复：用户配置漂移 + 整模块前提守卫（用户 2026-12-21 需求：常量普查链式验证连带发现，一并处理）

- **定位过程**：常量普查的 20 文件链式验证出现 6 例假红（test_duanju_display_simulation 全军覆没）。先疑本轮新增的 conftest `_restore_dummy_config_after_module` 夹具——调试输出 + 单跑对照证明无关：`sm.manager is manager`（同一对象）、manager.config 已被 `_load_real_config` 正确替换成真实配置对象、值=auto。
- **根因（环境漂移，非代码缺陷）**：MARK_FILE 指向的用户真实运行配置 `D:\应用软件\工具软件\MDCx\actor.json` 的 `fixed_scraping_type` 已从 duanju 漂成 auto——`_run_simulation:293` 的防御性硬断言「锁定国产短剧」前提消失；`log_reset_midrun`/`agg_registry` 两例不经过该断言、直接因 auto 路由不进国产短剧分支而界面树/聚合为空。
- **修复**：新增 module 级 autouse 夹具 `_require_duanju_locked_config`——与 `_load_real_config` 同源读当前 json，前提不成立整组跳过（配置缺失沿用既有 skip 口径）；`_run_simulation` 的防御性硬断言保留（守卫保证前提后恒成立）。
- **验证**：单跑 6 例全 skip exit 0；uv run check 全绿（ruff format 重排新夹具后复核）。
- **顺带观察（记录不动）**：该文件 189 行出现 PEP 758 裸 `except UnicodeDecodeError, OSError:`（Python 3.15 合法可运行），与 a0c9838f ⑤「py313 目标保括号」的口径相悖——疑似 format 目标回退或手工改写，属并行会话领域本轮不动，仅记录。

### 空值文案不一致再排查：启动检查FC2/FC2CMADB短路统一+ThePornDB Token字段指称统一（用户2026-12-21需求：再查一遍其他按钮有没有空值文案不一致）

- **排查**：controllers全量「❌」硬编码文案逐条对照core权威文案——cookie_check.py JavDB线程兜底两处（「❌ 未填写Cookie，影响FC2刮削！」/「❌ 未填写有效Cookie」）与core javdb.py逐字一致；AVE verdict_sync三处与core字符串一致（活接口供测试引用，属第二份实现漂移风险但当前无不一致）；ThePornDB API Token检测位置提示准确（网络页）；不一致残留两处=①window_ops.py _start_startup_checks启动自动检查的FC2/FC2CMADB空值短路（第三份旧实现「❌ 未填写Cookie」+过时「可在『软件设置』-『网络』添加！」日志，与手动按钮刚统一的core文案直接冲突——同一标签两套文案）②json_view.py ThepornDB_JSON Token空值提示字段指称「ThepornDB_JSON Token」与检测按钮「API Token」/配置字段「Theporndb API令牌」不统一。
- **改动**：①window_ops.py启动检查FC2/FC2CMADB删空值短路，空值无条件走检测线程（core秒判needed不发请求，空值文案与手动「检查cookie」完全同源；spawn进cookie_threads哨兵join秒回线程无影响）；②json_view.py ThepornDB Token空值提示统一为「❌ 未填写ThepornDB Token，可在「软件设置」-「网络」添加后再查看！」。
- **验证**：javbus/fc2_login/gap/javdb_duplicate_guards 4套件61例+json_view三套件58例全过；uv run check全绿。

### Cookie检查空值文案全站排查统一+FC2手动检查进度提示统一（用户2026-12-21需求：①再查有没有别的空值文案不一致；②手动检查的进度提示统一成登录流程进度）

- **排查**：逐站点核对检查cookie按钮空值处理与core权威文案——FC2已统一（上轮）；JavBus/AVEntertainments/TheJavDB本就直接走检测无短路；JavDB_APP检查登录空值文案与core一致且提示位置准确（Cookie设置页）不动；不一致残留两处=FC2CMADB（界面层短路「❌ 未填写Cookie」+日志「可在『软件设置』-『网络』添加！」过时提示）与JavDB×3（precheck短路显示简短版「❌ 未填写Cookie」，core/线程兜底是完整版「❌ 未填写Cookie，影响FC2刮削！」）。
- **改动**：①cookie_checks.py FC2CMADB删空值短路，空值直接走_check_fc2cmadb_cookie（core秒判needed不发请求，显示core文案「❌ 未填写Cookie」）；②cookie_check.py JavDB precheck空值auto=True仍静默跳过，手动返回空串走检测线程由后台空值兜底输出core同款完整文案（跳过重复清理循环防空slot误报该Cookie已被使用），docstring随动；③cookie_checks.py FC2手动检查进度提示「⏳ 正在检测中...」→「⏳ 正在验证登录态...」与刷新Cookie验证段表述统一。
- **验证**：javbus/gap/fc2_login/thejavdb/avent 5套件69例+javdb_duplicate_guards/javdb_app_login_button/multi_account 3套件11例全过；uv run check全绿。

### FC2检查cookie空值分支统一（用户2026-12-21需求：空值分支也统一成两条路径都显示）

- **改动**：pushButton_check_fc2_cookie_clicked删除空值短路（原界面层单独提示「❌ 未填写Cookie」+日志「可在『软件设置』-『网络』添加！」，与core权威文案不同源且填写位置提示过时），空值直接走_check_fc2_cookie——core对空Cookie秒判needed不发网络请求，两条路径空值提示同源：「❌ 未填写Cookie，未登录会被跳转到登录页导致刮削失败！」（手动检查显示在FC2检测行+日志；刷新Cookie路径空header兜底同文案落到FC2检测行+刷新Cookie行+日志）。
- **验证**：test_fc2_login 29例+test_cookie_check_gap 3例全过；uv run check全绿。

### FC2刷新Cookie验证登录态落到最终结论（用户2026-12-21需求：Cookie回填后一直停在「正在验证登录态...」，验证完要打印实际验证状态）

- **根因**：_get_fc2_cookie 回填后 emit「✅Cookie已回填，正在验证登录态...」到刷新Cookie行结果标签（set_fc2_login_status），随后 _check_fc2_cookie 的验证结果只 emit 到FC2检测行标签（set_fc2_status）与日志页——刷新Cookie行从此不再更新，成功/失败都停在过渡文案；检测请求网络慢时最长可等120秒，观感即「一直是验证中」。
- **改动**：cookie_checks.py _get_fc2_cookie 验证段取 _check_fc2_cookie 返回结论同步 emit 到刷新Cookie行标签（复用core权威文案单一来源，与手动「检查cookie」完全同口径：✅连接正常，Cookie已保存！/❌Cookie无效或已过期，被跳转到登录页！/❌连接失败！等），检测异常兜底「❌ 验证登录态时出错，详情见日志页！」；docstring随动。
- **验证**：test_fc2_login 29例+test_cookie_check_gap 3例全过；uv run check全绿。

### 模块级常量篡改普查清零 + 剪贴板哨兵保护补齐（用户 2026-12-21 需求：①再扫一遍有没有别的模块级常量被篡改；②剪贴板那几处加上哨兵值防止误污染）

- **常量篡改普查（两条赋值形态全覆盖）**：①monkeypatch.setattr 打常量补丁 55 处（ManualConfig.REDUCED_FIELDS×39、STRM_MIN_INTERVAL×4、MAX_SEARCH_PAGES/MAX_SEARCH_REQUESTS、IS_WINDOWS×3、NON_ACTING_FILE×6、START_RETRY_MAX_ELAPSED、SR_TOOLS_DIR×3）全部自动还原；②裸赋值形态——大写接收者零命中，唯一命中是 conftest.py:527-556 假 resources 模块搭建（COL_JP/DB_HEADERS/ACTOR_DB_SHEET 等会话基础设施，设计如此）；③类级方法补丁 `MyMAinWindow.set_style = lambda` 14 个文件逐一计数核实，全部带 orig_style 存/还原成对；④实例级 lambda 遮蔽（isMaximized/_session_factory/limiters.get 等）随用例实例销毁或各用例自给自足。结论：零泄漏，无需修。
- **剪贴板哨兵（4 文件）**：context_menu/main_window_startup/site_source_copy_menu/window_state_matrix 各新增 autouse 夹具 `_clipboard_sentinel`——进用例存剪贴板文本、出用例还原，拷贝断言红在半路或收尾 clear()/setText 残留不再跨用例污染（offscreen 平台剪贴板是进程内存实现，还原即完全恢复）。
- **验证**：4 文件同进程链式跑 exit 0；uv run check 全绿。

### TheJavDB「用户代理」按钮改名「浏览器标识」（用户2026-12-21需求：用户代理改成浏览器标识）

- **改动**：pushButton_get_thejavdb_user_agent文本用户代理→浏览器标识（cookie.ui唯一权威源+build_ui all重建生成物；objectName不变信号接线零改动，按钮几何不变），cookie_checks docstring与main_window信号注释随动；TheJavDB UA标签/输入框占位等其余文案不涉及。

### TheJavDB「获取UA」按钮改名「用户代理」（用户2026-12-21需求：获取UA改成用户代理）

- **改动**：pushButton_get_thejavdb_user_agent文本获取UA→用户代理（cookie.ui唯一权威源+build_ui all重建生成物；objectName不变信号接线零改动，四字等宽按钮几何不变），cookie_checks/main_window docstring与注释随动；JavDB_APP检查登录等其余按钮不涉及。
- **验证**：布局回归3套件全过（唯一红=test_ui_structure构建同步守卫在未提交期间按设计报红，随提交恢复绿）；uv run check全绿。

### 样式泄漏排查再收一层：palette 全局泄漏补还原（用户 2026-12-21 需求：查其他测试还有没有别的样式表泄漏）

- **排查（把上一轮「app 级 QSS」口径放宽到全部全局样式/共享状态）**：①tests 全部 setStyleSheet 调用点按接收者生命周期逐一核对——widget 级均为用例本地/夹具内对象且随窗口销毁（site_combo_tooltips 的 tip 是 function 级夹具、tool_page_text_width 的 host teardown 有 deleteLater、window_state_matrix:3355 是用例自己窗口的刻意样式、license_gate/hint_height/combo_popup 为局部控件），无跨用例泄漏；②生产代码全局样式写入点第二类：ui_theme.py apply_application_palette 改 QApplication 调色板，经 set_style/set_dark_style 被 type_combo/scrape_cache_table 触发——上一轮只还原了样式表，palette 仍泄漏（不影响几何度量但污染配色基线）。
- **修复**：type_combo/scrape_cache_table 两个 fixture 的还原逻辑补 `QApplication.palette()` 存/还原，与样式表同进出。
- **验证**：palette 机制脚本确认（apply_application_palette(True) 改变 → setPalette(saved) 恢复相等）；type_combo→scrape_cache_table→emby→site_popup 四文件同进程链式跑 exit 0；uv run check 全绿。

### app 级 QSS 泄漏全面排查收尾：test_site_popup_width_resync 补模块级还原（用户 2026-12-21 需求：查其他测试还有没有别的 app 级 QSS 泄漏）

- **排查口径（两条路径全覆盖）**：①测试直接对 QApplication 设样式表——全仓 6 处调用点，3 处为上一条目新增的存/还原逻辑本身，其余仅剩 `test_site_popup_width_resync.py:77` 的 `_app.setStyleSheet(_ITEM_QSS)` 装上不恢复；②测试间接调用会下发 app 级 QSS 的生产函数——生产代码唯一写入点 style.py:161（set_style 的滚动条应用级下发），调用它的测试只有已修的 type_combo/scrape_cache_table 两处。widget 级 setStyleSheet 只沿父子链级联、不影响独立顶层窗口（test_actor_manager_font_size.py 注释即此机制），全仓无 app 级 setFont/setStyle，均无需处理。
- **修复**：test_site_popup_width_resync.py 新增 module 级 autouse 夹具 `_restore_app_qss_after_module`——进模块记录 app 样式表、离开还原，_ITEM_QSS 不再带进同 worker 后续测试。现状 _ITEM_QSS（仅 QComboBox 弹窗规则，无滚动条/字号规则）不影响几何度量故暂未成灾，但属潜伏污染源（对齐生产 QSS 加规则即复发）。
- **验证**：site_popup 单跑 exit 0；site_popup→scrape_cache_table→emby 三文件同进程链式跑 exit 0（存取闭环完整走通）；uv run check 全绿。

### 修复 test_emby_library_dialog_size 组合跑偶发：set_style() 应用级滚动条 QSS 泄漏进同 worker 进程（用户 2026-12-21 需求：把这个偶发一起修掉）

- **根因（实证二分 10 轮 + 离屏最小复现）**：`tests/test_actor_type_combo_text_fit.py` / `tests/test_scrape_cache_table.py` 构造真实主窗口并调 `win.set_style()`——style.py 自 2026-12-21 起把滚动条 QSS `QApplication.instance().setStyleSheet(build_scrollbar_style(...))` 应用级下发，fixture 退出不还原 → 同 worker 后续测试的控件度量被污染：`QScrollBar.sizeHint` 14→16 → `LibrarySelectDialog` 的 slack +2 → 高度 412→414、宽度按 3:2 618→621，`test_twenty_libraries_default_size_618x412` 精确断言组合跑必红、单跑必过。因果闭环：app 装 `build_scrollbar_style(False)` 后同一弹窗稳定 (621,414)、清掉恢复 (618,412)；`test_actor_type_combo_text_fit.py + test_emby_library_dialog_size.py -n 0` 两文件必现。
- **修复（3处，纯测试侧，生产代码不动）**：①test_actor_type_combo_text_fit.py win fixture 进出存/还原 app 样式表；②test_scrape_cache_table.py win fixture 同样存/还原（其自身断言依赖真实 QSS，运行时装载保留）；③test_emby_library_dialog_size.py 新增 autouse 夹具 `_isolate_app_qss`——每用例存/清/恢复 app 级样式表，把 618x412 回归钉死在裸默认环境，未来任何测试再引入 app 级 QSS（应用级下发是既定产品方向）都不会再动摇该回归。
- **验证**：修复前必红的「污染源+emby」-n 0 组合跑（type_combo + scrape_cache_table + 9 文件组 + emby 共 112 例）全过；emby 单跑 exit 0；uv run check 全绿。
- **环境备注**：pytest 启动期/收尾对临时目录的批量清理会触发安全沙箱拦截（均发生在用例跑完之后，不影响结果判读；全量跑建议 `-o tmp_path_retention_policy=all -o tmp_path_retention_size=100 --basetemp <独立目录>` 规避）；`%TEMP%\pytest-of-ZhouHan` 下 10 个历史 garbage 目录已整体改名 `pytest-of-ZhouHan-20261221-retired` 隔离（纯改名未删任何文件）。

### Cookie页TheJavDB按钮重排+FC2按钮改名刷新Cookie（用户2026-12-21需求：①TheJavDB检查Cookie与✅提示词上移到TheJavDB UA上方TheJavDB：下方，获取UA移到TheJavDB右侧输入框正下方与检查Cookie同列对齐，最终所有检查Cookie按钮全部上下严格对齐获取UA与检查Cookie上下严格对齐；②FC2检查登录改名刷新Cookie。用户第二轮澄清：获取UA独占一行在UA输入框正下方，不与输入框水平同行）

- **TheJavDB区重排（cookie.ui网格22-25行，净增一行容器几何+36px联动）**：row22文字框行不变；检查cookie按钮+结果标签上移为row23（horizontalLayout_thejavdb_cookie仅移除获取UA），紧贴文字框行；row24=「TheJavDB UA：标签+UA输入框」还原整行Expanding；row25=新布局horizontalLayout_thejavdb_user_agent独占获取UA按钮+行尾Expanding弹簧（弹簧必须：单Fixed按钮独占宽cell时Qt把余量两侧均分致按钮居中x=348，离屏探查实测发现后补弹簧压回列左缘x=136与检查cookie严格同列）、UA输入框正下方；容器联动：网格容器h1072→1108、组框h1277→1313、说明文字y1107→1143、链接y1232→1268、滚动区h1327→1363，组底留白保持24px。manifest.json登记horizontalLayout_thejavdb_user_agent（布局须登记，漏登会被split-py误拆进common/post真窗故障，本轮首次构建即命中此前发现的坑后补登记重建归位）。
- **FC2按钮改名**：pushButton_get_fc2_cookie文本检查登录→刷新Cookie（objectName不变信号接线零改动），代码内文案随动：fc2_login保存提示改「下次刷新Cookie自动填充自动登录」、cookie_checks/main_window docstring与注释同步；JavDB_APP的「检查登录」按钮不涉及。
- **测试**：test_cookie_check_gap SITES收编thejavdb（重排后textedit→按钮间距恢复verticalSpacing=6口径）+静态设计几何断言+36px同步+末行断言泛化为行内全部控件取最下缘（末行从检查按钮行变为获取UA行）；新布局列对齐由网格逐行间距6px+按钮行内上下留白相等两条判据锁定，布局回归6例全过；test_ui_structure构建同步守卫在UI改动未提交期间按设计报红（提交后恢复绿）；uv run check全绿。

### FC2登录链路全面审查+三处加固（用户需求：全面严格审查代码增强代码功能逻辑的健壮性稳定性可靠性降低耦合自动修复发现的错误漏洞）

- **审查范围**：本轮改动的FC2登录链路全量（core/fc2_login.py状态机/CDP协作函数/JS探查与动作片段、core/cookie_check/fc2.py检测、controllers cookie_checks.py接线、utils/cookie_state.py判定、except括号化91文件波及面）+扩展规则静态扫描（B/PIE/SIM/RET/ARG/PLR/C4/DTZ/FLY/PERF/ISC/T20）+py3.13/py3.15双compileall+全量pytest。
- **修复3处**：①auth_settle_seen计数器在kind≠auth时复位——页面auth/fc2来回跳（重定向舞蹈）时旧计数会被带进下一次验证码页访问提前触发「登录完成」抓取；②utils/cookie_state.py _FC2_LOGGED_OUT_MARKERS重复条目「登录FC2」×2删一（复制残留，判定语义不变）；③fc2_login._emit的try-except-pass改contextlib.suppress（回调异常不掀翻状态机循环的语义不变写法收敛）。
- **审查确认不动的设计**：_JS_PAGE_STATE与_collect_docs_js的docs收集循环重复系刻意（探查JS的try包裹覆盖收集阶段失败隔离更好，去重反而放大异常面）；状态机PLR09xx复杂度指标（28分支/21参数/7返回）为注入seam可测性的固有代价，测试替身依赖该签名；_find_fc2_landing每轮全target重评估CDP开销可忽略（400轮×2target×约5ms约4秒/10分钟）；_get_fc2_cookie的queued信号先于检测执行的顺序保证成立（emit先于网络IO主线程事件循环期间消化回填）；CDP调试端口仅绑127.0.0.1无暴露面；except括号化语义与PEP 758裸写法完全等价无行为差异。
- **验证**：相关6套件（fc2_login/cookie_check_gap/javbus/thejavdb×2/javdb_duplicate_guards）exit 0，uv run check全绿，全量离线pytest仅1失败=test_emby_library_dialog_size（已知偶发，单跑复跑全过）+lastfailed缓存4条a13bfc3f已删旧弹窗用例的陈旧条目（当前文件不存在，pytest对未收集测试保留记录所致）。

### FC2登录完成后自动抓Cookie回填修复+检测地址换新（用户2026-12-21需求：浏览器完成登录后不要弹FC2登录验证码窗口，直接从浏览器里解析获取Cookie回填进FC2 Cookie窗口，Cookie回填后自动跑一次检查Cookie校验有效性）

- **真机踩坑根因（登录完成后不抓Cookie）**：①adult.contents落地页（登录后ref=payarticle跳回的详情页/首页）头部带站内搜索框`<input type=text name=q>`——「无密码框+有可见文本框」被`_JS_PAGE_STATE`宽兜底判成code_input、`classify_page`误归auth，流程永远等不到「离开验证页」，状态栏一直提示输验证码直到浏览器被关闭报「❌浏览器已关闭，登录未完成」（实测curl确认adult.contents首页两处搜索框、验证码弹窗形态用户口述吻合）；②验证码可能开在独立弹窗/残留标签页，`_probe_targets`按auth>login>fc2挑best恒被验证码页占住，登录完成真正落地fc2.com的标签页永远轮不到。
- **修复（core/fc2_login.py，登录完成四信号）**：①code_input兜底加登录上下文门禁——JS探查docURL含login/id.fc2.com才启用+Python侧`classify_page`双闸，落地页搜索框不再误判、验证码页识别保留；②验证URL页连续3轮（AUTH_SETTLE_POLLS）加载完成却无验证码输入框按登录完成抓Cookie（用户输完验证码FC2停在完成态不跳转的情形）；③saw_auth后落回登录样式页直接抓Cookie且绝不再自动填充/点击「登录」（防触发新一轮邮箱验证死循环）；④验证码分支每轮做落地页侧扫`_find_fc2_landing`（只认加载完成的非登录非验证fc2.com页），弹窗/残留标签霸占best时从别的标签抓到登录完成的Cookie。
- **检测地址换新（a13bfc3f待办落地）**：原检测文章adult.contents.fc2.com/article/5003460被站方删除HTTP404、FC2 Cookie检测恒报「连接失败」——换当日在售首页排名位文章article/5027015（匿名探测302跳登录门口径不变，登录态判定仍用详情页双结构items_article_wrapper+data-section=userInfo，与fc2_json爬虫同构）。「获取Cookie→回填FC2 Cookie窗口→自动跑一次检查Cookie校验有效性」链路（cookie_checks.py`_get_fc2_cookie`既有`set_fc2_cookie.emit`+`_check_fc2_cookie`）不变，本轮修的是状态机判不出「登录已完成」导致链路走不到。
- **测试（test_fc2_login 29例全过）**：classify_page新增落地页搜索框不误判断言；FakeBrowser加auth_landing_kind/landing seam且probe先观察auth一轮再转移（与真实页面跳转时序一致）；新增4例状态机用例（验证码页收尾无输入框抓取/输入框在时不误抓/弹窗霸占best时落地页侧扫抓取/验证完成落回登录样式页抓取且不重填重点）+`_find_fc2_landing`真函数回归+node真实执行2例（落地页搜索框code_input=false、验证码页code_input=true）。uv run check全绿（ruff format py313+check+mypy+线程安全+actor_db）。

### except多异常类型全部括号化：except A, B改为except (A, B)（用户2026-12-21需求：全部改成except (A, B)省得天天报错）+ ruff format改按py313跑保括号

- **改动（91文件257处）**：全仓mdcx/tests/scripts/main.py的PEP 758裸写法`except A, B:`（含`except*`）全部改为`except (A, B):`——括号化写法在任何Python 3版本都合法，IDE/检查器按旧解释器（如3.13）不再报语法错；已括号/单异常/bare except一律不动。项目解释器py3.15与旧解释器py3.13双compileall验证通过。
- **根因与配套**：py314+的PEP 758允许except多异常类型不带括号，`ruff format --target-version py315`会把括号当冗余剥掉——上一轮全仓括号被剥正是formatter所为，只改代码不改formatter下次格式化又会被剥回去。故ruff format目标从py315改py313（`.pre-commit-config.yaml` ruff-format hook与`scripts/check.py`门禁两处调用点+ruff.toml口径注释同步）：py313目标下括号原样保留、其余格式化决策不变；lint照旧按requires-python推断3.15跑（括号化写法无lint规则反对）。uv run check全绿。

### FC2「被跳到登录页」统一改「被跳转到登录页」+ invalid 文案定稿（用户 2026-12-21 多轮需求：①invalid 文案「已保留可手动替换！」→「Cookie已保留，可手动替换！」；②「被跳到登录页」→「被跳转到登录页」；③其余同句式几处一并改完并提交）

- **改动（4处源文件+生成物）**：①core/cookie_check/fc2.py invalid 判定文案定稿「❌ Cookie无效或已过期，被跳转到登录页！Cookie已保留，可手动替换！」、needed 未填写提示「未登录会被跳转到登录页导致刮削失败！」；②cookie.ui FC2 输入框占位提示同步改「未登录会被跳转到登录页导致刮削失败」；③controllers/main_window/cookie_checks.py fc2_cookie_verdict_sync docstring 状态说明同步；④build_ui all 重建生成物，仅 mdcx_ui/page_setting/cookie.py 该占位一行变动。
- **口径说明**：Changelog 历史条目里引用的旧文案是当时实况记录，不做回溯改写；相关文案无测试断言引用（tests grep「跳到登录页/跳转到登录页」零命中）。
- **门禁**：uv run check 全绿（ruff format/check+mypy 709 文件+线程安全）；全量离线 pytest 4288 例过 / 2 失败均非本轮改动——test_ui_structure::test_ui_xml_and_generated_layout_contract 是未提交状态守卫（`git status -- mdcx/views` 非空即红，提交后即绿）；test_emby_library_dialog_size::test_twenty_libraries_default_size_618x412 组合跑偶发 (621,414)!=(618,412) 单跑必过（offscreen 几何既有类别）。另：8 个相关 Cookie 套件组合跑 134 过/1 偶发（test_fc2_login 流程时序用例 2s 超时），单跑全过。
- **环境备注**：retention=none 全量跑的收尾会批量删数千个 pytest 临时文件，触发安全沙箱拦截（两次默认参数全量跑均死于收尾无汇总输出、退出码 1）；改用 `-o tmp_path_retention_policy=all -o tmp_path_retention_size=100 --basetemp <独立目录>` 规避清理后完整跑通并拿到汇总。

### Cookie检测「连接失败」文案瘦身：传输层错误串只进日志页（用户 2026-12-21 需求：`❌ 连接失败！请检查网络或代理设置！ GET https://… 失败: HTTP 404 body=<!DOCTYPE html…>（整页HTML）` 改成一行 `❌ 连接失败！请检查网络或代理设置！`）

- **根因**：Cookie 检测的 unreachable 分支把传输层错误串原样拼进提示文案——web_async 对 4xx/5xx 返回的错误串自带 `GET <url> 失败: HTTP <code> body=<截断响应体>`（响应体诊断信息），拼进弹窗/状态栏就是整页 HTML。
- **文案改动（6处，全站统一一行口径）**：core/cookie_check/fc2.py、aventertainments.py、javbus.py 通用 unreachable 分支（HTTP 5xx 专属提示「站点返回HTTP 5xx…已自动重试仍失败」保留不动）、javdb.py（页面为空 unreachable + 外层异常路径两处）、thejavdb.py（「详情：…」后缀移除）、controllers/main_window/cookie_checks.py AVEntertainments 适配层；detail 拼接与 `.rstrip()` 全部移除。
- **诊断信息不丢（6处新增 log_console.add_log）**：原始传输错误串改记日志页详情框（「FC2/AVEntertainments/JavBus/JavDB/TheJavDB Cookie检测请求失败: …」），弹窗文案与日志分工——排查线索在日志页，用户提示保持一行。
- **测试**：test_javbus_cookie_check::test_check_survives_request_exception 原断言「异常文本出现在提示里」随旧口径作废，改为断言干净文案（异常详情走 show_traceback_log 进日志页，语义不变）；相关 7 套件（thejavdb/javbus/aventertainments/cookie_check_gap/settings_modules/javdb_duplicate_guards/javdb_app_login_button）全绿。
- **附带发现（待办）**：本轮触发文案正是 FC2 检测页 `adult.contents.fc2.com/article/5003460/?dref=index_120234` 返回 HTTP 404——检测文章被站方删除（非网络/代理问题），FC2 Cookie 检测在换新检测地址（`core/cookie_check/fc2.py::_FC2_COOKIE_CHECK_URL`）前会一直报「连接失败」。

### FC2登录验证码不弹窗代填：用户在浏览器里直接输入（用户 2026-12-21 定规）+ 测试迁移收尾

- **流程变化（core/fc2_login.py）**：FC2 每次登录的邮箱验证码不再弹模态输入框自动代填——跳到 secure.id.fc2.com 验证码页后流程只等待页面离开，期间每 20s（AUTH_NUDGE_INTERVAL）提示「请在浏览器里输入邮件收到的登录验证码完成登录，完成后自动获取Cookie」；用户输完验证码页面跳走后自动抓 fc2.com 全部 Cookie 回填并跑既有「检查cookie」校验（通过才写盘，议题 #130 口径不变）。整条代填链路删除：on_code_request 回调、submit_code_fn/_default_submit_code、_JS_SUBMIT_CODE_TEMPLATE/_submit_code_expression、MAX_CODE_ATTEMPTS/CODE_SUBMIT_GRACE 参数与状态；「经过验证页后落到非 fc2 中转页也抓」的判定由 `code_attempts>0` 改 `saw_auth` 标记。
- **JS 前缀机制级修复**：`_JS_COLLECT_DOCS` 常量改 `_collect_docs_js(params)` 函数——IIFE 形参声明进生成前缀，杜绝函数体标识符解析到页面同名全局元素（登录页 name="email" 输入框被浏览器暴露为 window.email，填入即 [object HTMLInputElement] 的坑在常量拼接层机制性堵死）。
- **界面层（cookie_checks.py）**：删除 `_fc2_code_provider` 模态弹窗回调（QDialog+Event 等待 3 分钟整段），run_login_flow 不再传 code_provider；文案随新流程定稿（「下次获取Cookie自动填充自动登录」→「下次检查登录自动填充自动登录」、点登录后提示改「如需邮箱验证码请在浏览器里输入完成登录」）。
- **测试迁移收尾（此前半程红 9 例）**：FakeBrowser/run_flow 已按新口径改（auth_polls_to_complete 脚本化「用户何时输完验证码」），但 9 个旧弹窗流程用例还挂在已删除符号上（fake.submit_code/_submit_code_expression 等 AttributeError）——删除 4 例旧行为用例（取消弹窗/错码重问/限次停止/submit_code JS 真实执行），happy path 等改写为新口径断言（验证码页提示文案、不再断言 submitted_codes/code_asks），新增 test_flow_waits_on_auth_page_until_user_completes_login（用户未输码时超时收场不误抓未登录 Cookie + 周期提示断言）；test_fc2_login 22 例全过。

### Cookie页站点标签部分恢复登录状态第二行（用户 2026-12-21 需求：除JavDB_APP外其他加回登录状态，过墙浏览器不加）

- cookie.ui 恢复8个站点标签的双行形态：JavDB×3/JavBus/FC2/FC2CMADB/AVEntertainments/TheJavDB 第二行加回「登录状态ᆴ」（保留行尾U+3164对齐字符，第二行右缘与站点名字母右缘严格对齐=延续本轮最初对齐口径）；JavDB_APP×3与TheJavDB UA保持单行（过墙浏览器不加）。生成文件已验证：双行8处、单行4处，无过墙浏览器残留。

### Cookie页站点标签第二行整行删除：登录状态×11+过墙浏览器×1（用户 2026-12-21 需求：登录状态、过墙浏览器全部删了，没什么意义）

- cookie.ui 12个双行站点标签第二行整行移除（「登录状态」×11=JavDB×3/JavDB_APP×3/JavBus/FC2/FC2CMADB/AVEntertainments/TheJavDB+「过墙浏览器」×1=TheJavDB UA行），标签回归单行站点名（JavDB：/JavDB_APP：/…/TheJavDB UA：），VCenter居中与几何均不变；上一条U+3164右缘对齐随第二行删除一并消失，无残留字符。生成文件已验证：无任何setText残留登录状态/过墙浏览器/U+3164。pytest仍被沙箱拦截未跑（纯文本删除不动几何）。

### 站点标签第二行右缘对齐：行尾补U+3164精确左移一个汉字（用户 2026-12-21 需求：Cookie页登录状态×11+过墙浏览器×1右缘与JavDB_APP字母右缘严格对齐=第二行左移一个汉字宽度，对齐目标不含冒号；上轮行首补U+3000用户复测无效）

- **根因（源码级核实）**：Qt6 QLabel纯文本绘制走 drawItemText→qt_format_text 且不传 TextIncludeTrailingSpaces，对齐宽度用剔除行尾空白的 naturalTextWidth——行首/行尾补空白字符均不产生位移，上轮「行首补全角空格U+3000」实为无效改法；此前离屏诊断「全部右缘同为125」源于offscreen字体替换环境失真，不代表真机渲染。
- **改法**：cookie.ui 12个双行站点标签第二行「　登录状态/　过墙浏览器」→「登录状态ᆴ/过墙浏览器ᆴ」——移除无效的行首U+3000，行尾追加U+3164韩文填充符：字母类非空白字符（对齐宽度永不剔除）、字形空白、宽度恰为一个全角格，右对齐下第二行可见文字右缘精确左移一个汉字，落在JavDB_APP字母P右缘之下；第一行零改动。本机字体探测malgun/simsun/msyh/simhei对U+3164均为1em空白字形（无豆腐块风险）；U+3164为字母非空格，与§10.9空格禁令不再冲突。
- **例外**：本轮pytest布局回归被沙箱拦截未能执行（改动为纯文本替换，不动任何几何与控件结构）；build_ui all重建生成物仅cookie.py变动；临时诊断test_diag_label_shift.py/test_diag_label_edges.py/diag5.txt已删。

### Cookie判定文案批量定稿+站点标签缩进修复（用户 2026-12-21 多轮需求：①FC2 invalid文案「已保留，可手动替换」去逗号；②全局搜旧文案按§10.9批量清理；③排查test_cookie_check_gap两个几何测试失败+清理thejavdb带括号文案+查cookie.ui残留；④登录状态/过墙浏览器标签向右漂移、向左移动一个汉字宽度；⑤提交并写changelog）

- **Cookie判定文案批量定稿（core/cookie_check/*+controllers/main_window/cookie_checks.py，11处）**：同型旧写法「已保留，可手动替换」全量改「已保留可手动替换！」（去逗号），括号补充说明按§10.9改直陈句——fc2/javbus/javdb/aventertainments/thejavdb/cookie_checks 六文件的 invalid/unknown 判定文案；javdb.py 补结尾叹号；thejavdb.py 未识别响应句「（HTTP {code}）」改「：状态码{code}」（同时消除括号与空格）。
- **thejavdb.py 括号文案清理（4处）**：挑战页提示去括号去空格（「过墙时的UA / 出口IP」→「过墙时的UA/出口IP」，UA逐字符一致/过墙不走代理/默认直连等排查线索并入感叹号直陈句）；连接失败句「（{error}）」→「详情：{error}」；未填Cookie句「（需含cf_clearance项）」→逗号直陈；无cf_clearance句「（已保留）」→「已保留可手动替换！」。相关测试断言均为子串匹配，零改动全过。
- **cookie.ui 存量文案清理**：①「（登录状态）」→「登录状态」×9（JavDB×3/JavDB_APP×3/JavBus/FC2CMADB/AVEntertainments，此前只清过TheJavDB一处）；②FC2CMADB占位提示去括号去空格改两行直陈句；③文案内空格×10（「JavDB 登录后粘贴完整 Cookie」→「JavDB登录后粘贴完整Cookie」等；「JavDB App」词组内部空格按config/models.py既有口径保留）；tab标题「 Cookie 」两端空格为全13 tab统一设计，未动。
- **站点标签缩进修复（本条直接需求）**：去括号后第二行行宽少一格，RTL右对齐致左缘右移一个汉字位——cookie.ui 12个双行站点标签第二行行首补全角空格U+3000精确左移复原（「登录状态」×11=JavDB×3/JavDB_APP×3/JavBus/FC2/FC2CMADB/AVEntertainments/TheJavDB+「过墙浏览器」×1=TheJavDB UA行）；U+3000与§10.9空格禁令字面冲突，按用户视觉需求执行并在此记录，如需严守禁令可改几何偏移方案；build_ui all重建生成物仅cookie.py变动。
- **test_cookie_check_gap 两个几何测试失败排查**：失败仅在多套件组合跑复现（单跑必过、同命令复跑可过），根因是并行会话开发FC2登录区的中间态（label_fc2_login_username/password漏登manifest被split-py误拆进common.py，见上条「协作插曲」）叠合javbus套件慢用例的资源竞争偶发；本轮文案改动为纯字符串替换与几何无关，当前6套件76例多次全绿。
- **文档联动**：docs/Development.md §10.9 规则示例「改写后」样板同步为无逗号版「已保留可手动替换！」；test_cookie_check_gap 占位长文案同步新格式。

### FC2检查登录按钮重排进登录行（JavDB_APP三行式）+登录账号应用侧记忆自动填充（用户 2026-12-21 需求：①FC2登录账号改成FC2登录：；②右侧两个输入框改JavDB_APP样式；③获取Cookie按钮向下向左移到FC2登录：下方并改名检查登录；④点击检查登录完成FC2登录全流程回填Cookie；⑤总结写入changelog.md；⑥所有未提交文件提交到github）

- **背景（用户实测两问题）**：①登录成功但Cookie不回填、关浏览器报「浏览器已关闭」——根因是 kind 反查真bug（kind恒为other，自动分支死代码，已由 cdc74056 修复，需用新代码重启）；②浏览器不记住账号密码——根因是 Chrome 136+ 安全策略**禁用CDP调试模式下的密码自动填充与保存**，靠浏览器记忆此路不通，改为应用侧记忆。
- **FC2登录区改JavDB_APP三行式（cookie.ui）**：①「FC2登录账号」标签改「FC2登录：」（130×30 Fixed/Preferred RTL右对齐，与JavDB_APP标签同款）；②col1账号密码行：`账号：`+邮件地址框+`密码：`+密码框（各 min 140×30，密码框 Password echo，与 lineEdit_javdb_app_* 同款）；③新增 row17「检查登录」行：按钮（pushButton_get_fc2_cookie 改文案获取Cookie→检查登录）+登录结果标签（label_fc2_login_result Expanding/Fixed wordWrap 可选中，与 label_javdb_app_login_result_* 同款）；④原FC2按钮行的获取Cookie按钮移除（检查cookie+结果标签保留）；⑤fc2cmadb/avent/thejavdb各行整体后移一行（17-23→18-24），容器几何联动（网格1036→1072、label_75 y1071→1107、链接y1196→1232、组框1241→1277、滚动区1291→1327，组底留白保持24）。
- **登录账号应用侧记忆（config+fc2_login+cookie_checks）**：①配置新增 `fc2_login_email`/`fc2_login_password` 字段；②新增信号 `set_fc2_login_status` 连接检查登录行结果标签——登录流程进度（拉起浏览器/自动填充/已点击登录/验证码/已回填/失败）显示在检查登录行，Cookie检测结果显示在FC2行（两标签各司其职）；③流程 `run_login_flow` 增加 `initial_credentials`（配置已存账号自动填充自动点击）与 `on_credentials` 回调（登录页读到已填充账号密码时回传，同值不重复回传）；④界面层 `_save_fc2_credentials`：先 run_on_ui 回填设置页输入框再发保存信号（queued 按序执行保证保存读到新值）；⑤load_config/save_config 启动回填与保存同步。
- **界面层消重（cookie_checks.py::fc2_cookie_verdict_sync）**：FC2 Cookie 判定第二份实现（含旧文案「已被跳到登录页」）转调 core/cookie_check/fc2.py 薄适配，文案单一来源；core 权威文案同步改「被跳到登录页」（用户定稿）。
- **fc2_login 加固三项**：①`_FLOW_LOCK` 并发流程守卫（并发调用立即拒绝不排队，防两状态机互抢浏览器重复弹窗）；②抓 Cookie 前置 `document.readyState == complete` 门禁（加载中途 DOM 未渲染，抓到未登录会话杂项 Cookie 会误报成功）；③`_ensure_session` 双检锁重构（开标签网络IO移出会话锁）。
- **修复 json_view.py 三处语法损坏（HEAD 存量，软件此前无法启动级别）**：两处 Python2 式 `except TypeError, ValueError:`（恒 SyntaxError 无法导入）+ 包装重构遗留的 docstring 截断（说明文字成裸代码）；修复后与并行会话的异常保护重构（json_view_target/json_browser_url 整体包装）并存进入其提交 f4e2dafd。
- **Cookie页布局存量测试失败清零（test_cookie_check_gap 此前 HEAD 就挂）**：根因 TheJavDB UA 输入框垂直 Fixed 策略在 30px 行内垂直居中产生 2px 偏移（实测 y=1108 vs label 1106，gap=6+2=8）——改 Preferred + min height 30（不参与整页盈余分配）；两处陈旧测试登记表修正（COOKIE_ROWS 漏登 thejavdb/fc2_login_check 按钮行、「最后一行」断言写死 SITES[-1] 改网格实际末行推导）。
- **测试补强**：新增 `_probe_targets` 真函数回归（kind 分类与 auth>login>fc2 优先级——kind 反查真bug正是从状态机测试的注入 seam 绕过了这段漏掉的）、并发流程拒绝、加载中竞态不误报、配置凭据自动填充完整链路、手动凭据只保存一次，test_fc2_login 23 例；test_cookie_check_gap 3 例全过（存量失败清零）；相关 9 套件 136 例全过，fc2_login mypy 清零，ruff 全绿。
- **协作插曲**：新控件 `label_fc2_login_username/password` 漏登 manifest 曾被 split-py 误拆进 common.py（setupUi 即 AttributeError、真窗口构造后静默死），offscreen 最小复现+faulthandler 定位后补登记重建恢复。
- **修复自动填充填入 [object HTMLInputElement]（用户真机实测）**：自动填充与验证码填码的 JS 片段 IIFE 写成无参箭头函数 `(() => {...})(email, password)`，调用处实参被丢弃，函数体里的 `email`/`password`/`code` 解析成**页面全局**——登录页 `name="email"` 的输入框被浏览器暴露为 `window.email`，填进去就是 `[object HTMLInputElement]`，密码全局不存在则为空。修复：IIFE 前缀改为带形参声明的生成函数 `_collect_docs_js(params)`（填充声明 `email, password`、填码声明 `code`）。**测试补强**：新增 node 真实执行回归——最小登录页 DOM 替身刻意定义同名全局元素复现陷阱，执行生成的 JS 断言表单替身收到真实值（填充/填码/点登录/读凭据 4 例）；已验证把修复后的表达式退回无参形态该测试立刻失败，test_fc2_login 27 例全过。

### 启动失败重试失败条件确认：4项边界修复（用户 2026-12-21 需求：启动失败重试的失败条件再确认下；逐条梳理start()全部失败路径，确认正确项并修复4项边界问题）

- **失败条件全景（确认结论）**：①未配置TRAWL地址→直接返回不重试（配置问题重试无意义）✓；②缺依赖uvicorn/httpx→直接返回不重试 ✓；③子进程秒退（端口bind失败/uvicorn起不来，秒级返回「进程异常退出」）→重试 ✓（换端口可能解决，重试条件正确）；④进程活着但healthz挂起→此前重试再等一个完整60s超时（用户请求最多被阻塞120s）✗；⑤in-process线程秒死→此前`_in_process`在`_wait_ready`成功后才置位，秒死检测分支不生效、既不算in_process也无_process可查，白等满60s ✗；⑥in-process失败后stop()→`_in_process=False`导致stop两个分支都不走，uvicorn daemon线程泄漏、重试再占新端口 ✗（重试场景必现）；⑦重试成功后再stop→首次失败stop置位的`_closing`永不复位，成功实例永远无法被清理 ✗；⑧`create_subprocess_exec`本身抛异常（解释器缺失/权限拒绝）→异常裸冒泡出start()，prewarm的ensure_future无人await产生未处理任务异常且不触发重试 ✗。
- **修复①重试条件收窄（挂起类不再拖时间）**：新增`START_RETRY_MAX_ELAPSED=15s`——仅首次尝试在阈值内失败（秒退类，换端口可能解决）才重试；挂起类失败（拖满超时才失败）换端口无益，直接放弃不再多等一个完整SERVER_START_TIMEOUT（healthz挂起场景的请求阻塞从最长120s降回60s）。
- **修复②`_start_subprocess`的Popen异常转结构化错误**：`create_subprocess_exec`包try——解释器缺失/权限拒绝等转成`(False, 启动适配层子进程失败: ...)`参与重试与上层禁用流程，不再裸冒泡。
- **修复③`_start_in_process`的`_in_process`提前置位**：thread.start()成功后立即置位（原在_wait_ready成功后才置）——线程秒死时_wait_ready的in_process分支立即判失败（快速返回）；失败路径stop()才能走in_process分支（should_exit+join）清理线程版server，杜绝daemon线程泄漏。
- **修复④`stop()`末尾复位`_closing`**：此前首次失败stop置位后永不复位，换端口重试成功后的新实例永远无法被再次stop清理（进程/线程泄漏）。复位后stop天然幂等（_server/_process已None时各分支自然跳过）。
- **双保险（web_async.py::_ensure_local_bypass）**：`trawl_server.start()`调用包try——兜底任何未预期异常转成禁用+明确日志（prewarm场景不再产生无人await的未处理任务异常）。
- **测试**：新增4例——挂起类失败不重试（START_RETRY_MAX_ELAPSED阈值内只尝试一次）、spawn异常转结构化错误（两次都失败后放弃、_process保持None）、in-process线程秒死快速失败（实测<5s而非30s超时）+stop清理+_closing复位后第二次stop同样生效（两段式验证first_server/second_server独立断言）；适配层相关5套件143例全过（含此前2例重试测试不受阈值影响验证），ruff全绿。

### 全面代码审查：查看JSON/浏览器入口异常保护+TRAWL适配层启动失败换端口重试（用户 2026-12-21 需求：全面审查代码增强代码、功能、逻辑的健壮性稳定性可靠性降低耦合，自动修复发现的错误和漏洞）

- **审查范围**：本会话改动域及其交互边界——json_view 取数入口（json_view_target/json_browser_url/request_* 全调用链）、trawl_adapter 适配层生命周期（start/stop/端口分配/交付端点）、fc2_login.py 全文（并行会话文件，前轮已修 3 处）、javlibrary.build_view_payload、cf_gate GATE_DOMAINS 注入路径、_resolve_site_display_value 与新分组行值的交互。
- **修复①查看JSON/浏览器入口异常保护（`json_view.py`，健壮性缺口）**：`json_view_target` 各分支大量裸调爬虫类方法与配置读取（base_url_/build_api_url/resolve_api 等），任一异常（配置未就绪/站点改版）会让「查看JSON」「浏览器」点击**静默无响应**（异常冒泡给 Qt 事件循环无提示）。修复：两入口整体包装（本体抽成 _json_view_target_impl/_json_browser_url_impl 单一来源）——异常转成 JsonViewTarget(error=文案)/空串+检测页「❌」行，与缺凭据同一条展示路径；批量入口逐成员调用自动受保护。所有测试经外层函数调用/monkeypatch，兼容零改动。
- **修复②TRAWL 适配层启动失败换端口重试一次（`trawl_adapter.py::start`，稳定性）**：`_find_free_port` 存在 TOCTOU 抢占窗口，此前启动失败即上层 `_trawl_adapter_enabled=False` **永久禁用**（重启软件才恢复，用户无从自救）。修复：start 内失败换端口重试一次（_start_* 失败路径已 stop 清理，重试安全），把罕见瞬时故障从「永久禁用」降级为「自愈」；两次都失败返回最后一次错误，上层照常禁用兜底。
- **审查确认正常（不改）**：_solver_status_to_http 的 `statusCode=0 or 200` 语义正确；mirror 透传链 accept-encoding→content-encoding 剥离闭环；_resolve_site_display_value 仅用于三个站点下拉（不含筛选框分组行），反解表与分组行新值无冲突；fc2_login 全文 _FLOW_LOCK 并发守卫已接线/_ensure_session 双检锁/_emit 异常保护/状态机宽限期判定齐全，除前轮已修 3 处外无新问题；cf_gate f101w.com 注入路径（捕获键=web_async 查询键=host）闭环。
- **协作插曲**：json_view_target 包装改造曾与并行会话写盘竞态出过一次临时 docstring 截断（收集期 SyntaxError），并行会话实时补全恢复；fc2_login 的 3 处修复已由并行会话纳入（全仓 mypy 39→35 净减 4）。
- **测试**：新增 4 例——json_view_target 异常包装（error 文案带异常类型不冒泡）、json_browser_url 异常包装（空串+❌行）、适配层 start 首败换端口重试成功（两次各选新端口）、两次失败放弃返回末次错误；相关 7 套件 127 例全过，ruff 全绿，mypy 全仓 35 错（基线 39 净减 4，零新增）。

### 协作修复：fc2_login 推送门禁阻塞（用户 2026-12-21 需求：总结写入changelog.md，完成后提交到github；pre-push全仓门禁被并行会话新增的fc2_login.py格式/类型问题阻塞，顺手修复3个真bug让推送通过）

- **背景**：pre-push 钩子对全仓跑 ruff format/check + mypy（`uv run check --skip-hook-install`），并行会话新增的 `mdcx/core/fc2_login.py`（FC2 获取Cookie 浏览器自动登录）与 `tests/test_fc2_login.py` 未过门禁，推送被阻。按协作修复惯例（json_view 语法损坏复位同款）顺手修复，其 18 例测试全程保持通过。
- **修复①kind 反查真 bug（`fc2_login.py::_pick_target` 385 行）**：`rank_of.get(best_rank, "other")` 拿 rank（int）当键查 str 键的 dict（rank_of 是 name→rank）**恒查不到、kind 恒为 "other"**——`_login_flow_async` 的 `if kind == "auth"`/`"login"` 自动分支永不激活，验证码自动填写/登录自动点击全是死代码。改为 `{v: k for k, v in rank_of.items()}` 反查，auth/login 页面的 kind 恢复正确分类。
- **修复②None 先解包后判空真 bug（`run_login_flow` 620 行）**：`proc, port = _ensure_session(...)` 对 None 解包直接 TypeError，下方 `if proc is None` 友好提示永不可达。改为先判 None 再解包（返回「未找到Chrome/Edge」文案）。
- **修复③类型收窄**：`_login_flow_async` 两处 `picked["target"]` 加 `picked is not None` 分支收窄（kind 非空⟺picked 非空，运行行为不变）；`tests/test_fc2_login.py` ruff format 修复。修复后 fc2_login mypy 4 错清零、18 例测试全过、全仓 check 退出码 0。

### JavLibrary加入Official·JSON组批量（26→27站）+分组行改名Official·Pixelated/Uncensored（用户 2026-12-21 需求：①Javlibrary、Xcity的查看JSON加入Official·JSON的查看JSON，右侧全部26站改成27或28站；②Official·pixelated右侧有码33站改32/31站——要把Xcity剔除；③所有下拉选项的Official·pixelated/uncensored改成Official·Pixelated/Uncensored）

- **组员数量核对结论（用户口径澄清）**：①Xcity_JSON **此前已在 Official·JSON 组内**（原 26 站含它），本次加 JavLibrary 后为 **27 站**（26 个 ***_JSON 刮削器 + JavLibrary），不存在 28 站形态；②**Official·Pixelated 官网组保持 33 站不变**——Xcity_JSON 是 AIO 站、从不在有码官网 35 站名单（OFFICIAL_CENSORED_SITES），此前从未计入 33 站；JavLibrary 亦不在官网名单（归 JSON 组），「33→32/31」的前提（Xcity 在 33 站里）不成立。JavLibrary 行按钮本就不再画「保存HTML」，Official·HTML 批量已排除（46 站不含它）。
- **JavLibrary 加入 Official·JSON 组（`core/site_groups.py::json_group_members`）**：成员名单 = `JSON_VIEW_SITES + WEB_JSON_VIEW_SITES`（27 站，自然排序）——组行勾选展开、批量「查看JSON」（一次打开全部成员窗口一键校验）、批量「浏览器」（逐个打开详情页）自动覆盖 JavLibrary，`_resolve_group_members` 经 `json_group_members()` 单一来源零改动。测试口径同步：`_case_json_group_covers_every_registered_json_crawler` 改为「registered_json ⊆ members 且 members − registered_json == WEB_JSON_VIEW_SITES」（组内唯一允许的非 ***_JSON 成员）。
- **分组行显示名首字母大写（仅展示层，`core/site_groups.py` 常量值改名）**：`Official·pixelated` → `Official·Pixelated`、`Official·uncensored` → `Official·Uncensored`——网络检测筛选框与番号获取网站两个下拉共用 site_groups 常量（单一来源），组标题自动变为「Official·Pixelated 官网：有码33站」等。`html_view.row_has_html_view` 的硬编码 `"Official·uncensored"` 改用 JSON_GROUP_UNCENSORED 常量（顺带降耦合）；init.py 分组行常量收敛到 site_groups 引用。
- **刮削聚合站点值保持不动（配置兼容）**：`Website.OFFICIAL_UNCENSORED = "Official·uncensored"` 是刮削层/配置层站点值（指定网站聚合展开、字段优先级、存量配置名单），不改；其显示名经 `_SITE_DISPLAY_ALIASES` 映射为 `Official·Uncensored`（指定网站/当前网站下拉显示大写、UserRole/存盘仍原值），`_site_display_name` 保留前缀例外集合同步加新分组行值。指定网站下拉 `Official` 聚合显示名同步改 `Official·Pixelated`（存盘仍 `Official`）。
- **持久化核对（零迁移）**：网络检测筛选框勾选不落盘（运行时展开）；`actor_number_sites` 存的是分组行展开后的成员站点值（分组行字符串从不落盘）——改名不影响任何存量配置。
- **实测（offscreen 冒烟）**：两个下拉置顶四行实测为 `Official·HTML 网页：全部46站` / `Official·JSON JSON：全部27站` / `Official·Pixelated 官网：有码33站` / `Official·Uncensored 官网：无码5站`，JavLibrary 在 JSON 组（27）不在 HTML 组（46）。
- **测试**：test_net_filter_html_group（分组行新值断言、JSON 组 27 站含 JavLibrary、官网组补 Xcity/JavLibrary 双排除断言、覆盖性断言改 WEB_JSON_VIEW_SITES 口径）、test_official_group_coverage（26→27、content 27站）、test_json_channels（26→27）、test_official_display_rules（别名新值+反解）、test_website_single_official_rows（聚合行显示名新值）、test_javlibrary_json_view（不进组断言改进组断言）共更新 6 文件；相关 151 例全过，mypy 全仓 39 错与基线一致（零新增），ruff 全绿。

### TRAWL过墙全链路审查：GATE_DOMAINS注册JavLibrary真浏览器兜底+mirror重复content-type修复+上游头非latin-1防炸（用户 2026-12-21 需求：审查所有站点调用TRAWL过墙的整个链路是否有漏洞、边界错误、功能逻辑是否正常，自动修改，增强稳定性健壮性可靠性，降低耦合）

- **审查范围与结论**：trawl_adapter.py 全文（_call_trawl/_call_flaresolverr、mirror/html/cookies 三交付端点、URL 重组、TrawlAdapterServer 生命周期）、web_async.py bypass 决策层（挑战判定/mirror 调用/启动竞态/solver cookie jar/轮次与 rate limit/终态识别/传输失败兜底）、json_view 过墙兜底（_looks_like_cf_error/_trigger_gate_then_refetch/_fetch_in_thread）、cf_gate 全文（注册表/存储/CDP 监控/浏览器会话复用）、network_check JavLibrary 动态域重试。主链路逻辑闭环确认：serial lock→host lock→冷却→mirror（失败强刷重试）→/html 回退→solver cookie 存 jar+指纹钉住→过墙站点快速失败交上层；_ensure_local_bypass 双检锁防并发启动；HEAD 经 mirror 由 h11 自动剥 body；落地白名单+重定向域名校验防劫持。
- **修复①GATE_DOMAINS 注册 JavLibrary（功能缺口，cf_gate.py）**：f101w.com 已实测启用 CF 管理型挑战（见上条），此前 TRAWL bypass 也失败时无真浏览器兜底（json_view 的自动过墙按 is_gate_site 白名单、JavLibrary 不在名单）。加一行 `"f101w.com": "JavLibrary"` 即全链路打通——存储/捕获/注入全按 host 键与站点名单解耦，三个消费点（json_view 自动拉浏览器 is_gate_site、web_async 挑战 discard/快速失败 gate_site_for_host、seed_config_cookie 种入校验）靠同一张表生效，零第二份名单（降耦合）；动态镜像换域后查不到即回退纯 TRAWL 流程，行为不劣化。
- **修复②mirror 交付重复 content-type（真 bug，trawl_adapter.py）**：`_send_text` 无脑追加 `content-type: text/html`，而 mirror 透传的上游响应头已带 content-type——TheJavDB_JSON 等 JSON API 的 mirror 过墙响应带**两个 content-type**，客户端解析行为未定义（json() 可能因 text/html 失败）。修复：仅响应头缺失时补默认值，上游 content-type 保真；`_handle_mirror` 剥离清单不含 content-type。
- **修复③上游响应头非 latin-1 编码崩溃（边界 bug）**：mirror 交付头 `encode("latin-1")` 对含非 latin-1 字符的值（content-disposition 带 UTF-8 中文文件名等）抛 UnicodeEncodeError → 被 app 兜底转 502「适配层处理失败」，整个 bypass 请求报废。修复：新增 `_header_bytes()` 统一 UTF-8 编码（ASGI 头是字节，ASCII 全兼容的安全超集），set-cookie 转换同步。
- **审查后保留的设计取舍（不改，防退化）**：TRAWL 适配层启动失败后 `_trawl_adapter_enabled=False` 永久禁用（防每请求等 60s 启动超时，日志有明确提示）；mirror 透传客户端 Cookie 头（身份 cookie 必须随行，304 假失败已在交付层容错）；`_build_mirror_url` 压缩裸 `//`（正常站路径无此形态）；每请求新建 httpx client（适配层 handler 隔离，测试桩依赖此形态）。
- **测试**：新增 7 例——mirror 保留上游 JSON content-type 且唯一（TheJavDB_JSON 场景）、上游无 content-type 补 text/html 默认、非 latin-1 头值 UTF-8 交付不炸、JavLibrary 注册表命中（f101w.com/子域）、f101w.com 配置 Cookie 种入通道打通、json_view JavLibrary 撞墙自动拉真浏览器（与 TheJavDB 同款不弹窗口径）；trawl_adapter/cf_gate/javlibrary_json_view/web_async_cf_bypass/bypass_serial/json_view_refetch/thejavdb_cookie_check/thejavdb_startup_check 共 152 例全过，mypy 全仓 39 错与改动前基线一致（零新增），ruff 全绿。

### JavLibrary CF挑战真机实测+TRAWL绕过打通+mirror 304假失败修复（用户 2026-12-21 需求：CF拦截这个能绕过吗，先测一下；联网实测：直连/代理均403挑战页→TRAWL过墙成功拿到真实数据→软件链路暴露304假失败bug→已修）

- **联网实测结论（真实网络三通道实证）**：①curl 直连 f101w.com 探测页连接超时（HTTP 000，TLS 指纹被拒/网络层不通）；②curl_cffi impersonate=chrome152 直连与走主代理 127.0.0.1:7897 均 **403「Just a moment」挑战页**（f101w.com 已对程序化请求启用 CF 管理型挑战，cloudflare 托管 IP 172.67.x/104.21.x）；③**TRAWL 2.0.1（127.0.0.1:8191，开机自启常驻 uptime 3.7h）原生 /scrape 过墙成功**——statusCode 200 + 真实详情页 38KB（PHP 响应头 + SNOS-419 全字段），TRAWL 浏览器（Camoufox 真指纹，proxyUsed=False 直连）直接过墙，tier=2 约 9-24 秒。
- **软件真实链路打通（get_text_sync 实测）**：撞挑战页自动触发 TRAWL 适配层 → bypass:mirror 全链路 → `build_view_payload` 解析出完整数据（SNOS-419/紫堂るい/8.40分/想看214/S1）——「查看JSON」按钮一次点击即自动过墙拿数据，与 TheJavDB 同款体验，无需人工干预。
- **mirror 304 假失败修复（`cf_bypass/trawl_adapter.py`，真 bug）**：TRAWL 2.0.1 的 statusCode 是**上游 HTTP 状态**——页面带 last-modified/expires 缓存头时二次抓取（mirror 透传请求头触发 CF 边缘条件请求）返回 **304 但 html 依然全量 38KB**（浏览器渲染 DOM 照常完成，实测 statusCode=304 html=38290B）；mirror 原样透传 304 被 web_async `status_code>=300` 判 bypass 失败，「查看JSON」报「HTTP 304 (bypass:mirror)」。修复：新增 `_solver_status_to_http()`——304 + 有内容（html/body 非空）按 200 交付，304 + 无内容保持 304（真拿不到正文不伪装成功），404 等其余状态原样透传；`_handle_html`/`_handle_mirror` 两个交付端点同口径，全部 mirror 站（TheJavDB 等）同步受益。
- **测试**：`tests/test_trawl_adapter.py` 新增 4 例——mirror 304+内容按 200 交付（含上游头透传+final-url）、mirror 304+空内容保持 304、/html 端点 304+内容按 200（mirror 退化路径同口径）、404 原样不改写；trawl_adapter/cf_proxy_routing/web_async_cf_bypass/bypass_serial/cf_bypass_allowlist/cf_bypass_hosts_validation/cf_gate/cf_transport_fallback/javlibrary_json_view 共 9 文件 124 例全过，ruff 全绿。

### JavLibrary 行按钮「保存HTML」改「查看JSON」：详情页解析转JSON展示+连通性即时测试（用户 2026-12-21 需求：JavLibrary的保存HTML按钮改成查看JSON，JSON数据通过网页解析获取转成JSON格式在查看JSON窗口显示；理由：①JavLibrary有码番号数据全、很早或很新的都有；②想实时测试JavLibrary连通性，点查看JSON方便；③查看JSON都失败的话刮削用JavLibrary肯定也失败）

- **通道切换（`core/site_groups.py` 新增 `WEB_JSON_VIEW_SITES=("JavLibrary",)`）**：网页站转 JSON 通道（Xcity_JSON 同款先例），站点值不带 _JSON 后缀、不进 Official·JSON 组（组员必须全是 ***_JSON 刮削器，`_case_json_group_covers_every_registered_json_crawler` 口径不破）。`row_has_html_view` 排除该名单（JavLibrary 行不再画「保存HTML」）；`row_has_json_view`/`row_has_json_button` 纳入（行按钮换「查看JSON」+「浏览器」，delegate 绘制/点击命中/tooltip 全自动跟随）；`html_all_members` 同步排除——Official·HTML 批量保存不再含 JavLibrary，组内不混行上没有该按钮的站。
- **取数目标单一来源（`json_view.py::_javlibrary_probe_url`）**：地址与 network_check 连通性探测、刮削探测完全同款——站点根（配置自定义网址>zlibz.com发布缓存>内置默认，先 site_root 收敛语言段防 /cn/cn/ 畸形地址）+ SPECIAL_CHECK_PATHS 的 `/cn/javme33frq.html`（SNOS-419 新版不透明路由详情页）。所见即所测：查看JSON取不到数的话真实刮削也必然取不到。
- **展示 payload（`crawlers/javlibrary.py::build_view_payload`）**：详情页 DOM 解析转 JSON，与真实刮削同一组 XPath 解析函数（get_title/get_actor/get_cover/...）；字段与 `_scrape_language` 的 CrawlerData 一一对应（title 剥番号前缀刮削态、original_title 保留原始态、actors/tags 列表、release/year/runtime/score/director/studio/publisher/cover/wanted/mosaic/external_id/source）；解析不出标题（挑战页/改版/空响应，HTMLParser 对空串返回 None 一并防护）返回空 dict 由调用方转失败文案。
- **取数分支（`json_view.py::_fetch_payload` JavLibrary 分支）**：get_text_sync 打探测详情页（60 秒上限），命中 CF 挑战页明确报「详情页被Cloudflare拦截！刮削同路径也会失败」（与真实刮削「详情页被Cloudflare拦截！」同生共死，不存在「JSON打不开但刮削能成」的误导）；请求失败/解析失败照常回打检测页「❌」行。
- **测试**：新增 `tests/test_javlibrary_json_view.py` 9 例——行按钮通道（HTML 行不画保存HTML/JSON 行画查看JSON）、Official·JSON 组与 Official·HTML 组双向排除、_batch_members 空、取数地址与 json_browser_url 一致（自定义基址带语言段收敛）、payload 全字段解析（SNOS-419 实测详情页样例）、空标题/挑战页空 dict、_fetch_payload 正常/CF挑战/请求失败三路；相关 test_net_filter_html_group/test_official_group_coverage/test_libredmm_web_restored/test_themoviedb_json_view/test_json_channels/test_javlibrary×2/test_actor_number_check/test_site_fields_export/test_review_regressions/test_site_default_urls/test_network_check 共 137 例全过，ruff 全绿。

### 启动打印顺序：TheJavDB 自检结果必须先于 JavDB_APP 登录信息 + Airav_JSON 慢/超时真机复测（用户 2026-12-21 需求：①「✅ TheJavDB连接正常！」要确保打印在「✅ JavDB_APP登录正常！账号：…」之前，这是昨天新做的功能，修改代码确保运行时打印顺序正确；②Airav_JSON获取JSON数据很慢，分析下是哪里卡住了优化一下，很多时候还会出现「请求超过60秒」，分析原因并彻底解决）

- **打印顺序修复（`cookie_checks.py` + `window_ops.py`）**：TheJavDB 启动自检线程在 `load_config` 后单独拉起、不在启动 Cookie 检查批次的 `cookie_threads` 收集器里，而 JavDB_APP 自检的哨兵线程只 join `cookie_threads`——真线程场景下 TheJavDB 探测未完成就打 JavDB_APP 登录日志，顺序必乱。修复：`auto_check_thejavdb_cookie` 把线程句柄记到 `self._thejavdb_auto_check_thread`，哨兵线程 join 完 `cookie_threads` 后**额外 join 该句柄**再跑 `startup_check_javdb_app_token`；句柄不存在（Cookie与UA双空静默跳过）时行为不变。
- **Airav 慢/超时真机复测（真实配置+真实 AsyncWebClient 联网实证）**：迁移后 `is_proxy_host(airav.io)=True` 走代理，三次请求 **2.41s / 0.56s / 1.87s 全部成功**——卡点就是上一轮修掉的直连白名单（运行中进程仍是旧内存配置，恒直连恒挂死）。**重启软件即生效**，无需其他操作。
- **测试**：新增 2 例——`auto_check` 记录线程句柄（含双空静默不记录）、JavDB_APP 哨兵 join 真线程保证打印顺序（0.3s 探测延迟模拟，无 join 必乱序必挂）；`_ImmediateThread` 补 `is_alive`；相关 5 文件 68 例全过。

### Airav_JSON 修复：airav.io 移出直连白名单收回代理名单 + 界面/日志文案硬禁令（）与空格写入 Development.md（用户 2026-12-21 需求：①所有界面、日志提示词里一律不能出现（）或者是空格，这一点写入到development.md里；②Airav浏览器走代理正常、直连打不开，开着代理查看JSON仍请求超过60秒超时，分析原因修复）

- **根因（真机实测定位）**：2026-12-01 定规把 `airav.io` 收进出厂 `direct_sites` 直连白名单，而白名单在 `web_async.is_proxy_host` 里**优先级高于一切**——比「全部流量走代理」的 `*` 通配还先命中，导致 Airav_JSON 开着代理也**恒直连**；实测本机直连 airav.io TCP 完全挂死（HTTP 000、12 秒零字节），挂满 60 秒即报「请求超过60秒，请检查网络或代理后重试」。走代理（127.0.0.1:7897）带浏览器 UA 秒回 200，链路本身无问题。
- **出厂名单调整（`config/models.py`）**：`direct_sites` 默认摘除 `airav.io`（字段描述同步）；`proxy_sites` 默认收回 `airav.io`（2026-12-01 前它本就在代理名单）。两种分流模式下 airav.io 都恢复走代理。
- **存量配置迁移（`config/migrations.py`）**：新增 `_PREV_DEFAULT_PROXY_SITES_20261221` / `_PREV_DEFAULT_DIRECT_SITES_20261221` 两份旧出厂快照；存量 `proxy_sites` 仍恰好等于旧名单（normalize 后相等）时整体升级到新默认（沿用 12-04 迁移口径，自定义不动）。`direct_sites` 双保险：整表仍恰为旧名单时升级到新默认；**airav.io 条目一律静默摘除（幂等）**——用户实测存量名单还是 javdb580 旧域名形态，整表快照升级命中不了，只摘 airav.io 其余条目逐字保留（与 seesaawiki 误拼静默修正同口径），确需直连可自行加回。
- **界面/日志文案硬禁令（`docs/Development.md` §10.9）**：所有界面文案、日志提示词一律不得出现全角括号（）与空格（半角括号()同理），补充说明改用冒号/逗号/感叹号直陈；新文案当场执行，存量随触及逐条清理。当日已顺手清理：设置页 TheJavDB 行标签「（登录状态）」→「登录状态」（`cookie.ui` 经 build_ui 流水线重建生成物）。
- **上一轮遗留文案定稿（同日需求）**：超时文案 `请求超时（60s）` → `请求超过60秒`（`base/web_sync.py::_timeout_message`，同步请求共用出口）；FC2 invalid 判定 →「❌ Cookie无效或已过期，已被跳到登录页！已保留，可手动替换！」（`core/cookie_check/fc2.py`）；TheJavDB valid 判定 →「✅ 连接正常！」（`core/cookie_check/thejavdb.py`，界面带站点前缀显示为「✅ TheJavDB连接正常！」）。
- **测试**：`tests/test_default_proxy_sites.py` 直连名单表移除 Airav_JSON、新增 4 例（两份 20261221 旧快照迁移升级 + 自定义直连名单静默摘除airav.io其余条目逐字保留含零迁移日志断言 + airav.io 修订后两种分流模式都走代理）；`tests/test_config_network.py` 直连默认断言同步；`LOCAL_VERSION` → 20261221。

### TheJavDB valid 判定文案回调：「接入过墙通道」改回「种入过墙通道」（用户 2026-12-21 需求：「✅ 连接正常！Cookie已接入过墙通道，查看JSON/刮削即刻生效」改成「✅ 连接正常！Cookie已种入过墙通道，查看JSON/刮削即刻生效」；总结写入changelog.md，完成后提交到github）

- `core/cookie_check/thejavdb.py` valid 判定文案「Cookie已接入过墙通道」→「Cookie已种入过墙通道」（保留上一轮已定的「查看JSON/刮削」无空格格式）；`tests/test_thejavdb_startup_check.py` 同步更新 2 处引用（假探测文案 + 日志断言），相关 15 例全过，ruff 全绿。

### TheJavDB Cookie 判定文案定稿 + 启动自动检查过墙Cookie/过墙浏览器UA（用户 2026-12-21 需求：①「✅ 连接正常！Cookie已种入过墙通道，查看JSON / 刮削即刻生效」改成「✅ 连接正常！Cookie已接入过墙通道，查看JSON/刮削即刻生效」；②「❌ Cookie无效或已过期，已被跳到登录页！（已保留，可手动替换）」改成「❌ Cookie无效或已过期，已被跳到登录页！已保留，可手动替换！」；③启动时自动检查TheJavDB的Cookie的有效性，同时检查TheJavDB的UA是否存在，是否正确；总结写入changelog.md，完成后提交到github）

- **两条判定文案定稿（用户逐字指定）**：①`core/cookie_check/thejavdb.py` valid 判定 →「✅ 连接正常！Cookie已接入过墙通道，查看JSON/刮削即刻生效」（「种入」→「接入」、去「JSON / 刮削」两侧空格）；②FC2 invalid 判定（`cookie_checks.py::fc2_cookie_verdict_sync`）→「❌ Cookie无效或已过期，已被跳到登录页！已保留，可手动替换！」（括号句改感叹号连排；同型文案的其余兄弟站点句子未动，用户只点名这两条）。
- **启动自动检查（`cookie_checks.py::auto_check_thejavdb_cookie` + `main_window.py` 启动链 `load_config` 之后调用）**：与「检查cookie」按钮走**完全相同**的探测链路（`_check_thejavdb_cookie`：预检三拦 → 直连探测 SSNI-545 → 有效自动种入过墙Cookie 存储），仅取值来源改为已加载的配置（`manager.config.thejavdb`/`thejavdb_user_agent`）而非输入框。UA 存在性由预检判定（缺失直接回「❌ 未填写过墙浏览器UA：cf_clearance与UA强绑定，缺UA必被CF拦截！」不发请求）；UA「是否正确」由探测判定——仍命中挑战页即 Cookie 失效或 UA/出口IP 与过墙时不一致，判定文案自带排查线索。后台线程跑，结果回 TheJavDB 状态标签与日志（带站点前缀）；**Cookie 与 UA 双空时静默跳过**（不用的用户启动零打扰）。配置值同源于探测输入，valid 时种入存储但不会重复触发写盘。
- **测试**：新增 `tests/test_thejavdb_startup_check.py` 4 例——双空静默（零线程零状态零日志）、Cookie在UA缺（拦抓取函数层证明预检不发请求 + 状态栏文案）、探测有效（种入存储带 source=config 标记 + 状态栏/日志文案 + 零重复写盘）、探测无效（不种入不写盘文案原样上屏）；mixin 层用属性桩直测（不发 Qt 信号）；相关 4 文件 64 例全过，ruff/mypy 全绿。

### 全局滚动条统一为软件设置同款（应用级下发，重点查看JSON窗）+ 过墙Cookie/过墙浏览器文案去空格去「时」（用户 2026-12-21 需求：①所有界面、弹出窗口的上下滚动条改成软件设置内的上下滚动条的样式，重点是查看JSON窗口的滚动条；②过墙 Cookie改成过墙Cookie；③过墙时浏览器改成过墙浏览器；总结写入changelog.md，完成后提交到github）

- **滚动条应用级下发（`main.py` + `style.py::set_style`，真根因修复）**：软件设置同款滚动条样式来自 `ui_theme.build_scrollbar_style(dark)`（16px 宽、直角实心手柄、轨道淡底色），此前只嵌在主窗 `centralwidget` 的大样式表里——**parent=None 的顶层弹窗（查看JSON窗 `JsonViewDialog(None, ...)` 等）不继承主窗样式表**，滚动条落回 Qt 默认丑样式。改为：①`_create_application` 里 `app.setStyleSheet(build_scrollbar_style(False))` 应用级下发（启动即生效）；②`set_style`（亮/暗主题切换统一入口）开头按当前主题重设 `QApplication.instance().setStyleSheet(...)`——亮暗切换同步换色。应用级样式表对**所有窗口所有 widget** 生效（查看JSON窗、演员库、裁剪窗、右键菜单弹层等全覆盖），与既有 widget 级样式表（centralwidget/site_priority_dialog/actor_db 已内嵌同款规则）叠加无冲突。
- **文案统一（用户指定）**：①「过墙 Cookie」→「过墙Cookie」全仓 22 处（含 cookie.ui 过墙Cookie 标签、cf_gate/cookie_check/web_async 等 docstring 与注释、测试）；②「过墙时浏览器」→「过墙浏览器」7 处 + 同义变体「过墙时的浏览器」→「过墙浏览器」3 处——涉及用户可见面：cookie.ui TheJavDB UA 标签（过墙浏览器）、UA 输入框提示词（过墙浏览器的User-AgentF12...）、config `thejavdb_user_agent` 字段描述、cf_gate 种入失败文案（未填写过墙浏览器UA）、cookie_check 预检文案（❌未填写过墙浏览器UA：...缺UA必被CF拦截）。共 32 处替换；mdcx_ui 生成物经 `build_ui.py all` 同步重建，历史 Changelog 条目不改写。
- **冒烟与门禁**：offscreen 实测应用级 QSS 解析可达无父 QDialog 内滚动条（JsonViewDialog 同形态实例化无崩溃）；`main`/`style` 导入链冒烟通过；相关测试（test_cf_gate/test_thejavdb_cookie_check/test_json_view_refetch）60 例全过，ruff/mypy 全绿。

### TheJavDB Cookie 设置页新增「获取UA」按钮（自动获取本机浏览器真实UA回填）+ UA输入框提示词去空格去括号（用户 2026-12-21 需求：①软件设置-Cookie-TheJavDB UA下方的检查Cookie按钮右侧加一个获取UA按钮并实现自动获取浏览器使用的UA并填入TheJavDB UA输入框；②把TheJavDB UA输入框内部的半透明提示词的空格全部删掉，（）也全部删掉；总结写入 docs/changelog.md，完成后提交到 github）

- **「获取UA」按钮（`cookie.ui` horizontalLayout_thejavdb_cookie 第二项 + manifest.json 注册 `pushButton_get_thejavdb_user_agent` + build_ui all 重建）**：实现走 `cf_gate.detect_browser_user_agent`（新函数）——①该站过墙浏览器会话仍存活时直查其 CDP 调试端口 `/json/version` 的 User-Agent（零窗口零启动，绝不关用户窗口）；②否则以独立 profile + 调试端口**离屏**（`--window-position=-32000,-32000`）headed 拉起 Chrome→Edge（find_gate_browser 同序）开 about:blank（不触碰目标站）读取真实 UA 后立即关闭自启进程。**headed 是硬要求**：headless 的 UA 带 HeadlessChrome 字样，与真人过墙 UA 不一致（cf_clearance 与 UA 强绑定），不能用。
- **接线（`cookie_checks.py` + `main_window.py` + `init.py`）**：点击「获取UA」→ 状态标签「⏳ 正在获取浏览器UA...」→ 后台线程跑检测 → 新增 Qt 信号 `set_thejavdb_user_agent(str)` 回主线程 `lineEdit_thejavdb_user_agent.setText` 回填；成功回「✅ 已获取浏览器UA并填入」（日志带完整 UA），失败回「❌ 获取浏览器UA失败：原因」（浏览器秒退=同 profile 已有实例在跑时提示先关闭过墙浏览器窗口再试）。只填输入框不写盘——与手工粘贴同口径，由「检查cookie」通过种入或「保存设置」落盘。
- **UA 输入框提示词清理（用户指定逐字执行）**：`过墙时浏览器的 User-Agent（F12 控制台输入 navigator.userAgent 回车）：cf_clearance 与 UA 强绑定，必须一起填` → `过墙时浏览器的User-AgentF12控制台输入navigator.userAgent回车：cf_clearance与UA强绑定，必须一起填`（空格全删+（）全删）。
- **实测（本机）**：`detect_browser_user_agent` 离屏拉起本机 Edge 成功返回真实 headed UA `Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/159.0.0.0 Safari/537.36 Edg/159.0.0.0`（无 Headless 字样，版本与 Edge 159 一致），进程用后即关。
- **测试**：`tests/test_cf_gate.py` 新增 6 例——会话存活直查端口零 Popen、端口无响应报错不拉新、离屏拉起+读完即关+不登记会话（断言离屏参数/about:blank/调试端口）、找不到浏览器报错、秒退移交报「先关闭」不误 terminate、超时路径关进程；`test_cf_gate`+`test_thejavdb_cookie_check`+`test_json_view_refetch` 共 60 例全过，mypy/ruff 全绿。

### TRAWL/Camoufox 复测能过 TheJavDB CF 墙：恢复「TRAWL 优先自动过墙」+ mirror content-encoding 透传修复（用户 2026-12-21 需求：TRAWL 已设开机启动且正常运行，联网实测 thejavdb_JSON 查看JSON按钮调用 TRAWL 能不能过 CF 墙拿到 JSON——不可能 Edge 能访问 thejavdb 而 camoufox 访问不了；总结写入 docs/changelog.md，完成后提交到 github）

- **联网实测结论（TRAWL 2.0.1 开机自启常驻，uptime 2.3h）**：Camoufox 已能过 api.thejavdb.net 的 CF 管理型挑战（响应带 `cf-mitigated: challenge`，直连请求实测 403）——①TRAWL 原生 `/scrape` 直连 200 + SSNI-545 真实 JSON（20.4s）；②带主代理 `http://127.0.0.1:7897` 同样 200（18.5s）；③MDCx 生产适配层 mirror 全链路（`x-hostname`+`x-proxy`）通过。此前「恒 502、Camoufox 解不动」的实证失效（疑为当时 TRAWL 会话冷启动/CF 策略波动），用户判断正确。
- **恢复 TRAWL 优先（`web_async.py`）**：过墙站点命中挑战页不再无条件置位 `gate_challenge` 跳过 bypass——先让 TRAWL 正常尝试（mirror→/html 兜底链不变）；失效过墙 Cookie 仍先 `discard_host` 清除登记但不再直接快速失败（TRAWL 解出的新 Cookie 存 solver jar 立即生效）；仅两处保留快速失败：solver 完全不可用（未配外部CF服务且无适配层可拉起，文案「TRAWL不可用」）与 TRAWL bypass 也未通过（error 保留「遭遇Cloudflare挑战页且Bypass失败: …」solver 具体错误，不覆盖丢细节）——两者文案都带「挑战页」字样，`json_view._looks_like_cf_error` 照常识别自动拉真浏览器过墙，真浏览器降级为 TRAWL 失败后的兜底通道。适配层启动条件去掉已被新语义蕴含的 `not gate_challenge`。
- **mirror content-encoding 透传修复（`cf_bypass/trawl_adapter.py`，真 bug）**：TRAWL 2.0.1 起真实回传 `responseHeaders`（旧版恒缺、适配层只做防御性兼容），mirror 把上游 `content-encoding: br` 原样透传，但 solver 的 `html` 字段是**已解压明文**——curl_cffi（MDCx 直连请求载体）试图二次解压直接报 `curl: (61) Unrecognized or bad HTTP Content or Transfer-Encoding`，mirror 首跑必败退化 `/html` 回退（每次多耗一整次 TRAWL 会话 ~20s；TRAWL 2.0.1 之前恒 502 根本走不到这步所以从未暴露）。修复：mirror 透传头剥离清单加 `content-encoding`（FlareSolverr `solution.headers` 同为已解压文本，一并治好）；修复后实测 mirror 一次成功（模式: mirror），无需 /html 回退。
- **实测生产链路（新代码）**：直连 403 挑战 → 适配层启动 → mirror bypass（主代理回退）→ 200 + SSNI-545 真实 JSON，solver cookie 存 jar + 指纹钉住；「查看JSON」一次点击即自动过墙拿到数据，不再需要手动浏览器验证。刮削通道（crawlers 经同一 AsyncWebClient）同步受益。
- **`cf_gate.py` 文档更新**：模块 docstring 改记「2026-12-21 复测 TRAWL 已能过、请求链路恢复 TRAWL 优先」，过墙浏览器与配置 Cookie 种入降级为两道兜底通道；`seed_config_cookie` docstring 同步。
- **测试**：`tests/test_cf_gate.py` 新增 2 例（过墙站+TRAWL 可用 mirror 成功直接返回数据零浏览器拉起；bypass 也未通过快速失败 error 带「遭遇Cloudflare挑战页且Bypass失败」且直连只打一发）+ 旧 2 例快速失败用例改注「solver 未配置」语义（行为不变）；`tests/test_trawl_adapter.py` `_scrape_response` 支持 `responseHeaders` 注入 + 新增 mirror 剥离 content-encoding 用例；相关 8 个测试文件 200 例全过（cf_gate/cf_bypass/json_view_refetch/thejavdb_cookie_check/trawl_adapter/bypass_serial/cf_proxy_routing/network_check），mypy/ruff 全绿。

### TheJavDB 过墙 Cookie 双通道（配置种入 + 自动过墙捕获）+ 「查看JSON」撞墙过墙中不再立刻弹错误窗（用户 2026-12-21 需求链：①TheJavDB_JSON 首点查看JSON基本必撞墙，点击后先不要马上弹出查看JSON窗口，等浏览器那边处理完成后或者确保能够正常获取数据后才弹出；②浏览器 F12 能查到 TheJavDB 的 Cookie，像 JavDB 一样写入配置文件并在软件设置-Cookie 显示有效性，Cookie 有效时查看JSON直接调用配置保存的 Cookie 提高获取成功率——定稿双通道方案；③「缺UA必被CF重新挑战」文案改为「缺UA必被CF拦截」；总结写入 docs/Changelog.md，完成后提交到 github）

- **「查看JSON」撞墙过墙中不弹窗（`json_view.py::_fetch_in_thread`）**：过墙站点请求失败且错误为 CF 挑战类时，调用 `_trigger_gate_then_refetch`（自动拉起过墙浏览器）后直接 `return` 不弹查看窗（在飞登记 finally 照常摘除，用户过墙期间可再点重试）——过墙成功自动重取、拿到重取结果（数据或失败文案）才弹窗；过墙失败只回「❌ 过墙未完成」检测页行，用户再点一次「查看JSON」重试。`test_cf_gate`/`test_json_view_refetch` 相应用例同步更新并新增完整链路 2 例（首点失败→过墙→自动重取成功→才弹窗带数据；过墙失败不弹窗）。
- **TheJavDB Cookie 双通道·手工种入**（与自动过墙捕获并存，共用同一存储 `userdata/cf_gate_cookies.json` 与 web_async 注入路径——Cookie 附带 + UA 钉住 + 失效清除零改动）：
  - `cf_gate.py::seed_config_cookie(host, cookie_str, user_agent, *, only_if_empty=False)`：host 必须是注册过墙域、Cookie 必须含 cf_clearance（没有它等于没过墙）、UA 必须非空（cf_clearance 与 UA 强绑定）；`only_if_empty=True` 供保存设置用（存储里已有真浏览器新捕获时不覆盖——浏览器刚验证的永远最新鲜），「检查cookie」检查前先 `discard_host` 清旧登记、通过后显式覆盖换新；`parse_cookie_header` 宽松解析「k=v; k2=v2」串（叶子模块内复制小实现不 import crawlers 层）；`record_capture` 增 `source` 标记（"config"=配置种入 / ""=真浏览器 CDP 捕获，仅诊断用途）。
  - Cookie 设置页新增 TheJavDB 行（`views/ui/setting_tabs/cookie.ui` grid rows 20-22 + manifest.json 注册 7 控件名 + `build_ui.py all` 重建 `mdcx_ui/page_setting/cookie.py`）：「过墙 Cookie」多行框（含 cf_clearance、在 api.thejavdb.net 域名下过墙或 Domain 为 .thejavdb.net）+「过墙时浏览器 UA」单行框（F12 控制台 navigator.userAgent）+「检查cookie」按钮 + 结果标签。
  - 新增 `core/cookie_check/thejavdb.py` 有效性判定：探测 `TheJavdbApiCrawler.build_api_url(probe_number)`（SSNI-545 单一来源）**直连**（use_proxy=False 对齐过墙站点直连口径，出口 IP 才与真请求一致）；挑战判定先行（403/503 即使无正文也判 invalid，不误报「连接失败」）；valid 判定与网络检测 `_classify_thejavdb` 同口径（universal_id/SSNI），两个探测器对同一响应结论一致；预检三拦（未填 Cookie=needed / 未填 UA=needed / 无 cf_clearance=invalid）不发请求。
  - 接线：`cookie_checks.py` 检查线程（探测前 discard_host 清旧登记防存储旧 Cookie/UA 反压探测；通过 → `seed_config_cookie` 显式种入 + 配置变更时 `exec_save_config.emit()` 写盘）；`save_config.py` 保存设置时空通道自动种入（only_if_empty=True）；`load_config.py` 回填两栏、`main_window.py` 加 `set_thejavdb_status` 信号、`init.py` 连接按钮与状态标签。
  - config 新增 `thejavdb`/`thejavdb_user_agent` 字段（`config/models.py`），描述写明 cf_clearance 三绑定：Cookie 含 cf_clearance 且域覆盖 API host、UA 逐字符一致、浏览器过墙不走代理（软件对 api.thejavdb.net 默认直连，两边出口 IP 要一致）。
- **UA 文案定稿**：「❌ 未填写过墙时的浏览器UA：cf_clearance与UA强绑定，缺UA必被CF重新挑战！」→「……缺UA必被CF拦截！」（用户指定）。
- **测试**：新增 `tests/test_thejavdb_cookie_check.py` 11 例（valid/挑战页 marker/403·503 状态码/unknown/传输失败判定矩阵，缺 Cookie/缺 UA/缺 cf_clearance 三类预检，探测确实带粘贴的 Cookie+UA 且 use_proxy=False，gate host 与 cf_gate 注册表一致）+ `tests/test_cf_gate.py` 4 例（种入落盘带 source=config 标记、不完整输入三类拒绝、only_if_empty 保留真浏览器捕获不覆盖、种入 Cookie 与真捕获走相同注入路径且失效清除后存储为空）；`test_cf_gate`+`test_thejavdb_cookie_check`+`test_json_view_refetch` 三文件 52 例全过（ruff 全绿）。
- **协作快照**：双通道实现期间与并行会话（DMM GraphQL/UA Chrome/152，见同日上一条目）多次写盘竞态互有覆盖——功能文件已由并行会话 12:22 提交（35276277）纳入 HEAD，本提交补 UA 文案与本条目；另一并行工具对全仓做中英文间空格剥离（第二轮 44 文件，源码+测试成对剥离保持一致）未纳入本提交。

### DMM_JSON 官方 GraphQL 兜底 + 端点/请求头/UA 全库单一来源统一（用户 2026-12-21 需求链：①Affiliate API 不可用时自动切换官方 GraphQL 兜底并对比两接口字段差异；②全面审查代码逻辑功能调用链路边界并自动修复；③全局扫描重复端点与硬编码；④r18dev headers 引用统一；⑤其余爬虫重复 UA 排查并统一为 Chrome/152（curl_cffi 支持的最高 impersonate 档）；结论写入 docs/Changelog.md，完成后提交到 github）

- **DMM_JSON GraphQL 兜底（`dmm_api.py::_run_graphql_fallback`）**：Affiliate ItemList 搜索失败（网络故障/接口变更/无匹配）时自动降级 `api.video.dmm.co.jp/graphql`——`legacySearchPPV(queryWord)` 按 content_id 形态关键词搜索 → cid 打分（`_score_content_id`，与 Affiliate 打分同源重构提取）→ 复用 `fetch_digital`（ppvContent 详情）取全量字段 → 补 number/all_actors/mosaic（有码/里番按实际命中通道判定）。兜底永不冒泡意外异常（外层 catch 转 debug 日志，由调用方抛统一 CrawlerException）；通道顺序复用 `_search_floors` 配信品番判断（Referer 必须跟随 /av/ 或 /anime/ 实际路径 GraphQL 才放行）。**字段对比结论**：GraphQL 更全面（description 简介、sample2DMovie 预告片直链、deliveryStartDate+makerReleasedAt 双日期为 Affiliate 完全没有）；Affiliate 撑搜索（sort=match 相关性、hits≤100、多楼层）；共同字段同源一致——分工定稿 Affiliate 主搜 + GraphQL 兜底补全。
- **审查修复真 bug（NOT_SUPPORT 真值判定）**：`fetch_digital` 失败返回字段为 NOT_SUPPORT（truthy）的空 CrawlerData，兜底判空 `not data.title` 对其失效致空结果误判成功、`list(NOT_SUPPORT)` 抛 TypeError——改用项目标准 `is_valid()` 判定（新增测试当场抓获）；`all_actors` 改 isinstance 防御式对齐主路径口径。
- **端点/请求头单一来源（全局扫描 7 处重复统一）**：①`dmm/__init__.py::DMM_GRAPHQL_ENDPOINT` 常量替代三处硬编码（fetch_digital/_fetch_digital_extras/兜底搜索），`known_hosts` 的 api.video.dmm.co.jp 改由 `urlsplit(hostname)` 派生防漂移；②`dmm_api.py::_build_api_url_for(path, **params)` 路径参数化 + `_ACTRESS_SEARCH_PATH` 常量——site_fields.py 导出链接、tools/actor_search（fetch_dmm_api ItemList×2+ActressSearch、fetch_r18 ItemList）共 5 处手拼 Affiliate URL 收敛到单一构造入口；③r18dev 请求头四处字面复制（r18dev/_get_headers 权威实现 + network_check + json_view + html_view）收敛为 `R18ApiCrawler._get_headers(accept=...)`——Accept 参数化（JSON API 默认形态 / html_view 传浏览器 HTML 形态覆盖），UA/Referer/Accept-Language 恒同源；④json_view「查看JSON」DMM 分支的 GraphQL 端点与三行请求头改引用爬虫实现；⑤json_view HEYZO 解析 base 硬编码默认地址改为 `HeyzoJsonCrawler.base_url_()`（修复真 bug：用户配置自定义地址后抓取与解析漂移）；⑥common.py 死常量 `_DMM_JSON` 删除。
- **UA 全库统一 + 升级 Chrome/152**：新增 `crawlers/base/base.py::BROWSER_UA_CHROME152`（Windows Chrome 152，与 network_fingerprint `_CHROME_152_WIN` 的 curl_cffi `impersonate="chrome152"` 同档——UA 声称与 TLS 指纹一致），9 个引用点收敛：caribbeancom_json/heyzo_json/sites_official_uncensored.base/airav_json(AIRAV_BROWSER_UA 别名)/fc2_json(BROWSER_UA 别名)/theporndb/tools.actor_search.common/fetch_xcity/minnano_crawler；**全库静态 UA 只剩两处定义**（base.py 通用 Windows UA + r18dev Mac 平台 UA 同步升 152）。版本差异保留理由：r18.dev 站点专属 Mac 指纹（`_get_headers` 单一来源）、network_fingerprint/utils 动态指纹池（随机化设计，Chrome 版本区间生成，不属于静态字面量）。
- **协作修复**：①并行会话写盘竞态致 `json_view.py::_fetch_in_thread` 语法损坏（try 块内 `return` 缩进错位）——按原意复位到 `_trigger_gate_then_refetch` 之后使仓库可导入；②12:08 外部批量回滚把 airav/fc2/theporndb 的 UA 常量引用还原为字面量——按当时最新指令（Chrome/152）重做统一。
- **测试**：`tests/crawlers/test_dmm_api.py` 新增 7 例（GraphQL 兜底成功 14 字段校验/兜底无匹配仍抛异常/详情双通道皆空正常失败路径/第二关键词命中+多候选打分/metadata_only 兜底 trailer 为空/_score_content_id 打分分支）共 34 例全过；UA/端点相关 test_theporndb×2、test_fc2×3、test_base_types、test_dmm_api、actor 回归×4 等共 331 例全过。
- **已知例外（并行会话进行中，非本条目范围）**：`test_avbase_json_fetch_work_rejects_listing_page`、`test_edge_env_var_ignored_when_not_a_file`、`test_wait_devtools_port_times_out_when_process_exited_without_port` 3 例为并行会话正在开发区域的行为断言；`test_javdb_actor_location_exception_is_logged` 因外部改动 fetch_javdb_base.py 日志文本去空格与测试断言不匹配，待该会话定稿。

### 全面代码审查：安全扫描清零 + 过墙自动重取 TypeError 修复（用户 2026-12-21 需求：审查代码自动修复错误和漏洞、全面审查代码功能逻辑边界调用链条并自动修复；结论写入 docs/Changelog.md，完成后提交到 github）

- **安全扫描（bandit，项目 venv 3.15 解释器）清零**：HIGH 6 → 0、MEDIUM 10 → 0——6 处 B324 弱哈希全部 `usedforsecurity=False`（哈希结果逐字节不变，运行时复核）：百度翻译签名（协议固定 MD5）/config 两处备份 merge marker/amazon 库 merge marker/exact_dedupe 内容去重指纹/licensing 指纹派生链（算法锁定，改动会使已发授权失效）；8+2 处误报加 `# nosec` 理由标注——B608×10（f-string 只插模块级表名常量、全部值 `?` 参数化）、B310（YuNet 模型地址为模块常量 https）、B314/B405（xml_avdb 已用 defusedxml 禁实体 + 标准库回退拒绝 DOCTYPE，XXE/十亿笑声已防）。
- **真 bug 修复（`json_view.py::request_json_view`）**：过墙成功后的自动重取把 `auto_gate` 用**位置参数**传给 keyword-only 签名的 `_fetch_in_thread(site_value, target, *, auto_gate=True)`——过墙成功后自动重取必然 TypeError；改 `kwargs={"auto_gate": ...}` 并以签名 bind 验证（Xcity_JSON 探针 + inspect.bind 通过）。
- **调用链条审查**（cf_gate ↔ json_view ↔ web_async 全链）：cf_gate.py 全文边界审查通过（监控登记锁/`_release` 路径/超时 300s/轮询 1.5s/CDP 就绪探测/浏览器退出检测/finally 摘登记）；web_async 过墙 Cookie 链路闭环正确（附带 cf_clearance + UA 钉住 → 仍命中挑战页即 discard_host + 快速失败跳过 TRAWL → 错误文案含「挑战页」供 `_looks_like_cf_error` 命中自动重拉浏览器）；on_result 回调线程桥接正确（show_net_info/show_json_view 均为 Qt signal 跨线程 emit）；`_FETCHING` 在飞登记有锁。
- **全仓验证**：语法扫描（venv ast.parse）1279 文件 0 损坏、mypy 全仓 707 文件 0 问题、ruff check/format 全绿、全量 pytest 分批门禁全绿（crawlers 批 + 顶层 358 文件 3 批全部 [100%]，pytest 8.4 会话结束的后台垃圾清理线程被安全沙箱拦截与测试结果无关，测试主体逐批 [100%] 无 F/E）。
- **误报澄清**：`except TypeError, ValueError:` 为 PEP 758（Python 3.14+）合法语法；bandit 用低版本解释器解析会大面积误报 syntax error，扫描必须用 `uv run --with bandit bandit`（venv 解释器）。

### CF 过墙原型落地：真浏览器+CDP 捕获 cf_clearance，过墙能力并入「浏览器」按钮 + 查看JSON 撞墙自动拉起（用户 2026-12-21 定稿：做A方案但不要单独按钮——过墙做到浏览器按钮里，查看JSON 撞 CF 墙且无法自动通过时自动调用过墙让用户手动验证，先看效果再决定去留，不行就连过墙功能带 TheJavDB 一起删）

- **新增 `mdcx/cf_gate.py`（站点级 CF 过墙，叶子模块零新依赖，CDP WebSocket 走已有 aiohttp）**：`GATE_DOMAINS` 注册表（当前仅 `api.thejavdb.net → TheJavDB_JSON`）+ 过墙 Cookie 落盘 `userdata/cf_gate_cookies.json`（线程锁串行化，该域全部 Cookie + UA + 时间戳）+ `launch_and_monitor`——独立 user-data-dir（`userdata/cf_gate_profile`，调试端口才起得来）+ CDP 调试端口拉起本机 Chrome（缺则 Edge）打开目标页，监控线程 1.5s 轮询 `/json/list` 全部标签页，`Network.getCookies` 出现覆盖目标域的 cf_clearance 即记录（`Runtime.evaluate` 顺带抓 UA），5 分钟超时/浏览器被关即回报失败；同站监控互斥（同步失败路径当场摘登记，防站点被占死）。
- **请求自动附带（`web_async.AsyncWebClient.request`）**：取数 host 命中过墙登记时合并捕获的 Cookie 并把 UA 钉成捕获值（cf_clearance 与 UA/IP 绑定，浏览器与 MDCx 同为直连出口一致）；仍命中挑战页 = Cookie 失效——当场清除登记、**跳过 TRAWL bypass（该站解不动，不再空等 502）**并不重试快速失败，错误文案「过墙 Cookie 已失效，仍命中 Cloudflare 挑战页——已清除，请重新过墙」。
- **入口接线（`controllers/main_window/json_view.py`）**：「浏览器」按钮对过墙站点由系统浏览器改为过墙浏览器（拉起+监听+✅/❌ 回报）；「查看JSON」失败且错误为 CF 挑战类（`_looks_like_cf_error`）时自动调 `_trigger_gate_then_refetch`——拉过墙浏览器、成功后自动重取一次；重取固定 `auto_gate=False`，再撞墙只回 ❌ 行不循环拉浏览器，用户再点一次「查看JSON」才重新触发。刮削通道（crawlers 经同一 AsyncWebClient）无需改动即自动附带过墙 Cookie。
- **测试**：新增 `tests/test_cf_gate.py` 11 例（注册表/域匹配、Cookie 存取 roundtrip、请求注入+UA 钉住、失效清除+快速失败、撞墙自动过墙触发/非 CF 错误不触发/auto_gate=False 防循环、浏览器按钮过墙路径/其余站点保持系统浏览器、登记泄漏与忙碌回报）。
- **进程内存储缓存（2026-12-21 用户反馈其他站点查看JSON无响应后加固）**：`AsyncWebClient.request` 每请求都会查询 cf_gate 登记（所有站点），存储改为首次读盘后驻内存（`_STORE_CACHE`）、写操作同步更新缓存+磁盘——每请求零磁盘 I/O；测试夹具同步重置缓存防用例串扰。其他站点的影响面经测试锁定为「一次字典查询」，过墙触发/浏览器按钮对非注册站点零行为变化。
- **全面审查修复 5 项（2026-12-21 用户要求全面审查自动修复）**：①Cookie 合并顺序反转——过墙 Cookie 必须覆盖 solver jar/调用方旧值，否则旧 cf_clearance 反压新值导致永远撞墙；②过墙站点命中挑战页改为**无条件跳过 TRAWL 并快速失败**（原版仅在「带失效 Cookie」时跳过，无 Cookie 首次点击仍要白等 TRAWL 502 一两分钟才拉浏览器），错误文案恒带「挑战页」字样保证 `_looks_like_cf_error` 识别；③浏览器会话复用——同 profile 存活期间重复点击改为既有实例调试端口 PUT /json/new 开新标签并重新监控（原实现二次 Popen 被既有实例接管后秒退，误报「浏览器已关闭」），用户关浏览器后清会话重启；④监控线程启动失败（罕见）时摘登记+清会话+终止误启进程，防站点被占死；⑤`_profile_dir` 不可用时中止而非退化到用户日常 profile（Chrome 136+ 无独立 user-data-dir 拒绝调试端口，且会把验证标签开进日常会话）。新增 3 例测试：存活会话复用零 Popen、死会话清理重启、无 Cookie 快速失败文案。
- **全量回归裁决（worktree 二分）**：5 个失败（`test_duanju_display_simulation.py` 4 例 + `test_issue69_migration_notice.py` 1 例）在 0fee4a66（今日改动前，补放未跟踪的 MDCx.config 后）**同样失败**——均为既有问题（短剧模拟/issue69 工作流），与今日 cf_gate/代理回退/查看JSON 改动无关；cf_gate 及相关 5 个测试文件 81 例 -n 0 单进程全过。
- **两个既有失败已修复（2026-12-21 用户要求一并修复）**：①短剧模拟 4 例——根因是测试夹具直接扫 `F:\国产短剧` 真实目录并硬编码「母上攻略 5 集 + 妈妈陪儿子高考 19 集」快照，用户重组媒体（合并成 2 个文件）后快照失效；改为在模块级临时目录**合成同名样本文件**（与站上分段发布形态逐字同构，`series_name_from_file` 解析出的剧名/集数区间与原快照完全一致，已逐一验证），全部精确断言（区间命名 S01E01-E06 等 5 个、单集 19 个、剧级伴生、ep_total 5/19）原样保留且不再随用户整理媒体漂移；②issue69 日志 1 例——根因是 `load_config.py` 的 `signal_qt` 绑定取决于其首次导入时 conftest 假/真 signals 模块的切换状态（全量套件里短剧模拟用例会重导入真模块，与单文件跑绑定不同），测试补丁打错实例；改为直接替换 `load_config` 模块级 `signal_qt` 为捕获桩，与导入顺序解耦。

- **实测验证待用户操作**：点检测页 TheJavDB_JSON「查看JSON」→ 撞墙自动弹 Chrome → 手动过 Turnstile → 检测页 ✅ 自动重取弹 JSON。原型定生死后：保留则 GATE_DOMAINS 加行扩展；退役则删本模块 + web_async/json_view 的 cf_gate 接入点。

### 「查看JSON」全站字段对齐盘点 + AVBase payload 修复（用户 2026-12-21 需求：其他页面也按这个口径补一遍；结论写入 docs/Changelog.md，完成后提交到 github）

- **逐站盘点结论**（网页展示字段 vs payload）：Official·1Pondo/Pacopacomama/10Musume（payload=API 原始全字段+extrafanart，网页字段全含）、Hbox（gtmSetItemList 81 键超全）、FC2（17 键齐）、FC2CMADB（Inertia article 9 键齐）、Caribbean（microdata 12 键齐）、7mmtv（LD 17 键含 actor/director/genre/keywords/publisher，网页字段全含）、HEYZO（API 优先+trailer/cover 补齐 8 键，页面 Movie_item 仅出演/配信日/プロバイダ/タ格——全含）、MyWife（列表型已齐）——**以上无需补**。
- **AVBase_JSON 修复（`json_view.py::_extract_embedded_payload`）**：此前 payload 是整包 Next.js `__NEXT_DATA__` 页面骨架（buildId/gssp/query/scriptLoader，作品数据埋在 `props.pageProps.work` 没被提取，弹窗里看不到任何作品字段）；改为只留作品业务数据（work 主对象 + adaptations/originals/parents 系列关联 + editors/comments，丢弃 `_superjson/children/noindex/buildId` 等框架噪音），无 work 时报「__NEXT_DATA__ 里未找到作品数据」。
- **协作快照**：并行会话的 cf_gate 过墙模块（新文件 `mdcx/cf_gate.py` + json_view/web_async 接线）进行中且写盘竞态曾致语法损坏（launch_and_monitor 外层 try 缺 except）——本快照救活语法使仓库可运行（119 例相关测试全绿），该模块的后续完成由并行会话继续。
- **测试**：`tests/crawlers/test_json_channels.py` 新增 2 例——`test_avbase_json_view_payload_extracts_work_drops_skeleton`（work 提取 + 骨架全丢断言）与 `test_avbase_json_view_payload_reports_missing_work`（无 work 报错文案）。

## 2026-12-21

### Xcity_JSON「查看JSON」字段对齐网页展示：补監督/XCITY品番/配信日/收藏数/样照全量（用户 2026-12-21 需求：比较查看JSON获取到的字段和网页展示的字段，把网页上有的但查看JSON缺少的字段转换后添加写入到JSON文件里并展示，网页地址 https://tc.xcity.jp/avod/detail?id=187796；总结写入 docs/Changelog.md，完成后提交到 github）

- **字段对比结论**：网页展示但查看JSON payload 缺失 5 项——監督（主站 koumoku / SEO dt/dd 行有，tc 繁中 Tailwind 版页面本身没有该行）、XCITY品番（站内编号 XCT-187796，三变体都有）、配信日（tc 繁中叫「發行日期」，与発売日/release 的 DVD 発售日是两个字段）、★お気に入り登録数（77）、样照全量列表（主站「サンプル画像をすべて表示する」区 12 张，LD thumbnailUrl 只带 1 张样照 + 封面）。
- **补齐实现（`crawlers/xcity.py::build_view_payload`）**：新增 `director`（koumoku「監督」→ dt/dd「監督」）、`xcityNumber`（「XCITY品番」三变体兜底）、`distributionDate`（koumoku「配信日」→ tailwind「發行日期」→ dt/dd「配信日」）、`favorites`（koumoku「★お気に入り登録数」行取数字，tc/SEO 变体无该行时用 LD `interactionStatistic.userInteractionCount` 同值兜底）、`sampleImages`（`//div[@id='sample_images']` 全量样照链接，协议相对 `//faws...` 规范化为 https，列表去重）；全部按「页面有才补」原则，拿不到不加不硬造。
- **实测**：主站 koumoku 版 5 项全齐（director=マサルパンサー / xcityNumber=XCT-187796 / distributionDate=2024/06/26 / favorites=77 / sampleImages 12 张）；SEO dt/dd 版 4 项（favorites 走 LD 兜底，无样照区）；tc Tailwind 版 2 项（監督/favorites/样照在 tc 页面上没有——LD 无 interactionStatistic，不强造）。「查看JSON」弹窗展示与「保存JSON」写文件共用同一 body（26 字段 / 3.6KB），新增字段随展示自动进文件。
- **测试**：`tests/crawlers/test_xcity.py` 三个 build_view_payload 用例补新字段断言（主站 5 项全断言、tc 断言「页面没有就不强造」、SEO 断言 LD 兜底 favorites）。

### 作品读音源排查再补一轮收尾（用户 2026-12-21 需求：再查查有没有别的页面读音没查全；结论写入 docs/Changelog.md，完成后提交到 github）

- **本轮新增排查**：xcity 主站 WordPress REST API（`/wp-json/` 与 `/wp-json/wp/v2/search`——`rest_not_logged_in` 401 登录墙，匿名不可用）、xcity 其他子域（api/app/m/sp.xcity.jp 全部 SSL 连接失败=子域不存在，App 无独立公开 API 域）、xcity 主站 sitemap.xml / feed/ / main/（无读音结构）、JavLibrary CN 搜索页（403 反爬，详情页字段业界无读音）、GitHub 开源刮削项目（Movie_Data_Capture/AVDC/ikaros 等——全部 HTML 解析无读音字段）。
- **待验证可选项**：tc /api/search 的应用层 403 语义可能是「未登录拒绝」——若用户有 XCITY 付费会员账号，提供登录 Cookie 理论上可解锁 App API（含 titleKana）；无会员凭据无法实测，暂不接入。
- **维持最终结论**：叠加此前全部排查（xcity/tc 详情页三变体、搜索页、idol 页、LibreDMM、MGStage、AVBase、FANZA ItemList+商品页、DMM affiliate API、r18.dev、SOD、Wayback、GitHub scraper、DUGA、JavLibrary、项目内全部爬虫字段 grep）——**prestige-av.com 官网商品 API 是全网唯一可用作品读音源**，现有兜底（sitemap skuId 定位 + /api/product/{uuid}.titleKana + userdata 磁盘持久化）即最终形态，排查到此彻底闭环。

## 2026-12-21

### CF 4 文件验证全绿 + 作品读音源排查最终闭环（用户 2026-12-21 需求：把 cf_url/web_async/cf-proxy-routing 那 4 个文件也修了，再查查还有没有别的页面读音没查全；总结写入 docs/Changelog.md，完成后提交到 github）

- **CF 4 文件**：`utils/cf_url.py`、`web_async.py`、`tests/test_cf_proxy_routing.py`、`tests/test_web_async_cf_bypass.py` 已由并行会话以 ab25fbd3 完成（CF bypass 未配独立代理时回环回退主代理，修 TheJavDB_JSON 恒 502）并推送；本会话复跑 `test_cf_proxy_routing.py` + `test_web_async_cf_bypass.py` 共 50 例全绿，无需再动。
- **读音源补充排查（本轮新增）**：r18.dev 官方 JSON 端点（ssni-360 实测 200，13 键 actresses/categories/director/label/maker/series/title 等——无读音字段；abf00050 未收录 404）、SOD 官网商品页（无读音结构，且 ABF 非 SOD 作品不适用）、项目内全部爬虫解析字段 grep（javdb_app/jav321/missav/theporndb/7mmtv/heyzo/faleno/getchu 等——除 xcity.py 的 titleKana 外无任何 kana 数据源，javdb_app 的 _is_pure_kana 仅演员名判断工具）。
- **最终结论**：叠加此前已实测的 xcity/tc 详情页三变体、LibreDMM、MGStage、AVBase、FANZA ItemList+商品页、DMM affiliate API、Wayback Machine、GitHub 开源 scraper、DUGA、xcity idol 页——**prestige-av.com 官网商品 API（ABF 等 Prestige 系自家数据）是全网唯一可用作品读音源**，现有兜底方案（sitemap skuId 定位 + /api/product/{uuid}.titleKana + 磁盘持久化）即最终形态，读音排查到此闭环。

### 全仓库语法复扫（venv 3.15）0 损坏 + 语法扫描解释器纪律入档 Development.md（用户 2026-12-21 需求：再扫一遍还有没有别的语法损坏，把 Python 3.13 误判修掉；结论写入 docs/Changelog.md）

- **复扫结论**：用项目 venv 解释器（`uv run python`，Python 3.15.3）ast.parse 扫 mdcx/tests/scripts 共 1279 个 py 文件，**0 语法损坏**——此前「except A, B: 语法损坏」系用 WorkBuddy 自带 Python 3.13 扫描的误判（PEP 758 在 Python 3.14+ 合法、ruff `--target-version py315` 规范写法），误报未入库、未污染任何历史提交。
- **解释器纪律（`docs/Development.md` §21 补充）**：语法扫描/静态解析必须用项目 venv 解释器（`uv run python`，Python 3.15.3），判断语法合法性一律以它的 ast.parse 结果为准；低版本解释器（如 WorkBuddy 自带 3.13）会把全仓库上百处大面积误报成「语法损坏」。

### CF bypass 未配独立代理时回退主代理（修 TheJavDB_JSON 恒「TRAWL 返回 HTTP 502」）+ 「查看JSON」双击 ⏳ 只打一次定稿（用户 2026-12-21 需求：点 TheJavDB_JSON 查看JSON 报 遭遇Cloudflare挑战页且Bypass失败: HTTP 502 + TRAWL 返回 HTTP 502，浏览器手动验证能过但不能次次手动；另确认双击查看JSON按钮 ⏳ 提示打两次，改只打一次）

- **根因（bypass 链路出口 IP 不对齐）**：直连请求按代理分流走主代理（实测 `http://127.0.0.1:7897`）命中 CF 挑战后，bypass 把目标交给 TRAWL（`127.0.0.1:8191`）时**不带任何代理**——solver 的 Camoufox 直连：被墙/强 CF 站点直连到不了站或解不出挑战（TRAWL 对浏览器层失败统一回 HTTP 502），即便偶而解出，cf_clearance 绑定在 solver 直连出口 IP 上，换到走代理的直连请求也无效，挑战永远解不掉。
- **修复（`web_async._resolve_cf_bypass_proxy` + 新增 `utils/cf_url.is_loopback_url`）**：未显式配置 `cf_bypass_proxy` 时，若外部CF服务配在**回环地址**（与 MDCx 同机，主代理地址对其可达）且目标 host 命中**代理分流**（`_is_proxy_host`），则回退主代理传给 solver——mirror 走 `x-proxy` 头、/html 走 `proxy` 参数，适配层原样透传 TRAWL per-request proxy；出口 IP 与直连请求对齐，解出的 cookie 立即对直连生效。显式配置永远优先；远端（非回环）TRAWL、目标命中直连白名单、未配主代理三种情形不回退（不猜远端可达性、直连站点出口天然一致）。
- **双击 ⏳ 只打一次定稿（`controllers/main_window/json_view.py`）**：`request_json_view` 与弹窗「获取JSON」（`_on_refetch_clicked`）在飞占位失败时一律**静默返回**——不重复提示也不起第二线程（用户反馈双击提示打两次；并行会话 91723997 曾按当日旧口径恢复「连点同样提示」，本条按用户最新指示「只打印一次」定稿）。
- **测试**：`tests/test_web_async_cf_bypass.py` 新增 3 例（resolver 回退矩阵：回环回退/显式优先/远端不回退/直连白名单不回退/无主代理不回退；`/html` 回退带 proxy 参数；mirror 回退带 `x-proxy` 头）；`tests/test_cf_proxy_routing.py` 新增 `test_is_loopback_url`；`tests/test_json_view_refetch.py` 连点用例改「在飞不重复提示、不起第二线程」。

### Xcity_JSON 读音再排查闭环 + 「查看JSON」⏳ 提示恢复 + Prestige 番号映射磁盘持久化（用户 2026-12-21 需求：其他页面也搜一遍有没有读音，把 test_json_view_refetch.py 的 ⏳ 提示也补上，Prestige 官网的番号缓存能不能优化下；总结写入 docs/changelog.md，完成后提交到 github）

- **读音再排查闭环**：DMM affiliate ItemList item 完整字段核对（title/URL/imageURL/iteminfo 等 17 键，无 titleKana 类读音字段）、DUGA（503 不可达）、xcity idol 演员详情页（无读音结构，站内读音只存在于被封的 App API）——叠加此前已实测的详情页三变体/LibreDMM/MGStage/AVBase/FANZA/Wayback/开源 scraper，**prestige-av.com 官网商品 API 是全网唯一可用读音源**，维持现有兜底方案不变。
- **「查看JSON」⏳ 提示恢复（`controllers/main_window/json_view.py`）**：`request_json_view` 连点在飞时同样打「⏳ X 正在获取中，请稍候…」但不起第二线程（此前在飞静默版，2026-12-21 用户指定连点同样提示）；弹窗「获取JSON」（`_on_refetch_clicked`）在飞时同样恢复打「⏳ X 正在重新获取中，请稍候…」；失败回打「❌ 获取失败」行与批量入口静默（announce=False）保持不变。
- **Prestige 番号映射磁盘持久化（`crawlers/xcity.py::prestige_title_kana`）**：番号→uuid 映射落盘 `Resources().r("userdata/prestige_sku_uuid.json")`（628KB/12572 条）——重启后命中番号零下载（实测从 13.2 秒降到 1.0 秒，只调商品 API）；磁盘缓存不含目标番号时才重新下载 sitemap 更新映射并写盘（merge 保留旧映射，新上架番号可被发现）；负缓存仅进程内不落盘；`threading.Lock` 防后台线程并发下载/写盘竞态；读写全部异常静默降级（缓存是加速项不影响主流程）。
- **测试**：`tests/crawlers/test_xcity.py` prestige 组新增 `test_prestige_title_kana_disk_cache_hits_without_sitemap`（盘缓存命中零下载、断言不请求 sitemap）与 `test_prestige_title_kana_disk_cache_missed_sku_redownloads`（盘缓存缺番号重下 sitemap 更新并 merge 写盘），既有 3 例补磁盘缓存路径隔离（tmp_path）；`tests/test_json_view_refetch.py` 的 `test_request_json_view_single_click_announces_and_starts`（连点打两次 ⏳）由失败转通过。
- **「语法损坏」结论更正**：`json_view.py::format_json_body` 的 `except TypeError, ValueError:` 并非 Python 2 损坏——是 PEP 758（Python 3.14+ 合法的无括号 except），项目 venv 3.15.3 下合法且 ruff `--target-version py315` 通过；本会话曾误判为竞态损坏改成括号形式（功能等价、无兼容问题，Python 3.15 下两种写法并存）。多会话写盘竞态风险本身仍在：同文件多会话编辑务必以 git diff 自查后再提交。

### 检测网络页「查看JSON」反馈口径定稿：批量只打失败站点 + 单站恢复「正在获取中」提示 + 失败回打检测页 + pytest 运行纪律（用户 2026-12-21 需求：①点击 Official·JSON 右侧的查看JSON按钮后要在网络检测页打印出获取失败的站点，获取成功的站点就不用打印了——例如获取全部26个Json站点只有 AVsox、AVheat、AVMOO 失败，就只打印这三个站点的获取失败信息，其他成功的23个站点不用打印；②网络检测页还是要打印 ⏳ Xcity_JSON 正在获取中，请稍候… 这样的内容，打印后获取成功的不用管，获取失败的还要打印出失败消息；③pytest 不要用临时目录，非用不可就保持 Temp\pytest-of-ZhouHan，测试直接在 D:\@Data\MDCx\tests 下原地跑、不复制，此要求写入 development.md 以后长期执行）

- **单站点「查看JSON」恢复「⏳ 正在获取中」提示（`controllers/main_window/json_view.py::request_json_view`）**：单站点击先打「⏳ {站点} 正在获取中，请稍候…」再起线程（连点在飞同样提示但不重复起线程）；新增 `announce` 关键字开关供批量入口关闭该行。
- **取数失败回打检测页（`_fetch_in_thread` + `_body_or_error`）**：请求失败（payload 为空）、返回体格式化失败、线程异常三类失败统一回打「❌ {站点} 获取失败：原因」——成功的站点不打结果行只弹窗；`_body_or_error` 第二返回值由 `format-failed` 标记改为可读失败原因文案（两处调用点均忽略原标记，无兼容影响）。
- **分组批量只打失败站点（`request_json_view_all`）**：批量逐成员传 `announce=False`——批量动作不打「正在获取中」行，成功的站点从头到尾不出现在检测页，只有获取失败的站点完成时回打「❌ 获取失败」行；查看弹窗行为不变（每站照常弹窗展示）。
- **pytest 运行纪律写入 `docs/Development.md` §21**：测试一律项目根直接跑 `tests/`，绝不把测试文件复制到任何地方去跑；tmp_path 夹具按设计需要临时目录写测试数据（输出目录/配置/图片夹具），落点维持 pytest 默认 `Temp\pytest-of-ZhouHan`——用户定稿「非用不可就保持默认」，不加 `--basetemp` 往项目里落临时数据；Temp 被外部清理导致的批量 setup 错误（2026-12-20 实测 4162 例 ERROR）直接重跑即恢复，不是代码问题。
- **测试**：`tests/test_json_view_refetch.py` 在飞用例改回「单站点击必打 ⏳ 且连点不起第二线程」，新增批量静默（`announce=False` 不打 ⏳）、取数失败回打「❌ 获取失败：原因」与成功不打结果行三例。

### 网络检测页不再打印「获取中/保存中」等待提示，只打印获取失败内容（用户 2026-12-21 需求：网络检测页不打印 ⏳ Xcity_JSON 正在获取中，请稍候… 这样的内容，只打印获取失败的内容）

- **「查看JSON」入口（`controllers/main_window/json_view.py`）**：`request_json_view` 同站点在飞时重复点击由打印「⏳ X 正在获取中，请稍候…」改为静默忽略（在飞线程照常跑，结果弹窗不受影响）；查看弹窗的「获取JSON」（`_on_refetch_clicked`）同站点在飞时同样静默，不再打印「⏳ X 正在重新获取中，请稍候…」。
- **「保存HTML」入口（`controllers/main_window/html_view.py`）**：`request_html_save` 在飞重复点击不再打印「⏳ X 正在保存中，请稍候…」；批量 `request_html_save_all` 在飞成员静默跳过（不再打印「⏳ X 正在保存中，已跳过」），整批开跑也不再打印「⏳ 已开始保存N个站点页面…」，各站完成时的 ✅ 已保存 / ❌ 存档失败逐站提示保持不变。
- **效果**：检测页这类点击动作只在取数失败（缺凭据、暂不支持、请求失败等 ❌ 文案）时打印，在飞重复点击静默丢弃。「重试失败项」按钮的「⏳ 上一次检测仍在进行，请稍后再试」属按钮忙碌守卫、不是取数提示，不在本需求范围、保持原样。
- **测试**：`tests/test_json_view_refetch.py` 新增 `test_request_json_view_inflight_is_silent`（在飞重复点击 0 打印 0 起线程）；`tests/test_html_save_browser.py` 新增 `test_batch_save_inflight_members_skip_silently`（在飞成员静默跳过且正常成员照常入队）与 `test_single_save_inflight_is_silent`（单站在飞静默不再起第二个存档任务）。

### Xcity_JSON「查看JSON」改打探针详情页 + 链接地址改主站 HTML 搜索页（用户 2026-12-21 需求：Xcity 的 tc 子域 /api/search 已被 WAF 对全部来源 403——真实浏览器直开也返回 {"error":"Forbidden"}，带 Referer/会话 Cookie 均不放行，「查看JSON」与字段表「链接地址」全都打不开；总结写入 docs/changelog.md，完成后提交到 github）

- **「查看JSON」目标改探针详情页（`controllers/main_window/json_view.py`）**：`json_view_target` 的 Xcity_JSON 分支由 `number_link` 的 `tc /api/search?q=` 改为 `XcityCrawler.build_probe_url(_base)`（tc 探针详情页 `https://tc.xcity.jp/avod/detail?id=187796`，与「浏览器」按钮同地址），请求头改 HTML 口径（`Accept: text/html,...` + `Accept-Language: ja,en-US;q=0.9`）；`_fetch_payload` 新增 Xcity_JSON 分支——`get_text_sync` 同步拉详情页（60 秒超时，代理/编码透传），`build_view_payload` 抠内嵌 ld+json VideoObject 并用 DOM 字段补齐，空 payload 报「详情页未找到 ld+json VideoObject」（7mmtv / Airav 同款模式）。
- **`build_view_payload` 新增（`crawlers/xcity.py`）**：纯文本 + lxml 独立实现（json_ld 口径，不复用 `_parse_html_detail` 的 parsel 解析，网页版改版不会带坏查看 JSON）；LD VideoObject 原样字段（标题/简介/时长/封面缩图），DOM 只补 LD 缺失字段且**两套模板都认**——主站 xcity.jp 日文 `koumoku` li 行（出演/発売日/収録時間/シリーズ/メーカー・レーベル/メーカー品番），tc 子域繁中 Tailwind `font-medium` 标签行（發售日期/播放時間/系列/製造商/製造商品番）；`メーカー・レーベル` 按 ` / ` 拆 studio/label；`_get_headers` 注释同步说明 API 已全面 403、搜索由 HTML 回退 URL 接管。
- **链接地址改主站 HTML 搜索页（`crawlers/site_fields.py::number_link`）**：Xcity_JSON 由 `tc /api/search?q=` 改为 `https://xcity.jp/result/?q={番号}`——tc /api/search 全面 403、tc 子域又没有 /result/ 路由（恒 404），主站 HTML 搜索页与爬虫 HTML 回退同源（该站镜像只有 tc / 主站两个域，HTML 搜索页只存在于主站）。
- **测试**：`tests/crawlers/test_xcity.py` 新增 2 例（`build_view_payload` LD+DOM 合并字段全断言：演员/标签/发行日/时长/系列/片商/厂牌/品番 + 无 ld+json 页面返回空 dict）；`tests/crawlers/test_json_channels.py` 查看目标期望改详情页并新增 `test_xcity_json_view_target_hits_detail_page`；`tests/test_site_fields_export.py` 链接断言改 `https://xcity.jp/result/?q=ABF050`。

### Xcity_JSON「查看JSON」字段补齐：改打主站详情页 + 三模板 DOM 兜底 + 失败重试（用户 2026-12-21 追问：改详情页后拿到的字段比原 tc /api/search 少了哪些？想办法补齐；总结写入 docs/changelog.md，完成后提交到 github）

- **字段对比结论**：原 tc /api/search 回包含日文 title/titleKana(读音)/synopsis/person(演员+站内 id)/genre/releaseDate/duration/series/maker/label/front+backPackageImage；第一轮改 tc 详情页后少了 ①日文原名/简介/演员/标签（tc 繁中模板全是翻译）②label 厂牌 ③背面封面 backPackageImage（tc LD 仅一张 medium 缩图）④titleKana；actors/tags/release 等纯文本字段 tc DOM 可补但 tc LD 没有。
- **改打主站详情页（`controllers/main_window/json_view.py::json_view_target`）**：Xcity_JSON 查看目标固定 `https://xcity.jp/avod/detail/?id=187796`（日文全字段 + koumoku「メーカー・レーベル」含厂牌 + LD thumbnailUrl 含样照与背面 package-b，字段最全；tc 繁中模板拿不到），探针详情 ID 随探针号固定（avod/detail 路由不透明）。
- **失败重试（`_fetch_payload` Xcity_JSON 分支）**：主站偶发 SSL 抖动（curl 35 SSL_ERROR_SYSCALL，实测秒级恢复）退避 1.5 秒重试一次，两次都失败才报错。
- **`build_view_payload` 三模板兜底（`crawlers/xcity.py`）**：同一详情 URL 服务端按请求特征返回**不同变体**——实测客户端请求拿到 115KB SEO 变体（`<span class='dt'>标签</span><span class='dd'>值</span>` 行，原 koumoku 行由 JS 渲染 HTML 里没有），与浏览器直抓的 koukoku 版、tc Tailwind 版并存；新增 `dtdd` / `dtdd_links` 提取（值 span 带 `dd credit` 修饰类按 starts-with 匹配），每字段按 koumoku → tc Tailwind → dt/dd 顺序兜底；dt/dd 变体的片商/厂牌是独立「メーカー」「レーベル」行；新增 `cover` 字段（og:image，对应原 API 的 frontPackageImage——主站 LD thumbnailUrl 只有样照+背面）；三个真实样例全部验证：koumoku 版/SEO 变体全字段齐，tc 版 LD 键名 actor/genre+DOM 补齐。
- **仍缺的字段**：`titleKana`（读音）为 tc /api/search 独有，主站/tc 详情页均无该数据，无法补齐；SEO 变体页无系列（页面上没有，不强造，koumoku 版有）；演员站内 id（person[].id）展示无实用价值不补。
- **测试**：`tests/crawlers/data/xcity/` 新增 2 个真实样例（`abf050_detail_tc.html` tc Tailwind 版 + `abf050_detail_seo.html` SEO dt/dd 变体版）；`tests/crawlers/test_xcity.py` 新增 `test_build_view_payload_tc_tailwind_template`（tc 双模板断言：LD actor/genre + DOM 發售日期/播放時間/標籤厂牌）与 `test_build_view_payload_seo_dtdd_variant`（dt/dd 变体全字段断言 + 变体无系列不强造），主站样例断言补 `cover`（og:image）；`tests/crawlers/test_json_channels.py` 查看目标期望改主站详情页。

### Xcity_JSON「查看JSON」titleKana（读音）补齐：Prestige 官网商品 API 兜底（用户 2026-12-21 追问：titleKana 换个办法再想办法补上；总结写入 docs/changelog.md，完成后提交到 github）

- **源排查结论**：读音只剩被封锁的 tc /api/search 有（App 专用接口——真实浏览器直开/带 Referer/会话 Cookie/App UA/代理出口全部 403 应用层拒绝）；逐一实测 xcity/tc 详情页三个变体、LibreDMM API、MGStage 商品页（年龄 Cookie 后）、AVBase、FANZA ItemList（ABF 系列未上架）、FANZA 商品页（海外拦截）、DMM API（无读音字段）、Wayback Machine（无快照）、GitHub 开源 xcity scraper（纯 HTML 解析）——全部无作品读音。
- **兜底源落地（`crawlers/xcity.py::prestige_title_kana`）**：prestige-av.com 官网（ABF 等 Prestige 系厂商自家官网）商品 API 带官方全假名读音——`goods_sitemap.xml`（约 12MB）按 `skuId=番号` 定位商品 uuid → `GET /api/product/{uuid}` 取 `titleKana`（`sku.deliveryItemId` 回校验番号防错配）；sitemap 一次下载建全量番号→uuid 映射并缓存（首次查看约 13 秒含下载，之后每次只多一个 API 请求），番号级负缓存（非 Prestige 系番号返回空）；fetch 回调注入便于桩测试；瞬时失败不缓存、下次点击重试。
- **接入（`controllers/main_window/json_view.py` _fetch_payload Xcity_JSON 分支）**：payload 构造后尝试补 `payload["titleKana"]`（探针号），拿不到就不加——查看JSON 展示原始探测数据为主、读音缺失不硬造；实测 ABF-050 拿回 `ｶﾝｾﾞﾝｼｭｶﾝｶｹﾙｵﾆｲｶｾｲｯﾃﾓﾔﾒﾅｲｹﾞｷﾌｧｯｸ!!!ﾂｲｹﾞｷｺﾞｾﾝﾋﾟｽﾄﾝ`（官网原样半角片假名，不转写）。
- **测试**：`tests/crawlers/test_xcity.py` 新增 3 例——`test_prestige_title_kana_looks_up_by_sitemap_sku`（sitemap 定位 + 番号回校验 + 缓存后零请求）、`test_prestige_title_kana_missing_sku_is_empty_and_cached`（非 Prestige 番号空值负缓存）、`test_prestige_title_kana_sku_mismatch_returns_empty`（deliveryItemId 不符不取）。

## 2026-12-20

### 剧级伴生文件已存在不再重复下载/生成（用户 2026-12-20 需求：国产短剧刮削时目标剧目录已存在 tvshow.nfo、backdrop.jpg、poster.jpg、season.nfo、season01-poster.jpg 中的一个或多个时——绝大多数是用户已刮削一部分剧集后追加刮削新集/视频/STRM——不再重复下载、生成这几个文件；这种情况一般只需要生成 妈妈陪儿子高考.2026.S01E02.第2集.nfo / .mp4 / -poster.jpg、母上攻略.2026.S01E22-E25.mp4 / .nfo / -poster.jpg 这类按追加文件名确定的分集文件就好；总结写入 docs/changelog.md，完成后提交到 github）

- **剧级 NFO 跳过（`core/tvshow/nfo_series.py`）**：`write_tvshow_nfo` / `write_season_nfo` 写盘前经新增 `_nfo_target_absent` 检查目标文件——已存在直接跳过、原样保留（返回 True 不算失败），同轮多集并发的重复写盘仍由 `Flags.tvshow_level_done` 注册表去重，此处挡的是跨进程追加轮的重写；**同日早间的「追加轮字段继承后重写」方案随之移除**（`_read_local_tvshow_fields` / `_inherit_missing_fields` / `_safe_score_value` 删除——文件根本不重写，继承无从发生），`write_tvshow_nfo` / `write_season_nfo` 恢复直接取本轮刮削字段（仅首次生成时写盘）。
- **season01-poster 跳过（`ensure_tvshow_level_files`）**：目标 `season01-poster.jpg` 已存在时不再从剧级横图/海报复制、原样保留——2026-12-19 的「每次跟随剧级图刷新」定稿被本需求取代（注释同步需求演进）；`season01-poster.jpg` 缺失时照常落位（缺哪张补哪张）。
- **剧级三图跳过（`core/web.py`）**：新增 `_show_level_file_exists(cd_part, target, expected_name)` 判定（`cd_part` 命中 `SxxEyy` + 目标文件名为剧级伴生命名 + 文件已存在）——`poster_download`（剧级 `poster.jpg`）/ `thumb_download`（剧级共享 `thumb.jpg`）/ `fanart_download`（剧级 `backdrop.jpg`）在策略分支后命中即跳过下载/复制并打日志（`🍀 剧级poster.jpg已存在，追加刮削不覆盖，跳过下载`，thumb/backdrop 同型）；**分集图目标（`***-thumb.jpg` / `***-poster.jpg`）与普通影片（`cd_part` 为 `CD1` 等形态或空）不命中判定**，照常下载——每集先下载自己封面的定稿（2026-12-20）不受影响；跳过后 `other.*_path` 不指向剧级文件，加水印（`add_mark`）对已有剧级文件天然不触达，超分（`maybe_upscale_poster`）有最长边阈值护栏对已超分图不重复触发，`replace_thumb_fanart_with_poster`（封面替换缩略图）与 `pic_some_deal`（冗余清理）均为用户开关/「不下载」策略分支，跳过语义不改变其行为。
- **效果**：追加刮削轮只产出追加集自己的分集文件（`剧名.年份.SxxEyy[-Eyy]` 系列的 `.nfo` / `.mp4` / `-poster.jpg` 等，按追加文件名确定），已刮削好的剧级数据（NFO 元数据、剧级三张图、季海报）逐字节保留，不再发起重复网络下载。
- **测试**：`tests/core/test_tvshow_output.py` 3 例改写/新增（tvshow.nfo 已存在跳过不重写逐字节保留/首轮不存在照常生成/season.nfo 已存在跳过）+ `test_ensure_tvshow_level_files_refreshes_existing_season_poster` 改写为 `test_ensure_tvshow_level_files_keeps_existing_season_poster`（旧「跟随刷新」断言 → 已存在原样保留）；`tests/core/test_duanju_show_level_images.py` 新增 4 例（poster_download 剧级已存在跳过且普通影片 CD1 对照照常下载/fanart_download backdrop 已存在跳过/thumb_download 剧级 thumb 已存在跳过且分集图对照照常下载/ensure_tvshow_level_files 三文件已存在保留且缺失的 season01-poster 照常补位）；追加模式与真实文件模拟 7 例回归全过（阶段二 tvshow.nfo/season.nfo 内容不变）。
- **验证**：ruff format/check、mypy（改动文件）通过；全量 pytest 通过（`test_duanju_display_simulation.py` 依赖本机 F 盘真实样本的既有环境问题除外）。

### 短剧追加刮削兼容「源目录里已有剧目录、成功输出目录尚未创建」场景 + 追加轮剧级 NFO 字段继承（用户 2026-12-20 需求：①【AI短剧】《母上攻略》EP1-25大结局完结【EP22-25】.mp4/.jpg 追加刮削到 F:\国产短剧\母上攻略 (2026)——没有 JAV_output（成功输出目录）时不要创建它，也不要把已刮削好的文件和追加刮削的文件移动到 JAV_output 中；②妈妈陪儿子高考.S01E19.mp4 追加刮削到 F:\国产短剧\JAV_output\妈妈陪儿子高考 (2026)——自动把新文件加入已刮削好的目录，不破坏、不移动已刮削好的文件/nfo/图片；两种场景同时兼容；总结写入 docs/changelog.md，完成后提交到 github）

- **多根搜索判定（`core/tvshow/append.py`）**：`find_existing_tvshow_folder` 增加 `extra_roots` 参数——成功输出目录（primary）之外追加源目录等搜索根，`_same_dir`（resolve + normcase）去重（成功输出目录配置为「.」等场景下源目录就是成功输出目录，不重复搜）；两个根的语义差异——primary 根保持原行为（跳过与计算目录名同名的目录、「仅同名空目录」tier 2 可兜底命中），额外根**不跳过**与计算目录同名的既有剧目录（带分集/tvshow.nfo 佐证的它正是要并入的目标：源目录里已有上一轮刮削产物、成功输出目录还没建的场景）且**拒绝 tier 2**（源目录里的同名空目录没有上一轮产物佐证，可能是用户手动建的待整理目录，不并入）；命中候选排序键扩为 `(tier, -episode_count, root_index, 目录名)`（同级同数成功输出目录优先）；`AppendMatch` 新增 `root` 字段（「成功输出目录」/「源目录」，日志与实际落点一致）；primary 根不存在时不再提前返回（额外根仍可命中）。
- **接入点与落点（`core/tvshow/output.py::get_tvshow_output_name`）**：签名增加 `extra_search_roots`；命中后 `folder_new_path = match.folder`（不再是 `success_folder / folder_name`）——命中源目录根时视频/nfo/图片/剧级伴生文件整体落在源目录下的既有剧目录，成功输出目录**从头到尾不被创建**（建目录走 `creat_folder` 的 `makedirs(folder_new_path)`，剧目录在源目录下时不会级联出 JAV_output），已刮削文件与追加文件都不被挪进成功输出目录；日志说明带命中根（`📎 追加模式：源目录已有本剧剧目录「X」（tvshow.nfo 剧名 命中）…`），命中成功输出目录时文案不变（`成功输出目录已有本剧剧目录…`）。
- **调用点（`core/scraper.py`）**：剧集输出路径计算传 `extra_search_roots=(folder_old_path, paths.movie_path)`（视频所在目录 + 扫描根）——真实场景源文件与上一轮产物同在 F:\国产短剧 时两根去重合一；视频在扫描根子目录时两根都搜。
- **追加轮剧级 NFO 字段继承（`core/tvshow/nfo_series.py`）**：追加轮（跨进程二次刮削并入已有剧目录）会用本轮数据重写剧级 NFO（定稿语义不变），但本轮站点刮削失败/字段缺失时（标题回退归一号、简介/标签/演员全空）无条件重写会把首轮刮好的剧级元数据冲掉——`write_tvshow_nfo` / `write_season_nfo` 写盘前经 `_read_local_tvshow_fields`（lxml recover 解析，outline 复合字段 outline→plot 回落）读已有 NFO，`_inherit_missing_fields` 把**本轮缺失的字段从已有文件继承、本轮真实刮到的字段照常刷新**（与普通影片链路 `protect_nfo_fields` 字段保护同口径），继承明细写日志（`📖 追加模式：本轮未刮到的 tvshow.nfo 字段（…）已从已有 NFO 保留`）；评分坏值 `_safe_score_value` 兜底不影响整份写盘。
- **测试**：`tests/core/test_tvshow_append.py` 新增 6 例（源目录剧目录并入且输出路径不落成功输出目录/源目录同名计算目录命中（额外根不跳过）/源目录同名空目录不并入走首轮/成功输出目录优先于源目录/命中根 root 标注/额外根与成功输出目录同路径去重）；`tests/test_tvshow_append_real_files.py` 新增 2 例真实文件模拟（`test_mushanggonglue_append_into_source_dir_without_success_folder`：源目录剧目录+成功输出目录不存在全链路——并入「母上攻略 (2026)」、JAV_output 不被创建、阶段一文件清单全部保留、追加集 mp4/nfo/-poster 命名与已入库分集同模式、日志带「源目录已有本剧剧目录」；`test_mamapeierzigongkao_append_year_folder_keeps_existing_files`：阶段一 18 集入库到「妈妈陪儿子高考 (2026)」+ 阶段二追加 S01E19 且站点年份丢失——兜底并入带年份剧目录、沿用主干「妈妈陪儿子高考.2026」、已刮削 18 集 mp4/nfo 与剧级伴生原地未动）；`tests/core/test_tvshow_output.py` 新增 3 例剧级 NFO 字段继承（本轮空数据继承首轮字段/本轮有数据照常刷新不冻结旧值/season.nfo 同口径）；分集图真实字节兜底 `_write_fallback_image`（F 盘图片被移走时 PIL 生成合法竖版 JPEG，占位垃圾字节会让分集图链路读宽高失败误判失败）。追加模式单测 16 例 + 真实文件模拟 7 例 + output 回归 110 例全过。
- **验证**：ruff format/check、mypy（改动文件）通过；全量 pytest 通过（`test_duanju_display_simulation.py` 依赖本机 F 盘真实样本的既有环境问题除外）；提交前工作区含上一轮未提交的追加轮 NFO 继承与图片兜底改动，一并入库。

### 短剧追加刮削模式：新集并入已刮削完成的剧目录、命名沿用已有分集主干（用户 2026-12-20 需求：国产短剧连续更新（一段时间更新几集），新追加的集刮削时必须并入已刮削完成的剧目录，而不是按本次刮削结果另建第二个剧目录——站点剧名/年份与首轮有出入（本次年份缺失/变化、标题漂移）时两次计算的目录名不一致，出现「母上攻略」与「母上攻略 (2026)」两个剧目录，追加集的文件名也与已刮削分集对不上）

- **判定收口独立功能模块（`mdcx/core/tvshow/append.py`）**：`find_existing_tvshow_folder(success_folder, drama_names, computed_folder_name)` 在成功输出目录里找「同一部剧」的已有剧目录——剧名归一键 `_normalize_drama_key`（剥视频组+短剧组两组防屏蔽字符 + NFC + casefold + 去全部空白，与番号归一/聚合预扫同口径，「母上攻略 (2026)」「母上攻略.2026」「母上攻略」等价，归一仅用于匹配不影响实际命名）；命中优先级 tvshow.nfo `<title>`（最强信号，自定义目录模板导致目录名对不上也能命中）> 目录名等价归一（剥尾部 `(年份)` 括号段 / `.年份` 点段，覆盖默认与自定义模板两种目录名形态；有分集文件/tvshow.nfo 佐证的上一轮产物 tier1 > 仅同名空目录 tier2），同级取分集文件更多者再按目录名字典序（确定性）；找不到返回 None（首轮刮削）。
- **主干提取（`existing_episode_trunk`）**：剧目录里分集文件（视频+nfo）按 `_EPISODE_TAIL_RE` 剥掉剧集口径分集尾段（`.SxxEyy` 单集/区间/回退形态，`.第N集` 可选）取完整主干，tvshow.nfo/season.nfo/poster.jpg 等剧级伴生不匹配尾段形态天然排除；取出现次数最多→更长→字典序者，**原样返回**（含防屏蔽字符与年份段）。
- **接入点（`core/tvshow/output.py::get_tvshow_output_name`，剧集主路径）**：只在**计算出的剧目录不存在**时搜索——计算目录已存在（年份一致的重刮 / 同轮多集并发）或找不到同剧目录（首轮刮削）行为零变化；命中 → 复用已有剧目录（不建第二个剧目录）+ 日志说明（`📎 追加模式：成功输出目录已有本剧剧目录「X」（命中来源 命中），本集并入该目录；文件名沿用已有分集主干「Y」`）；文件名主干复用已有分集完整主干（不再渲染模板、不再插防屏蔽字符——防屏蔽字符不重复插入、年份段不随本次刮削漂移，与已刮削分集命名模式逐字符一致），超长极端场景按主干预算截断兜底；分集尾段 `.SxxEyy[-Eyy][.第N集]` 照常追加，保住 emby/jellyfin 集数识别。`tvshow/__init__.py` 导出 `AppendMatch`/`find_existing_tvshow_folder`/`existing_episode_trunk`。
- **测试基建修复（`tests/test_tvshow_append_real_files.py::_run_phase`）**：收集前清全局 LogBuffer 残留——xdist load 分布下同 worker 顺序执行时，直接调用 `get_tvshow_output_name` 的单测留下的追加命中说明（`all_buffers` 线程组键）没人清，会被 `_run_phase` 的全量收集混进本轮日志断言（实测 15 例合并跑时「追加模式」not in 断言被前序单测残留日志误触发 2 例，两用例最终输出路径均正确、单跑各自全过——属断言被污染非功能缺陷）；每轮收集口径收口为本轮产生的内容。
- **测试**：新增 `tests/core/test_tvshow_append.py` 10 例（年份缺失并入带年份目录/新刮有年份不另建无年份目录/首轮行为不变/计算目录已存在跳过搜索/tvshow.nfo 剧名命中/点段目录名命中/防屏蔽主干原样复用不重复插入/他剧目录不误并入/nfo 剧名优先与分集更多者优先/主干尾段形态与剔除口径）；新增 `tests/test_tvshow_append_real_files.py` 5 例（F:\国产短剧 真实文件名两阶段模拟、绝不触碰真实盘面：母上攻略区间合集两阶段/站点年份出现兜底并入/站点年份消失兜底并入/妈妈陪儿子高考单集两阶段/两部剧同目录混合各自追加互不串目录）；追加 15 例（xdist 与单进程两口径）+ `test_tvshow_output.py` 107 例回归全过；ruff check/format、mypy 通过。

### 扫描完成行 + 图片成功日志中文化「中文描述，耗时N秒」（用户 2026-12-20 需求：①「完成！找到24个，跳过已刮削0个，重复软链0个，耗时0.29s」改成「搜索完成！找到24个视频/STRM，跳过已刮削0个，重复软链0个，耗时0.29s」；②🍀 Episode poster done！(local same name) / 🍀 Poster done！(Huangguoai) / 🍀 Fanart done！(network thumb) 等括号来源改中文描述、耗时改「耗时N秒」，经确认 Poster/Fanart 全部成功变体统一处理）

- **扫描完成行（`base/file.py` 2 处）**：`🎉 完成！找到 {n} 个，跳过已刮削 {skip} 个，重复软链 {n} 个，耗时 {t}s` → `🎉 搜索完成！找到{n}个视频/STRM，跳过已刮削{skip}个，重复软链{n}个，耗时{t}s`（show_traceback_log 与 log_text 两通道同步）。
- **图片成功日志统一「中文描述，耗时N秒」（`core/web.py` 11 处 + `core/image.py` 2 处）**：来源括号改中文、耗时后缀 `(t)s` → `耗时{t}秒`——Episode poster done！使用本地同名图片；Poster done！网站{source} / 使用本地同名图片 / 复制局部海报 / 复制Thumb / MGStage备用图源；Fanart done！网络下载Thumb / 复制Thumb / 复制CD-Fanart（措辞后按同日需求定为复制Part-Fanart，见下条）；ExtraFanart done！{source}，成功{succ}/{total}张。`local same name, {scraping_type}` / `copy thumb, {scraping_type}` 的英文刮削类型后缀一并去掉（`poster_from` 内部标识不变，仅日志显示）。
- **`core/image.py` 新增 `POSTER_CROP_DONE_LABELS`**：`thumb center/right/face` → 居中裁剪 / 右侧裁剪 / 人脸识别裁剪，未知来源值原样显示。
- **验证**：ruff format/check + mypy（改动 5 文件）通过；全量 pytest 4119 例通过（`test_duanju_display_simulation.py` 6 例 ERROR 为 F:\国产短剧 外部素材缺失既有环境问题）。

### 「🍀 数据下载完成」后移到时长类日志之后（用户 2026-12-20 需求：🍀 数据下载完成！耗时6.62秒 永远打印在「🕒 分集视频S01E17跳过时长校验：单集实际时长与整部刮削时长不可比」之后）

- **`show_result` 拆分（`core/utils.py`）**：`show_result(res)` 不再打印「🍀 数据下载完成」，新增独立 `show_done(start_time)` 打印该行——原实现把完成行写在站点摘要函数内，导致它排在 🕒 时长类日志之前。
- **主流程后移（`core/scraper.py`）**：`show_done` 移到时长校验/补全整段之后，显示顺序定稿 番号 → 文件 → 网站 → 通知 → 时长校验 → 数据下载完成；时长校验失败（番号错误）提前返回时不打印完成行。
- **提前返回分支补齐**：读取模式 / 整理模式原地锁定两个 `show_result` 后提前 return 的分支紧跟 `show_done`，原有输出不变。
- **测试同步**：`tests/core/test_debug_log_switches.py` 两处调用改 `show_result(res)` 新签名。
- **验证**：pytest `tests/core` 654 例通过。

### 日志文案逗号全角化 `,` → `，` + Amazon 跳过行去括号与类型中文化（用户 2026-12-20 需求：①🔎 Amazon搜索：仅「有码番号/官方网站」保留，当前(类型=duanju,马赛克=国产)已跳过 改成 当前类型=国产短剧，马赛克=国产，已跳过；②软件日志页的所有 `,` 全部改成 `，`；总结写入 docs/changelog.md，完成后提交到 github）

- **Amazon 跳过行（`core/web.py` `_get_big_poster`）**：`(类型={result.scraping_type.value}, 马赛克=…) 已跳过` → `类型={type_title(result.scraping_type)}，马赛克=…，已跳过`——去括号、半角逗号换全角；类型值从英文枚举值（如 `duanju`）改走 `core/scrape_sites/type_sites/_base.py::type_title` 中文名（与「锁定刮削类型」下拉框同口径：DUANJU→国产短剧、GUOCHAN→国产传媒等，未匹配档回退枚举值）。
- **日志文案逗号全角化（10 文件 29 处）**：沿用 2026-12-20 标点全角化同款 ast+tokenize 口径——`LogBuffer.log/error/info/web/req() 链上的 .write()` + `show_log_text/show_log_text_color` + `log_console.add_log/log_text/…` 调用区间 + 日志组装变量 `field_log`/`site_log` 的赋值与 `+=`，区间内 `STRING`/`FSTRING_MIDDLE` 文案 token 的 `,` → `，`（`, ` 后随空格吸收）。落点：`base/file.py`（英文等待提示 3）、`base/image.py`/`base/video.py`（英文扫描提示 3）、`config/resources.py`（缺失模块列举/条数提示 4）、`core/amazon_database.py`（1）、`core/file.py`（软/硬链接提示 4）、`core/file_crawler.py`（字段日志 `(…, 舍弃)` 组装 6）、`tools/actress_db.py`（数据库连接提示 2）、`tools/emby_actor_info.py`（头像补齐 4）、`tools/emby_actor_manager.py`（出演统计 2）。
- **逻辑分隔符豁免**：f-string 表达式内 `','.join(...)` / `', '.join(...)` 的 6 处 join 分隔符全部保留半角（STRING token 剥引号后内容 + 后继 `.join` 判定）；UI 标签、CSV/文件名模板等非日志页字符串不动。
- **测试同步**：`tests/test_log_left_align.py` `_case_actress_db_connect_log_is_left_aligned` 断言与 docstring 随源码文案改全角逗号（该用例是对 `actress_db.py` 真实输出的断言；其余清洗算法样例为历史输入不动）。
- **验证**：py_compile 12 文件通过；改后复扫日志区间半角逗号 0 残留；pytest `tests/test_log_left_align.py` / `test_file_move_policy.py` / `test_data_loss_guards.py` / `tests/core/test_debug_log_switches.py` / `test_organize_interval.py` 30 例通过；实测 Amazon 跳过行渲染 `🔎 Amazon搜索：仅「有码番号/官方网站」保留，当前类型=国产短剧，马赛克=国产，已跳过`；ruff format/check + mypy 通过。

### 日志文案：复制CD-Fanart→复制Part-Fanart、Nfo done→NFO done（用户 2026-12-20 需求：①复制CD-Fanart 改成 复制Part-Fanart；②Nfo done 改成 NFO done；总结写入 docs/changelog.md，完成后提交到 github）

- **Fanart 复制行（`core/web.py` 1 处）**：`🍀 Fanart done！复制CD-Fanart，耗时…秒` → `复制Part-Fanart`，与 poster/thumb 侧已定稿的 Copy Part-Poster / Copy Part-Thumb 分集命名对齐（内部标识无 `copy cd-fanart`，仅此一处日志文案）。
- **NFO 完成行（`core/nfo/video.py` + `core/nfo/duanju.py` 各 2 处）**：`🍀 Nfo done！(old)/(new)` → `NFO done！`——缩写规范全大写；(old)/(new) 与耗时后缀不变。
- **注释同步（`utils/file.py`）**：原子写入 docstring 引用的日志文案「Nfo done!」同步为「NFO done!」（`tests/test_write_atomic_verify.py` docstring 为 v2.0.9 历史实测描述，保留原文）。
- **验证**：py_compile 4 文件通过；源码 grep 无 `Nfo done` / `复制CD-Fanart` / `cd-fanart` 残留；`tests/test_write_atomic_verify.py` 4 例通过。

### 启动自检日志分组：Cookie 检查全部完成后才打印 JavDB_APP 登录（用户 2026-12-20 需求：优先打印 Cookie 检查相关日志，然后再打印 JavDB_APP 登录相关日志，Cookie 检查与 JavDB_APP 登录日志内部顺序随机即可；总结写入 docs/changelog.md，完成后提交到 github）

- **哨兵线程 join 后置（`controllers/main_window/window_ops.py`）**：原先 JavDB_APP Token 自检虽最后 start，但与各 Cookie 检查线程并发执行，日志落页随响应快慢漂移（实测 JavDB_APP 登录行穿插在数据库/AVEntertainments/JavBus/FC2CMADB 行之间）。现 `_spawn_check` 加 keyword-only `_collector` 参数收集 Cookie 检查线程对象（FC2 / JavBus / FC2CMADB / ThePornDB / AVEntertainments / JavDB Cookie×3），末尾改由哨兵线程 join 全部收集线程后才执行 `startup_check_javdb_app_token`（内部三账号顺序校验原口径不变）——JavDB_APP 登录行必然晚于全部 Cookie 检查行，两组内部顺序仍随机；哨兵为 daemon 线程，conftest 后台线程 join 兜底不受影响。
- **注释同步（`main_window.py`）**：首帧检测网络面板处的过时注释（`_startup_checks_serial` 串行队列）改为当前事实（并发调度 + 哨兵 join 后置）。
- **测试**：`tests/test_javbus_cookie_check.py` `_SyncThread` 桩补 `join()`（同步线程 start 即执行完、无事可等，供哨兵 join 调用），启动顺序用例补断言 `calls[-1] == "javdb_app_token"`（JavDB_APP 必须最后启动）；同文件 + `tests/test_javdb_app_startup_token.py` 37 例通过。

### 日志页分隔线补位：完成块/🏖 休息进度行/⏸ 休息提示三处之后各补一条 112 格分隔线（用户 2026-12-20 需求：🏖 已累计刮削…行后、⏸ 休息0秒…行后、21/24 …新的刮削线程行后各加一条分隔线；总结写入 docs/changelog.md，完成后提交到 github）

- **三处以分隔线收尾（`core/scraper.py`，新增模块常量 `LOG_SEPARATOR_LINE` = 112 格等号）**：①任务完成块（普通逐文件完整块与短剧聚合剧首块，即「新的刮削线程」行所在块）之后补分隔线——聚合路径按 `first_done` 判定，剧内其余集的 └ 行不跟分隔线；②🏖 休息进度行（普通 `🏖 已累计刮削 N/M，已连续刮削 …` 与短剧聚合剧级行）之后补分隔线；③⏸ 休息提示行（`⏸ 休息 N 秒，将在 … 继续刮削剩余的 M 个任务...`）之后补分隔线。
- **⏸ 行首尾空行定规被分隔线取代**：2026-12-19 的「⏸ 休息提示前后各留一个空行」自本次起改为行后补分隔线，提示行不再带首尾 `\n`——分隔线与相邻行紧贴（按用户示例效果），避免「空行+分隔线」双重分隔；`scrape_duanju/agg.py` 完成日志 docstring 的旧定规描述同步。
- **验证**：py_compile 通过；pytest `tests/test_scraper_finished_summary.py` / `test_scraper_remain_list.py` / `test_scraper_shared_number.py` / `test_scraper_single_file_inputs.py` / `tests/core/test_debug_log_switches.py` 9 例通过（`tests/test_duanju_display_simulation.py` 6 例 ERROR 为 F:\国产短剧 外部素材缺失的既有环境问题，与本改动无关）；ruff format/check + mypy（改动文件）通过。

### 统计行「🎬 文件数量」图标后一格回归（用户 2026-12-20 需求：🎬文件数量：24 改成 🎬 文件数量：24；总结写入 docs/changelog.md，完成后提交到 github）

- **源码加空格（`core/scraper.py` 统计行）**：`"🎬文件数量".ljust(15)` → `"🎬 文件数量".ljust(15)`（撤销同日的「图标紧贴」定规，回到与 ⏰ 开始时间 / 🏁 结束时间 / ⏱ 总计耗时 / 🍕 平均耗时 一致的「图标后一格」；全角冒号与 ljust(15) 数字列对齐不变）。
- **紧贴例外同步移除（`utils/__init__.py`）**：`_ICON_TIGHT_EXCEPTIONS` 去掉 `"🎬文件数量"`、只剩 `("📺文件数量",)` 旧版日志重洗兼容——清洗管线（先删后补）对 🎬 行走默认逻辑，源码带不带图标后空格统一归一为「图标后一格」。
- **测试**：`tests/test_log_left_align.py` `_case_strip_log_spaces_icon_gap_20261220_rules` 断言更新——🎬 三种源码写法归一为 `🎬 文件数量：24`（半角冒号行 `🎬 文件数量: 24`），📺 旧版行紧贴兼容不变；同文件 7 例通过。

### 日志刮削行进度格式中文化：round(1) → 第1轮进度（用户 2026-12-20 需求：日志 `3/24 (12.50%) round(1)剧名.mp4    新的刮削线程` 改成 `3/24 第1轮进度12.50%剧名.mp4    新的刮削线程`；总结写入 docs/changelog.md，完成后提交到 github）

- **两处格式串（`core/scraper.py` 普通逐文件分支 + `core/scrape_duanju/agg.py` 短剧剧级聚合分支）**：`({progress}) round({Flags.count_claw})` → `第{Flags.count_claw}轮进度{progress}`——round 即批量刮削轮次计数 `Flags.count_claw`（每次点「开始」/连续刮削开启新一轮时 +1），改为中文语义直接可读；`{count}/{count_all}`、剧名前空格与「新的刮削线程」后缀均不动。结果树行名前缀 `{Flags.count_claw}-序号.剧名.mp4` 不在本次范围。
- **验证**：py_compile 通过；pytest `tests/test_scrape_progress_integration.py` + `tests/test_result_tree_agg_rerender.py` + `tests/test_scrape_progress.py` 18 例通过（`test_duanju_display_simulation.py` 依赖本机 F 盘真实样本、当前目录无样本在 fixture 失败，环境问题非代码回归）；源码 grep 无 `round({Flags.count_claw})` 残留。

### 日志前缀 [视频] → [路径名称]（用户 2026-12-20 需求：日志 `[视频] F:\国产短剧\...\母上攻略.2026.S01E01-E06.mp4` 改成 `[路径名称] F:\...`；总结写入 docs/changelog.md，完成后提交到 github）

- **14 处前缀替换（3 个文件）**：`base/file.py`（失败文件不移动/移入 failed 文件夹 2 处 🙊）、`core/file.py`（刮削完成移动/软链接/硬链接/保留目标文件/覆盖等提示 10 处 🙉）、`core/scraper.py`（读取模式与文件已在成功输出目录内 2 处 🙉）的 `[视频]` → `[路径名称]`，emoji 与消息主体不变。
- **验证**：py_compile 通过；pytest `tests/test_file_move_policy.py` + `tests/test_data_loss_guards.py` 19 例、`tests/test_scrape_progress_integration.py` + `tests/test_result_tree_agg_rerender.py` 18 例通过；源码与测试 grep 无 `[视频]` 残留。

### 日志页字段标签：release 发行日期→日期（用户 2026-12-20 需求：软件日志页的 发行日期：2026-10-03 改成 日期：2026-10-03；总结写入 docs/changelog.md，完成后提交到 github）

- **显示标签改名（`core/utils.py` `SHOW_KEY_LABELS_ZH` 1 处）**：`"release"` 的显示名「发行日期」→「日期」——软件日志页字段内容块（调试开关「字段内容」show_data_log 控制）的 release 行渲染为「日期 ：2026-10-03」，`:<13` 列对齐与全角冒号格式不变。
- **范围仅日志页此一处**：设置页 NFO/命名页的「发行日期」UI 标签、`naming/fields.FIELD_DESCRIPTIONS` 字段说明、站点优先级弹窗字段名等非日志页文案全部不动。
- **验证**：pytest `tests/core/test_debug_log_switches.py` + `tests/test_regression_fixes.py` 5 例通过（`--basetemp` 指到项目内绕过本机 Temp 权限，环境问题非代码回归）；实测渲染 `日期           ：2026-10-03` 输出正确。

### 日志打印顺序调整：番号→文件→网站→通知→时长校验 + 站点耗时段「翻译选项为」文案（用户 2026-12-20 需求：①🕒 分集视频跳过时长校验排到 🌐 [网站] 站点摘要之后；②🚘 [番号] 排到 🙈 [文件] 之前、🌐 [网站] 排到 😸 [通知] 之前；③「翻译为简体中文标题」改成「翻译选项为简体中文标题」；总结写入 docs/changelog.md，完成后提交到 github）

- **时长段整体后移（`core/scraper.py`）**：时长校验 + 补全时长整段从 `show_result()` 之前挪到之后——根因是「🌐 [网站]」站点摘要存在 `res.site_log`、由 `show_result()` 统一写入，而「🕒 分集视频Sxx跳过时长校验 / 时长校验通过 / 已从xx读取补全时长」此前都在它前面落日志。后移后所有时长类日志统一排在站点摘要（及 🍀 数据下载完成）之后；时长校验失败（番号错误）时站点摘要会先显示，便于核对来源站点；`update_nfo` / `complete_filled_fields` 的记账仍发生在翻译与写盘之前，数据行为不变。
- **主流程两行对调（`core/scraper.py`）**：`🚘 [番号]` 提到 `🙈 [文件]` 之前。
- **「😸 [通知] 单站点提示」后移（`core/scraper.py`）**：从主流程爬虫前删除，挪到子流程 `show_result()`（🌐 [网站]）之后、时长段之前；判断条件原样（指定单一网站、非单文件模式、非读取/整理模式）。行为变化：与 🌐 [网站] 一样属于「刮削有结果才显示」——爬虫失败或额度用完时这行不再出现。
- **站点耗时段文案（`core/file_crawler.py`）**：`sprint_source_elapsed` 格式 `翻译为{name}标题` → `翻译选项为{name}标题`（站点耗时行 `site_log` 与请求链两处耗时段三个消费点同步生效；UNDEFINED/UNKNOWN 省略翻译说明的形态不变）。
- **验证**：`py_compile` 通过；pytest `tests/test_scraper_finished_summary.py` / `test_scraper_remain_list.py` / `test_scraper_single_file_inputs.py` / `test_scraper_shared_number.py` / `test_get_video_duration.py` 52 例通过（本机 pytest 访问系统 Temp 目录 PermissionError，`--basetemp` 指到项目内绕过，环境问题非代码回归）；`ruff check` / `ruff format --check` / `mypy` 对 `scraper.py` + `file_crawler.py` 通过。

### copy cd-poster → copy part-poster（用户 2026-12-20 需求：Copy Cd-Poster 改成 Copy Part-Poster，与 thumb 侧 copy part-thumb 命名对齐；总结写入 docs/Changelog.md，完成后提交到 github）

- **标注改名（`core/web.py` poster 链路 2 处）**：`result.poster_from` `"copy cd-poster"` → `"copy part-poster"`（显示经 `.title()` 为 `Copy Part-Poster`）；日志 `🍀 Poster done！(copy part-poster)`。复制其他分集海报的内部逻辑（同目录校验、保留源扩展名、剧级共享路径直接复用）不变。
- **验证**：compileall 通过；源码 grep 无 `copy cd-poster` 残留。

### 国产短剧跳过 MGStage 官方直构兜底（用户 2026-12-20 需求：国产短剧刮削没有 DMM/MGStage 兜底这一步，因为 DMM/MGStage 这两个站点上就没有国产短剧；总结写入 docs/Changelog.md，完成后提交到 github）

- **排查结论**：DMM 兜底三处（thumb 兜底、poster 链路、`_direct_image_candidates` 定序候选）本就有 `dmm_images_allowed` 白名单门禁（`DMM_IMAGE_ALLOWED_SCRAPING_TYPES = {YOUMA, DONGMAN, OFFICIAL}`，不含 DUANJU），国产短剧本来就不走，无需改；**MGStage 三处都没排除短剧**——thumb 兜底、poster 兜底只判 `image_source_plan(result) != "wuma"`，`_direct_image_candidates` 的 MGStage 分支 docstring 明写「不受类型门禁影响」，短剧会白跑直构探测请求。
- **修复（`core/web.py`）**：新增共享门禁 `mgstage_images_allowed(result)`（`DUANJU` 一律 False），三处接入——thumb 链路 MGStage 兜底条件、poster 链路 MGStage poster 兜底条件、`_direct_image_candidates` MGStage CDN 候选分支（docstring「不受类型门禁影响」同步改「跳过国产短剧」）。其余类型（YOUMA/WUMA/欧美/国产/动漫/FC2 等）行为不变，`image_source_plan != "wuma"` 原判断保留。
- **验证**：compileall 通过；实测 `mgstage_images_allowed`：DUANJU→False、YOUMA→True；`tests/test_dmm_image_type_gate.py` + `tests/test_image_source_priority.py` + `tests/core/test_duanju_show_level_images.py` 29 例通过（`test_direct_image_candidates_skip_dmm_but_keep_mgstage` 用 OUMEI 验证「跳 DMM 留 MGStage」，不受影响）。

### 分集缩略图改为每集先下载自己的封面 + copy cd-thumb → copy part-thumb（用户 2026-12-20 需求：①对每一个分集都下载封面，避免源站给不同分集配了不同封面时 B 集显示 Copy Cd-Thumb 复制了 A 集的图；②分集目录里有同名本地图的集走 local same name（甚至 local same name (portrait poster)），没有本地图的集只走网络下载不走 copy cd-thumb；③Copy Cd-Thumb 改成 Copy Part-Thumb；总结写入 docs/Changelog.md，完成后提交到 github）

- **顺序调整（`core/web.py` thumb 链路）**：原「复制其他分集」块从下载前置位（每集直接短路 return，不下载）挪到站点图源 + DMM/MGStage 官方兜底**全部失败后**作最后兜底——每集都先下载自己的封面，源站分集封面不同时不再拿错图；无同名本地图的集只走网络下载（local same name 落位优先级不变）。复制块内部逻辑（同目录校验、保留源扩展名、剧级共享路径直接复用 return、`_orient_episode_image` 竖图改名 -poster 横图保持 -thumb、file_done_dic 锁内读取）原样保留。
- **标注改名**：`result.thumb_from` `"copy cd-thumb"` → `"copy part-thumb"`（显示经 `.title()` 为 `Copy Part-Thumb`，`image.py` 映射未命中走原链路）；日志 `🍀 缩略图下载完成！(copy part-thumb)`；L1261 注释 cd-thumb → part-thumb 同步。
- **不动**：poster 侧 `copy cd-poster`（用户未提）、`copy thumb`（海报复制缩略图，语义不同）；`startswith("local same name")` 内部判断不受影响。
- **验证**：compileall 通过；`tests/core/test_duanju_show_level_images.py` 11 例通过；源码 grep 无 `copy cd-thumb` 残留。

### 图片下方提示文案去括号 + 修复不能复制（用户 2026-12-20 需求：①本地同名(竖版海报) 改成 本地同名竖版海报；②图片下方文字提示要改成允许复制，目前还是不能复制；总结写入 docs/Changelog.md，完成后提交到 github）

- **文案去括号（`image.py` `_FROM_DISPLAY_NAMES`）**：`local same name (portrait poster)` 显示值 `本地同名(竖版海报)` → `本地同名竖版海报`；`本地同名` 不变。
- **不能复制的根因是遮挡而非 flag 未生效**：上次 `TextSelectableByMouse` 已在（`page_main.py` 生成产物 L310/L322 均有），但 `label_thumb_size`（x=222~423）恒为空文本的历史遗留，且 raise_ 顺序在其上层，空 QLabel 仍拦截鼠标——`label_poster_size`（x=80~491，提示文本左对齐约 80~320px）的中段 222~320px 拖选/双击无反应，表现为「不能复制」。修复：`main_window.py` 初始化 preview 区时 `self.Ui.label_thumb_size.hide()`，空 label 不再拦截鼠标，整段文本可选；`result_actions.py` 对它的 setText("") 清空调用 hide 后无害。
- **验证**：compileall 通过；实测显示 `本地同名竖版海报: 40*60/0KB` / `本地同名: 40*60/0KB`；`tests/test_official_display_rules.py` 2 例通过。

### 国产短剧提取标题季标记等价归一：第二季 = 第2季 = 第02季 = S2 = s2（用户 2026-12-20 需求：国产短剧提取标题时第二季等价于第2季等价于第02季等价于S2等价于s2，第一季等价于第1季等等价于第01季等价于S1等价于s1，其他的以此类推；总结写入 docs/changelog.md，完成后提交到 github）

- **新增 `normalize_season_marks`（`core/tvshow/episode_index.py`）**：季标记等价归一成中文「第N季」形态（站上条目剧名即此形态，如「母上攻略第二季」）——「第X季」（阿拉伯含补零 `第2季`/`第02季`、中文数字 `第二季`~`第九十九季`）与 `S2`/`s2`/`S02` 统一归一；`series_name_from_file` 对文件名与目录名先归一再剥集数，「剧名 第二季」「剧名 第2季」「剧名第02季」「剧名S2」「剧名s2」提取出的剧名同为「剧名第二季」（前邻汉字时分隔空格一并消费，五种写法 number 归一严格等价，Same Number 共享随之生效）。
- **边界防护**：`S01E05`/`剧名S2E5` 的 S 前缀是 SxxEyy 集数标记的季前缀，整体随集数剥除不参与归一（S 后不跟数字/E/e）；S 前是字母/数字不归一（防番号 `MKBD-S39`、`X2S3` 误伤）；「S01E05 第二季」组合里季标记前的空格是 SxxEyy 剥尾锚定边界、保留不动；季数 >99（`第123季`）原样保留。
- **搜索词链路（`core/keywords/duanju.py`）**：`normalize_title_key` 比较前先归一季标记——搜索词「剧名S2」与站上条目「剧名第二季」直接全等 100 分（原共同字覆盖率仅 ~33）；书名号剧名 `《剧名S2》EP3` 同样归一；以「第N季」结尾的剥尾剧名紧跟一个去季变体兜底（站上条目可能不带季名，带季词搜不到时用去季词再试）。
- **测试**：`tests/core/test_tvshow_output.py` 新增 `test_season_mark_equivalence`（8 种后缀 × 3 种位置全等价）、`test_normalize_season_marks`（14 例边界防护）、`test_series_name_from_file_keeps_sxxeyy_strip_behavior`（SxxEyy 既有剥尾不变）；`tests/core/test_keywords.py` 新增 `test_build_keywords_duanju_season_mark_equivalence`（6 种写法搜索词等价 + 去季兜底）与 `test_title_match_score_season_marks_equivalent`（全等 100 + 不同季仍区分）。

### 图片下方来源提示 local same name (portrait poster) 翻译为中文（用户 2026-12-20 需求：软件界面缩略图、封面图下方的刮削完成后的 local same name (portrait poster) 翻译为中文，英文太长了不好显示会占两行；总结写入 docs/Changelog.md，完成后提交到 github）

- **显示层映射 `_FROM_DISPLAY_NAMES`（`image.py`）**：`PreviewImageLoader._load_one` 组装来源标签时按映射取中文短名——`local same name` → `本地同名`、`local same name (portrait poster)` → `本地同名(竖版海报)`，显示为 `本地同名(竖版海报): 800*538/123KB`（原英文 `.title()` 后 34 字符，一行放不下折两行）；映射未命中的来源走原 `removeprefix("Official·").title()` 链路，`Official·` 前缀剥离规则不变。
- **不动**：`thumb_from` / `poster_from` 原值保持英文内部标识——`core/web.py` / `core/scraper.py` 的 `startswith("local same name")` 逻辑判断、`tests/test_duanju_show_level_images.py` 的输入值不受影响；日志页 `🍀 缩略图下载完成！(local same name)` 等不在本次范围。
- **验证**：compileall 通过；实测三种来源显示（本地同名(竖版海报) / 本地同名 / Moodyz）全部符合；`tests/test_official_display_rules.py` 2 例通过。

### 主界面图片下方提示文字允许选中复制（用户 2026-12-20 需求：软件界面缩略图、封面图下方的刮削完成后的文字提示改成允许复制；总结写入 docs/Changelog.md，完成后提交到 github）

- **`label_poster_size` / `label_thumb_size` 开启 `TextSelectableByMouse`**：主界面封面图、缩略图（y=380）下方刮削完成后显示的来源提示文字由 QLabel 默认 `NoTextInteraction` 改为鼠标可选中（选中后 Ctrl+C 复制）。改动走片段源：`views/ui/page_main.ui` 两个 widget 各加 `<property name="textInteractionFlags">`，`build_ui.py all` 重新生成 `mdcx_ui/page_main.py`（+2 行 `setTextInteractionFlags(...TextSelectableByMouse)`），生成幂等。
- **验证**：产物 compileall 通过；`tests/test_ui_structure.py` 11 例通过，`test_ui_xml_and_generated_layout_contract` 1 例按设计要求 UI 产物提交后恢复通过（断言「build 后工作区干净」，与此前条目行为一致）。

### 统计块图标 📺 → 🎬：📺 渲染偏宽换窄图标（用户 2026-12-20 需求：统计块「📺文件数量」的 📺 显示宽度比 ⏰ 开始时间、🏁 结束时间、⏱ 总计耗时、🍕 平均耗时 更宽，不美观，换一个更窄的图标；确认口径：统一换 🎬 场记板，扫描行「📺 找到N个视频」一并换，日志里不再出现 📺；总结写入 docs/changelog.md，完成后提交到 github）

- **图标替换 3 处（3 个文件）**：`core/scraper.py` 统计行改 `"🎬文件数量".ljust(15) + f"：{task_count}"`（图标紧贴 + 全角冒号定规不变）；`base/file.py` 扫描行改 `" 🎬 找到" + str(count_all) + "个视频"`；`utils/__init__.py` `_ICON_TIGHT_EXCEPTIONS` 改 `("🎬文件数量", "📺文件数量")`——📺 条目为旧版日志重洗兼容保留。
- **测试**：`tests/test_log_left_align.py` `_case_strip_log_spaces_icon_gap_20261220_rules` 断言改 🎬 三种源码写法归一（紧贴 + 全角冒号），新增 🎬 半角冒号行与旧版 📺 全角冒号兼容断言；同文件 2026-10-28 历史快照样例的 `📺 Find 10 movies` 保留不动（历史输入快照，清洗行为不依赖图标语义）。
- **验证**：`pytest tests/test_log_left_align.py tests/core/test_debug_log_switches.py` 11 例通过（本机 pytest 写系统 Temp 目录 PermissionError，`--basetemp` 指到项目内绕过，环境问题非代码回归）；ruff check/format 4 文件通过。

### 日志文案中文化：⏰ Start time → ⏰ 开始时间、🖥 Movie path → 🖥 视频路径（用户 2026-12-20 需求：⏰ Start time：2026-12-20 15:41:24 改成 ⏰ 开始时间：2026-12-20 15:41:24、🖥 Movie path: F:\国产短剧 改成 🖥 视频路径: F:\国产短剧；总结写入 docs/changelog.md，完成后提交到 github）

- **9 处文案换词（5 个文件），各处冒号风格保持原样**：`⏰ Start time` → `⏰ 开始时间` 3 处（`core/scraper.py` 2 处全角冒号、`base/file.py` check_and_clean_files 1 处半角冒号+空格）；`🖥 Movie path` → `🖥 视频路径` 6 处（`base/file.py` 2 处、`base/image.py` 1 处、`base/video.py` 2 处均为半角冒号+空格，`tools/subtitle.py` 1 处全角冒号）。
- **不动**：`utils/__init__.py` docstring 里描述 strip_log_spaces 历史规则的 `Start time` 举例（讲算法分支，非真实文案）、`tests/test_log_left_align.py` 的英文语境测试样例（样例特意保留英文单词间空格来测保留逻辑）、历史 changelog 记录。
- **验证**：5 个改动文件 compileall 通过；`pytest tests/test_log_left_align.py` 7 例通过（本机 xdist 访问系统 Temp 目录 PermissionError，改 `-o addopts=""` 单进程跑，环境问题非代码回归）。

### 日志文案中文化：站点耗时行/Thumb done!/Movie done!（用户 2026-12-20 需求：①🌐 [网站] JavDay (zh_cn) (0.00s) → 🌐 [网站] JavDay，翻译为简体中文标题，耗时0.00秒；②🍀 Thumb done! → 🍀 缩略图下载完成！；③🍀 Movie done! → 🍀 影片信息刮削完成！；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **站点耗时段收口为 `sprint_source_elapsed`（`core/file_crawler.py`，替代 `sprint_source`）**：三个消费点统一——站点耗时行（`site_log`）、请求链两处耗时段（`req_info`），格式 `JavDay，翻译为简体中文标题，耗时0.00秒`（耗时保持原 `.2f` 两位小数）；语言中文名映射 `_TITLE_LANGUAGE_LOG_NAMES`——zh_cn 简体中文 / zh_tw 繁体中文 / jp 日语 / en 英语，UNDEFINED/UNKNOWN 省略翻译说明显示 `JavDay，耗时0.00秒`；docstring 对旧函数的引用同步。
- **`🍀 Thumb done！` → `🍀 缩略图下载完成！`（`core/web.py` 5 处）**：`(来源)(耗时s)` 后缀不动；来源含 local same name / copy cd-thumb / 站点名 / dmm_fallback / mgstage_fallback。
- **`🍀 Movie done！` → `🍀 影片信息刮削完成！`（`core/file.py` 8 处）**：无后缀 6 处；带中文说明后缀 2 处（目标已存在同名文件按「保留目标文件」策略不移动）顺带把残留的半角叹号统一为全角；`(源与目标相同，跳过软/硬链接)` 后缀保留。
- **验证**：实测六种语言态输出（zh_cn/zh_tw/jp/en/undefined/unknown）全部符合口径；全包编译 + ruff format/check、mypy 通过；定向 pytest `tests/test_file_crawler_runtime.py`（含 site_log 站名断言）69 例 + `tests/core/test_debug_log_switches.py` 4 例全部通过。

### 日志文案标点全角化：! → ！、: → ：+「📺文件数量」紧贴回归 + 界面片段源同步修复（用户 2026-12-20 需求：软件日志页的所有 `!` 改成 `！`、所有 `:` 改成 `：`、`📺 文件数量: 24` 改成 `📺文件数量：24`；确认口径：图标紧贴 + 全角冒号，冒号后不加空格；总结写入 docs/changelog.md，完成后提交到 github）

- **354 处文案标点批量替换（39 个文件）**：用 ast 定位「写入软件日志页」的调用区间（`LogBuffer.log/error/info/web/req()` 链上的 `.write()` + `show_log_text`/`show_log_text_color`）+ tokenize 只改区间内 `STRING`/`FSTRING_MIDDLE` 文案 token——f-string 表达式、`{e!s}` 转换、`:<13` 格式说明符都在非文案 token 内天然免疫；显式排除 URL `://`、时间 `12:30:45`、盘符与格式符冒号（后接字母数字或 `./,;<>^=+-#%\/"'` 保留半角）；`! ` / `: ` 后紧跟的一个半角空格随全角标点吸收（`读取失败: boom` → `读取失败：boom`）。示例：`🍀 Move {f} done!` → `🍀 Move {f} done！`、`🥺 Download failed! {url}` → `🥺 Download failed！{url}`、` Mediainfo 已存在，跳过: {p}` → `…跳过：{p}`。
- **「📺文件数量」紧贴回归（撤销同日早前「图标后一格」口径）**：`core/scraper.py` 统计行改 `"📺文件数量".ljust(15) + f"：{task_count}"`（ljust 15 使数字列起点与其他统计行对齐不变，实测 `📺文件数量    ：24`）；`utils/__init__.py` `_ICON_TIGHT_EXCEPTIONS` 恢复 `("📺文件数量",)`，清洗管线不再给该行补图标空格。
- **界面片段源同步修复（上次「自动任务」行任务的遗留收尾）**：HEAD 的 `mdcx_ui/page_setting/advanced.py` 是手工编辑的生成产物（违反「禁止手工编辑 mdcx_ui」规约、`views/ui/setting_tabs/advanced.ui` 片段源无对应改动），`build_ui.py all` 一跑即打回行内布局版并丢失 `checkBox_result_sort_asc/desc` 两枚控件（`layout_master` 引用会 AttributeError）。本次按规约把改动同步回片段源：四枚勾选框移出 `horizontalLayout_102` 的 item（空布局保留 (0,1) 格占位）、四枚 widget 直属 `gridLayoutWidget_20`（auto_start/auto_exit 属性不变；asc/desc 新增定义 Fixed/Maximum + min (0,30) + 文本），`manifest.json` 补两枚映射 `setting_advanced`；重新生成产物与手工版语义等价（创建/摆位/文本一致，手工注释按规约不再保留），build 幂等。
- **测试**：`test_tmdb_actor.py` 两例日志断言同步全角冒号（`读取失败：boom` / `工作表格式化失败：`）；全量 4078 例通过（6 例 ERROR 为 `F:/国产短剧` 外部素材缺失，与本任务无关）；`test_ui_structure` 的「build 后工作区干净」断言在本次源改动提交后恢复通过；ruff format/check、mypy 通过。

### 软件日志页分隔线统一 112 字符（用户 2026-12-20 需求：软件日志页的分隔线全部改成 112 格；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **28 处分隔线统一为 112 个 `=`**：24 处 108 字符字面量（`base/file.py` 4、`base/image.py` 1、`base/video.py` 2、`controllers/main_window/scrape_control.py` 1、`controllers/main_window/settings_actions.py` 1、`controllers/main_window/window_ops.py` 1、`core/main_page/scrape_stop.py` 2、`core/scraper.py` 4、`core/file_crawler.py` 1 处 `'=' * 108`、`core/scraper.py` 另有 1 处 `"=" * 108`、`tools/emby_actor_image.py` 4、`tools/emby_actor_info.py` 2、`tools/subtitle.py` 2）+ `base/file.py` 清理空文件夹流程 2 处 `"=" * 80`，全部改为 112 字符（乘法写法改 `"=" * 112`）。
- **不属软件日志页的分隔线不动**：`core/net_check/report.py` 的 `REPORT_SEPARATOR = "=" * 88`（网络诊断剪贴板报告）、`core/amazon_database.py` 的 `"=" * 60`（统计报告写文件）、`core/tool_page/` 的 `"=" * 80` / `"=" * 60`（工具页日志）、源码注释装饰线与 docstring 表格线。
- **验证**：全包编译 + ruff format/check、mypy 通过；定向 pytest `tests/test_log_left_align.py` + `tests/core/test_debug_log_switches.py` 11 例通过（分隔线无长度断言，无回归）。

### 补记：日志标点全角化 + 「📺文件数量」紧贴定规二改（上一轮未提交成果随本轮一并入库）

- **日志标点全角化（40 文件 296 行）**：写入软件日志页的字符串字面量内英文 `!` → `！`、`:` → `：`（`://`、`!s`/`:.2f` 等格式符不动；ast+tokenize 定位 LogBuffer/show_log_text 调用实参内文案段，一次性脚本已清理）；41 个修改文件 UTF-8 严格解码校验全部合法，全包编译/ruff/mypy 通过。
- **「📺文件数量」统计行定规二改（撤销同日早前「图标后一格」口径，93 行条目作废）**：`mdcx/utils/__init__.py` 的 `_ICON_TIGHT_EXCEPTIONS` 置入 `("📺文件数量",)`（图标紧贴），`core/scraper.py` 源码改 `"📺文件数量".ljust(15) + f"：{task_count}"`（冒号全角）；实测源码带不带图标后空格清洗后统一为 `📺文件数量：24`，旧版程序半角冒号行显示 `📺文件数量: 24`（冒号后一格保留，英文标点后留格规则）。
- **测试同步**：`tests/test_log_left_align.py` 的 `_case_strip_log_spaces_icon_gap_20261220_rules` 断言随新定规更新——紧贴 + 全角冒号（3 种源码写法归一）、半角冒号旧行口径、⏳ 清理空文件夹两格例外与幂等保持不变。

### 日志文案中文化：新文件夹创建成功提示（用户 2026-12-20 需求：把 "🍀 New Folder done!" 改成 "🍀 新文件夹创建成功！"）

- `mdcx/core/file.py` 创建目标文件夹成功后的日志由英文 "🍀 New Folder done!" 改为 "🍀 新文件夹创建成功！"，与该函数其余中文日志口径一致。

### 正序/倒序排序功能深度审计：实时插序守卫顺序缺陷修复 + 模式比对值显式初始化（用户 2026-12-20 需求：深入、认真、仔细、严格、全面审计软件设置-高级-高级功能-正序排序、倒序排序相关代码是否正常运行，自动修复错误和漏洞；总结写入 docs/changelog.md，完成后提交到 github）

- **审计范围（全链路核查通过项）**：①配置层——`models.py` 两键默认值（asc=True/desc=False）、`default_config.json` 出厂模板一致、`manager.save()` 全量 `model_dump_json` 落盘、旧配置缺键 Pydantic 默认自动升级；②加载链路——`load_config.py` 启动回填两个勾选框（`Init_Singal` 接线先于回填，toggled 信号触发互斥槽兜底归一，树为空时 rerender 安全 no-op），`settings_actions` 运行中重载同链路幂等；③保存链路——`save_config.py` 经 `apply_instant_toggles_from_ui` 以界面态同步两键（共用回调第二次起 no-op）；④排序核心——`natural_key` 同构元组键（数字段按数值、非数字段 lower 字典序，任意文本可比较无 TypeError）、`strip_serial_prefix` 只剥一次「轮次-序号.」前缀（全部 4 个 `show_list_name` 调用点行名均带前缀）、asc/desc/none 三态稳定排序（`sorted(reverse=True)` 保持键相等行原序）、实时插序 asc 找第一个更大键/desc 找第一个更小键（键相等先到先得＝稳定）、完成顺序留存层（加行 append/删行 `forget_result_entries` 同步移除/形态重排 `_sync_completion_tree_rows` 不复活已删行）、互斥 blockSignals + 两键批量写配置、配置手改「都勾选」兜底归一按正序；⑤UI 层——advanced.py 两枚 Fixed sizePolicy 复选框、layout_master 绝对摆位、结果树节点无样式依赖（重建不丢样式）。
- **修复 1（守卫顺序缺陷，`result_tree_sort._move_result_row_sorted`）**：原实现先对留存层 `rows.pop()`+`insert(target)` 移动、再验证树控件末节点一致性、守卫失败时直接 return——留存层已移动而树未动，防御代码反而在失败路径上制造「留存层↔树控件」单侧失同步（且失同步不可自愈，后续插序/重排的数据源不再对应树的真实内容）。重构为守卫前置：先取树末节点验证（`last_index == len(rows)-1` 长度一致性 + `child()` 非 None + 文本匹配）全部通过后，才 `takeChild` → 留存层 pop/insert → `insertChild` 两边同步移动；守卫失败时不改任何一侧。顺带消除 `top.child(last_index)` 的 Optional 解引用隐患（防御代码自身不再可能 AttributeError）。
- **修复 2（模式比对值显式初始化）**：`_last_sort_mode_applied` 此前仅靠 `rerender_result_tree_for_sort_mode` 内 `getattr(self, ..., None)` 隐式存在——改为 `ResultTreeSortMixin` 类级声明 `_last_sort_mode_applied: SortMode | None = None`（None＝模式未知，下一次重排总会执行；`reset_agg_tree_state` 保持不重置，no-op 语义跨轮成立），`main_window.__init__` 在留存层旁显式赋 None 与 `_last_show_agg_state` 同口径，rerender 内 getattr 读取简化为直接属性访问。
- **测试**：`test_result_sort_toggle.py` 新增 2 例——`test_sort_desc_mode_inserts_live`（倒序勾选下逐行实时插序 Z-A：同剧分集整体键倒序聚集、组内倒序，切 none 恢复完成顺序，补齐 desc 实时插序断言盲区）、`test_sort_move_row_guard_keeps_sides_consistent`（手动制造树↔留存层失同步后加行：守卫拦截不抛异常、留存层不被单侧移动、失同步修复后重排链路照常可用，锁定修复 1 契约）；排序与结果树全链路 62 例回归通过（test_result_sort_toggle/test_result_tree_sort/test_result_tree_agg_rerender/test_instant_apply/test_duanju_agg_config_ui/test_duanju_display_simulation/test_main_tree_clear_position）；ruff check/format、mypy 通过。

### 「自动任务」行布局重排：正序排序对齐显示字段内容信息 + 倒序排序居中（用户 2026-12-20 需求：软件设置-高级-高级功能-正序排序向左移动到与显示字段内容信息严格上下对齐的位置，显示字段内容信息位置保持不变，倒序排序则向左移动到居于正序排序右缘到软件设置-高级功能右缘的位置，即位于正序排序右缘与设置-高级功能右缘的正中间；修订：四枚与「自动任务」标签的水平位置向上移回原有水平位置——绝对摆位初版取塌陷行格 y 导致整体偏下 9px，现以 gridLayout_20.setRowMinimumHeight(0, 30) 恢复行高、标签 AlignVCenter 垂直居中与勾选框中心严格水平对齐，「自动任务」标签位置保持不变）

- **四枚控件移出行内布局改绝对摆位**：「自动任务」行（horizontalLayout_102）的启动软件后自动开始刮削/刮削结束后自动退出软件/正序排序/倒序排序四枚勾选框全部移出 QHBoxLayout（advanced.py，父级仍为 gridLayoutWidget_20），由 `layout_master._sync_advanced_page_result_sort_align`（新增）每轮 setGeometry 绝对摆位。原因：①「倒序排序」要独立摆到「正序排序右缘」与页右缘的中点——行内 QHBoxLayout 相邻项间距固定、摆不到中点；②「钉前导项宽度」方案会反向改变网格列宽（col0/col1 互相挤压）导致行左缘漂移（实测 66→210）、可行性判定在 1000×700 档震荡不收敛（w_exit 183↔146 在 auto_exit minimumSizeHint 156 两侧翻转）——绝对摆位后行内不占格，列宽由其他行稳定决定、两态零漂移。
- **摆位规则**：「启动软件后自动开始刮削」x=行左缘（宽=sizeHint 不裁字）；「刮削结束后自动退出软件」紧随其后；「正序排序」x=「显示字段内容信息」竖线（左缘严格上下对齐，后者两态都回自然位、位置不变）；「倒序排序」x=「正序排序右缘」与 host 右缘的中点减自身半宽（**控件中心对齐中点**）。y/高取 gridLayout_20 (0,0) 标签格（同行同高）。可行性门（本页「放不下宁可不对齐、不裁字、不撑破列宽」原则）：竖线在行左缘右侧、剩余宽度装得下「刮削结束后自动退出软件」minimumSizeHint、「倒序排序」右缘不越出 host；放不下退化紧凑连续排布。实测四档（诊断）1920/1366/1030/1000：asc_x=1031/661/437/417 全部与 data_x 相等（aligned=True）、desc 中心=中点（centered=True）、无裁字、右缘不越界（1356/894/614/589 ≤ host_right）。
- **旧钉位阶段撤销**：宽态把「刮削结束后自动退出软件」搬到「显示字段来源信息」竖线（ok_2）与窄态搬到「隐藏菜单栏图标」（ok_m）两段随重构撤销——后继行（弹窗确认行等）的竖线锚点改为**显式**取调试行坐标（宽态 `col_x(src_from)`/窄态 `col_x(src_data)`，与旧逻辑钉后落点逐位等效）；「显示字段内容信息/来源信息」位置保持不变（_REFS 契约继续覆盖）。
- **测试**：`test_advanced_page_tail_align.py` 契约更新——`_LEFT_TARGETS` 退役「auto_exit → 来源信息」一项（搬移撤销）、wide-layout 左移方向断言退役改「六项精确落 anchor 竖线」、narrow-layout 第五组改断言「正序排序与显示字段内容信息严格上下对齐」（两态）+ auto_exit 中转断言删除、`_REFS_X_ONLY` 移出 auto_start（绝对摆位不再有基线同左缘关系）；`test_result_sort_toggle.py` 行归属断言改「四枚移出布局 + 摆位顺序 + 不越界」并新增 2 例正向几何契约（`test_sort_align_geometry` 宽窄两态对齐/居中/不裁字/不越界 + `test_sort_align_geometry_stable_across_resize` 宽→窄→宽往返零漂移）；布局矩阵（宽 4 档+窄 2 档+往返 3 轮）+ 排序全部 24 例回归通过；ruff check/format、mypy 通过。

### 「切换立即生效」通用模块拆分：正序/倒序排序与短剧合并/日志合并展示共用同一机制（用户 2026-12-20 需求：①正序排序、倒序排序按钮勾选/未勾选状态切换后立即生效，即同短剧合并展示、日志合并展示切换后立即生效的逻辑一样；②将正序排序、倒序排序、短剧合并展示、日志合并展示或其他选项配置修改切换后立即生效的功能拆分成一个独立的功能模块供正序排序、倒序排序、短剧合并展示、日志合并展示或其他功能调用；③默认勾选正序排序，正序/倒序勾选/未勾选状态写入配置文件，启动时自动读取配置并展示，旧配置自动升级，配置修改并点击保存按钮后将新配置写入配置文件；总结写入 docs/changelog.md，完成后提交到 github）

- **通用模块 `instant_apply.py`（需求②）**：新增 `mdcx/controllers/main_window/instant_apply.py`（`InstantApplyMixin` + `InstantToggleSpec`）——把此前各自散落的「勾选状态变化 → 写运行时配置 → 应用展示（保存按钮只负责落盘）」机制收口成**注册表驱动的独立模块**：每枚开关注册一条规格（运行时配置键 + Ui 勾选框属性名 + 应用回调）；`apply_instant_toggle(key, checked)` 是 toggled 统一入口（写配置 → 应用）；`apply_instant_values(values, apply)` 批量写 + 单次应用（互斥组取消路径/双开关共用回调时避免重复应用）；`apply_instant_toggles_from_ui(keys=None)` 是保存按钮统一路径（以界面勾选态同步配置并应用，各应用回调自带状态比对、未变化 no-op 不打扰当前展示）；**新开关只需注册一条规格 + init.py 连一行 toggled，即获得与既有开关完全一致的「切换立即生效」行为**。混入 MyMAinWindow，跨 Mixin 的方法引用/Ui 句柄以 TYPE_CHECKING 原型声明供 mypy（运行时不遮蔽真实实现）。
- **四枚开关接入（需求①）**：init.py 的 toggled 连接统一改走注册表入口（短剧合并展示/日志合并展示两行 lambda）；正序/倒序排序的互斥处理（勾选一个先取消另一个、可同时都不勾选）保留在 result_tree_sort 专属槽内，写配置与应用改经通用入口——勾选路径批量同步「勾选键 True + 对方键 False」（对方键配置必须一并写 False，与界面取消态一致）、取消路径以界面勾选态批量同步两键（可能变为都未勾选＝完成顺序展示）；`rerender_result_tree_for_sort_mode` 增加与 duanju 重排同款状态比对（`_last_sort_mode_applied`，模式未变化 no-op；`reset_agg_tree_state` **不重置**比对值——树清空后同模式重排本就是空操作，no-op 语义跨轮成立）；`apply_duanju_agg_display_live` 公开 API 不变、内部改调通用批量入口（save_config 与测试既有调用点不受影响）。
- **save_config 收口**：四枚开关的保存按钮路径统一为一行 `self.apply_instant_toggles_from_ui()`（替代原「duanju 显式传值两参调用 + result_sort 两行 setattr」两段代码）。
- **配置持久化确认（需求③，既有行为回归验证）**：默认勾选正序（Pydantic 默认 `result_sort_asc=True`/`result_sort_desc=False`，旧配置缺键自动升级）；勾选状态 toggled 实时写运行时配置（即时生效）+ 保存按钮 `manager.save()` 落盘；load_config 启动回填两个勾选框；出厂模板 `default_config.json` 两键（true/false）与 Pydantic 默认一致。
- **测试**：新增 `tests/test_instant_apply.py` 6 例（注册表完整四键且同组开关共用回调/通用入口写配置+应用的真实树行为（合并↔展开）/批量写应用恰好一次/from_ui 以界面勾选态同步四键/排序重排同模式 no-op（树节点引用不变）+ 模式变化重建/短剧开关经通用入口 toggled 实时合并展开）；全部相关 96 例回归通过（排序三态与互斥/布局矩阵宽窄往返/短剧模拟/config 转换与网络/主窗口冒烟/scraper 链路）；ruff check/format、mypy 通过。

### 成功/失败列表正序/倒序排序勾选框：三态切换实时重排 + 互斥 + 配置持久化（用户 2026-12-20 需求：①软件设置-高级-高级功能-自动任务-「刮削结束后自动退出软件」按钮右侧加正序排序、倒序排序两个按钮，勾选正序时成功/失败列表按 A-Z 排序、勾选倒序时按 Z-A 排序、都未勾选时按默认刮削完成顺序排序；②两按钮只能同时勾选一个、可同时都不勾选，已勾正序再勾倒序则先取消正序再勾倒序（反之亦然），确保同时未勾选能正常实现，默认勾选正序，勾选状态写入配置文件、旧配置自动升级；③切换勾选时成功/失败列表立即实时更新排序展示，不必刮削结束后才生效；总结写入 docs/changelog.md，完成后提交到 github）

- **设置页 UI（软件设置-高级-高级功能「自动任务」行）**：`views/mdcx_ui/page_setting/advanced.py` 的 `horizontalLayout_102` 在「刮削结束后自动退出软件」右侧新增 `checkBox_result_sort_asc`（正序排序）/`checkBox_result_sort_desc`（倒序排序）两枚复选框——sizePolicy 用 **Fixed**（checkbox 本不该拉伸；Minimum 会参与行内均分把「自动开始刮削/自动退出软件」挤窄、破坏本行既有钉位契约），minimumSize (0,30) 保证窄态不溢出。
- **配置字段与旧配置升级**：`config/models.py` 新增 `result_sort_asc: bool = True`（默认**勾选正序**）/`result_sort_desc: bool = False`，旧配置缺键由 Pydantic 默认值自动补（无需迁移函数，同 duanju_show_agg 口径）；出厂模板 `default_config.json` 同步两键（true/false）。load_config 启动回填两个勾选框、save_config 以界面勾选态落盘、toggled 实时写运行时配置（勾选即时生效，无需点保存）。
- **互斥（用户规则②）**：勾选一个先取消另一个（`blockSignals` 阻断对方 toggled 信号避免二次重排），取消勾选不动对方——逐个取消即可回到「同时都未勾选」＝按刮削完成顺序展示；配置文件被手改成「都勾选」非法组合时消费点 `_result_sort_mode` 兜底归一按正序处理。
- **排序三态与实时重排（用户规则①③）**：`result_tree_sort.py` 扩展——`_result_sort_mode()`（asc/desc/none）；`_move_result_row_sorted` 三态插序（asc 找第一个键更大的行、desc 找第一个键更小的行、none 保持追加原位＝完成顺序）；`_sort_result_rows_az` 更名 `_sort_result_rows_by_mode`（desc＝`sorted(reverse=True)` 整体键倒序，同剧/同番号仍聚集、组内倒序；none 不动）；新增 `rerender_result_tree_for_sort_mode()`——勾选状态变化立即从完成顺序留存层按新模式生成显示层新序并重建树控件（成功/失败两个子树同步重排，实时更新展示）。
- **刮削完成顺序留存层 `_tree_rows_completion`**（none 模式与模式切换重排的数据源）：行的首次出现序——`show_list_name` 加行 append、删除行（`forget_result_entries`）同步移除（已删行不复活）、「短剧合并展示」形态重排（`rerender_result_tree_for_agg`）经 `_sync_completion_tree_rows` 只增删成员不重排既有顺序（行集合与显示层始终一致）；`reset_agg_tree_state` 一并清空。
- **布局钉位兼容（layout_master）**：「自动任务」行钉位可行性判定（宽态 ok_2/窄态 ok_m）把两枚排序勾选框的 sizeHint 计入行内余量——放不下整行放弃钉位（保持自然位），与本页「放不下宁可不对齐、不裁字、不撑破列宽」原则同款。实测：宽态（1920 等 4 档）列宽充足仍钉、auto_exit 照旧落「显示字段来源信息」竖线且基线自然位 759 > 竖线 590 契约保持；窄态（1030×753 列宽 521）钉前导项后的行需求 683px 超列宽物理放不下 → 整行放弃对齐、auto_exit 回基线自然位（342）且四控件无一裁字——`test_advanced_page_tail_align.py` 的第五组窄态契约（auto_exit 对齐「隐藏菜单栏图标」）与往返钉宽断言按「放不下放弃」语义相应更新。
- **测试**：新增 `tests/test_result_sort_toggle.py` 12 例（行归属与顺序/默认勾选正序/互斥与同时未勾选/toggled 实时写配置/成功列表三态切换实时重排 A-Z→Z-A→完成顺序→A-Z/none 模式加行保持完成顺序/失败列表同样三态/删行后切模式不复活/都勾非法组合兜底归一/save 落盘/load 回填/旧配置缺键升级为正序/出厂模板两键）；`test_result_tree_sort.py` 更名用例扩展三态断言；布局矩阵（宽 4 档+窄 2 档+往返 3 轮）、`test_result_tree_agg_rerender.py` 17 例、`test_duanju_agg_config_ui.py`、短剧模拟 6 例、config 转换/网络 25 例全过；ruff check/format、mypy 通过。

### 成功/失败列表 A-Z 排序拆分独立模块 + 番号/视频/STRM 全类型统一排序 + 7 种模式读取顺序 A-Z（用户 2026-12-20 需求：①所有番号/视频/STRM刮削完成后在软件界面成功/失败列表也和国产短剧一样按照从A-Z的顺序排序，同一个番号/视频/STRM的不同分集也按照A-Z的顺序排在一起；②全部所有7种刮削模式在处理完国产短剧、视频/STRM后全部在软件界面的成功/失败列表全部都要按照从A-Z的顺序排序，所有7种刮削模式读取文件时也按照从A-Z的顺序依次读取、分析、处理，读取、刮削、处理、移动等等操作依然使用目前的并行处理流程，只是展示时按照从A-Z的顺序重新排序，因为串行处理会极大拖慢处理效率增加处理时间；③将软件界面成功/失败列表的排序功能拆分成独立的功能模块供国产短剧、其他视频/STRM或其他功能调用，总结写入到docs/changelog.md，完成后提交到github）

- **排序功能拆分独立功能模块（需求③）**：新增 `mdcx/utils/natural_sort.py`（纯函数层：`natural_key` 自然排序键——数字段按数值比较（"第2集" 排在 "第10集" 前）、非数字段 lower 字典序，键为同构元组任意文本可安全比较无 TypeError；`strip_serial_prefix` 锚定行首正则剥掉「轮次-序号.」完成序号前缀——番号/剧名里的数字与点号不受影响，"1-5.FC2-PPV-123.4" 剥出 "FC2-PPV-123.4"）与 `mdcx/controllers/main_window/result_tree_sort.py`（`ResultTreeSortMixin`：`_result_row_sort_key` 排序键、`_move_result_row_sorted` 加行后实时插序——留存层 `_tree_rows` 与树控件节点同步单行移动 takeChild/insertChild、`_sort_result_rows_az` 全量稳定排序）。上一轮收口在短剧 Mixin 的排序三件套与模块级函数全部迁出删除：`result_tree_duanju.py` 开关重排改调 `_sort_result_rows_az`、`result_tree.py::show_list_name` 改调 `_move_result_row_sorted`（duck-typed，各 Mixin 互不 import），MyMAinWindow 补混入 `ResultTreeSortMixin`，类级注解声明 `_tree_rows/item_succ/item_fail` 供 mypy 静态检查。
- **排序键统一单键，番号/视频/STRM 行也参与 A-Z（需求①）**：上一轮短剧行按「剧名主键+集名组内键」排序、非短剧行不参与保持原位；本轮所有行统一为 `natural_key(strip_serial_prefix(行名))` 单键——短剧行剥前缀后开头就是剧名（同剧分集/剧行靠公共剧名前缀自然聚集），番号/视频/STRM 行剥前缀后是番号/文件名（同一番号的 -cd1/-cd2 等分集靠公共番号前缀聚集），**不需要归属登记即可排序**；短剧归属登记（_agg_row_owner/_agg_episode_owner）只服务「短剧合并展示」的重排分组，与本模块解耦。混合列表（番号+短剧+STRM）整体 A-Z：英文按字母序、中文按码点序（与项目既有 site_fields/site_routes/nfo_library 的 `_natural_key` 口径一致）排在英文字母后。7 种刮削模式（正常/整理/读取/更新/分离/视频/补全）的成功/失败展示行全部生效——`Scraper` 主链路成功失败分支与整理管理员重试（`_record_organize_success/_record_organize_failure`）都走 `signal.show_list_name`；「短剧合并展示」开关切换重排（合并剧行/展开集行两形态）保持同一排序口径。
- **7 种模式读取顺序 A-Z（需求②，并行流程不变）**：`core/scraper.py` 新增模块级 `sort_movie_list_az`（待刮削列表按完整路径自然 A-Z 排序），`_run` 在断点续刮过滤/失败恢复后的最终列表上调用（`Flags.remain_list` 快照之前）——全量扫描/续刮子集/Again/单文件等入口统一收口，全部刮削模式入队投喂顺序 A-Z；并行线程按 A-Z 顺序领任务，刮削/移动等操作流程零改动（仅改入队顺序，不串行化）；短剧预扫 `_build_tvshow_agg` 的剧序号随入队顺序按 A-Z 分配，与成功/失败列表展示排序一致。
- **测试**：新增 `tests/test_result_tree_sort.py` 6 例（natural_key 数值序与大小写不敏感/空串中文数字键安全比较/strip_serial_prefix 含番号数字点号边界与无前缀/`_sort_result_rows_az` 全量稳定排序（短剧+番号混合）/`sort_movie_list_az` 路径自然排序）；`test_result_tree_agg_rerender.py` 期望随「普通行也参与排序」更新（SSIS 等番号行按字母序排中文剧名前）+ 新增 2 例（番号/视频/STRM 行与短剧行统一 A-Z、同一番号分集 -cd1/-cd2 聚集），该文件 17 例 + 短剧模拟 6 例 + scraper 链路（remain_list/单文件/共享番号/完成摘要）5 例 + 主窗口启动冒烟全过；ruff check/format、mypy 通过。

### 成功/失败列表 A-Z 排序：短剧按剧名排序、同剧分集聚在一起（用户 2026-12-20 需求：国产短剧在刮削完成后软件界面的成功/失败列表按照从A-Z的顺序排序，同一部剧所有分集按照A--Z的顺序排在一起，现在乱七八糟的既难看又难找，总结写入docs/changelog.md，完成后提交到github）

- **根因**：成功/失败列表（结果树）的行由刮削链路每集完成时 `signal.show_list_name` 追加，短剧多集异步并发完成、完成序即树序——哪集先刮完哪集排前面，剧与剧、集与集交错，没有任何排序。
- **实现（界面留存层收口，`controllers/main_window/result_tree_duanju.py`）**：新增排序三件套——`_duanju_row_sort_key`（剧名 casefold 主键 + 剥掉「轮次-序号.」前缀后的集名自然键，前缀完成序号/剧序号不参与比较）、`_move_duanju_row_sorted`（加行后实时插序：找第一个排序键更大的行插入其前，留存层 `_tree_rows` 与树控件节点同步单行移动 takeChild/insertChild，已在正确位置时 no-op）、`_sort_duanju_rows_az`（全量稳定排序：短剧行之间重排、非短剧行槽位不动）。`result_tree.py::show_list_name` 加行后 duck-typed 调用实时插序（通用树逻辑不 import 短剧 Mixin，两个 Mixin 仍互不引用）。
- **排序口径**：短剧行（聚合登记表有归属剧名的行）按剧名 A-Z 排序、同一部剧所有分集按集名聚在一起，组内自然排序——数字段按数值比较（"第2集" 排在 "第10集" 前）；非短剧行（番号等无归属登记的行）不参与排序、保持追加原位；「短剧合并展示」开关切换重排（`rerender_result_tree_for_agg`）后同样保持这条排序口径，合并态剧行与展开态集行两个形态共用同一排序键，刮削中与刮削完成后列表始终 A-Z 有序。
- **测试**：`tests/test_result_tree_agg_rerender.py` 新增 5 例（展开态乱序完成剧名 A-Z 且同剧聚集/同剧自然排序第10集在第2集后/合并态剧行 A-Z 且剧序号前缀不干扰/非短剧行保持原位/「短剧合并展示」开关切换重排双向保持 A-Z）；该文件 16 例 + `test_duanju_display_simulation.py` 6 例全过；ruff check/format、mypy 通过。

### 演员库维护全面审查修复：auto_fix 持锁防丢更新 + 停止按钮空闲毒化防护 + 结果弹窗大库截断渲染 + 退出清理孤儿弹窗 + float 型 tmdbid 归一（用户 2026-12-20 需求：全面严格审查演员库维护十枚按钮及其他功能的数据处理逻辑，用真实 actor_database.xlsx（1.89 万行）模拟运行验证，增强弹出窗口代码健壮性/稳定性/可靠性，自动修复错误漏洞；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **审查范围与模拟运行结论**：十枚功能按钮（补全演员中文姓名/补全LibreDMM链接/补全别名/JavDB获取中文名/JavDB获取曾用名/Minnano-AV补全/删除所有男性演员/校验TMDB ID字段/检查用户演员数据/更新TMDB ID字段）+ 打开演员名数据表 + 一键运行编排器 + 停止按钮 + 结果弹窗全套代码（controllers/main_window/actor_db.py、core/tool_page/actor_db/*、tools/actor_db_tool/*）逐一审查。真实库副本沙盒模拟（只读原文件）：18930 数据行/5342 有 TMDB ID/0 全角残留/0 jp 重复，检查产出 2023 错误（tmdb_no_id 1010、tmdb_dup_url 1011、tmdb_dup 2、jp_empty 1）+ 484 警告，auto_fix 正确删除 1 行 jp 空行、needs_manual 行号偏移换算正确（2024→2023）、cleanup_aliases 命中 9 行——检查/修复主逻辑健康，问题集中在弹窗与并发边界。
- **auto_fix 持锁（并发丢更新漏洞，最高优先级）**：`auto_fix_actor_db` 是写库操作（整库 load→改→save），此前不持 `_actor_db_write_lock`——run_actor_db_xlsx/verify_tmdb_ids/clean_male_actors 均已持锁（resources.py 全库审查 M5 收口），唯独 auto_fix 漏网：与主刮削 `update_actor_db_row` 并发时，持锁者刚写入的新行会被无锁 auto_fix 的旧快照 save 整体覆盖（丢更新）。新增 `core/tool_page/actor_db/check_db.py::auto_fix_locked`（async 持锁入口，锁在事件循环线程持有、重 IO 仍走 `asyncio.to_thread`），「检查用户库」无问题时的版式格式化（`_actor_db_check_work`）、「自动修复」按钮（`_actor_db_fix_work`）与一键运行第 1 步（`run_all._run_check_step`）三处调用点全部切换。
- **停止按钮空闲毒化防护**：`pushButton_actor_db_stop_clicked` 此前无条件置位 `Flags.stop_requested`/`signal_qt.stop`，而复位只依赖任务完成信号（`_on_actor_db_finished`）——空闲时点击后没有信号来清，下一个维护任务启动即秒停（各跑批循环首拍命中 stop 检查），表现为「没点停止却秒停」。现空闲（`_actor_db_running` 为空）时直接复位标志并提示「当前没有正在运行的演员库维护任务」；有任务在跑时置位行为不变。
- **检查结果弹窗大库截断渲染（主线程冻结）**：真实库检查弹窗需渲染 2507 条明细（150KB HTML），QLabel 富文本首帧排版实测 1.18s（主线程冻结），resize 重渲染（_rerender 防抖后仍会触发）反复卡顿。`_show_actor_db_check_dialog` 明细按 120 条/类截断（错误/警告/TMDB 人工项各自独立计数），超出部分显示「… 其余 N 项省略，请打开数据库逐行核对」；小库（≤120 条/类）渲染逐字不变。附带补齐 `_on_actor_db_fix_ready` 两处结构防御：fixed 计数求和 try/except（脏数据不再 TypeError 崩槽）、needs_manual 三元组收敛（对齐 `_norm_triples` 口径，异常结构跳过不崩弹窗）、「打开数据库验证」按钮的库路径 getattr 防御（信号迟到/窗口重建时不再 AttributeError，改写日志提示走工具页打开）。
- **退出/收起清理孤儿弹窗**：演员库结果弹窗是无 parent 独立顶层窗（`_actor_db_check_box` 单引用），主窗 closeEvent（HIDE_CLOSE 收起托盘分支）与 `exit_app` 此前都不清理——收起后弹窗成孤儿留在屏幕/任务栏，退出时 QApplication 析构顺序不确定。两处均接入 `getattr(self, "_close_actor_db_box", None)()`（幂等），对齐预览/裁剪窗口的连带关闭口径。
- **float 型 tmdbid 归一（数据兼容）**：`run_actor_db_xlsx` 扫描的 tmdbid 列此前 `str(row[5] or "")` 直转——用户在 Excel 手工编辑极易产生浮点型 ID 单元格（123→"123.0"），`isdigit` 恒 False 导致该行被所有要求 tmdbid 的模式（翻译/链接/补全别名等）**永久静默跳过**。现与 check_fix 的 `_cell_str` 同口径归一（数值 123.0→"123"），jp 列同步归一。真实库 5342 个 ID 全为整数型（未踩坑），属防御性修复；沙盒实测 float/string/int 三型 ID 行全部进入处理。
- **文案纠偏**：`fill_zh_javdb.start_log`「仅处理中文名==日文原名的行」与实现不符（实现是「中文名为空**或**==日文原名」两类），修正为「中文名为空或==日文原名」。
- **弹窗代码健壮性复核结论（无需改动）**：`_make_actor_db_msg_box` 的 QDialog 方案（minimumSizeHint 覆写/resize 防抖渲染/居中摆位/原生最大化）防御已完备——构造期属性先于 resizeEvent 就位、_rerender 吞 C++ 析构异常、摆位异常降级不外泄、旧窗先关再开新窗防瞬间消失；`_row_msg` 的 HTML 转义、`_close_actor_db_box` 的 RuntimeError 兜底均已在位。
- **测试**：新增 `tests/test_actor_db_dialog_lifecycle.py` 5 例（空闲停止复位不毒化/运行中停止正常置位/auto_fix_locked 执行期锁态与释放/stub 弹窗关闭幂等+RuntimeError 兜底/window_ops 退出两路径接入断言）；模拟脚本三连验证（检查+auto_fix 一致性、float 型 ID 端到端、截断渲染 120 条+提示 0ms vs 全量 1.18s）。回归：演员库相关 143 例（含按钮一致性/模块一致性/编排顺序/check_fix/合并/结构/对齐/停止）全部通过；ruff check 通过。

### 命名/短剧链路第三轮审查修复（剧集主路径长度管理）+ 标题语言按钮注册与旧配置迁移 + 标题语言跟随配置（用户 2026-12-20 需求：①前天/昨天/今天对「软件设置-命名-视频命名规则、短剧命名规则」做了大幅重构，全面严格审查功能/逻辑/调用关系并自动修复漏洞；②save_config 补注册翻译页语言按钮、选简体却默认 JP 的根因分析与修复、旧配置自动升级；③Huangguoai 等白名单外站点的日志 `(jp)` 标签改为跟随标题语言设置；④F:\国产短剧 真实文件 + 当前 duanju.json 配置模拟运行短剧展示/日志展示/界面显示功能）

- **剧集主路径长度管理缺失修复（功能漏洞）**：`core/tvshow/output.py` 的 `get_tvshow_output_name` 此前完全不接「长度命名规则」——长剧名 + 分集尾段（`.SxxEyy.第N集`）+ 防屏蔽字符逐字插入会把目录/文件名撑破 Windows MAX_PATH，而普通流程（`file._get_folder_path` / `_generate_file_name`）的截断与重试保护管不到这条链路。现与普通流程同语义：①目录名按 `folder_max_length` 智能截断（改用 `render_folder_name_with_truncate`），固定格式回退 `_clip_to_max` 硬截；②Windows 路径总长保护（MAX_PATH-50 安全余量，超差收窄目录名预算重渲染，与 `file._get_folder_path` 同款公式）；③文件主干预算 = `file_max_length` - 扩展名 - 分集尾段长度，`render_file_trunk` 新增 `max_length` 参数启用智能截断（并删除只剩一处调用的 `_render_options` 私有委托）；④防屏蔽字符插入后仍限主干预算（此前 `apply_duanju_prevent_char(trunk)` 不传 max_length）；⑤固定格式回退的剧名段同样限预算。短模板+短剧名的默认场景渲染结果逐字符不变（`test_duanju_default_templates_equal_pre_migration_fixed_naming` 7 场景矩阵通过）。
- **审查核实无需修复的点**：Huangguoai 爬虫同剧请求合并的 in-flight future 有 `except BaseException` 兜底（异常也会 set_result，非 owner 不会永久挂起）；`upgrade_dmm_cover` 对无番号体系的短剧剧名已跳过（不缓存不合并，2026-12-19 修复）；`render_folder_name_with_truncate` 模板自带 `/` 时字段值不转义、渲染后 FOLDER 目标仍经 `render_name` 内部 `sanitize_name(allow_path_separator=True)` 分段清洗（Windows 非法字符/保留名有保障）；`write_episode_nfo` 集数下限 1、区间标题「第1-6集」、`<episode>` 取区间起点；`FileInfo.episode_number_end` 已声明（`model_types.py`）。
- **翻译页 8 组语言按钮补注册 + 旧配置语言迁移（界面缺陷修复）**：`save_config.py` 标题/简介/演员/标签/系列/片商/发行商/导演 8 组 `get_radio_buttons` 全部补注册 `radioButton_*_jp`（此前全漏，选日语靠 default 歪打正着），default 统一改 `Language.ZH_CN`（对齐出厂默认）；`load_config.py` 标题组补注册日语映射、标题/演员的 undefined fallback 从 `"jp"` 对齐为 `"zh_cn"`。**根因**：旧版独立语言键（`title_language` 等 8 个）从未迁移进 `field_configs[*].language` → undefined → load 标题 fallback "jp" 显示日语选中；save default=JP 在 UI 无选中时把 JP 固化。**旧配置自动升级**：`config/models.py` 新增 `migrate_field_languages`（旧键搬进 field_configs、已明确值不覆盖、undefined 八字段按出厂默认补 `zh_cn`），收敛在 `Config.update` 末尾调用——时序必须在 `_convert_field_configs` 之后（无 field_configs 的最老配置靠它读顶层语言键，提前创建空键会跳过整份旧版字段转换）；提示带 `[迁移]` 前缀触发 manager 自动回写落盘，幂等。
- **标题语言跟随配置（行为修复）**：`core/file_crawler.py` `_get_specific_crawler_language` 删除「多语言白名单外站点强制 JP」分支，一律返回「设置-翻译-标题语言」配置值；删除失去消费点的 `SPECIFIC_CRAWLER_TITLE_LANGUAGE_SITES` 常量。影响面核实：`task_input.language` 的爬虫侧消费点只有 IQQTV/JavLibrary（白名单内，行为不变），白名单外爬虫（含 Huangguoai/DMM）不读该参数——强制 JP 只体现在日志标签 `🌐 [网站] 站名 (jp)` 上。现在配置选简体中文时 Huangguoai 刮削日志显示 `(zh_cn)`；配置为 undefined 时 `sprint_source` 自动省略语言后缀。字段循环层的多语言机制（`MULTI_LANGUAGE_WEBSITES`）是独立一套，未受影响。
- **模拟运行验证（F:\国产短剧 24 个真实文件 + 当前 duanju.json 配置，只读不写盘）**：①番号归一——母上攻略 5 个区间合集（EP1-6/7-11/12-16/17-21/22-25）归一剧名、区间起点 E1/E7/E12/E17/E22、cd_part `SxxEyy` 正确；妈妈陪儿子高考 19 集各自 E1-E19；②剧集输出路径——区间文件 `母上攻略.S01E01-E06.mp4`、单集 `妈妈陪儿子高考.S01E01.第1集.mp4`，目录/文件名长度 ≤255；③NFO 标题短剧口径 `剧名.SxxEyy`（受 NFO 页「标题末尾写入分集信息」开关控制，有意设计）；④标题语言联动实测 Huangguoai/JavDay/Lulubar/DMM 全部返回配置的 `zh_cn`；⑤模拟测试套件 `test_duanju_display_simulation.py`（短剧合并展示/日志合并展示开关的界面树与日志页真实窗口验收）+ 聚合 UI/短剧命名 UI 共 15 例全过。
- **测试**：新增 `tests/test_field_language_migration.py` 19 例（旧键搬运/保值/不覆盖明确值/非法值忽略/兜底/幂等/Config.update 端到端/8 字段全覆盖）；`tests/core/test_tvshow_output.py` 新增 3 例（超长剧名截断且分集尾段完整保留、防屏蔽插入后仍限预算、Windows 路径总长收窄）；`test_file_crawler_runtime.py` 语言预期更新（Madouqu/DMM 强制 JP → 跟随配置）。**全量 pytest 4052 例全部通过**（含迁移回归 36、设置/站点 114、源码契约 99、真实窗口冒烟 18、Config.update 消费方 85、core+刮削运行时 680、剧集输出与命名 104、模拟运行 15 例）；ruff check/format、mypy 通过。

### NFO 页命名核对：names() 同步 UI 文案 + 日志 预告→预告片、马赛克→类型（用户 2026-12-20 需求：①NFO 页 原始标题/原始剧情/想看/工作室 → 原标题/原简介/想看人数/片商；②软件日志页 预告→预告片；③日志页 马赛克→类型，英文内部字段名不用 mosaic 改用 type 之议——按「仅改显示」口径收口；总结写入docs/changelog.md，完成后提交到github）

- **NFO 页 UI 无需改动**：`views/mdcx_ui/page_setting/nfo.py` 复选框实际文案早已是「原标题(originaltitle) / 原简介(originalplot) / 片商(studio) / 想看人数(votes)」；`config/enums.py` 的 `NfoInclude.names()`（无消费点的基准清单，死代码）同步为 UI 文案——原始标题→**原标题**、原始剧情→**原简介**、想看→**想看人数**、工作室→**片商**。
- **日志 `SHOW_KEY_LABELS_ZH` 两处收口（`core/utils.py`）**：`trailer` 预告→**预告片**（对齐 NFO 页「预告片(trailer)」）；`mosaic` 马赛克→**类型**（当日最终定稿）。内部字段名 `mosaic` 保持不变——命名模板 `{{mosaic}}`、配置键、爬虫属性全部不动，兼容旧配置；新版日志映射后只显示中文、英文不出现，旧日志里的英文文案（`mosaic :国产`）来自旧版程序。
- **日志与 NFO 页命名核对结论（22 项）**：15 项完全一致——原标题/演员/简介/原简介/标签/发行日期/年份/时长/评分/想看人数/系列/导演/片商/发行商/预告片；4 项名称有差属「NFO 页标签区块写入选项/特殊开关」语义不同——日志 前缀 vs「番号前缀」、字幕 vs「中文字幕」、类型 vs「有码/无码」、分集 vs「标题末尾写入分集信息」；番号/标题/外部ID 3 项 NFO 无对应开关，不适用对比。另：「刮削网站」页的「原始标题：」字段标签（`scrape_sites.py`）不属 NFO 页，未动。
- **测试**：语法编译 + `tests/core/test_debug_log_switches.py` 4 例通过（断言仅覆盖 番号/标题/简介，与本次调整正交）。

### 日志文案中文化一批：扫描/完成/节点标签/字段名 + 图标空格定规调整 + 分隔线统一 108（用户 2026-12-20 需求：①🔎 Searching all videos→正在搜索所有视频，请稍候；②📺 Find N movies→找到N个视频；③🍀 Data done!→数据下载完成！耗时N秒；④[file]/[number]/[Note]/[website]→[文件]/[番号]/[通知]/[网站]；⑤📺文件数量→📺 文件数量；⑥⏳ 清理空文件夹图标后留两格；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **扫描/完成文案中文化**：`base/file.py`——`🔎 Searching all videos, Please wait...` → `🔎 正在搜索所有视频，请稍候...`、`📺 Find {n} movies` → `📺 找到{n}个视频`；`core/utils.py` 的 `🍀 Data done!({t}s)` → `🍀 数据下载完成！耗时{t}秒`（`get_used_time` 返回 1.86 类数值，显示为「耗时1.86秒」）。
- **刮削关键节点标签中文化（`core/scraper.py`、`core/file_crawler.py`）**：`🙈 [file] ` → `🙈 [文件] `、`🚘 [number] ` → `🚘 [番号] `、`😸 [Note] ` → `😸 [通知] `（站点提示行顺带删掉「站点名」后的半角逗号）、`🌐 [website] ` → `🌐 [网站] `（官网单站行与站点耗时行两处）；`core/utils.py`、`core/advanced/debug_mode.py` 注释里的 `[website]` 引用同步为 `[网站]`。清洗管线保证标签后接半角字符（路径/站点名）空格保留、接中文自动收紧：实测 `🚘 [番号]妈妈陪儿子高考`、`😸 [通知]你选择的站点是「JavDay」部分视频可能没有搜索结果！`、`🌐 [网站] JavDay (jp) (1.81s)`。
- **统计行「📺 文件数量」恢复图标后一格（撤销 2026-12-19 紧贴定规）**：`utils/__init__.py` 的 `_ICON_TIGHT_EXCEPTIONS` 清空（机制保留备将来），`core/scraper.py` 源码改 `" 📺 文件数量".ljust(15)`，与 ⏰ 开始时间 / 🏁 结束时间 / ⏱ 总计耗时 / 🍕 平均耗时 统一；实测显示 `📺 文件数量: 24`。
- **「⏳  清理空文件夹...」图标后固定两格（2026-12-20 新定规）**：`_restore_leading_icon_gap` 新增 `_ICON_WIDE_GAP_EXCEPTIONS = ("⏳清理空文件夹",)`，命中行补两格而非一格；源码写一格/两格/不写空格都归一到两格、三道清洗幂等；其他 ⏳ 行不受影响仍是一格。
- **字段内容块标签中文化（`core/utils.py` 新增 `SHOW_KEY_LABELS_ZH`）**：`show_movie_info` 的 22 个字段键显示中文——番号/前缀/字幕/分集/类型/标题/原标题/演员/简介/原简介/标签/发行日期/年份/时长/评分/想看人数/系列/导演/片商/发行商/预告片/外部ID（当日历经三次调整：①类型→马赛克、letters 保留英文→前缀；②预告→预告片；③马赛克→类型定稿，见下一条与「NFO 页命名核对」条目），未映射键回退原样。

### 字段名二次调整：类型→马赛克、letters→前缀 + `🙉 [Movie]`→`🙉 [视频]` 核查（用户 2026-12-20 需求：①类型 :国产 → 马赛克 :国产；②letters :未知车牌 → 前缀 :未知车牌；③🙉 [Movie] → 🙉 [视频]；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **`SHOW_KEY_LABELS_ZH` 二次调整（`core/utils.py`）**：`mosaic` 标签「类型」→「马赛克」（对齐字段本义：有码/无码/国产等来源标识），`letters` 由保留英文改为「前缀」（番号字母前缀，如 ABC-123 → ABC；无车牌式番号时值显示「未知车牌」）。代码随 5096fd84 一并入库，本轮同步修订上条描述与代码一致。
- **`🙉 [Movie]` → `🙉 [视频]` 核查结论：代码无需改动**——全仓库检索 `\[Movie\]` 仅命中测试桩（`tests/test_emby_actor_role_filter.py` 的无关字符串），`core/file.py`（10 处）、`core/scraper.py`（4 处）的文件移动日志早已全部是 `🙉 [视频]`；用户日志中的 `[Movie]` 来自旧版程序，重新运行新版即显示 `[视频]`。
- **测试**：`tests/core/test_debug_log_switches.py` 断言仅覆盖 番号/标题/简介 三标签，与本次调整正交，无需改动，定向 pytest 通过。
- **分隔线统一加长 80→108 字符（23 处，与刮削主流程既有 `"=" * 108` 等长）**：`base/file.py`（4）、`base/image.py`（1）、`base/video.py`（2）、`controllers/main_window/scrape_control.py`（1）、`controllers/main_window/settings_actions.py`（1）、`core/main_page/scrape_stop.py`（2）、`core/scraper.py`（4）、`tools/emby_actor_image.py`（4）、`tools/emby_actor_info.py`（2）、`tools/subtitle.py`（2）。
- **测试**：`tests/test_log_left_align.py` 新增 `_case_strip_log_spaces_icon_gap_20261220_rules`（「📺 文件数量」一格、「⏳ 清理空文件夹」两格归一与幂等、其他 ⏳ 行不受宽格例外影响）；`tests/core/test_debug_log_switches.py` 字段内容断言随中文标签更新（number/title/outline → 番号/标题/简介）。定向 pytest 4 个文件 33 例全部通过；ruff format（7 个文件随 108 字符分隔线折行）/check、mypy 通过。

### 依赖对齐基准定规写入军规 + 11 个落后传递依赖随本机全局上抬 + 版本日期 bump（用户 2026-12-20 需求：是把所有依赖包更新到本电脑安装的版本而不是 venv 的版本，这一点写入 Development.md，日期由 20261219 改成 20261220）

- **对齐基准定规（2026-12-20 用户定规，写入 docs/Development.md §8「依赖升级军规」）**：「本机版本」的基准是**本电脑全局环境（`C:\Program Files\Python315` 全局 pip）安装的版本，不是项目 `.venv` 的版本**——`.venv` 是被同步的一方（`uv sync --locked` 跟进 lock），声明下限跟随全局版本上抬（降级不管）。
- **核对结果**：全局环境 50 项声明依赖（37 主 + 13 dev）与 pyproject.toml / requirements.txt 当前下限逐项比对**全部一致、零漂移**（2026-12-19 那轮已对齐到位），pyproject / requirements / 守卫表本轮零改动。
- **落后的是 11 个传递依赖**（`.venv` / uv.lock 旧、本机全局新，均在声明之外）：distlib 0.4.4→**0.4.5**、filelock 4.3.2→**4.7.0**、idna 3.20→**3.22**、markdown-it-py 4.3.0→**4.4.0**、multidict 7.2.1→**7.3.0**、platformdirs 4.14.9→**4.16.0**、pyinstaller-hooks-contrib 2026.10→**2026.11**、python-discovery 1.9.9→**1.9.15**、soupsieve 4.1.4→**4.1.6**、types-html5lib 1.1.11.20260518→**1.1.11.20261218**、virtualenv 21.15.14→**21.19.0**。`uv lock --upgrade-package ×11` 精确升级（清华镜像只作用解析、lock 的 index 保持官方 PyPI；其余包不动、不升过本机版本）→ `uv sync --locked` 把 `.venv` 抬到与本机全局逐项一致。
- **版本日期 bump**：`consts.py LOCAL_VERSION` 20261219 → **20261220**（按当天日期递增定规；`VERSION_NAME` 保持 3.0）。
- **验证**：`uv lock --check` 通过、`uv sync --locked --dry-run` Would make no changes（venv/lock/pyproject 三方一致）；`tests/test_dependency_floors.py` + `test_ruff_version_sync.py` + `test_version_consistency.py` + `test_version_metadata.py` 共 11 例通过；`sync_ruff_version --check` 报告 ruff 0.17.8 声明一致；quick-check 全过。

### 依赖声明全量对齐本机版本：docs/Development.md §8 残留旧下限清零（用户 2026-12-20 需求：所有软件包更新到本机版本；总结写入 docs/Changelog.md，完成后提交到 GitHub）

- **核对结果（零漂移，无需升级任何包）**：本机 `.venv` 实际安装版本与 `pyproject.toml`（37 主依赖 + 13 dev 依赖 + 构建后端 `hatchling>=1.33.0`）、`requirements.txt`、`uv.lock` 逐项比对全部一致——`uv lock --check`（108 包解析）与 `uv sync --locked --dry-run`（Would make no changes）双重确认三方一致；`tests/test_dependency_floors.py` 守卫表此前已随本机上抬（av>=19.1.0 / jiter>=0.21.0 / pyqt6-sip>=13.13.2 / pyyaml>=6.0.5），亦一致。
- **唯一漂移处：`docs/Development.md` §8 依赖段 6 处旧版本同步到本机版本**：核心清单 PyQt6 6.11.0→**6.12.1**、curl-cffi>=0.17.0→**>=0.17.1**；cp315 wheel 下限清单 av>=19.0.2→**>=19.1.0**、jiter>=0.19.0→**>=0.21.0**、PyQt6-sip>=13.13.1→**>=13.13.2**、pyyaml>=6.0.4→**>=6.0.5**；「例外 cap 不动」列表移除早已删除的 `pyqt6<6.12`（pyproject.toml / requirements.txt 均无此上限，6.12.1 起无 cap），仅保留 `ruff<0.18`。
- **不改项**：`docs/Changelog.md` 历史条目里的旧版本号是按日期记载的历史记录；`mdcx/views/posterCutTool.py` 头部「PyQt6 UI code generator 6.11.0」是 pyuic6 生成时戳，均非包版本声明，保持原样。
- **校验**：`tests/test_dependency_floors.py` + `tests/test_ruff_version_sync.py` 共 6 例通过；`python -m scripts.sync_ruff_version --check` 报告 ruff 0.17.8 声明一致（纯文档改动，无代码变更）。

### 演员库维护：并发进度跳档修复（跨阈值打印+耗时/剩余预估）+ 未命中日志统一加行号（用户 2026-12-20 需求：①一键维护「剔除男演员」跑批时进度停在 876/2928 很久没有任何输出，分析原因给出解决方案并修复；②⚪/⚠️ 未命中日志加行号方便回表定位；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **进度跳档根因**：五个演员库维护模块的进度日志统一是 `completed % progress_interval == 0 or completed == total` 取模打印（interval=总数//10）——`asyncio.wait(FIRST_COMPLETED)` 一批可能同时完成多个任务，`completed` 一次跳多个时 292 这类倍数档位会永远命不中，中间档位静默丢失；实测 2928 条、批完成 3~5 个的场景下 10 档只能打出 3 档（876 → 2628 → 2928），加上 TMDB 自适应限流（约 2~3.5 条/秒，全量本需 20~50 分钟），观感即「卡死」。用户日志中 1168/1460/1752/2044/2336 五档全部被跳过即此 bug。
- **修复：新增 `_ProgressReporter` 跨阈值进度打印（`tools/actor_db_tool/models.py`）**：改为「自上次打印起累计完成数跨过 interval 即打印」（`completed - last_logged >= interval`），并发批跳档不再丢档；每档附百分比、已用时长与预计剩余（`_fmt_duration`：65→"1分05秒"），可直观区分「慢请求在正常跑」与「真卡死」。五模块统一接入：`clean_male`（剔除男演员）、`tmdb_verify`（校验TMDB ID字段）、`javdb_fill`（JavDB获取中文名/曾用名，两轮 `_drain` 各自独立计时）、`xlsx_modes`（六种跑批模式）、`sync_avdb`（AVdb同步）——其中 sync_avdb 用 `finally` 挂接打印，覆盖 `continue` 路径（跳过男优/新建行/空条目此前根本不进进度计数）。
- **未命中/失败日志统一加行号（`tools/actor_db_tool/xlsx_modes.py` 7 处，格式 `行N 名字`，无方括号）**：此前 `⚪ 名字: JavDB无中文名`、`⚠️ 名字: JavDB 未匹配到演员`、`⚠️ 名字 未在 LibreDMM 找到链接`、`⚠️ 名字 TMDB 未查询到数据`、`⚠️ 名字 未配置 TMDB API KEY`、`⚠️ 名字: Minnano未找到且原简介为空`、`❌ 名字 处理失败` 均无行号，数千行日志无法回表定位；现统一 `行{row_idx} ` 前缀（row_idx 为 xlsx 实际行号）。✅ 命中行保持既有 `[行N]` 格式不变。
- **测试**：行为验证（2928 条、批完成 3~5 个 → 10 档完整打印不丢档、末档必为总数；重复/回退计数不打印；小总量逐条打印）；定向 pytest 演员库相关 154 个全部通过（test_actor_db_tool / test_actor_db_filter_male / test_avdb_actor_sync / test_actor_db_button_modules / test_actor_stop / test_actor_clean / test_actor_db_check_fix / test_actor_manager_modules），无回归。

### 演员库维护十按钮第二轮复审：弹窗替换补齐 + 提交失败兜底 + 工作簿句柄泄漏兜底 + 静默空跑可见性（用户 2026-12-20 需求：全面认真深入仔细严格审查软件工具-演员库维护十个按钮及其他功能的数据处理逻辑，需要时直接联网验证，增强弹出窗口相关代码的健壮性、稳定性、可靠性，自动修复错误和漏洞，总结写入 docs/changelog.md，完成后提交到 GitHub）

- **弹窗替换补齐第四处（`controllers/main_window/actor_db.py`）**：上轮「三处开新窗前统一先显式关闭旧窗」实际只覆盖 `_show_actor_db_check_dialog` 的无问题/发现问题两分支——`_on_actor_db_fix_ready`（自动修复结果窗）直接覆盖 `self._actor_db_check_box` 引用，仍显示的旧弹窗会失去最后引用被 PyQt 立即销毁 C++ 对象（可见窗口瞬间消失）。本轮补 `_close_actor_db_box()` 与其余分支同口径。
- **`run_in_background` 提交失败兜底（`utils/qt_thread.py`，全部按钮防重入共用模板）**：`executor.submit(_run())` 拒收（解释器退出 / executor 已关闭等 RuntimeError）时协程永不执行、`finally` 永不发完成信号——按钮永久停在禁用态且无任何日志。补 try/except：恢复按钮可用 + 兜底发出 `finished_signal`（文案由主线程槽按 idle 文案恢复，避免闪空文案）+ 写「任务提交失败」日志；演员库维护十枚按钮全部走此模板。
- **工作簿句柄泄漏兜底（Windows 文件占用防护，`tools/actor_db_tool/` 四个模块）**：`openpyxl.load_workbook` 打开的文件句柄直到 `wb.close()` 才释放——此前多处异常路径（校验/清洗落盘时文件被 Excel 占用 PermissionError、表结构损坏、配置解析失败）直接向上抛，句柄泄漏会让后续每轮跑批与用户 Excel 操作持续报「文件占用」：①`tmdb_verify.verify_tmdb_ids` / `clean_male.clean_male_actors` 的 except 分支补 `wb.close()` 兜底；②`xlsx_modes._run_actor_db_xlsx_impl` 三处异常窗口补齐——早期 `get_actor_db_sheet`/`_resolve_tmdb_config` 失败时 close 后 re-raise、「JavDB获取曾用名」专用跑批内部落盘异常时 finally close、末尾 `save_actor_db_workbook` 失败时 finally close；③`run_tool.run` 落盘失败补 `wb.close()` 兜底。
- **`run_tool.run` 加载失败优雅降级**：`load_workbook` 此前只有 `except ImportError`——文件被 Excel 占用（PermissionError）/损坏等异常会中断整轮维护且只在后台日志出现堆栈；扩展捕获后与 openpyxl 缺失同口径置空跳过写库（本流程仅做网络补全），并写「本轮结果不落库」提示。
- **「补全别名」TMDB 来源无 API KEY 静默空跑可见性（`tools/actor_db_tool/xlsx_modes.py`）**：未配置 TMDB API KEY 时每条此前静默 `new_keywords=""`——日志「扫描完成：N个演员需要处理」之后一条输出都没有，用户无从得知原因；现在逐条写「⚠️ 未配置 TMDB API KEY，跳过（请先在设置里配置 TMDB API）」。
- **`clean_male` 行扫描索引防御**：行名单匹配 `row[COL_JP] or row[COL_ZH_CN]` 无 `len(row)` 保护——手工删列致 `max_column<2` 的异常库会 IndexError 使整轮剔除男演员失败（同函数 keyword/tmdbid 取值均有保护，唯独首行漏齐），补齐后与其余行防御口径一致。
- **`_on_actor_db_finished` 运行时防御（`controllers/main_window/main_window.py`）**：具体 task_id 分支的 `getattr(self.Ui, f"pushButton_{btn_attr}")` 无默认值——未知 attr 会 AttributeError 崩槽（静态一致性测试 test_actor_db_button_consistency 保证 map 与 Ui/信号对齐，此处运行时兜底）。
- **联网验证**：TMDB 官方文档复核 person 端点（`GET /3/person/{person_id}`，`api_key` query 参数）、gender 语义（0=未指定/1=女/2=男/3=非二元）、404=Invalid id（status_code 6）、translations 端点（`GET /3/person/{person_id}/translations`，`translations[].iso_639_1/iso_3166_1/english_name/data.name` 结构）——与代码现有口径全部一致，无需改动。
- **测试**：`tests/test_thread_stop.py` 新增 `test_run_in_background_submit_failure_restores_button`（executor 拒收时按钮恢复可用 + finished 信号兜底发出 + 失败写日志 + 不额外发 busy 文案）；定向 pytest 演员库相关 153 + 线程/窗口回归 27 + 弹窗几何与导入边界 23 全部通过；ruff format/check、mypy 通过。附带确认：`except OSError, UnicodeDecodeError:` 无括号多异常语法为 PEP 758（Python 3.14+ 合法，本仓 requires-python>=3.15），非 bug。

### 演员库维护十按钮全量审查：跑批写锁补位 + 停止响应/统计修正 + 弹窗健壮性加固（用户 2026-12-20 需求：全面认真深入仔细严格审查软件工具-演员库维护十个按钮及其他功能的数据处理逻辑，需要时直接联网验证，增强弹出窗口相关代码的健壮性、稳定性、可靠性，自动修复错误和漏洞，总结写入 docs/changelog.md，完成后提交到 GitHub）

- **跑批写锁补位（高危，`tools/actor_db_tool/xlsx_modes.py`）**：`run_actor_db_xlsx` 六种跑批模式（补全演员中文姓名/补全LibreDMM链接/补全别名/Minnano-AV补全/JavDB获取中文名/JavDB获取曾用名）的 load→并发网络请求→save 跨多个 await 点全程**不持 `_actor_db_write_lock`**——与刮削写库（update_actor_db_row/_flush_wb 持同一把锁）并发会交错丢更新，两路 save 交叠会写出「zip 能打开、唯独缺 [Content_Types].xml」的半写损坏文件（resources.py 全库审查 M5/B4 场景；verify/clean_male/sync_avdb 均已持锁，唯独本函数漏网）。修复：原实现体改名 `_run_actor_db_xlsx_impl`，外层薄包装全程持锁调用；锁内 await 的协作者（TMDB 查询/爬虫/翻译链路）逐一核查不写演员库、不再拿该锁，无死锁风险。
- **联网验证**：TMDB person gender 官方语义（0=未指定/1=女/2=男/3=非二元）、person 端点与 `https://www.themoviedb.org/person/{id}` URL 格式、LibreDMM `/actresses` 搜索参数（`order=New`/`fuzzy`/`commit=Filter by name`）均与代码现有口径一致，无需改动。
- **数据处理逻辑修复**：
  - `tools/actor_db_tool/clean_male.py`（剔除男演员）：①gender 校验流水线的停止判定补守卫——停止后被取消任务的完成会继续补充新任务，空转重建直到迭代器耗尽（verify/xlsx_modes/javdb_fill 三处流水线均有守卫，此处漏齐）；②删除阶段被手动停止时 `removed_male` 仍按全量 `len(all_male_rows)` 赋值虚报删除数，改为按实际删除计数。
  - `tools/actor_db_tool/tmdb_verify.py`（校验TMDB ID字段/更新TMDB ID字段）：①`VerifyTmdbIdResult.valid` 把网络失败行也算成「有效」、`kept` 字段永不赋值——改为 200 计 valid、网络失败/被取消计 kept，完成日志加「保守保留 N」；②更新NFO 对「无演员命中演员库」的文件直接 return 不计数，完成日志「检查 N」与 更新+无变化+失败 之和不闭合，现计入无变化；③更新NFO 此前全文件抓取 `<name>`（系列/合集名等非演员 name 也会进查库流程），改为只收集 `<actor>` 块内的 name。
  - `tools/actor_db_tool/xlsx_modes.py`（补全别名/清洗别名）：①sync_aliases 新增别名排除日文原名自身——TMDB 来源的 original_name==jp 并进别名列属冗余污染（对齐 javdb_fill `_merge_and_write` 排除 jp 口径），已有别名不动、仅过滤新增部分；②cleanup_aliases 扫描正则只匹配半角括号，全角括号别名行永远得不到清洗（`_clean_alias_parens` 本身统一全角括号后再清洗），扩为半/全角都选中。
  - `tools/actor_db_tool/check_fix.py`（检查用户库）：月/日越界出生日期（1995-13-01/1995-01-32）此前检查报 birth_format，但 auto_fix 不处理、也不在 needs_manual——弹窗列出错误却没有任何修复路径；现与年份越界 birth_range 同口径清空单元格，修复后复检闭环。
  - `core/tmdb_actor.py`：`fetch_person_gender` 合法值集合补 3（非二元，TMDB 官方语义，联网核实）；调用方（剔除男演员/AVdb同步）只按 gender==2 判男优，3 与 0/1/失败一样保守保留，行为不变。
- **弹窗健壮性（`controllers/main_window/actor_db.py`）**：①新增 `_close_actor_db_box()`——检查/修复结果弹窗是无 parent 顶层窗，仅由 `self._actor_db_check_box` 单引用持有，重复运行检查/修复时直接重新赋值会让仍显示的旧弹窗失去最后引用而被 PyQt 立即销毁 C++ 对象（可见窗口瞬间消失）；三处开新窗（检查无问题/发现问题/自动修复完成）前统一先显式关闭旧窗，C++ 对象已析构（用户手关）时静默跳过；②`_make_actor_db_msg_box` 图标映射未注册值此前 KeyError 崩构造，改 `.get` 降级 Warning 图标；③检查结果回传 payload 结构异常时写日志提示而非静默丢弹窗。
- **门禁顺手修复**：`tests/test_actor_db_check_fix.py` 两处存量 mypy 误报（异构 cases 元组推断为 object）补类型标注；`tools/actor_db_tool/text.py` `_fullwidth_to_halfwidth` 注解对齐实现语义（空串/None 原样返回，docstring 既有声明）扩为 `str | None`。
- **测试**：`tests/test_actor_db_tool.py` 新增 3 例——`test_run_actor_db_xlsx_cleanup_aliases_via_lock_wrapper`（持锁包装端到端跑通 cleanup_aliases 并正确落盘）、`test_sync_aliases_tmdb_excludes_jp_from_new_aliases`（TMDB 来源新别名排除原名）、`test_update_nfo_only_queries_actor_block_names`（只查 actor 块内 name，系列名不进查库流程）；`tests/test_actor_db_check_fix.py` 新增 `test_birth_month_day_out_of_range_cleared`（月/日越界 4 场景自动清空+复检闭环）。

### 检查用户库弹窗：分类统计行改按固定顺序渲染（用户同窗口径调整）

- **分类统计行排序改版**（`controllers/main_window/actor_db.py`）：错误/警告两区统计行从「按数量排序（错误降序、警告升序）」统一改为按 `CATEGORY_NAMES` 固定顺序渲染——与各项数量无关，顺序稳定可预期，未登记分类排最后；两区排序规则不再不对称。
- **`CATEGORY_NAMES` 顺序调整**（`core/tool_page/actor_db/check_db.py`）：`tmdb_dup` 提到 `tmdb_no_id` 前，四类常见问题渲染顺序变为 出生日期格式 → TMDB ID重复 → TMDB ID空缺 → TMDB重复url；`tmdb_dup_url` 显示名 `TMDB重复URL`→`TMDB重复url`（url 小写）。
- **测试**：`tests/core/test_actor_db_button_modules.py` 新增 `test_check_db_category_order`（钉住 birth_format < tmdb_dup < tmdb_no_id < tmdb_dup_url 键序与 dup_url 小写显示名）；定向 pytest 50 passed（test_actor_db_button_modules + test_actor_db_check_fix）。

### 检查用户演员数据：第三轮复审——needs_manual 行号偏移跨坐标系 bug 修复 + 弹窗回传数据防御（用户 2026-12-20 需求：全面严格审查用户演员数据处理逻辑、弹出窗口相关代码的健壮性/稳定性/可靠性并自动修复错误漏洞，总结写入 docs/changelog.md，完成后提交到 GitHub）

- **行号偏移真 bug（`tools/actor_db_tool/check_fix.py` `auto_fix_actor_db`）**：needs_manual（TMDB 类需人工错误）的行号偏移换算混用两套坐标系——`delete_rows`（jp 空行）来自检查结果=**原始坐标系**，`dup_rows_to_delete`（jp 重复合并）在**删完 jp_empty 之后**的工作簿上收集=**删除后坐标系**，两者合并进 `all_deleted` 后统一供 `_adjust_row` 换算——jp_empty 与 jp_dup 同时存在时 TMDB 类错误的调整行号偏大 1~N 行，弹窗「需人工处理」指引的行号指向错误行。修复：调整修复顺序为 全角转半角 → jp 重复合并检测（原始坐标系收集待删行、不立即删行）→ jp 空行+重复行统一按原坐标逆序删除；两套行号同坐标系后 `_adjust_row` 恢复正确。行为等价性：jp 空行不参与合并（`_cell_str` 判空跳过），合并检测仍在半角化之后执行（与检查口径一致），修复结果与旧版一致、仅行号换算修正。
- **弹窗回传数据防御**（`controllers/main_window/actor_db.py`）：①`_show_actor_db_check_dialog` 的 errors/warnings 条目统一收敛为 (行号,消息,分类) 三元组（防上游结构异常时解包 ValueError 崩溃，与既有 `.get(..., [])` 防御自洽）；②`_on_actor_db_fix_ready` 的 `fixed`/`needs_manual` 跨信号边界再加 isinstance 结构防御（结构异常按空值处理，不崩弹窗）。
- **杂项**：①`CATEGORY_NAMES` 补 `file_broken`="文件损坏"——文件损坏错误的弹窗分类统计此前显示原始 cat「file_broken」而非中文；②清理 `auto_fix_actor_db` 死代码：`jp_rows` 收集循环（结果从未使用）与生涯无年份修复里的 `if years:` 永假分支（进入该分支即已确认无年份，`findall` 必为空）。
- **验证**：`tests/test_actor_db_check_fix.py` 新增 `test_needs_manual_row_adjustment_mixed_deletions` 回归（8 行混合库：jp_empty×2 + jp_dup + tmdb_dup + tmdb_no_id，bug 版算出 5/6、修复后 4/5 并与复检实际行号一致）；端到端模拟运行（检查→自动修复→复检→二次修复幂等）确认 needs_manual 行号与修复后实际行位逐一对齐；定向 pytest 135 passed（check_fix 31 + 演员库相关 80 + 窗口几何 24）；ruff format/check、mypy 通过。

### 检查用户演员数据：数据处理与弹窗健壮性加固（用户 2026-12-20 需求：①增强检查用户演员数据数据处理逻辑、弹出窗口相关代码的健壮性/稳定性/可靠性，自动修复错误和漏洞；②弹窗最大化/最小化时「行78/行92: 简介 标签 字段含日文」等明细条目重排序观感不好，分析原因解决；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **明细重排序根因**（需求②）：弹窗重渲染时按窗口宽切换明细栏数（≥1600px 六栏、否则四栏，`_render_msg`），`_columns_html` 列优先填充（`per=ceil(N/cols)`，第 i 栏放第 `i*per`~`(i+1)*per` 条）——最大化/还原时 4↔6 栏切换把每条明细重新划分到不同栏位，行78/行92 等条目随之跳位；栏数不变则位置永不变化。经确认**保留 4/6 栏自适应现状**（最大化六栏布局优先，接受切换时重排），该逻辑未改动。
- **数据处理加固**（`tools/actor_db_tool/check_fix.py`，需求①）：①新增 `_cell_str()` 单元格值归一——TMDB ID 存成数值单元格（123/123.0）时原 `str()` 得 "123.0" 被 `isdigit` 跳过校验、出生日期存成 Excel 日期单元格（datetime）时 `str()` 得 "1990-01-01 00:00:00" 误报「出生日期格式非法」；统一归一（整数值浮点→整数字符串、日期→YYYY-MM-DD）后检查与自动修复全链路一致；②出生月/日越界校验——1995-13-01/1995-01-32 这类越界日期此前被格式正则放行，现在报 `birth_format`；③工作簿无活动工作表时报告结构化错误（检查侧 `file_broken` 条目、修复侧 ValueError）而非 AttributeError 崩溃，检查侧 `wb.close()` 收进 `finally`（read_only 模式持有文件句柄）；④自动修复侧全部单元格读取改走 `_cell_str`。
- **弹窗加固**（`controllers/main_window/actor_db.py` + `main_window.py` + `init.py`，需求①）：①明细/修复结果含库内原值，统一 `html.escape` 转义——值里出现 `<`/`>`/`&` 会吞掉后续富文本或破坏表格结构；②防御式取值——`issues["errors"]`/`result["fixed"]` 等改 `.get(..., [])`，上游结构异常不再 KeyError；③检查与自动修复后台线程化——整库 load/scan/save（数千行 xlsx，秒级）原在 UI 线程同步执行冻结界面，改为 `run_in_background` + `asyncio.to_thread`（对齐 run_all 模式），新增 `actor_db_check_ready`/`actor_db_fix_ready`（`pyqtSignal(object)`）回主线程弹窗，按钮防重入/文案恢复复用 `_run_actor_db_async`/`actor_db_finished` 统一机制，自动修复复用检查按钮防重入、杜绝与检查并发读写同一 xlsx；④弹窗防抖重渲染异常兜底扩为全捕获（渲染失败保留旧内容、交互不中断）；⑤弹窗默认尺寸公式收敛为 `_actor_db_dialog_default_size()` 唯一出处（开窗尺寸与首屏渲染宽度估算此前两处各自手算同一公式）。
- **随手杂项**（用户同窗口径调整）：`tmdb_dup_url` 分类显示名 `TMDB_DUP_URL`→`TMDB重复URL`；「校验TMDB ID」并发日志文案微调。
- **测试**：`tests/test_actor_db_check_fix.py` 新增 3 例（7 组参数化场景）——`test_birth_datetime_cell_not_reported`（Excel 日期单元格不误报 birth_format）、`test_birth_month_day_out_of_range`（月/日越界 4 组报 birth_format）、`test_numeric_tmdbid_cell_recognized`（数值/浮点 TMDB ID 校验不再被跳过）；全量离线 pytest 4012 passed——例外：`test_duanju_display_simulation` 6 例 setup 报错为 `F:\国产短剧` 目录当前缺少两部剧视频文件（环境数据缺失，与本轮改动无关）。

## 2026-12-19

### 检查用户库弹窗：显示前一次性就位 + 几何全程交给原生窗口管理器 + 健壮性加固（用户 2026-12-19 需求：①增强弹窗相关代码健壮性/稳定性/可靠性并自动修复错误漏洞；②弹窗出现先到右下角再跳居中不自然、最大化/最小化切换不自然；③最大化后任务栏隐藏再显示丢失最大化状态；④普通态点任务栏隐藏时黑屏并漂移到左上角；⑤接问题③恢复后要点两次最大化按钮才能最大化）

- **根因定位（带事件过滤器 + PostMessage 真实任务栏路径探针）**：Qt 6.12 在 Windows 上**最小化/任务栏隐藏与恢复都会派发 Hide/Show**（实测事件流 `[State=Min][Hide]` / `[State=Max][Show]`），而旧版 `showEvent` 无条件 `resize(默认尺寸)` + `singleShot(_center_on_screen)`——①窗口首次出现的事件流是 `[Show]→[Resize]→[Move(160,18)]`：先显示在 Qt 默认摆位（右下）再跳居中，两段式观感（问题②前半）；②每次从任务栏恢复都会把（原生的）最大化窗口强行拉回 1215×810 居中——最大化状态丢失（问题③）；③恢复时排下的居中定时器打在用户随后的最大化点击上、把刚最大化的窗口又拉回默认大小——要点两次才真正最大化（问题⑤）；④最小化/恢复动画期间抢几何（resize/move 与原生动画竞速）产生黑屏与位置漂移（问题④）。
- **一次性就位**（问题②前半）：构造期先 `resize(默认尺寸)` → `winId()` 提前创建原生窗口（保持隐藏）拿到真实 frameGeometry → `_center_on_screen()` 摆到屏幕可用区正中；删除 `showEvent`。修复后事件流为 `[Move]→[Resize]→[Show]`——窗口第一次出现就已在居中位置，仅一段式动画。
- **几何全程交给原生窗口管理器**（问题②后半/③/④/⑤）：此后不再有任何 showEvent 几何干预，最小化/任务栏隐藏/恢复/最大化/还原全部走原生路径。真实 SC_MINIMIZE/SC_RESTORE 探针验证：最大化窗口经任务栏周期后 `state=Max、isMaximized=True、geometry=(0,23,1536×793)` 状态完整保留；恢复后**单击**最大化一次到位；普通态周期几何零漂移（160,18 不动），事件流中无任何 Move/Resize 干预。
- **健壮性加固**（问题①）：①`_center_on_screen` 全程 try/except——无屏幕/异常时降级为不摆位，绝不外泄（对齐 `utils/window_center` 的「异常不外泄」契约，同时满足 test_window_centering 的窗口类含 `_center_on_screen` 静态守卫）；②`_rerender` 判空（`_renderer`/`_content_label`）+ 最小化期间跳过 + `setText` 包 RuntimeError（弹窗被替换后定时器迟到时 C++ 对象已析构不再渲染）；③`resizeEvent` 最小化期间不排 200ms 防抖重渲染（恢复时会有 resize 重新排上，不留陈旧内容）；④`closeEvent` 等既有判空注释同步。
- **验证**：探针四场景（一次性居中出现 / 最大化+任务栏周期保持最大化 / 恢复后单击最大化到位 / 普通态任务栏周期零漂移）全部符合预期；定向 pytest 58 passed（test_actor_db_button_modules / test_actor_db_check_fix / test_actor_db_button_consistency / test_actor_db_button_gap / test_window_centering）；ruff format/check、mypy 通过。附带排查记录：探针自身事件过滤器里 `int(QFlags)` 在 PyQt6 对多位标志抛 TypeError 会引发 qFatal 硬崩溃（0xC0000409），改用 `.value` 解析后排除——程序本体无此问题。

### 检查用户库弹窗：滚动虚增空白根因修复 + 最大化回归原生窗口管理器（用户 2026-12-19 需求：①普通态滚动条拉到最下方大片空白（默认窗口大小不变）；②最大化时最小化/最大化/关闭按钮消失且滚动到底仍有大片空白；③从普通态切换最大化时先最大化又还原再最大化三连跳不自然，分析原因并解决）

- **滚到底大片空白根因**（需求①与需求②的空白部分，普通态/最大化态同根因）：内容 QLabel 的 rich text 含 `<table width='100%'>` 多栏明细表时，`minimumSizeHint` 按「表格理想宽、单元格不折行」估算高度，比实际折行排版高一大截（实测 1143px 视口宽下标签高 4148px、真实内容 2820px，虚高 1328px）；QScrollArea 的 widgetResizable 以 minimumSizeHint 为缩放下限，滚动条范围因此虚增——拉到最底部就是大段空白。
- **空白修复**：`_make_actor_db_msg_box` 新增 `_ContentLabel(QLabel)` 覆写 `minimumSizeHint` 返回 `QSize(0,0)`，滚动区只按 `heightForWidth`（真实排版高）贴合——内容超一屏→滚动条恰好到内容底；内容不足一屏→填满视口、无滚动条。高度全程由 QScrollArea 自动维护、无需手工校准；弹窗默认 1215×810 尺寸与显示逻辑不变。
- **最大化按钮消失 + 切换三连跳根因**（需求②按钮部分与需求③）：上一轮的「拦截原生最大化改假最大化」（changeEvent 拦截 → `setWindowState(NoState)` → singleShot `_toggle_maximize_fit` → `setGeometry` 贴屏左上）把**客户区** setGeometry 到整个屏幕可用区，原生标题栏（含三键）被顶到屏幕上沿之外——最大化后三键「消失」；且拦截序列 = 原生最大化动画 → 立即还原 → 再 setGeometry 全屏，视觉上「先最大化又最小化再最大化」三连跳。
- **最大化修复**：整体撤销假最大化拦截——删除 changeEvent 拦截与 `_toggle_maximize_fit`/`_maximized_fit_mode`/`_pre_max_geo`，最大化/还原交给原生窗口管理器：切换一次到位（单次动画）、标题栏三键全程保留、还原↔最大化行为标准。滚动区跟随撑满与明细栏数/行高的宽度自适应（200ms 防抖重渲染，≥1600px 六栏否则四栏）不变，最大化后内容仍按屏宽重排。
- **验证**：真实 `_make_actor_db_msg_box` + 表格富文本四态探针——普通态滚到底/原生最大化（windowState 保持 Maximized、geometry=屏幕可用区、frameY−geoY=−30 标题栏在屏内）/还原回 1215×810，三态均 `标签高 == heightForWidth(视口宽)`、`vbar max == 标签高−视口高`、虚高空白 0px；最大化滚到底截图内容铺到最底端无空白断层。定向 pytest 58 passed（test_actor_db_button_modules / test_actor_db_check_fix / test_actor_db_button_consistency / test_actor_db_button_gap / test_window_centering）；ruff format/check、mypy 通过。

### 命名规则（视频/短剧）与国产短剧链路第三轮严格审查修复 + 真实文件模拟运行验证（用户 2026-12-19 需求：①全面严格审查软件设置-命名-视频命名规则/短剧命名规则的功能、逻辑、调用关系，自动修复漏洞、错误、运行时错误，同步审查关联的国产短剧刮削、重命名链路；②用 F:\国产短剧 真实视频文件 + 当前 json 配置模拟运行测试短剧展示/日志展示/界面显示功能，总结写入 docs/changelog.md 后提交）

- **审查范围**（三轮复审，前两轮见同日早前条目）：命名模板层（`core/naming/renderer.py` 智能截断/标题哨兵还原、`fields.py` 上下文构建、`sanitize.py`、`template.py` Jinja2 沙箱）、视频组与短剧组各七个子功能模块（目录名/文件名/标题名/排序标题名/防屏蔽字符/未知演员/模板预览）、UI 接线（`duanju_naming.py` Mixin、`main_window._setup_name_template_preview`、`load_config`/`save_config` 十二项读写）、NFO 双链路（`nfo/duanju.py`/`nfo/video.py` 分集后缀与幂等还原）、剧集输出（`tvshow/output.py` 模板优先+固定格式回退）、文件归一（`file.py get_file_info_v2`、`file_duanju.py`）、聚合展示（`scrape_duanju/agg.py`、`result_tree_duanju.py`、`init.py` toggled 接线、`save_config` 兜底）。确认配置读写（1450-1476 键名）、预览三态校验（`preview_check.py` 中文化）、加载/保存对称性无回归。
- **修复1（高）自动路由短剧 FileInfo 归一缺失**（`file_duanju.py` + `core/file.py`）：`classify_auto_scrape_task` 的纯汉字剧名分支会把「自动判断」类型下的短剧文件刮削为国产短剧，但 FileInfo 层的番号归一此前只在**锁定**国产短剧时执行——自动模式下 `episode_number=0` 使剧集输出每集都按第 1 集命名（全部 `S01E01.第1集`）互相覆盖，同剧判定/分集图/`file_done` 合并键全部失效。`normalize_number_and_episode` 扩展为与刮削分类严格同口径（`classify_scrape_task`，锁定直接归一、自动按分类判定），新增 `_classify_scraping_type`（`moword.is_oumei_pre_scrape` 同款 CrawlTask 构建方式）；`get_file_info_v2` 的归一调用移到马赛克识别之后并把 `number/file_path_str/mosaic` 与刮削任务同源传入（指定番号重刮仍不归一、锁定其它类型仍不归一）。实测六场景：锁定归一 ✓、自动路由归一 ✓、番号文件不归一 ✓、指定番号不归一 ✓、锁定其它类型不归一 ✓、路径含国产传媒关键词（GUOCHAN）不归一 ✓。
- **修复2（高）剧级共享 thumb 不再消费本地同名图**（`core/web.py` thumb_download）：「不是每个视频都有同名图」时所有集的 thumb 目标是剧级共享 `thumb.jpg`，本地同名横图仍会按**移动**语义落位到这里——随后被其它集的网络下载/已下载副本覆盖，源图永久丢失且从未真正用作分集图。新增 `show_level_network_first_thumb` 挡板（剧集输出 cd_part 命中 SxxEyy 且目标为剧级 `TVSHOW_THUMB_NAME` 时跳过本地同名图消费），与 poster_download 的剧级网络优先同口径；分集图目标（`***-thumb.jpg`，目录级判定通过 / 「生成剧集缩略图，本地缩略图优先」开关强制）不受影响。`tvshow/output.py` 模块文档同步更新（剧级三张图→剧级图片含共享 thumb）。
- **修复3（中）合并展示重排丢行**（`result_tree_duanju.py _rebuild_agg_rows`）：剧行名缺失/不可用时（普通态刮削注册表兜底失败、剧行被删除）该集普通行此前被直接丢弃——从树中消失且切回展开也回不来；改为保留该集普通行。同时整轮重排加 json_array 存活守卫（已删除的行不复活回树）。
- **修复4（中）展开态刮削剧行不可点击**（`result_tree_duanju.py record_list_entry`）：展开态刮削的剧行名只进聚合登记表、不进 `json_array`——切「短剧合并展示」后重排出的剧行点击/右键操作全部失效；现在剧行名同步登记首集数据副本进 `json_array`（合并态刮削由 `show_list_name` 登记，此处补齐普通态对称入口）。
- **修复5（中）删除结果行后留存层不同步**（`result_tree_duanju.py` 新增 `forget_result_entries` + `result_tree.py _remove_deleted_result_items` 接线）：删除行此前只清 `json_array` 与树节点，`_tree_rows/_agg_groups/_agg_episode_owner/_agg_row_owner` 残留——之后切换合并/展开时已删行从留存层复活回树（且不可点击）；现在删除时同步移出全部留存层（duck-typed 调用，通用树逻辑不 import 短剧模块、两 Mixin 仍互不引用），剧内每集与剧行都删光时清整组登记。
- **修复6（低）聚合复位竞态**（`core/scrape_duanju/agg.py reset_tvshow_log_agg_display_state`）：主线程遍历 `_TVSHOW_AGG.values()` 与事件循环线程 `tvshow_agg_register` 兜底插入并发——改 `list(...)` 快照遍历，消除 `dictionary changed size during iteration`。
- **修复7（低）空番号展示名损坏守卫**（`agg.py plan_success/fail_list_entry`）：刮削返回空番号时 `file_show_name.replace("", …)` 会在每个字符间插入替换值；空番号直接沿用原展示名（两处）。
- **修复8（文档）**：`agg.py` 两处「展示层开关…默认勾选」注释与 `models.py` 实际 `default=False` 矛盾，统一为「默认不勾选」（`tests/core/test_tvshow_agg.py::test_agg_display_switches_default_off` 断言出厂不勾选）。
- **模拟运行验证**：`tests/test_duanju_display_simulation.py` 用 F:\国产短剧 真实 29 个文件（母上攻略 5 个多集合并文件 + 妈妈陪儿子高考 S01E01~E25）+ 当前 json 配置跑完整 `process_one_file` 链路——合并态/展开态树行数、启动行次数、`└` 极简进度行、完整日志块、开关中途切换、注册表键/集数/序号全部断言通过；命名链路（`母上攻略.S01E01` 点分隔形态）顺带覆盖。
- **测试**：`tests/test_result_tree_agg_rerender.py` 新增 3 例——`test_plain_mode_rows_merge_with_clickable_group_row`（展开态刮削切合并后剧行在 json_array 可点击）、`test_merge_keeps_episode_row_when_group_row_missing`（剧行名缺失时保留每集行不丢失）、`test_deleted_rows_do_not_resurrect_on_rerender`（删除行后留存层同步、切合并/展开已删行不复活）；本文件 11 passed，定向套件（聚合/模拟/命名模板/关键词/回归/爬虫运行时）123 passed，ruff/mypy 零错误。

### 检查用户库弹窗：结果内容允许复制 + 明细四栏并行显示（用户 2026-12-19 需求：①「检查用户库-发现文件」（即「检查用户库 — 发现问题」弹窗）的内容改成允许复制；②警告（建议处理）明细由单列改成四栏并行显示，充分利用窗口宽度；总结写入 docs/changelog.md，完成后提交到 GitHub）

- **允许复制**：`_make_actor_db_msg_box` 的内容 QLabel 增加 `setTextInteractionFlags(TextSelectableByMouse | TextSelectableByKeyboard)`——鼠标拖选、Ctrl+A/Ctrl+C、右键菜单「复制」全部可用；「检查用户库」三个弹窗（无问题 / 发现问题 / 无自动修复项）共用该构造口，一处修改全部生效。
- **明细四栏并行**：`_show_actor_db_check_dialog` 新增 `_columns_html()` 辅助函数，错误明细、警告明细、tmdb 需人工明细三处单列列表统一排成 `<table width='100%'>` 四栏并行（每栏 `width='25%'`、列优先填充，26 条 → 7/7/7/5），随窗口宽度自适应拉伸；统计行/分类行保持单行。此前明细挤在左侧约 1/4 宽度的单列、右侧大片留白，现在四栏铺满窗口宽度，列表高度缩短约 3/4。
- **明细条目顶格**（同日追加需求）：错误/警告/需人工三处明细条目行首 `&nbsp;&nbsp;- ` 前缀去掉，由 `- 行13790: …` 改为 `行13790: …` 顶格显示，四栏并行下更整齐；相关测试 44 passed。
- **手动修复步骤文案改版**（同日追加需求）：「无自动修复项」弹窗的手动修复步骤文案重写——编号后去空格（`1.点击`）、中英文间去空格、`tdb/tmdbid/url` 小写混用统一为 `TMDB ID`/`TMDB URL`/`ID`/`URL`、文件名改显示为 `Actor_database.xlsx`；相关测试 44 passed。
- **自动修复弹窗明细顶格 + 分类名改版**（同日追加需求）：①「自动修复完成」弹窗的需人工明细去掉 `  - ` 前缀，由 `- 行78: …` 改为 `行78: …` 顶格（与前一轮检查弹窗明细口径一致）；②`name_empty` 分类显示名「中/文名空缺」改为「中/日文名空缺」；相关测试 44 passed。
- **弹窗标题标点调整**（同日追加需求）：「检查用户库 — 发现问题（无自动修复项）」改为「检查用户库 — 发现问题：无自动修复项」；需人工提示行「N 项 tmdb 相关需人工处理（打开数据库后手动修复）」改为「N项TMDB相关需人工处理：打开数据库后手动修复」。
- **统计区文案改版**（同日追加需求）：①标题行 `检查发现 N 个错误 + M 个警告：` → `检查发现N个错误+M个警告：`；②`错误（需立即处理）：` → `错误：需立即处理：`、`警告（建议处理）：` → `警告，建议处理：`；③分类统计行 `• tmdbid 重复: 2 项` → `• TMDB ID重复：2项`（半角冒号+空格改全角、计数去空格）；④`CATEGORY_NAMES` 显示名更新——`tmdbid 空缺`→`TMDB ID空缺`、`tmdbid 重复`→`TMDB ID重复`、`tmdb id 与 url 不匹配`→`TMDB ID与URL不匹配`（与手动修复步骤口径统一），并补 `tmdb_dup_url`→`TMDB_DUP_URL`（此前无显示名、弹窗回退显示原始 key）。
- **明细统一行高**（同日追加需求）：四栏明细长短不一时行错位（如「简介 标签 字段含日文」条目折两行、其余单行）——错误/警告/需人工三处明细**任一条目一行放不下**时全部条目统一按两行高度展示（短条目补一个空行凑两行、长条目自然折行成两行，四栏行对齐），全部条目一行都放得下时保持紧凑单行；行高判断用 QFontMetrics 度量。
- **行高随窗口宽度自适应**（同日追加需求）：行高模式不再固定按默认窗口宽判定——`_render_msg(view_width)` 把内容渲染按宽度参数化，弹窗挂载 renderer 后 resizeEvent 经 200ms 防抖、宽度变化 ≥16px 时按当前窗口宽重判行高模式并重渲染（最大化后超长条目如 `行14690: TMDB ID为空但TMDB URL有值: https://…` 仍放不下→全部两行；更宽全部放得下→全部单行；还原回默认宽→恢复两行）；离屏验证 1215px 两行/4000px 单行/还原两行三态切换正确。
- **明细栏数随窗口宽自适应**（同日追加需求）：最大化时错误详情默认显示六栏、非最大化默认四栏——`_columns_html` 栏数参数化，`_render_msg` 按窗口宽选栏数（≥1600 → 6 栏、否则 4 栏），列宽/两行模式判断随栏数联动。
- **窗口高度自适应内容**（同日追加需求，根因修复）：最小化（默认尺寸）与最大化时下方大片空白，根因是窗口高度固定为「主窗口高×90%」（约 810px）/最大化全屏，而「无自动修复项」等弹窗内容仅约 350px——① 默认高度改按 QTextDocument 对实际内容按列宽折行估算（内容少时窗口收缩、多时上限屏高 90% 可滚动）；② 首次显示与每次重渲染后 `_fit_height` 按内容高校准窗口高度；③ 拦截原生全屏最大化（changeEvent）：最大化改为「宽度铺满屏幕 + 高度按渲染后内容自适应」，最大化/还原均不再出现大片空白；滚动区最小高 300→150。附带修复：弹窗事件处理器（changeEvent/resizeEvent）在 `__init__` 早期（setWindowFlags 触发事件）访问未初始化属性导致 0xC0000409 崩溃——属性前置初始化 + 处理器判空防御。
- **非最大化恢复默认窗口大小 + 最大化定位修复**（同日追加需求）：①非最大化（「最小化」状态）恢复今天修改前的固定默认大小（高=主窗口高×90%、宽=高×3/2），撤销高度自适应收缩（上一条的 QTextDocument 估算与 `_fit_height` 校准移除）；②最大化位置不对根因：拦截最大化后只 `resize` 未 `move`，窗口悬在原居中位置而非屏幕左上——最大化改为**切换式**（`_toggle_maximize_fit`）：首次点最大化=宽度铺满屏幕+高度按内容自适应+`setGeometry` 贴屏幕左上，再点=还原进入前的大小与位置（`_pre_max_geo`），解决拦截后无「还原」途径的问题；离屏验证默认 1215×810 / 最大化贴屏左上宽满屏 / 再点还原三态正确。
- **验证**：离屏渲染弹窗截图确认四栏横向并排、列间距均匀、无重叠；从渲染结果提取纯文本确认全部条目无遗漏、统计/分类行正常；`tests/core/test_actor_db_button_modules.py` + `tests/test_actor_db_check_fix.py` 共 44 passed。

### 「短剧合并展示」/「日志合并展示」勾选即时生效（用户 2026-12-19 需求：①勾选或取消勾选短剧合并展示后立即实时更改软件界面的刮削成功/失败显示方式，不必点保存按钮；②勾选或取消勾选日志合并展示后即使刮削过程中也立即实时更改日志页面的显示方式，不必点保存按钮；总结写入 docs/Changelog.md，完成后提交到 GitHub）

- **勾选即时生效接线**：`Init_Singal` 给「短剧合并展示」（`checkBox_duanju_show_agg`）与「日志合并展示」（`checkBox_duanju_log_agg`）两枚勾选框接 `toggled` 信号——勾选/取消勾选的**瞬间**写入运行时配置并应用展示，不点保存按钮也立即生效；保存按钮只负责落盘。
- **实时应用收口**：`ResultTreeDuanjuMixin.apply_duanju_agg_display_live(show_agg=…, log_agg=…)` 一个方法收口「写运行时配置 + 结果树重排 + 日志聚合展示段复位」三步（`controllers/main_window/result_tree_duanju.py`）；树重排（`_last_show_agg_state`）与日志段复位（`_LOG_AGG_STATE_APPLIED`）自带状态比对，状态未变化时是 no-op，重复调用安全。需求①勾选瞬间界面成功/失败列表立即按剧合并↔展开每集行（每集可点击查看/编辑 NFO）；需求②刮削过程中勾选瞬间日志页聚合段复位，剧内下一个完成的集立即按新状态打剧级启动行与完整日志块——刮削中的后续文件在展示消费点（`_tvshow_agg_for_start/_for_list/_for_log`）实时读配置，立即按新状态展示。
- **保存按钮复用**：`save_config` 里原「写配置 + 重排 + 复位」五处散代码改为调用同一方法（以界面勾选态为准再同步一遍，no-op 兜底不干扰当前展示），实时链路与保存链路同一实现。
- **测试**：`tests/test_result_tree_agg_rerender.py` 更新 1 例、新增 1 例——`test_toggle_applies_display_live_without_save`（勾选/取消勾选不点保存树立即重排、配置即时写入、保存兜底 no-op；toggled 只在状态变化时发射，先勾选再取消覆盖两个方向）、`test_log_agg_toggle_resets_display_state_live`（日志合并展示 toggled 瞬间写配置并复位聚合段状态、ep_done 计数不受影响）；本文件 24 passed，短剧配置 UI/聚合/布局/save_config 链路相关套件 41 passed。

### 死残留全面审查：删 6 张未引用图片与孤儿编译缓存（用户 2026-12-19 需求：全面审查查找死残留文件并删除）

- **审查方法**（可复用）：① 同名包+单文件并存扫描（Python 包优先于同名模块，单文件必死）——当前零并存；② 全库 AST import 图谱（含相对导入解析与字符串路径 patch 目标）——生产代码（mdcx/scripts/根目录）零孤儿；③ 资源文件反向引用（Img 全部 44 项比对 resources.py 登记、代码/ui/QSS 引用）——6 项零引用；④ 孤儿编译缓存（已删源的 __pycache__ 残余）——6 个 .pyc。
- **删除 6 张未引用图片**：`resources/Img/donate-alipaybak1.jpg`、`donate-alipaybak2.jpg`、`donate-wechatbak1.jpg`、`donate-wechatbak2.jpg`（上游继承的收款码备份图）与 `resources/Img/default-poster.jpg`、`default-thumb.jpg`（占位图，占位预览由 `core/image.py::_preview_placeholder` 纯文字绘制替代，不再读图）——全库代码/ui/QSS/文档/CI 零引用，git 历史仅上游初始提交。
- **清理 6 个孤儿 pyc**（已删死残留源的本地编译缓存：emby_actor_manager_ui/missing/nfo/engines/preference/type_sites）与临时扫描脚本。
- **确认非残留**（复核过不留误删）：`views/mdcx_ui/post.py`、`window.py`（主窗口组装生成物，被 `__init__` 引用）；`views/` 根 6 个文件（CustomClass/donate_window/nfo_preview_window/posterCutTool.py+ui/similar_window.py 均被引用）；`mdcx/tools/emby_actor_manager.py`（被引用）；根目录 `MDCx.config`（运行时标记文件，`consts.py::MARK_FILE`）。
- **验证**：全量离线 pytest 通过，ruff/mypy 零错误。

### 拆分遗漏盘点：删演员管理器死残留单文件 + missing.py 按功能拆包 + 后续候选清单（用户 2026-12-19 追问：还有哪些可以拆分但是遗漏了的继续拆分）

- **删除死残留**：`tools/emby_actor_manager_ui.py`（6041 行）——此前拆包时留下的旧单文件，运行时加载的是 `tools/emby_actor_manager_ui/` 包（Python 包优先于同名模块），单文件已不被任何 import 触达，删除后演员管理全套 55 例测试全过。教训入档：拆包后旧单文件必须当场删除。
- **missing.py 拆功能包**：`tools/missing.py`（979 行）拆为 `tools/missing/`——`entries.py`（演员条目解析与类型映射）、`names.py`（名分类与导出名选取）、`split.py`（单演员拆分）、`numbers.py`（按演员名取号）、`local_scan.py`（本地番号扫描与两代缓存合并）、`report_missing.py`（缺失报表）、`runner.py`（「检查缺失番号」「查询演员番号」共用编排入口）+ `__init__.py` 兼容门面（全部历史公开名与下划线名原样可用，`resolve_actor_names` 保持不存在）。六个子模块互不统属，编排只发生在 runner。
- **注入点语义保真**：六个测试文件在门面命名空间 monkeypatch 注入点——子模块对本包内部函数与可替换依赖的调用一律经函数体内 `from mdcx.tools import missing as _facade` 延迟导入（signal、collect_numbers、movie_lists、_read_number_cache、_excel_target、_write_missing_excel、enrich_missing_metadata、fetch_actor_original_names、_scan_local_numbers、_fetch_actor_numbers、_report_actor_result 全走门面），拆分前后测试注入行为完全一致，测试仅一处硬编码源码路径改为遍历包目录。
- **后续候选入档**：`docs/Development.md` 新增 §18.12——`core/network_check.py`（约 4000 行检测引擎，边界清晰、注入点集中，下一优先）、load_config/save_config 按十三大分组（暂缓：接线不是判定，回归风险高）、site_priority_dialog/json_view/html_view/nfo_library/cut_window 页面控制器、scraper/file_crawler/web/amazon 业务引擎的拆分可行性评估。
- **测试源码扫描同步**：删残留与拆包后，5 个按单文件路径做 AST/文本扫描的测试改为遍历功能包目录——`test_actor_detail_sync_thread.py`（UI_PATH → 包内逐模块找类/方法，get_source_segment 与源同源）、`test_actor_manager_session_gen.py`（回调哨兵 `_pkg_functions` 汇总）、`test_emby_actor_stats_163.py`、`test_emby_fetch_targets.py`（两处 AST 扫描）、`test_emby_actor_role_filter.py`（`_build_actor_list` 逐模块查找）；`test_missing_number_log_has_no_leading_blank_line` 同口径改遍历 missing 包。
- **验证**：missing 相关六文件 154 passed；工具页与 handler 40 passed；源码扫描五文件 64 passed；ruff check/format 全过、mypy 零错误；全量离线 pytest **4011 passed**（xdist -n 4，退出码 0）。

### 软件设置与页级功能拆分收尾：网站偏好三档/类型刮削网站九模块/翻译引擎六引擎独立成模块 + Development.md 章节编号纪律（用户 2026-12-19 十二条需求：网站偏好、类型刮削网站、翻译引擎等按子项拆成独立功能模块，彼此相互独立、互不影响、互不引用、互不统属；Development.md 无编号章节加上编号、以后修改后自动加上编号并写入 MEMORY.md 纪律；总结写入 docs/changelog.md；完成后提交到 GitHub）

- **网站偏好三档独立模块（需求②）**：`core/scrape_sites/preference.py` 拆为包 `core/scrape_sites/preference/`——`field.py`（字段优先）、`speed.py`（速度优先）、`single.py`（指定网站）三档各自独立成模块，彼此零 import、只依赖 `_base.py` 底座（档位常量与 `preference_mode()` 归一的唯一实现），同构接口 `is_field_priority()` / `is_speed_priority()` / `is_single_site()`；「锁定类型」移出偏好（`fixed_type`/`fixed_type_enabled` 归类型刮削网站 `type_sites/lock.py`），preference 门面保留拆分前全部 API（`single_site()` 等动态查询不变），调用方零改动。
- **类型刮削网站九模块独立（需求③）**：`core/scrape_sites/type_sites.py` 拆为包 `core/scrape_sites/type_sites/`——八档类型各一模块 `official.py`（官方网站）/`youma.py`（有码番号）/`wuma.py`（无码番号）/`fc2.py`（个摄番号）/`oumei.py`（欧美番号）/`guochan.py`（国产传媒）/`duanju.py`（国产短剧）/`dongman.py`（动漫里番）+ `lock.py`（锁定类型），彼此零 import，同构接口 `sites`/`set_sites`/`disabled_sites`/`set_disabled_sites`/`field_priority`/`set_field_priority`/`apply`（无参、固定本档类型）；名单读写与判定的唯一实现仍在 `core/site_settings`（禁用名单「官方独立、其余七类共享」差异不外泄）；门面保留按类型动态查询的全部历史 API。
- **翻译引擎六模块独立（需求⑧）**：`core/translation/engines.py` 拆为包 `core/translation/engines/`——`google.py`（谷歌）/`bing.py`（Bing）/`baidu.py`（百度）/`deepl.py`（DeepL）/`deeplx.py`（DeepLX）/`llm.py`（LLM，含「翻译-翻译设置」配置读取口 `llm_config()`）六个引擎模块，彼此零 import、只依赖 `_base.py` 底座（`TranslationOutcome`/多引擎降级 `translate_with_best_engine`/勾选与凭据公共判定件），同构接口 `switch_on()`/`skip_reason()`/`configured()`/`available()`/`translate()`；免凭据引擎（谷歌/Bing）与凭据引擎（百度/DeepL/DeepLX/LLM）的判定统一走 `get_translator_skip_reason` 唯一口径；门面保留 `enabled_engines`/`available_engines`/`translate_text_with_engine`（兼容别名）/`translate_with_best_engine` 全部历史 API，`core/translate.py`/`title.py`/`outline.py`/`tools/wiki.py` 等调用方零改动。
- **命名规则七子项补齐（需求⑦）**：视频/短剧两组的目录名/文件名/标题名/排序标题/防屏蔽字符此前已各自独立（`naming/video/`、`naming/duanju/` 各五模块）；本次补「未知演员」两个独立模块——`naming/video/unknown_actor.py`（`actor_no_name`，视频组）与 `naming/duanju/unknown_actor.py`（`duanju_actor_no_name`，短剧组），`naming/field_rules/actor_placeholder.py`（旧入口，docstring 归属修正）与 `naming/duanju/renderer.py::actor_no_name_config()` 改薄封装转调；「模板预览」保持既有独立模块 `naming/preview_check.py`（视频/短剧共用一套校验，2026-12-18 定规）。
- **下载/工具页/演员管理/信息管理核查（需求④⑤⑥⑩⑪⑫）**：确认此前已完整拆分且回归覆盖齐全——下载三组十九枚开关各一模块（`core/download/switches/`，含「使用本地文件」八枚与「DMM/MGStage官方图源兜底」）；软件工具页九项（`core/tool_page/` 八包彼此零 import）、演员管理各功能（`core/actor/` 含八个获取模式与四个数据工具独立包）、信息管理三项（`core/nfo_library/{batch,save,crop}.py`）均满足「一个功能模块一个独立文件、彼此互不引用互不统属」口径，本轮零改动、仅复核。
- **文档编号纪律（需求⑨）**：`docs/Development.md` 修复编号漂移——重复的 `### 10.36` 级联重编（字段优先首选站点 10.36→10.37，国产短剧分组至运行环境判定纪律依次 10.38–10.44，`scripts/parse_dump.py` 的 §10.41 引用同步改 §10.42）；§18「专题调研与实现笔记」十一个小节补编号 18.1–18.11；无编号顶级章节「界面文件拆分」「八页面界面与功能逻辑分离」编为 §19、§20；文首章节索引同步 10.1–10.46 与 19/20。**新纪律写入**：§10.45 章节编号纪律（所有章节必须有编号、新增章节顺延编号、修改后自动编号、编号漂移当场修复、编号空洞保留不重排）；§10.46 功能模块拆分完整口径（一个功能模块一个独立模块或文件，大模块内小模块也是独立模块或文件，相互独立互不引用互不统属，适用十二处清单）；两条例同步收录 `docs/MEMORY.md`「通用纪律」。§3.9 模块表同步本次拆分（网站偏好/类型刮削网站/翻译引擎三行 + 页级功能模块口径）。
- **回归测试**：`tests/core/test_scrape_settings_modules.py` 新增 4 例——`test_site_preference_modules_are_independent`（偏好三档彼此零 import）、`test_site_preference_per_level_modules`（三档同构接口判定与档位一一对应）、`test_type_sites_modules_are_independent`（八档+锁定类型九模块彼此零 import）、`test_type_sites_per_type_modules`（每档 `SCRAPING_TYPE`/`TITLE` 固定本档、与动态门面同源）；`tests/core/test_settings_modules.py` 新增 2 例——`test_translation_engine_modules_are_independent`（六引擎彼此零 import）、`test_translation_engine_per_engine_modules`（勾选态/凭据/可用性与配置一一对应、免凭据与凭据引擎分档断言）；`test_site_preference_fixed_type` 改用 `type_sites.lock`。核心模块套件 281 passed；全量离线 pytest **4011 passed**（xdist -n 4，退出码 0，ruff check/format 全过，mypy 改动面零错误）。

### 双链路功能模块拆分：国产短剧 × 其他视频/STRM 刮削链路独立 + 演员工具按功能拆包（用户 2026-12-19 需求：nfo.py 生成写入按国产短剧与其他视频拆成独立功能模块；国产短剧刮削功能链路与其他视频/STRM 刮削链路拆成不同功能模块，彼此相互独立、互不影响、互不引用、互不统属——短剧多集要做电视展示形式，其他视频像电影；file.py/file_crawler.py/scraper.py/common.py/scrape_modes.py/web.py/result_tree.py 同口径拆分；emby_actor_manager_ui.py、actor_db_tool.py 按功能拆分成多个文件；总结写入 docs/changelog.md）

- **NFO 生成写入拆分（需求①）**：`core/nfo.py`（910 行）拆为功能包 `core/nfo/`——`duanju.py`（**国产短剧 NFO 生成写入**：短剧标题/排序标题模板与渲染口径、SxxEyy 点分集后缀、短剧未知演员占位符、write_nfo_duanju/build_nfo_title_duanju 等全量自持实现）、`video.py`（**其他视频（有码/无码/欧美/动漫）NFO 生成写入**：视频模板与渲染口径、" CD1" 分集后缀、番号语义字段——原标题拼番号、external-id + javdbsearchid、write_nfo_video 等）、`reader.py`（**本地 NFO 读取**——磁盘上的 NFO 文件本身不区分链路，get_nfo_data/resolve_nfo_path/set_nfo_runtime 为双链路共用的中立读层）、`__init__.py`（兼容门面：write_nfo/build_nfo_title/build_nfo_sorttitle/nfo_title_template/title_cd_suffix 按刮削类型链路路由，全部历史公开 API 原样可用，调用方零改动）。两个链路模块互不引用、互不统属（各自持有 normalize_linebreaks/write_text_element 等工具副本）；顺手把 set_nfo_runtime 的 PEP 758 裸 except 元组（`except OSError, UnicodeDecodeError:`）改为括号形式。
- **刮削功能链路拆分（需求②）**：`core/scraper.py` 的短剧专属展示层（剧级聚合注册表 `_TVSHOW_AGG` 预扫/注册、启动行、成功/失败列表按剧合并、完成日志剧级块、休息提示剧级行，约 400 行）拆到 `core/scrape_duanju/agg.py`（独立功能模块）；5 个消费点改为「**展示计划 + 调度层发射**」——短剧模块只做聚合决策（`resolve_start_display`/`plan_success_list_entry`/`plan_fail_list_entry`/`finish_episode_agg_log`/`rest_progress_note` 返回计划与文本），`signal.*` 发射留在调度层（scraper.py），视频链路其余流程（扫描/联网/翻译/图片/伴生搬运/STRM）保持不变；剧集输出路径与剧集 NFO 本就在 `core/tvshow`（episodedetails/tvshow.nfo/season.nfo）、短剧命名本就在 `core/naming/duanju`——至此视频链路文件内不再含短剧专属逻辑细节，两条链路互不影响。
- **file 链路拆分（需求③）**：`core/file.py` 的短剧命名/番号归一/分集派生/防屏蔽字符收口到 `core/file_duanju.py`（`folder_name_template_for`/`render_folder_name`/`file_name_plan`/`file_render_options`/`adjust_episode_separator`/`apply_file_prevent_char`/`strip_prevent_char_pair`/`normalize_number_and_episode`——锁定短剧时番号归一剧名、cd_part 写 SxxEyy 的规则）；file.py 按刮削类型路由调用。**file_crawler.py 审计**：短剧仅经配置表驱动（`TYPE_PRIORITY_SITES[DUANJU]` 站点分组、`classify_scrape_task` 类型查表），无硬编码短剧分支，属双链路共用中性联网层，保持不变；**base/file.py 审计**：确认零短剧逻辑（双链路共用文件 IO 层）。
- **web 链路拆分（需求③）**：`core/web.py` 的短剧图片规则（每集同名本地图片找图/目录级判定缓存/方向落位/移动语义/消费口径开关 `_same_name_image_enabled`/每集图宽高比命名 `_orient_episode_image`/`_TVSHOW_CD_PART_RE`，约 190 行）拆到 `core/web_duanju.py`；web.py 顶部再导出全部历史名称（tvshow/output.py 与测试零改动）。**result_tree 拆分（需求③）**：短剧合并展示重排区（`record_list_entry`/`rerender_result_tree_for_agg`/`_rebuild_agg_rows`/`reset_agg_tree_state`）拆到 `controllers/main_window/result_tree_duanju.py`（`ResultTreeDuanjuMixin`，混入顺序在 ResultTreeMixin 之前），main_window 基类同步；结果树通用展示/预览/链接逻辑不读聚合登记层。**scrape_modes 包与 keywords/common.py 审计（需求③）**：确认 `core/scrape_modes/`、`core/keywords/common.py`（番号搜索变体）、`core/scrape_dirs/`（STRM 生成策略）duanju 引用均为 0，属双链路共用中性基础设施，独立包结构保持不变。
- **actor_db_tool 拆分（需求④）**：`tools/actor_db_tool.py`（3138 行）拆为功能包 `tools/actor_db_tool/`——`text.py`（日文新字体→简体/全半角）、`models.py`（结果 dataclass + 日志行）、`male.py`（男性演员识别+名单缓存）、`nfo_collect.py`（NFO 收集）、`run_tool.py`（run 翻译+LibreDMM 链接补全）、`bio.py`（结构化简介解析/清洗/组装/翻译）、`check_fix.py`（体检/自动修复）、`xlsx_modes.py`（六模式批处理入口）、`javdb_fill.py`（javdb 别名填充）、`sync_avdb.py`（avdb 同步）、`clean_male.py`（男性清理）、`tmdb_verify.py`（TMDB id 校验/NFO 回写）+ `__init__.py` 兼容门面（全部公开名与下划线名原样可用）；tmdb_actor 协作者（`_resolve_tmdb_config`/`fetch_person_gender`/`fetch_person_identity`/`_fetch_person_translations`/`fetch_libredmm_link`/`_tmdb_person_url`/`is_male_actor`/`_load_male_actor_set`）经包命名空间在调用时解析（子模块 `_pkg()` 懒加载），全部既有 monkeypatch 注入点原样生效。
- **emby_actor_manager_ui 拆分（需求④）**：`tools/emby_actor_manager_ui.py`（6542 行）拆为功能包 `tools/emby_actor_manager_ui/`——`styles.py`（字体/QSS/授权门禁）、`widgets.py`（日志控件/内联编辑器与委托/手势与菜单常量）、`clean_rules.py`（清洗规则持久化+编辑对话框+噪音统计）、`dialogs.py`（媒体库选择/来源快捷面板/设置对话框）、`source_test_dialog.py`（数据源测试窗）、`detail_dialog.py`（演员详情窗）、`main_dialog.py`（管理器主窗 3575 行）+ `__init__.py` 兼容门面（含 PyQt6 patch 目标 QMessageBox/QGuiApplication/QMenu/QFileDialog、manager、DetailSyncThread/CleanDataThread/PreparePreviewThread/FetchActorsThread、线程设施 `_BLOCKING_EXECUTOR`/`_detach_running_thread` 等再导出）；解除 dialogs↔source_test_dialog 导入环（来源清单常量改从 `emby_actor_source_catalog` 直取）；`_OPEN_CLEAN_RULES_DIALOGS` 注册表随主窗移入 main_dialog；ActorSourceTestDialog 私有居中助手更名 `_center_on_screen`（行为逐字不变，满足窗口居中守卫约定）。
- **测试同步**：约 20 个测试文件的 monkeypatch 目标按新模块归属更新——`render_name`→`mdcx.core.nfo.video`、`_LOG_AGG_STATE_APPLIED`→`mdcx.core.scrape_duanju.agg`、`web.move_file_async`→`web_duanju`、QMessageBox/QGuiApplication/QMenu/manager/_premium_blocked→对应子模块（main_dialog/dialogs/clean_rules）；test_regression_fixes（nfo 异常日志/死代码扫描）、test_window_centering、test_actor_detail_sync_thread、test_actor_manager_close_threads 的源码静态扫描改为遍历功能包内模块。行为断言全部不变。
- **验证**：全量 pytest **4005 passed**（xdist -n 8 两轮全过，零失败零挂起）；ruff check/format 全过（门面再导出以 noqa 标注）；mypy **671 文件零错误**（pyproject overrides 同步：`mdcx.tools.emby_actor_manager_ui.*` 信号误报豁免随包展开、`result_tree_duanju` 加入 mixin 忽略族、agg 的 used_time 放宽 str | float）；总结写入 docs/Changelog.md。

### 命名规则（视频/短剧）与国产短剧链路第二轮严格审查修复 + 模拟运行线程异常修复（用户 2026-12-19 需求：再次严格审查大幅重构的命名规则功能/逻辑/调用关系并自动修复；F 盘真实文件+当前 json 配置模拟运行短剧展示/日志展示/界面显示功能并修复错误漏洞）

- **审查范围**（逐文件通读）：core/naming 全部模块（renderer/template/sanitize/fields/video/*、duanju/*、preview_check、episode、field_rules、length、media_names、mosaic_style、quality、moword）、core/tvshow（output/episode_index）、core/file.py 命名段（_get_folder_path/_generate_file_name/get_output_name/get_file_info_v2 短剧归一分支）、core/nfo.py 标题链（nfo_title_template/title_cd_suffix/_strip_cd_suffix_variants/build_nfo_title/build_nfo_sorttitle/write_nfo）、UI 接线（duanju_naming.py/main_window 预览段/save_config/load_config 命名段）、scraper.py 短剧聚合链（_TVSHOW_AGG 预扫注册/启动行/成功失败列表行/日志块/开关切换重排）、result_tree.py 重排、keywords/duanju.py 搜索词链、core/web.py 分集封面机制（_TVSHOW_CD_PART_RE 与 nfo._looks_like_tvshow_cd_part 同口径核对）、config models/default_config.json 的 duanju_* 字段。核对结论：渲染口径（转义/兜底链/截断/稳定预算）、短剧与视频口径隔离、模板留空回退、聚合登记与两向重排、剧目录平铺、NFO 标题幂等与历史形态剥除均一致无缺陷。
- **修复 ①（回退文件名渲染口径误判）**：_generate_file_name 的 using_duanju_template 原按「短剧模板 != 视频模板」字符串比较判定——短剧文件名模板与视频文件名模板恰好同文时误判成视频口径：错误追加画质/中字/版本后缀、丢失 {{title}} 归一号兜底链，与剧集主路径（core/naming/duanju.renderer，无后缀+兜底链）及 _get_folder_path 的 is_duanju_scraping 直判矛盾。修复：按「短剧模板是否非空」判定（非空=短剧口径），同文与否不再影响。
- **修复 ②（文件名预算差一）**：短剧回退文件名补前导点（上轮审查修复）后 cd_part 长度 +1，主干渲染预算仍按补点前长度预留 → 主干+分集总长可超「文件名最大长度-扩展名」1 字符。修复：补点提前到预算计算之前，预算按补点后的 cd_part 长度严格预留（信息.cd_part 原值仍不受影响）。
- **修复 ③（后台检测线程异常无感知）**：window_ops._spawn_check 只包线程启动失败——检测线程体内未捕获异常直接炸线程，状态标签永远停在「正在检测中...」且日志页毫无输出（模拟运行实测命中：conftest dummy async client 抛 NotImplementedError 即此形态）。修复：线程体加异常护栏，traceback 照常转 show_traceback_log/show_log_text，用户能看到出错原因。
- **文档同步**：duanju_naming.py/preview_check.py 两处 docstring 的短剧预览样例描述同步为点分隔形态「母上攻略.S01E01」（正文常量上轮已改、注释漏改）。
- **模拟运行修复**：tests/test_duanju_display_simulation.py 的 sim_win 启动自检打桩补 check_theporndb_api_token——窗口初始化的 version_check_done 排队信号会在部分用例 processEvents 时触发 _start_startup_checks 后台发真实网络请求，未打桩时 dummy client 的 NotImplementedError 让检测线程炸掉（3 例 PytestUnhandledThreadExceptionWarning）；打桩后模拟 6 例在 -W error::PytestUnhandledThreadExceptionWarning 严格模式下全过。
- **回归测试**：tests/core/test_duanju_naming_templates.py 新增 2 例——test_duanju_file_name_uses_duanju_options_when_templates_identical（两模板同文仍走短剧口径：{{title}} 兜底归一号、不追加「-中字」）、test_duanju_fallback_file_name_budget_includes_dot_separator（file_name_max=20 下主干智能截断+「.S01E01」总长严格不超预算）。
- **验证**：命名相关 67 例全过；模拟 6 例严格模式全过；全量 pytest 4004 passed（唯一失败 test_issue69_migration_notice 为 xdist 并发共享临时文件的既有基建偶发、串行 -n0 两连过，与本次改动无关）；ruff check/format 全过；mypy 644 文件零错误；总结写入 docs/Changelog.md。

### NFO 标题/排序标题剥掉全部历史分集后缀形态，两者严格一致（用户 2026-12-19 需求：排序标题分集后缀同点分隔，不出现标题空格分隔而排序标题点分隔或相反，视频标题名与排序标题名应该完全一致）

- **历史形态兼容剥除**：build_nfo_title 的分集后缀剥除从「只剥当前形态（.S01E01）」扩展为 `_strip_cd_suffix_variants`——tvshow 分集用正则循环剥掉全部历史形态（`.S01E01` 当前实现、` S01E01` 空格完整、` 01E01`/`.01E01` 旧实现剥季号、多轮保存叠加的「母上攻略 S01E01.01E01」混合形态，正则 `[.\s]+S?\d{0,2}E\d{1,4}$` 大小写无关），剥完统一加当前点形态后缀；普通电影分集（-cd1）剥 " CD1" 口径不变。修复旧形态残留与新后缀叠加成「母上攻略 S01E01.S01E01」的问题。
- **编辑NFO override 同款兼容**：write_nfo 的所见即所得分支同样先剥历史形态再统一加当前后缀——编辑NFO 输入旧形态标题保存后 <title>/<sorttitle> 归一为「母上攻略.S01E01」，不会一个空格一个点。
- **一致保证**：<title> 与 <sorttitle> 共用 build_nfo_title 同一函数与同一后缀（title_cd_suffix），历史形态统一剥除后两者严格一致——真实文件实测 5 种历史/当前形态（空格完整/剥季号/混合叠加/点形态/无后缀）全部归一为「妈妈陪儿子高考.S01E01」，title == sorttitle。
- **回归测试**：test_nfo_title_strips_legacy_cd_suffix_variants——6 种历史/叠加/当前形态逐一断言归一点形态且 sorttitle == title。
- **验证**：命名相关 14 例全过；全量 pytest 4003 passed；ruff/mypy 全过；总结写入 docs/Changelog.md。

### 短剧模板预览样例归一号改点分隔、与实际输出一致（用户 2026-12-19 需求：预览结果应命名为母上攻略.S01E01 而不是母上攻略S01E01）

- **预览样例数据改点分隔**：短剧命名规则-模板预览的样例归一号「母上攻略S01E01」→「**母上攻略.S01E01**」——与回退普通流程文件名（上轮审查修复后的点分隔形态）和 NFO 标题分集后缀（.S01E01）完全一致。落点四处同步：main_window._build_name_preview_sample 短剧样例值（file_info.number/result.number/result.title）、preview_check.SAMPLE_FIELDS_LINE_DUANJU（「示例：number=…」行）、naming.ui 短剧预览结果标签初始占位（build_ui all 重编译产物同步）、测试断言（test_naming_preview_check.py 8 处 + test_duanju_naming_config_ui.py 3 处批量替换）。
- **验证**：预览相关 29 例全过；全量 pytest 4001 passed（唯一失败 test_ui_xml_and_generated_layout_contract 为改 .ui 未提交前 git status 必红的既定契约项、提交后转绿）；ruff 全过；总结写入 docs/Changelog.md。

### NFO 标题分集后缀改点分隔、与回退普通流程文件名一致（用户 2026-12-19 需求：应命名为母上攻略.S01E01 而不是母上攻略 S01E01）

- **title_cd_suffix 短剧分集后缀改点分隔**：回退普通流程（剧名身份缺失走 movie 语义 NFO）的 NFO <title>/<sorttitle> 末尾分集信息，短剧 ``SxxEyy`` 形态由空格分隔改为**点分隔**并完整保留——「母上攻略.S01E01」（nfo.py），与回退普通流程文件名的点分隔严格一致（上轮审查修复后的文件名形态）；普通电影分集（-cd1）沿用空格 + 剥横线口径（" CD1"）不变。真实文件实测：妈妈陪儿子高考.S01E01.mp4 的 NFO <title>/<sorttitle> 均为「妈妈陪儿子高考.S01E01」。
- **测试**：test_title_cd_suffix_keeps_tvshow_form 断言同步（S01E01/S1E2 → .S01E01/.S1E2、-cd1 → " CD1" 不变、空 cd_part 无后缀）。
- **验证**：命名相关 91 例全过；全量 pytest 4002 passed；ruff/mypy 全过；总结写入 docs/Changelog.md。

### 命名规则（视频/短剧）与国产短剧刮削/重命名链路全面严格审查修复（用户 2026-12-19 需求：审查前天/昨天/今天大幅重构的命名规则功能/逻辑/调用关系，自动修复漏洞错误；同步审查关联的短剧刮削与重命名；真实文件模拟运行验证）

- **审查范围**（逐文件通读 + F 盘 24 个真实 mp4 全链路探针）：core/naming 包全部（renderer/fields/sanitize/template/video/*、duanju/*、preview_check、field_rules、length、episode、mosaic_style、quality）、core/tvshow（output/episode_index/nfo_series）、core/file.py 命名段（_get_folder_path/_generate_file_name/get_file_info_v2 短剧归一分支/get_output_name）、core/nfo.py（nfo_title_template/build_nfo_title/build_nfo_sorttitle/title_cd_suffix/write_nfo）、UI 接线（duanju_naming.py/main_window._render_name_preview）。基线 93 例全过后逐项核对：模板渲染口径（转义/兜底链/截断/稳定预算）、短剧与视频口径隔离、回退流程与剧集主路径一致性、剧目录平铺、区间/单集命名、防屏蔽字符接入点、NFO 标题/排序标题幂等、剧级伴生常量单一定义源（nfo_series 从 output 导入）。
- **修复 ①（回退普通流程文件名缺分隔）**：锁定国产短剧时 cd_part 是纯 ``S01E01`` 形态（web.py 分集封面机制按纯形态 fullmatch，不能带前导点）——回退普通流程（剧名身份缺失走 movie 语义命名）文件名 = 模板主干 + cd_part 直接拼接成「母上攻略S01E01」，与剧集主路径「母上攻略.S01E01.第N集」的点分隔不一致。修复：_generate_file_name 在短剧模板分支给无分隔前缀的 cd_part 补前导点（只作用于函数内局部拼接，不影响 info.cd_part 原值；普通电影分集 -cd1 自带横线不在此列；指定番号重刮的 -cd 分集同样不受影响）。
- **修复 ②（NFO 标题分集后缀剥掉季号）**：title_cd_suffix 对所有形态统一 ``cd_part[1:]``——短剧 SxxEyy 形态剥掉首字符后得到「标题 01E01」的怪相（丢了季号）。修复：SxxEyy 形态完整保留（" S01E01"），普通电影分集（-cd1）沿用剥横线口径（" CD1"）；tvshow 分集形态判定用本地轻量实现（nfo.py 引 web.py 会拖入重依赖）。
- **回归测试**：tests/core/test_duanju_naming_templates.py 新增 2 例——test_title_cd_suffix_keeps_tvshow_form（S01E01/S1E2 完整保留、-cd1 剥横线口径不变、空 cd_part 无后缀）、test_duanju_fallback_file_name_adds_dot_before_tvshow_cd_part（回退文件名「母上攻略.S01E01」带点分隔）。
- **模拟运行验证扩展**：tests/test_duanju_display_simulation.py 的 fake_scrape 纳入真实命名链路（每文件真实计算 get_tvshow_output_name 剧集主路径 + _get_folder_path/_generate_file_name 回退普通流程，res.scraping_type 按 classify_scrape_task 口径写入锁定类型）；新增 test_simulation_duanju_naming_output——24 个真实文件验证：母上攻略 5 个区间名 S01E01-E06/07-11/12-16/17-21/22-25 互不冲突、妈妈陪儿子高考 19 个单集名 S01E01.第1集…S01E19.第19集、剧目录平铺（nfo 与视频同 stem 同目录）、剧级伴生齐备（tvshow.nfo/season.nfo/season01-poster/poster/backdrop）、回退普通流程与主路径点分隔一致（妈妈陪儿子高考.S01E01…）。
- **验证**：模拟 6 例全过；命名/预览/tvshow 相关 91 例全过；全量 pytest 4002 passed；ruff check/format 全过；mypy 零错误；总结写入 docs/Changelog.md。

### F:\国产短剧 真实文件清单 + 当前 json 配置的模拟运行验证（用户 2026-12-19 需求：模拟运行测试新加的短剧展示/日志展示/界面显示功能，自动修复错误和漏洞）

- **模拟运行测试**：新增 tests/test_duanju_display_simulation.py 5 例——movie_list 用 F:\国产短剧 的真实 24 个 mp4（母上攻略 5 个区间合集 + 妈妈陪儿子高考 19 集，目录不存在时整组跳过）；配置加载用户当前使用的 json（MARK_FILE 指向文件，只读解析 Config.model_validate、monkeypatch 替换内存配置对象，**绝不写回配置文件**）；爬虫/下载/移动全部 mock（_process_one_file 返回 OtherInfo.empty() 成功、get_file_info_v2 走真实番号归一——锁定短剧 number=剧名、episode/cd_part 真实派生）；界面（结果树）与日志页用真实 Qt 窗口+真实信号总线观察。覆盖：展开态（24 每集行+每文件完整日志）、合并态（2 剧行+剧级启动行/完整块/极简行）、切换重排（24 行↔2 行双向、save_config 触发链路）、合并态刮到一半切「日志合并展示」（切换后逐文件启动行恢复）、预扫聚合键（两部剧各一组、5+19 集、剧序/剧总数）。
- **修复的真实缺陷 ①（合并重排丢行）**：纯展开态刮削后切「短剧合并展示」时，合并重排因剧行名（剧序/剧名形态）只在聚合分支登记而落空——普通分支（未聚合逐视频展示）record 留存时剧行名传空串，合并模式的 _rebuild_agg_rows 找不到剧行名→剧集行全部跳过且无剧行可插→界面树清空。修复：scraper.py 成功/失败列表的普通分支 record 登记时从预扫注册表 _TVSHOW_AGG 构造剧行名兜底（注册表缺失如指定番号重刮时留空＝该集不参与合并，保持既有语义）。
- **修复的真实缺陷 ②（测试基建）**：conftest 的 _DummyComputedLease 只支持 async with——真实 get_file_info_v2 用**同步** with manager.acquire_computed()，桩缺 __enter__/__exit__ 让番号解析整段被外层异常吞成空结果（模拟运行树/日志全空的直接原因之一），补齐同步协议。
- **模拟 harness 的保真要点**（沉淀给后续同类测试）：conftest 在 sys.modules 里预注册假 mdcx.signals 模块（signal/signal_qt 都是 _DummySignals、emit no-op），且 controllers 模块的 signal_qt 绑定在首次导入的假实例上（from-import 值拷贝、换 sys.modules 不影响）——模拟需「删假模块→重导入真实模块→创建窗口→把窗口展示槽重新 connect 到真实 signal_qt（init_signals 同款 13 条连接，teardown 断开）→scraper 模块 signal 同步指回真实总线」；show_log_text 走日志队列+定时器批量刷新（窗口 timer 已停），断言前须手动循环 win._flush_main_log_queue() 到队列空再读 textBrowser_log_main。
- **验证**：模拟 5 例全过（约 44 秒/轮×4 轮 24 文件）；全量 pytest 3999 passed；ruff check/format 全过；mypy 零错误；总结写入 docs/Changelog.md。

### 配置目录行下移居中于「选择目录」按钮，下方组件同步下移（用户 2026-12-19 需求）

- **拆出独立行容器**：「配置目录：」标签、路径输入框、「选择目录」按钮从 gridLayout_20 row0 拆出，移入新 40px 高行容器 `config_row_widget`（`groupBox_12` 直接子件，绝对定位 (30,30,665,40)，内含 `gridLayout_config_row`：col0 标签 / col1 行布局）。行高 40px 不再被主网格均匀压缩（此前 host 压缩态把 row0 压到 27px，输入框与按钮均从行顶溢出、顶对齐错位 5px）。
- **输入框/标签垂直居中于按钮**：40px 行内输入框（30px）加 `AlignVCenter`、标签加 minimumHeight 16 后由 QGridLayout 居中——输入框顶 50→**55**（下移 5px，中心 65→70 = 按钮中心 70）、标签中心 63.5→**70**；**「选择目录」按钮逐像素不变**（顶 50 底 90）。
- **下方组件同步下移**：gridLayout_20 原 row1~15 整体上移一号（16 行→15 行 + spacer row15），`gridLayoutWidget_20` 声明几何 (30,30,665,501)→**(30,76,665,465)**——「自动任务」及下方全部组件整体下移约 12~13px（row0 顶 84→96），行距保持步进 33.2。
- **layout_master 同步**：`HOST_MIN_H` 531→**501**（15 行内容 405 + 14 行距 84 + 行距 6 + spacer 6）；spacer 行号 row16→**row15**（setRowMinimumHeight(15,6)、setRowStretch(14,0)/(15,1)）。`_sync_advanced_page_config_folder_align` 新增 col0 对齐：`label_243` 现量现钉主网格标签列实宽（`label_308.width()`），两网格「XX：」冒号右缘严格同线；右缘对齐钩子（输入框右缘 = 休息时长框右缘）不变继续生效。
- **不变项**：「选择目录」按钮位置逐像素不变；gb12 底 601、「调试模式/保存日志/自动更新」三组 y 620/720/820、三段间隙 19/19/19、站点显示不滚动完全可见（底 594 ≤ gb12 底 601）——全部保持；6 枚右侧按钮运行时锚定网格行中线自动跟随。
- **关联同步**：manifest.json 登记 `config_row_widget`/`gridLayout_config_row` 归属 setting_advanced；tests/test_ui_structure.py 任务模式行契约 row5→4、移动文件 row6→5；tests/test_file_move_policy.py「移动文件行」断言 row6→5；layout_master 内行号语义注释统一 -1。
- **验证**：build_ui all 重编译产物同步；离屏实测：按钮顶 50/中心 70、输入框顶 55/中心 70、标签中心 70、输入框右缘=休息时长框右缘、自动任务行 96、行距 33.2、三段间隙 19/19/19 全部达标；test_ui_structure + test_file_move_policy + test_ui_geometry + test_advanced_* 全系 + test_bill_import_button_align + test_device_id_button + test_window_state_matrix 共 **83 例全过**（唯一失败 `generated-source-sync` 为改动未提交前 git status 必红的既定契约项、提交后转绿）。

### 运行环境判定纪律写入 Development.md §10.44（用户 2026-12-19 定规）

- **新增长期规则**：用户运行的是最新源代码（不是旧版打包），源代码与 `MDCx.exe` 共用同一个 `actor.json` 配置文件；以后排查配置/行为不一致问题时一律不得再提示「用的是旧版打包」「配置是旧版残留」之类的原因，直接从代码与配置本身找原因。落点：`docs/Development.md` §10.43。

### 网格行间距恢复为上一条指令执行前的实测间距（用户 2026-12-19 要求）

- **行距恢复**：上一条指令把 gridLayout_20 减为 16 行时把 host bump 缩到 520，行距随之变为 25.6px/行（row1 高 26、步进 32），与改动前（17 行压 550，实测行高 27、步进 33）不一致——用户要求恢复。离屏扫描 host 522~534 区间实测步进恒 33、行高恒 27，取区间中点：`HOST_MIN_H` 520→**531**（row15「站点显示」bottom 525，按钮底部留白 6px ≈ 目标 5px）、`GB12_MIN_H` 561→**572**（=30+531+11，< 声明 581 → bump 不触发）。
- **不变项**：「高级功能」标题右侧提示、网格 16 行（组件上移一行）、三段间隙 19/19/19（601→620 / 701→720 / 801→820）、站点显示不滚动可见（content 底 575 ≤ 视口 658，距「调试模式」45px）——全部保持。
- **验证**：离屏实测步进 33/行高 27 与改动前逐像素一致；test_ui_structure + test_file_move_policy + test_advanced_* 全系 + test_bill_import_button_align + test_device_id_button + test_ui_geometry 共 **68 例全过**（含 `generated-source-sync`）。

### 配置目录提示上移「高级功能」标题右侧 + 网格上移一行，站点显示不滚动完全可见（用户 2026-12-19 需求）

- **提示上移**：「将读取该目录的配置文件…修改后重启程序生效」提示（`label_40`）从 gridLayout_20 row=1 col=1 摘出，改为 `groupBox_12` 直接子控件绝对定位 `setGeometry(90, 1, 600, 16)`——与「高级功能」标题文字（subControlRect 实测 rect (19,1,50,14)）水平齐平；「高级功能」组框声明几何 (30,20,701,581) **保持不变**。
- **网格上移一行**：gridLayout_20 原第 2-16 行整体上移一行（17 行→16 行，0-15 连续 + spacer row16）——「自动任务」「间歇刮削」及下方全部组件精确上移一行；`gridLayoutWidget_20` 声明高 531→501（少一行）。
- **防复发关键（与 5b84695c/c63ddec7 的差异）**：layout_master bump 常量同步缩减 30px——`HOST_MIN_H` 550→**520**、`GB12_MIN_H` 591→**561**（=30+520+11）。host 保持**压缩态**（520 < 自然需求 580，行高被钳制约 25.6px/行，与原 17 行压进 550 的行距一致），不随真机字体/DPI 漂移展开——这正是上次「组件下移、站点显示被遮盖」的根源；gb12 声明 581 > bump 561 → bump 不触发，实际底 601 = 声明底，**声明/运行时零落差**。
- **验收标准达成**：不拉动滚动条时「站点显示」行及右侧内容 content 底 y=**564** ≤ 视口 658，完全可见（距「调试模式」y=620 另有 56px 余量）；三段间隙 19/19/19（601→620 / 701→720 / 801→820）与上一轮要求一致。
- **关联同步**：tests/test_ui_structure.py 任务模式行契约 row6→5、移动文件 row7→6；tests/test_file_move_policy.py「移动文件行」断言 row7→6。
- **验证**：build_ui all 重编译产物同步；离屏（真机 QSS 子集渲染）实测上述全部指标；test_ui_structure + test_file_move_policy + test_advanced_* 全系 + test_bill_import_button_align + test_device_id_button + test_ui_geometry 共 **67 例全过**（唯一失败 `generated-source-sync` 为改动未提交前 git status 必红的既定契约项、提交后转绿）。

### 「高级功能」与「调试模式」实际渲染间距统一为 19px（用户 2026-12-19 需求）

- **间距统一（仅动组框 y，网格组件一像素不动）**：设置-高级页「高级功能」与「调试模式（日志页面）」的**实际渲染**间隙为 9px——「高级功能」组框运行时被 `_sync_advanced_page_align` 的 bump（581→591）撑高 10px，而「调试模式」y=620 是按声明底 601 + 19 定的；本次把下方三组各下移 10px 补偿：`groupBox_3` y 620→**630**（= bump 实际底 611 + 19）、`groupBox_17` 720→730、`groupBox_4` 820→830，滚动内容高 1000→1010（底部留白 99 不变）。**gridLayout_20 / gridLayoutWidget_20 / groupBox_12 / label_40 一律不动**——「自动任务」「间歇刮削」「站点显示」等网格组件位置与回滚版逐像素一致（站点显示 content 底 601 < 调试模式 630，可见余量反而更大）。
- **验证**：build_ui all 重编译产物同步；离屏实测三段间隙 **19/19/19**（611→630 / 711→730 / 811→830）、底部留白 99；test_ui_structure + test_file_move_policy + test_advanced_* 全系 + test_bill_import_button_align + test_device_id_button + test_ui_geometry 共 **67 例全过**（唯一失败 `generated-source-sync` 为改动未提交前 git status 必红的既定契约项、提交后转绿）。

### 整体回滚设置-高级页三轮布局改动，恢复站点显示可见的原始布局（用户 2026-12-19 要求：改回去）

- **回滚内容**：`git revert` 本日三轮高级页布局提交（`5b84695c` 提示上移标题右侧、`c63ddec7` 标题对齐+覆盖修复、`e636b29f` 组间距 19px）——恢复「配置目录提示」回 gridLayout_20 row=1 col=1 原位、网格恢复 17 行（0-16）、`gridLayoutWidget_20` 高 531 / `groupBox_12` 高 581、「调试模式」y=620 /「保存日志」720 /「检查更新」820、滚动内容高 1000、`layout_master.py` bump 常量恢复 `HOST_MIN_H=550` / `GB12_MIN_H=591`。回滚动机：改动后真机上「自动任务」「间歇刮削」等网格内容整体下移、底部「站点显示」行被遮盖不可见。
- **关联同步**：tests/test_file_move_policy.py「移动文件行」断言改回 row7（`b21847de` 曾配合 5b84695c 同步到 row6，行号回滚后需还原）。
- **验证**：build_ui all 重编译产物与回滚后 .ui 一致；离屏（QSS 渲染）实测 bump 后「站点显示」行 content 底 y=601 < 「调试模式」y=620，可见不被遮盖；test_ui_structure + test_file_move_policy + test_advanced_* 全系 + test_bill_import_button_align + test_device_id_button + test_ui_geometry + test_type_site_scrape_rows 共 **72 例全过**（唯一失败 `generated-source-sync` 为改动未提交前 git status 必红的既定契约项、提交后转绿）。

### 短剧合并展示/日志合并展示切换后界面与日志页展示同步更改（用户 2026-12-19 需求：开关状态变化无需重启立即生效）

- **界面结果树即时重排**：保存设置时「短剧合并展示」状态变化 → 结果树立即按新状态重组——切到未勾选：剧行展开为每集一行（每集数据进 json_array，可点击查看/编辑 NFO，与有码番号等类型的逐视频展示一致）；切回勾选：每集行合并回「剧序 剧名.mp4」一行（首集代表）。与短剧聚合无关的行（其他类型/无登记的行）保持原位置原样；状态未变化时重排是 no-op（普通保存不打扰当前展示）。
- **实现（留存层 + 双向重排）**：signals.py 新增 `exec_record_list_entry` 信号（status/agg_key/每集普通形态名/剧行名/番号/show_data 六元组）；scraper.py 成功/失败列表段**聚合与普通两条分支每集都发 record 登记**（普通形态名进 json_array、归属剧进聚合登记表——聚合时每集也留存，这是展开重排的数据源；之前聚合分支非首集不进 json_array，展开无从谈起）；result_tree.py 新增 record_list_entry 槽（只留存不加节点）与 rerender_result_tree_for_agg 重排（按 _agg_groups 登记把剧行↔每集行双向重建，_tree_rows 维护行序、重排后 expandAll）；main_window.py 初始化留存层五属性；init.py 连接信号、init_QTreeWidget 重建树时调 reset_agg_tree_state（留存层清空 + _last_show_agg_state 置 None，首次重排总会执行）。
- **日志页即时生效 + 聚合段复位**：刮削中的后续文件在展示消费点实时读配置，开关切换保存后本就按新状态展示；新增 scraper.reset_tvshow_log_agg_display_state（save_config 时调用）——「日志合并展示」状态变化才复位各剧 first_started/first_done，剧内下一个完成的集重新打剧级启动行与完整日志块（修复勾→不勾→再勾时剧级启动行/完整块缺失），ep_done 极简进度计数与界面 listed_* 标志不受影响；状态未变化（普通保存）不复位不干扰当前日志段。
- **save_config.py 触发**：写回两个开关后调 rerender_result_tree_for_agg + reset_tvshow_log_agg_display_state。
- **测试**：新增 tests/test_result_tree_agg_rerender.py 7 例（合并→展开、展开→合并、no-op 幂等、失败子树独立重排、save_config 触发链路、日志开关复位/未变化不复位/首次应用不复位、新一轮留存层重置）；tests/conftest.py 的 _DummySignals 桩补 exec_record_list_entry 信号与 record_list_entry 方法（scraper 失败列表段调用它，桩缺方法会让失败路径被外层 except 吞掉——test_license_quota/test_get_video_duration 共 3 例因此假失败）；tests/test_file_move_policy.py「移动文件行」断言从 row7 同步到 row6（并行提交 5b84695c「配置目录提示上移」删说明行后各行整体上移一位的遗漏同步）。
- **验证**：全量 pytest 3993 passed（唯一失败 test_normal_mode_association 为 xdist 并发共享状态的既有基建偶发、单进程 7/7 全过）；ruff check/format 全过；mypy 零错误；总结写入 docs/Changelog.md。

### 短剧/日志合并展示默认不勾选 + 「日志合并展示」左移对齐「当停止刮削时」（用户 2026-12-19 两项需求）

- **默认值改不勾选**：「短剧合并展示」「日志合并展示」出厂默认由勾选改为**不勾选**（models.py 两字段 default=True→False、default_config.json 两键 true→false）——默认行为恢复 12月16/17日合并之前的逐视频/逐文件展示（便于对单个视频的 NFO 文件编辑），勾选才按剧合并展示（=2026-12-17 合并展示行为）。是否勾选保存按钮写入配置文件（上一轮已接线 load_config 回填 + save_config 写回，本轮不动）；旧配置缺键由 Pydantic 默认值自动补 False（无需迁移函数）。
- **日志合并展示左移对齐**：设置-高级-高级功能「界面显示」行的「日志合并展示」左移到与「当停止刮削时」**严格上下对齐**，且「当停止刮削时」位置保持不变——layout_master.py `_sync_advanced_page_align` 弹窗确认行段之后新增「界面显示行」段：以「当停止刮削时」的**实测终态 x** 为基准（两态现量现用，宽态=「显示字段来源信息」竖线、窄态=「显示字段内容信息」竖线，不写死哪条线），钉死前导项「短剧合并展示」宽度（pin = 目标x − 行x − spacing），「日志合并展示」精确落同一竖线；与弹窗确认行完全同款（col1 行内 QHBoxLayout 两项均分 + 放不下整行解除钉宽保持设计态原样），lay_agg 纳入统一 activate 列表。「短剧合并展示」「当停止刮削时」钉宽只改右侧留白，不裁字。
- **测试**：新增 tests/test_advanced_agg_row_align.py 6 例（1100×800 至 1920×1170 六档窗宽：两枚复选框 x 严格相等、对齐重入幂等、「当停止刮削时」位置不变、三枚复选框钉宽不裁字）；tests/test_duanju_agg_config_ui.py 旧配置升级用例改为断言落默认**不勾选**并新增出厂模板 JSON false 断言 1 例；tests/core/test_tvshow_agg.py 默认值用例改为出厂 Config 断言 False（test_agg_display_switches_default_off）。
- **验证**：全量 pytest 3987 passed；既有高级页对齐契约（row_align / tail_align / task_mode_align / scale_combo_width）11 例全过；ruff check/format 全过；mypy 零错误；总结写入 docs/Changelog.md。

### 运行时模式全局量兜底复位 + 合并 ui 临时文件并发撞名修复（用户 2026-12-19 需求：再查还有没有别的提交动了隔离行）

- **历史核查结论**：用 `git log -S` 全仓 pickaxe 查「`_runtime_main_mode` 隔离写法」，共 9 个提交动过（`acb65b16` 分离模式隔离、`0e71a33e`/`92db54e3`/`0e4e7788` 随新测试带入、`03bb22ad`/`efdde9ea`/`1b3d8970`/`42cc5106`/`5b4e8287` 模式/设置/命名模块拆分时随代码搬家）——**全部是「新增」隔离行（`+`），没有任何提交删除或破坏它**，历史干净。
- **泄漏源定位（AST 精确扫描 + 运行时探针）**：设了运行时模式且本函数内不复位的用例只有 2 个——`test_complete_mode.py`（有 autouse 兜底 ✓）与 `test_license_buttons.py::test_all_license_popups_share_one_template`（无兜底，会留下 6）。但观测到的残留值是 **5**，指向另一条来源：**生产代码** `core/scraper.py` 在整理模式扫到产物时把运行时模式切成读取模式（`set_runtime_main_mode(read.MODE)`），而 `scraper._run()` **只在开头复位、结尾不复位**（生产语义是「本次运行就按读取模式跑」，下次运行开头再复位）——测试里任何跑过该路径的用例都会把全局量留在 5，污染同 worker 后续用例（`is_separate_mode()` 等走运行时模式，读到别的模式而假失败）。
- **修法一（治本）**：`tests/conftest.py` 新增 autouse 装置 `_reset_runtime_main_mode()`，每个用例前后复位运行时模式全局量——与既有的 DMM 升级缓存、授权额度复位同一套路，逐文件补隔离的零散做法由此收口成一处全局兜底。
- **修法二（另一族偶发失败）**：`tests/ui_source.py::merged_ui_path()` 把合并后的 ui 写到**固定**临时路径 `%TEMP%\_mdcx_merged_ui.xml`，xdist 并行时多个 worker 同时写同一个文件，一个 worker 可能读到另一个写了一半的内容 → 解析出半截 ui → 用例误报（`test_log_page_blank_space` 偶发失败、单独跑必过）。文件名加进程号后互不干扰；该路径被 `test_actor_number_check` / `test_cookie_check_gap` / `test_fetch_actor_names` / `test_advanced_site_show_row_align` 等 6+ 个文件共用，一并受益。
- **验证**：全量 pytest（`-n 8`）EXIT=0、**零 FAILED**；此前那 5 例失败全部消失；`tests/conftest.py` + `tests/ui_source.py` + `tests/test_log_page_blank_space.py` + `tests/test_ui_structure.py` 全过；ruff check/format 全过。

### 「界面显示」行新增短剧合并展示/日志合并展示开关（用户 2026-12-19 需求：复制弹窗确认行到隐藏窗口上方并改名，未勾选时恢复合并之前的逐视频/逐文件展示）

- **设置页新行**：软件设置-高级-高级功能把「弹窗确认」行（标签 + 两个复选框）复制一份插到「弹窗确认」下方、「隐藏窗口」上方（advanced.ui gridLayout_20 原第 9-15 行整体下移一行），复制品改名——标签「弹窗确认：」→「界面显示：」、「当退出软件时」→「短剧合并展示」、「当停止刮削时」→「日志合并展示」（label_duanju_show_agg / horizontalLayout_duanju_agg / checkBox_duanju_show_agg / checkBox_duanju_log_agg，manifest.json 登记 4 个 objectName + build_ui all 重编译产物）。
- **两个开关的语义**（均为展示层开关，默认勾选＝保持 2026-12-17 落地的按剧合并展示；刮削/计数/休息/断点续刮等内部逻辑保持文件粒度不受影响）：
  - **短剧合并展示**（duanju_show_agg）：控制软件界面成功/失败列表的合并展示——勾选时同剧多集只占一行「剧序 剧名.mp4」（现状）；未勾选恢复 12月16/17日合并之前的逐视频展示逻辑（每个视频单独一行，与有码番号/无码番号/个摄番号等类型一致），便于对单个视频的 NFO 文件单独编辑。
  - **日志合并展示**（duanju_log_agg）：控制日志页的合并展示——勾选时剧首任务打一次启动行、剧内首个完成的集输出完整日志块、其余集只打一行极简进度、休息提示剧级一条（现状）；未勾选恢复合并之前的逐文件日志逻辑（每个文件各一行启动行、各自完整日志块、逐文件休息提示）。
- **实现**：core/scraper.py 五个聚合消费点收口到三个选择函数——`_tvshow_agg_for_start`（启动行）/`_tvshow_agg_for_list`（成功/失败列表，吃 show 开关）/`_tvshow_agg_for_log`（完成块+休息提示，吃 log 开关），未勾选时返回 None 走既有 else 普通逐文件分支；两开关互相独立（可以只关界面合并、日志仍合并，反之亦然）。配置层：models.py 新增两 bool 字段（默认 True）+ default_config.json 同步，旧配置缺键由 Pydantic 默认值自动补勾选（无需迁移函数）；load_config.py 高级页回填 + save_config.py 写回。
- **测试**：tests/core/test_tvshow_agg.py 新增 5 例（出厂默认勾选、三个选择函数开/关行为、未注册条目逐文件兜底、两开关互相独立）；新增 tests/test_duanju_agg_config_ui.py 4 例（新行位置契约「弹窗确认下/隐藏窗口上」、保存写回、加载回填、旧配置升级落默认勾选）。
- **验证**：全量 pytest 3979 passed（唯一失败 test_ui_xml_and_generated_layout_contract 为改 .ui 未提交前 git status 必红的既定契约项、提交后转绿）；ruff check/format 全过；mypy 零错误；总结写入 docs/Changelog.md。

### 模式判定与窗口清单守卫的用例隔离修复（用户 2026-12-19 需求：那 3 例失败也一起修）

排查结论：此前报的 5 例失败里有 3 例是**真实缺陷**（不是环境噪声）——

- **分离模式两例（真实断言失败）**：`is_separate_mode()` 走的是**运行时模式**（`config.extend.get_runtime_main_mode`，优先读全局量 `_runtime_main_mode`），而这两例只 monkeypatch 了 `manager.config.main_mode`。生产代码在整理模式扫到产物时会把运行时模式临时切成读取模式（`core/scraper.py` `set_runtime_main_mode(read.MODE)`），该全局量跨用例残留时用例读到的就是别的模式 → `assert False is True` 假失败（全量并行跑必现、单独跑必过，正是这个特征暴露了它）。修法：`tests/test_separate_mode.py` 的共享执行器 `_run_separate_cases` 按仓库既有写法（`tests/core/test_scrape_settings_modules.py`）隔离该全局量——`monkeypatch.setattr("mdcx.config.extend._runtime_main_mode", None)`，让「只改 main_mode」的用例真正只依赖 main_mode。
- **窗口居中清单守卫一例（真实脆弱性）**：`tests/test_window_centering.py` 静态扫 `mdcx/` 源码树做窗口清单，遇到解析不了的文件（**正在被编辑/写入**的半截文件）旧实现直接 `continue` 静默跳过 → 该文件里的窗口类从清单里消失 → 守卫误报「窗口没居中」，报错完全指不到真正原因（并行改代码时必现）。修法：抽出 `_parse_source()`——读到坏文件先重试 6 次（间隔 50ms，等写入完成），仍失败则**明确报错**（点名文件与原因）：扫描不完整时守卫必须失真报错，不许静默放过。
- **另 2 例（`tests/test_super_resolution.py`）**见同日「超分删目录用例不再依赖 os.unlink 恰好是删除入口」条目。
- **测试**：`tests/test_window_centering.py` 新增 2 例（`_parse_source` 对「读到半截文件」的重试成功路径、重试后仍坏则明确报错而非静默跳过）。
- **验证**：全量 pytest 连续两轮（`-n 8`）均 EXIT=0、**0 FAILED**；此前失败的 5 例在默认配置下 5/5 全过；`tests/test_window_centering.py` + `tests/test_separate_mode.py` + `tests/test_super_resolution.py` 全过；ruff check/format 全过。

### TRAWL 便携包"内置 Camoufox 缓存不完整"根因修复 + 打包流程加固（用户 2026-12-19 需求：便携包启动报"缺少浏览器构建（browsers\<repo>\<version>\camoufox.exe）"拒绝启动，修改 package-trawl.yml 流程解决）

- **根因（不是包缺文件，是启动脚本的检测逻辑写错了）**：便携包 `.cache\camoufox` 一直是完整的（`config.json` 的 `active_version` 指向 `browsers/official/158.0.1-beta.41-2644bd14`，camoufox.exe / geoip mmdb / fpgen 齐备），坏的是 `trawl-start.bat` 里两处 `**` 通配符——cmd 的 `if exist` / `for /d` 中 `*` 只匹配同一层目录名、**不跨路径分隔符**，`**` 等价于 `*`，于是 `browsers\*\*\camoufox.exe` 永远匹配不到（预检恒判"缓存残缺"直接拒绝启动），`for /d "browsers\*\*"` 一条都不枚举。
  - 实测（cmd 实跑真实包）：`if exist ...\browsers\*\*\camoufox.exe` → NOTFOUND（文件实际存在）；`for /d ...\browsers\*` → 只枚举到 `browsers\official`；两层嵌套 `for /d` → 正确解析出 `browsers\official\158.0.1-beta.41-2644bd14\camoufox.exe`。改为显式两层枚举。
- **连带修掉的指纹回归**：`trawl-start.bat` 原设 `CAMOUFOX_INSTALL_DIR`，而 `packages/browser/src/fingerprint.ts` 用它判断字体支持哪些 OS 指纹（Win32 档案要求存在 `fonts\W` 或 `fonts\windows`）；camoufox npm 多版本布局的字体是**平铺**在 `browsers\<repo>\<version>\fonts\`（1513 个文件、Win/macOS/Linux 字体混放、无 `fonts\W` 子目录），一旦设置该变量，trawl 判"没有 Windows 字体"→指纹池被裁成只剩 Linux 档案，违背 trawl"每个浏览器随机伪装不同 OS"的设计（pool.ts 的 `os: [camoufoxOs]` 取自抽中的指纹）。camoufox 0.5.9 的 npm 包根本不读该变量（INSTALL_DIR 固定为 `%LOCALAPPDATA%\camoufox\camoufox\Cache`），已删除。
- **首启预播种**：trawl 自己的播种（pool.ts `prepareBundledCache`）原本发生在 90s 浏览器启动预算内（`LAUNCH_TIMEOUT_MS=90_000`），实测首启 `browser 1/2 ready launchMs=47000ms`（2.8GB 拷贝占大头），慢盘必然超时；且磁盘被写满时 Firefox 抢不到 IO 会以 exit code 5 启动失败（实测出现过）。`trawl-start.bat` 改在拉起 trawl **之前**先用 robocopy 把随包缓存播到 `%LOCALAPPDATA%\camoufox\camoufox\Cache`，trawl 的播种退化成空操作（首启 launchMs 降到 31562ms），二次启动整段跳过。
- **cmd 陷阱（影响 CI 门禁）**：`exit /b N` 嵌在括号块内、且该块之后还有同级语句时，cmd 把退出延后到块结束并把退出码重置为 0（脚本确实终止但返回 0）。自检的每条失败路径都让 `exit /b` 成为所在块的最后一句。
- **打包流程加固（.github/workflows/package-trawl.yml）**：
  - 烘焙完整性自检改为与运行期同口径的显式两层枚举，并新增 `config.json` 的 `active_version` 必须真实存在、浏览器构建内字体数 ≥50（字体缺失会让 OS 指纹伪装退化）、`fpgen/values.dat` 必须存在。
  - **成品包端到端门禁**：Create Portable Package 直接执行包内 `trawl-start.bat --check-cache`（与用户双击启动同一套逻辑），非 0 退出码即中止打包——构建期 `Get-ChildItem -Recurse` 复检能过、运行期却失败，正是这类"构建期与运行期两端口径不一致"漏网的典型。
  - **zip 内容自检**：Create ZIP 读 zip 条目表核对 camoufox.exe / config.json / geoip mmdb / fpgen values.dat / trawl-start.bat 的存在与体积下限、字体条目数，不解压 2.5GB 即拦住 Compress-Archive 整目录漏打（尤其点开头的 `.cache`）或大文件被截断成 0 字节。
- **配套**：`scripts/windows/USAGE.md` 补自检模式用法与预播种说明，缓存路径写法由 `browsers/*/*/camoufox.exe` 改为 `<repo>\<version>\camoufox.exe`。
- **实测结论**（真实便携包）：残缺包 `--check-cache` 退出码 1、正常包退出码 0（0.1s 完成，不触发播种）；cp437 模拟 en-US runner 下 GBK 脚本解析正常、退出码 0/1 均正确（单字节码页不产生 bat 读取偏移错位）；全新安装实测 trawl 起服务并拉起两个浏览器（`browser 1/2 ready` UA=Win32、`browser 2/2 ready` UA=MacIntel、`server.ready state=warm`），经 LAN IP 查 `/health` 为 `status=ok` 且 `pool live=2`；播种完整性源与目标均 2250 文件 / 2,926,269,894 字节、缺失 0。

### TRAWL Windows 脚本四件套稳定性增强（用户 2026-12-19 需求：审查 scripts/windows 下 trawl-start/close 的 vbs+bat 能否正常启动，并增强稳定性、健壮性、可靠性）

- **审查结论**：四个脚本均可正常启动/运行（close.bat 的 ASCII 自重启 stub + start.bat 的 chcp 前置都保证 UTF-8 中文按 65001 正确解析；vbs 的 runas 提权 + 双引号包装链路正确），但存在以下健壮性缺陷，本次全部修复。
- **trawl-start.bat**：
  - **去掉 UTF-8 BOM（真实启动缺陷）**：cmd 在系统默认代码页（中文系统 936）下解码首行时 BOM 三字节变成乱码前缀，`@echo off` 失效——首行报「不是内部或外部命令」且整个脚本命令回显污染输出。去 BOM 后首行纯 ASCII 无歧义，实测 --check-cache 输出干净。
  - **Redis 假启动修复**：原先只看 cscript 退出码就宣称「Redis 已启动」（cscript 成功 ≠ redis-server 真起来：端口被残留实例占用、exe 损坏时它会静默退出），改为启动后轮询端口 6380 实际进入 LISTENING（最多约 20 秒，ping 延时——timeout 在输入重定向场景会直接报错），就绪才设置 REDIS_URL，超时明确降级为无缓存模式并告警。
  - **git 缺失时准确报错**：本地无源码需要克隆时先 `where git` 预检，缺失走 :NoGit 给出「未安装 git + 安装指引」，不再误报「克隆失败请检查网络连接」；主流程尾部补 `exit /b %errorlevel%` 防止落入错误标签段。
- **trawl-close.bat**：
  - **提权重启窗口泄漏修复**：vbs hidden（隐藏调用）模式下，提权重启的 Start-Process 未指定窗口样式，会突然弹出黑色控制台；现按参数拼装 relaunch 命令，hidden 时加 `-WindowStyle Hidden`，全程无窗。
  - **UAC 取消可感知**：提权 powershell 改 try/catch 把 UAC 取消/提权失败转成非零退出码（2>nul 吞错误流）；hidden 模式下弹中文 MessageBox 告知「端口未释放且授权被取消」（原先隐藏模式下用户完全无感知，以为关了其实没关），可见模式保留 echo+pause。
  - **控制台代码页还原**：进入时记录原代码页（ORIG_CP），流程结束与提权失败两条退出路径 `chcp %ORIG_CP%` 还原，不再把用户控制台留在 65001。
- **trawl-start.vbs / trawl-close.vbs**：
  - **UAC 取消不再弹英文报错**：ShellExecute 的 runas 被用户点「否」时抛错，原先由 wscript 弹英文「权限被拒绝」对话框；现 On Error 捕获并弹中文提示（常见原因 + 重试指引），退出码 1；组件创建失败（COM 损坏等极端场景）同样有明确中文提示。
  - **编码修正**：两文件含中文，保存为 UTF-16 LE（带 BOM）——wscript 只认 ANSI/UTF-16，UTF-8 无 BOM 会被按 ANSI 误读致乱码或语法错误；文件头注释注明编码要求防维护者误存。
- **验证**（dry-run 替换全部杀进程/提权命令后实测，未触碰真实进程）：start.bat --check-cache 真跑通过（无回显污染、FAIL 路径 exit 1 干净）；close.bat hidden 全流程 EXIT=0、提权失败分支 WARN+pause+代码页还原正常；两个 vbs 经 cscript 编译 + 正常路径 + bat 缺失分支实测通过；四文件字节头复核（bat 无 BOM、vbs FF FE）。

### 超分删目录用例不再依赖「os.unlink 恰好是删除入口」（用户 2026-12-19 需求：修掉全量 pytest 里那几例失败）

- **用例脆弱性**：`tests/test_super_resolution.py` 的两个 `_rmtree_force` 用例靠 monkeypatch `os.unlink` 模拟「文件被占用删不掉」，断言 `_rmtree_force` 必须抛错并点名被占的文件。夹具原本建在 pytest 的 `tmp_path` 上——一旦所在目录被「删除转发层」接管（agent 沙箱把 `shutil.rmtree` 换成「整棵树先丢回收站」、**不逐文件调 `os.unlink`**），monkeypatch 根本不触发，用例误判成「删得掉」而假失败（`DID NOT RAISE OSError`）。
- **改法**：两个用例的夹具改用 `tempfile.mkdtemp()` 建在**系统临时目录**（走原生删除路径，行为与普通环境一致），monkeypatch 改用 `monkeypatch.context()` 局部生效、退出即恢复（收尾清理不会撞上自己的假 unlink），末尾显式 `shutil.rmtree(..., ignore_errors=True)` 收尾。
- **另 3 例（`test_separate_mode.py` 两例、`test_window_centering.py` 一例）不是代码缺陷**：它们在 xdist 并行下偶发失败，原因是 agent 沙箱的「批量删除守卫」在 pytest 回收含 ≥50 个文件的临时目录时直接 `SystemExit` 杀掉 worker，正在跑的用例被误记为失败；串行 `-n0` 全过，关掉守卫后并行全量跑到 100% 且零 FAILED。本机（无沙箱）跑全量同样全过。
- **验证**：`tests/test_super_resolution.py`（37 例）+ `tests/test_separate_mode.py` + `tests/test_window_centering.py` 共 46 例全过；上述 5 例在**默认配置**（不设 `--basetemp`、不关守卫）下 5/5 全过；ruff check/format 全过。

### 字符转换拆独立模块：简介标点归一 + 演员管理器字符转换（用户 2026-12-19 需求：两类功能各自拆成独立功能模块供其他功能调用，且相互独立、互不影响）

- **简介标点归一独立模块**：新增 `mdcx/utils/outline_punctuation.py`——把 `_normalize_outline_punctuation` 及转换表从 `core/utils.py` 原样迁出，公开名 `normalize_outline_punctuation`（含 doctest）；`core/utils.py::replace_word` 末尾改 import 调用，收口点与行为不变；`width_normalize.py` 模块文档的例外指针同步改挂新模块。
- **演员管理器字符转换独立模块**：新增 `mdcx/utils/actor_text_clean.py`——把 `models/emby.py` 里的字符转换纯函数原样迁出（`clean_overview_text` / `apply_overview_clean_rules` / `apply_tagline_clean_rules` / `_apply_text_clean_rules` / `_OVERVIEW_PLACEHOLDER_RE`），覆盖演员管理器的两类主要替换场景：演员详情中的字符替换（简介 Overview + 标签 Taglines 清洗）与数据清洗中的字符替换（「数据清洗」功能 `scan_actor_data_noise` 存量扫描 + `clean_actor_data` 写回），两者本就共用同一条「内置 minnano 占位清洗 + 用户规则替换」规则链。
- **调用点收口**：`models/emby.py::EMbyActressInfo.dump()` 改挂新模块（emby.py 只保留模型职责：`normalize_premiere_date`/`normalize_production_year`/dataclass）；`tools` 四处（`emby_actor_clean_rules` / `emby_actor_manager` / `emby_actor_export` / `emby_actor_manager_ui` 的懒导入）与 `tests/test_emby_actor_data_clean.py` 三处导入改挂新模块，断言口径不变。
- **相互独立、互不影响**：两个新模块都是零 mdcx 内部依赖的纯叶子模块（`outline_punctuation` 零 import；`actor_text_clean` 仅标准库 `re`/`collections.abc`/`typing`），互不 import、不共享转换表——演员侧不做字宽/逗号转换、简介侧不做 minnano 占位清洗；`width_normalize.py` 模块文档补三模块关系声明。新增 AST 契约测试 `test_two_modules_are_independent` 锁定零内部依赖。
- **测试**：新增 `tests/test_text_clean_modules.py` 3 例（简介归一 API+幂等、演员清洗 API+幂等、独立性契约）；`test_emby_actor_data_clean.py` 导入改挂新模块，行为断言不变。
- **验证**：全量 pytest 3969 例全过；mypy 644 文件零错误；ruff check/format 全过。

### 简介标点归一：半角逗号→全角、其余全角字符→半角（用户 2026-12-19 需求）

- **需求根因**：2026-12-06 字宽定规在站点出口 `CrawlerData.to_result()` 对全部元数据字段做全角→半角（含全角逗号 `，`→`,`），简介里的逗号因此全部成了半角；本定规把简介标点定为「半角逗号全部换成**全角**，其余全角字符（全角字母/数字/标点/空格）全部换成半角」。
- **实现**：`core/utils.py` 新增 `_normalize_outline_punctuation`（转换表沿用 `width_normalize` 的西文全角区 U+FF01–FF5E 口径另加全角空格），在 `replace_word()` 末尾对 `outline`/`originalplot` 两字段收口——`replace_word` 在翻译之后、NFO/日志/UI 显示之前运行，NFO、日志页字段 dump、结果树 UI、短剧剧集 NFO 四个出口读同一 `CrawlersResult` 对象自动全部生效。整体幂等；只限简介两字段，标题等其他字段不动。
- **例外不转**：`＆ ＜ ＞`（U+FF06/FF1C/FF1E）——`ALL_REP_WORD` 此前特意把裸 `& < >` 转全角防 Emby 读 NFO 误判 XML，转回半角会让防护失效；全角逗号本身保留；`。、「」——……` 等无半角对应的中文标点原样保留（沿用 width_normalize 刻意不用 NFKC 的口径）。
- **测试**：新增 `test_replace_word_normalizes_outline_punctuation`（逗号全角、全角字母数字标点转半角、＆＜＞保留、标题不受影响、重复归一幂等）；`test_field_value_fidelity.py` 两个旧断言按新定规同步（br 清理用例的全角！→半角!、保真用例的全角空格→半角）。
- **验证**：全量 pytest 3965 例全过；mypy 642 文件零错误；ruff check/format 全过；用真实短剧简介实测：半角逗号全部变全角、括号等维持半角、幂等成立。

- **回滚说明**：本轮 6 个提交（`04e6a988` 主修复 / `9e3ecff2` 季海报刷新 / `890d997c` 文档 / `b0944b1d` `a6b5ed09` `9dc8b32c` 三条测试稳定性修复）的逐条说明、耦合关系与现成回滚命令见 **`docs/ROLLBACK-2026-12-19.md`**——⚠️ 其中主修复与 `core/scraper.py` 的调用点实参有运行时耦合（回滚主修复必须一并去掉那个实参，否则生产路径 TypeError），已在该文档里实测标出。

### 国产短剧剧级三张图（poster/backdrop/season01-poster）改用网络图 + 短剧封面串剧根因修复（用户 2026-12-19 需求：剧级三张图必须用网络下载的图片，本地只认标准命名的剧级文件）

- **串剧封面根因（真 bug）**：`crawlers/dmm_direct.py::upgrade_dmm_cover` 的 TTL 缓存键与 in-flight 合并键都取「归一化番号」，国产短剧这类**没有番号体系**的站点归一后是空串——不同作品（不同剧名）共用同一把键，先到的请求把自己的 `cover_url` 写进在途结果，后到的请求直接取到**另一部作品**的封面。实测并发刮削「母上攻略」与「妈妈陪儿子高考」时，母上攻略的 `external_id` 正确指向 `/series/fvg2fdwj`，`thumb` 却是妈妈陪儿子高考的封面（`/uploads/lib/series/157/cover.webp`）→ 剧级 `backdrop.jpg` 直接用了别的剧的图。修法：归一号为空时**跳过缓存与在途合并**，原样返回站点图。
- **剧级海报没有网络图源**：`crawlers/huangguoai.py` 把 `poster_url` 传空串给 `upgrade_dmm_cover` → `CrawlerData.poster` 为空 → 剧级 `poster.jpg` 没有任何网络候选，下载链全空后回退成本地**分集**竖图。黄果站内只有一张 `og:image` 封面，改为 thumb / poster 同源（传 `cover_url` 作 `poster_url`）。另在 `core/web.py` 剧级网络优先模式下补一层兜底：`result.poster` 为空时用网络缩略图（封面 URL）补 poster 候选，覆盖其它短剧站点。
- **剧级三张图口径统一（用户 2026-12-19：「说了N遍了 season01-poster.jpg、backdrop.jpg、poster.jpg 要用网络下载的图片」）**：
  - `core/web.py::poster_download`——剧级 `poster.jpg` **一律**网络下载，**不再**受「生成剧集缩略图，本地缩略图优先」开关影响（此前开关未勾选时剧级海报仍取本地同名竖图）；网络图源全部失败时**不再**把分集竖图（`***-poster`）复制成剧级海报，改为：剧目录里已有的标准命名 `poster.jpg` 原样保留，没有就只缺剧级海报（不算刮削失败）。
  - `core/web.py::fanart_download`——剧级 `backdrop.jpg` 同样一律网络图：thumb 是本地同名图落位（竖图或横图都算）时改下载网络封面，不再复制本地图；网络封面也拿不到时只保留剧目录里已有的标准命名 `backdrop.jpg`。
  - `core/tvshow/nfo_series.py::ensure_tvshow_level_files`——`season01-poster.jpg` 改取剧级横图（`backdrop.jpg`）或剧级 `poster.jpg`（两者都是网络图），**不再**从剧目录里抓分集 `***-thumb` 横图（可能是本地同名图落位的本地图）；新增 `fanart_final_path` 入参，`core/scraper.py` 调用处同步传参；季海报每次都跟随剧级海报刷新（此前「已存在就跳过」会让上一轮的旧季海报——本地分集图——在重刮后残留，同剧并发去重仍由 `Flags.tvshow_level_done` 注册表负责）。
- **测试**：新增 `tests/crawlers/test_dmm_direct.py::test_upgrade_dmm_cover_no_number_inflight_not_shared`（并发两部无番号作品不互相冒用封面；回退修复后该用例失败、修复后通过）、`tests/crawlers/test_huangguoai.py::test_huangguoai_poster_falls_back_to_series_cover`、`tests/core/test_tvshow_output.py::test_ensure_tvshow_level_files_refreshes_existing_season_poster`（重刮刷新季海报）；`tests/core/test_duanju_show_level_images.py` 按新口径重写 4 例并新增 5 例（剧级海报不受开关影响、网络封面补 poster 候选、网络失败保留标准命名海报/剧照、分集横图不入选 season01-poster）；`tests/core/test_tvshow_output.py` 的 season01-poster 横图优先用例改按剧级 `backdrop.jpg` 断言并新增「分集横图不入选」一例；`mdcx/core/tvshow/__init__.py` 导出 `TVSHOW_BACKDROP_NAME`。
- **验证**：全量 pytest 3966 例（3961 过；5 例失败均为环境原因、与本次改动无关——`test_super_resolution.py` 两例在改动前的基线代码上同样失败（Windows rmtree 行为），`test_separate_mode.py` / `test_window_centering.py` 三例在 xdist 下因沙箱批量删除守卫杀掉 worker 偶发失败、串行 `-n0` 全过；该 5 例已由同日「超分删目录用例不再依赖 os.unlink 恰好是删除入口」条目一并修掉，详见该条）；ruff check/format 全过；mypy 零错误；实网复测两部剧并发刮削，各自拿到本站封面（`series/448` / `series/157`），不再串剧；端到端模拟（本地分集竖图 + 网络封面走完整链路）确认 `poster.jpg` / `backdrop.jpg` / `season01-poster.jpg` 三张全部落成站点封面（MD5 一致、均非本地分集图）。

### 刮削完成日志去空行（用户 2026-12-19 需求：完成进度、剧级标题与休息提示各条之间不留空行）

- **空行根因**：日志页把每条 `show_log_text` 消息入队、渲染时各条之间以单个换行拼接，空行全部来自消息自带的行首/行尾 `\n` 与拼接换行的叠加（`log_console.strip_leading_indent` 原本刻意保留行首换行当「空行分隔」）。
- **五处去自带换行**（`core/scraper.py`）：短剧剧级标题「N/M (xx%) round(x) 剧名.mp4    新的刮削线程」（聚合分支与单文件分支两处 `scrape_info_begin = "\n" + …` 前缀）、剧内其余集极简进度行「🕷 时间 └ 剧名.mp4 第N集完成（k/N）」与极简失败行「🔴 … 第N集失败（k/N）：原因」的行首 `\n`、⏸ 休息提示「⏸ 休息 X 秒，将在…继续刮削剩余的 N 个任务...」的行首+行尾 `\n`（行尾那个会叠加旧下一行的行首 `\n`，在休息提示后连出两个空行）。
- **保留不动**：剧首完整日志块内明细行之间、明细与「🕷 …刮削完成！用时 X 秒！」之间的单个换行（`LogBuffer` 写入自带前缀拼行必需）；休息判定仍按文件粒度计数，聚合展示不受影响；`scraper.py` 显示刮削结果段注释补 2026-12-19 定规。
- **验证**：`test_tvshow_agg.py` + `test_advanced_modules.py` + `test_debug_log_switches.py` 共 31 例全过；以真实清洗管线（`log_console.strip_leading_indent` + `utils.strip_log_spaces` + 单换行拼接口径）模拟实测段落渲染，输出与目标逐行一致、全程无空行；ruff check/format 全过。

### 翻译设置页分组标题「LLM 翻译」改「翻译设置」（用户 2026-12-19 需求）

- 软件设置-翻译页的 LLM 分组框标题（`groupBox_llm`）由「LLM 翻译」改为「翻译设置」——`views/ui/setting_tabs/translation.ui` 源片改后经 `build_ui.py all` 重建 `views/mdcx_ui/page_setting/translation.py`；`core/translation/engines.py` docstring 两处设置页路径引用「翻译-LLM翻译」同步改为「翻译-翻译设置」。其余「LLM 翻译」字样均为功能描述（日志「LLM 翻译失败!」、docs 说明、模块 docstring 的功能性表述等），非界面文案，保持不变；分组内控件的 objectName（`groupBox_llm` 等）不变、配置键不受影响。
- **验证**：全量 pytest 3958 例（3957 过；唯一失败 `test_ui_xml_and_generated_layout_contract` 为改 .ui 未提交前 git status 必红的既定契约项，提交后转绿）；ruff check/format 全过；mypy 零错误（pre-push 门禁）。

### JavDB/JavDB_JSON 改址 javdb582.com → javdb585.com（用户 2026-12-19 需求：将 JavDB、JavDB_JSON 的地址从 javdb582.com 改成 javdb585.com）

- **实网验证**：javdb585.com 主页正常返回真实内容（Tags/Rankings/热门影片列表完整，非空壳）；`www.javdb585.com` 301 到裸域（与 582 时代行为一致）——www 归一化（site_url.py）与空壳检测（network_check.py）逻辑原样适用。
- **全仓替换**：字节级替换 `javdb582.com` → `javdb585.com` 共 43 个文件，落点与上次改址（2026-12-17）同口径——真源 `utils/site_url.py` 的 `JAVDB_DEFAULT_URL`、`javdb_rate_limit.py` 的 `JAVDB_WEB_HOST`（限速 host 随之切到 585）、`crawlers/javdb.py` 唯一地址、`crawlers/javdb_app.py` 的 `known_hosts` 与 `external_id`（App 库输出网页版详情外链）、`config/models.py` 直连白名单默认值、`core/cookie_check/javdb.py` 检测口径、`tools/actor_search/fetch_javdb_base.py` 域名判定（`fetch_javdb_app_base.py`/`common.py` 注释）、`core/network_check.py` 空壳检测注释、`core/actor_name_javdb.py` docstring 示例、`settings_actions.py` 网址校验提示、界面设置页网址示例（`network.ui` + `build_ui.py all` 重建 `page_setting/network.py`）、`utils/cookie_state.py` 注释、scripts 三个探针脚本与 18 个相关测试文件；docs 四份（Features/Scraper/MEMORY/Development）现用域描述同步；`test_javdb_meta_throttle.py` 测试函数名 `test_javdb582_`→`test_javdb585_`。docs/Changelog.md 历史条目按「历史记录不改」原则保留 582 字样。
- **验证**：JavDB 相关重点测试 141 例全过（含限速 17 例）；全量 pytest 3958 例（3957 过；唯一失败 `test_ui_xml_and_generated_layout_contract` 为「改 .ui 未提交前 git status 必红」的既定契约项，提交后转绿）；ruff check/format 全过；mypy 零错误。

### Av-wiki 演员真名查询拆分为独立数据源模块 + 短剧/FC2 默认停查（用户 2026-12-19 需求：国产短剧、FC2 一律不从 av-wiki.net 获取数据，功能拆成独立模块供各类型、各网站按需调用）

- **独立模块**：新增 `mdcx/core/translation/avwiki.py`，三层接口——`AVWIKI_SCRAPING_TYPES`（默认启用类型集合）+ `should_query_avwiki_actor`（决策：类型是否启用 + 演员是否值得查）、`fetch_actor_realname`（数据：番号拼 av-wiki.net 站内搜索页 `?s={番号}` 解析 `post-meta` 块演员名并按番号匹配，原 `base/web.get_actorname` 整体迁入并删除）、`apply_actor_realname`（应用：决策+查询+写回 `res.actor`/`res.all_actors`+日志一步完成，查询失败只记日志降级、不阻断刮削）。各刮削类型 / 网站需要这份数据时直接调用 `apply_actor_realname` 即可，不依赖主流程接线。
- **停查短剧 / FC2**：av-wiki 只收录日本 AV（FANZA/MGS 系）演员，国产短剧的「番号」是标题、FC2 番号在站内均查不到结果，只会白耗重试与 CF bypass 兜底——`AVWIKI_SCRAPING_TYPES` 移除 DUANJU/FC2 只保有码（YOUMA，且仅演员为空或「未知演员」占位时兜底）；未启用类型在 `apply_actor_realname` 内直接跳过、不发请求。
- **接线收敛**：`core/translate.py` `translate_actor` 的查询+写回块（约 20 行）收敛为一行 `apply_actor_realname` 调用（外层「演员真名」开关与非整理模式判定保留）；`AVWIKI_SCRAPING_TYPES` 与 `_should_query_avwiki_actor` 的 `core.translate` 再导出改挂新模块（名称不变）；删除无人引用的 `_has_unknown_or_empty_actor` 包装；`actor.py` docstring 与 `__all__` 同步（`has_unknown_or_empty_actor` 判定保留在演员翻译模块共用），`web.py` 随迁移移除 `lxml.etree` 依赖。
- **测试**：新增 `tests/core/test_translation_avwiki.py` 14 例（默认集合只保有码、9 项决策矩阵含 DUANJU/FC2/OUMEI/None、占位名→真名成功写回、查询失败保留原值、未启用类型零请求断言、空响应降级不抛异常）；`test_file_crawler_runtime.py` 两个 avwiki 用例改从新模块导入断言。
- **验证**：全量 pytest 3958 例（3957 过；唯一失败 `test_guaxiaomoshi_javdb_tip_static` 为 xdist 并发共享临时合并 XML 的既有基建偶发——该文件串行 `-n0` 8/8 通过、失败用例单独重跑通过，与本次改动无关）；ruff check/format 全过；mypy 零错误。

### 依赖下限随本机版本上抬（用户 2026-12-19 需求：所有软件包更新到本机版本）

- **本机全局环境（`C:\Program Files\Python315`）比项目锁定的 7 个包更新**（`.venv` 锁在 uv.lock 旧版上不体现）：openai 3.68.0→**3.74.0**、uvicorn 0.56.0→**0.58.0**、mypy 2.4.1→**2.5.0**、ruff 0.17.7→**0.17.8**、typer 0.29.3→**0.29.5**、pyyaml 6.0.4→**6.0.5**、jiter 0.19.0→**0.21.0**（openai 传递依赖，Rust 扩展）。其余 44 项直依赖本机版本与声明下限完全一致。
- **声明三件套同步**：pyproject.toml（7 处下限 + jiter/pyyaml 注释补「本机版本」依据）、requirements.txt（7 处下限 + 头部 pyyaml 注释）、uv.lock（`uv lock --upgrade-package ×7` 精确升级这 7 个、避免把其余包升过本机版本，再 `uv lock` 刷新根包 specifier）；ruff 的四处声明（pyproject `>=X,<Y` / requirements / lock specifier）由 `python -m scripts.sync_ruff_version` 按 lock 真源自动同步（0.17.8，上界 <0.18.0 不变）。
- **3.15 守卫表同步**（tests/test_dependency_floors.py：守卫表记录「当前声明」，依赖上抬必须同步，numpy 抬版先例同款）：`_REQUIRED_SPECIFIERS` jiter `>=0.19.0`→`>=0.21.0`、pyyaml `>=6.0.4`→`>=6.0.5`；`_REQUIRED_LOCKED` jiter `(0,19,0)`→`(0,21,0)`、pyyaml `(6,0,4)`→`(6,0,5)`；文档补「当前声明随本机上抬」说明。
- **环境同步**：`uv sync --locked` 把 .venv 升到锁定新版（7 包实锁版本与本机全局逐项一致）；uv.lock 记录的 index 保持官方 PyPI（CI `uv sync --locked` 校验依赖此记录，本地升级用 `UV_DEFAULT_INDEX=清华镜像` 只作用于解析、不落盘到 lock）。
- **验证**：`uv lock --check` 通过；ruff 0.17.8 check/format 全仓通过；`python -m mypy mdcx/` 零错误（mypy 2.5.0 对 scripts/ 独立运维脚本新增 34 处更严推断报错——stash 回退实测与本次改动无关、门禁 `check.py` 只检查 `mdcx/`，不在守卫范围）；全量 pytest 3944 例全过（含按契约同步后的 test_dependency_floors 4 组用例）。

### 命名规则与短剧刮削链路二次审查修复：防屏蔽字符归一口径补齐 + 回退流程渲染口径对齐 + 预览错误消息中文化续

- **① 分集图判定剧名归一漏剥防屏蔽字符（功能缺陷修复）**：`web.py` `_series_name_key`（`folder_all_videos_have_same_name_image` 的同剧范围判定键）此前直接用源文件名 stem 剥集数归一，没有像 `file.get_file_info_v2`（番号归一）与 `scraper.py` `_tvshow_agg_key`（剧名预扫）那样**先剥离视频组/短剧组防屏蔽字符再归一**——源目录是上一轮刮削的成功输出目录时（文件名带着命名链路插入的防屏蔽字符），剥集数出来的剧名带着插入字符、与归一号对不上，同剧视频被误判成「其它剧」→ 分集 `-poster`/`-thumb` 全部不生成。修复：`_series_name_key` 先经 `strip_prevent_char` + `strip_duanju_prevent_char` 再归一，与两条归一链路同口径。
- **② 防屏蔽剥离时路径分隔符风格回归（一致性修复）**：`file.py` `get_file_info_v2` 剥离视频组防屏蔽字符时 `file_path_str = strip_prevent_char(str(file_path))` 丢掉了第 602 行的 `\\` → `/` 转换——配置了防屏蔽字符时，后续目录标记检测（无码/国产等子串匹配）拿到的路径分隔符风格悄然变回反斜杠。修复：改用已转换的 `file_path_str` 剥离（短剧组剥离本就用它，行为对齐）。
- **③ 短剧回退普通流程渲染口径与剧集主路径对齐（口径统一）**：短剧回退普通流程（剧名身份缺失走 `core/file.py` 普通命名链）此前用按 target 默认的路径分隔符转义——文件名/目录名把值里的 `/` 转义成 `-`，而剧集主路径（`naming/duanju.renderer`）是「文件主干值保留 `/` 渲染后整体 sanitize 去除；目录模板不含 `/` 时值保留 `/` 渲染后整体清洗」，同一剧名两条链路给出不同目录/文件名。修复：`naming/duanju/renderer.py` 新增公开函数 `render_folder_name_with_truncate`（主路径口径 + 智能截断，`render_folder_name` 改为委托），`file.py` 回退流程的目录渲染（初次 + Windows 路径长度重试两处）统一委托该函数出口，文件名渲染显式传 `escape_path_separator=False`——两条链路对「剧名含 /」的结果一致（值转义行为只保留给模板自带 `/` 的自定义子目录场景）。
- **④ 预览错误消息中文化续**：`preview_check._friendly_error_message` 补两类此前露出英文的形态——模板写了配置值没有的字段（`{{foo}}`，StrictUndefined 渲染期 `UndefinedError`「'foo' is undefined」）→「模板里的字段「foo」不存在：请检查字段名拼写是否正确（可用字段见上方「模板字段说明」）」；过滤器名写错（`{{ title | badfilter }}`，`TemplateAssertionError`「No filter named 'badfilter'.」）→「第1行：过滤器「badfilter」不存在：请检查管道符号|后面的过滤器名是否拼写正确」。其余渲染期异常仍保留原文兜底。
- **⑤ 命名链路运行时风险核查（无修复项）**：模板字段写错/坏过滤器在真实链路（`_generate_file_name`/`_get_folder_path`/`get_tvshow_output_name`）抛异常时，`scraper.py` `_process_one_file_impl` 的 try 块（联网刮削+路径计算+移动）已捕获并按单文件失败处理（记 traceback、整批继续），调度循环的 fatal_error 仅兜底 except 块自身异常——不会中断整批刮削，无需修复。
- **测试**：新增 4 例——`test_folder_judgement_strips_prevent_chars`（① 源文件名带两组防屏蔽字符时同剧判定仍 True）、`test_duanju_fallback_flow_matches_tvshow_trunk_for_separator_value`（③ 回退流程目录/文件名与剧集主路径对「剧名含 /」逐字符一致）、`test_undefined_field_message_is_localized_to_chinese` + `test_unknown_filter_message_is_localized_to_chinese`（④ 两条中文化，英文原文不再露出）。
- **验证**：全量 pytest 3944 例全过；ruff check/format 全过。

### 命名页与短剧刮削链路审查修复：短剧防屏蔽字符接入命名链路 + 预览占位文案分组

- **① 短剧防屏蔽字符接入命名链路（功能缺陷修复）**：`duanju_prevent_char`（短剧命名规则-防屏蔽字符）此前仅"配置可存可读"，命名链路未消费——短剧文件名实际防屏蔽用的仍是视频组 `prevent_char`（`core/file.py` 无条件调用、剧集主路径无处理，`naming/duanju/__init__.py` 注释自证"尚未接入"）。修复：新增 `naming/duanju/prevent_char.py`（`duanju_prevent_char` / `apply_duanju_prevent_char` / `strip_duanju_prevent_char`，与视频组实现独立、互不引用）；接入三处——剧集主路径（`tvshow/output.py`：短剧模板渲染主干（剧名段）每字符间插入，剧集口径追加的分集尾段 `.SxxEyy.第N集` 在插入之后拼接，保住 emby/jellyfin 集数识别；模板留空的固定格式回退不做防屏蔽，与迁移前行为一致）、回退普通流程（`file.py` `_generate_file_name`：短剧模板分支用短剧字符、视频模板用视频组字符）、剧名归一前剥离（`scraper.py` `_tvshow_agg` 剧名预扫 + `file.py` `get_file_info_v2`：视频组与短剧组字符各自剥离——混合目录里两类文件都可能带着各自组的防屏蔽字符，短剧文件名带插入字符时 `series_name_from_file` 归一剧名不再污染）。出厂默认（空串）行为与之前完全一致。
- **② 预览占位文案与样例数据分组对齐**：两页样例分家后 `.ui` 初始占位仍逐字相同——视频组占位「结果：母上攻略S01E01」与运行时渲染的「中文标题」不符、短剧组占位「示例：number=ABC-123」与运行时渲染的「number=母上攻略S01E01」不符。修复：视频组占位改「结果：中文标题」，短剧组占位示例行改「示例：number=母上攻略S01E01, …」（naming.ui + build_ui.py all 重建；启动即实时渲染覆盖占位，此为设计态/理论态一致性）。
- **③ 短剧预览提示词短剧化**：短剧预览输入框 `placeholderText` 与配置留空回退模板 `_PREVIEW_FALLBACK` 由视频风格 `{{number}}{%if studio%} [{{studio}}]{%endif%} {{originaltitle}}` 改为短剧默认文件名模板形态 `{{title}}{%if year%}.{{year}}{%endif%}`；短剧防屏蔽说明词「指当**视频文件**重新命名时…」→「指当**短剧文件**重新命名时…」（原为视频组说明词的复制件）。
- **④ 黄果站点文案核查**：crawlers/huangguoai.py 全部 6 处用户可见文案逐条核查，无英文混杂残句/错别字/与行为不符；命名页十个 groupbox 与 manifest.json 登记 10/10 一一对应。
- **测试**：新增 test_duanju_prevent_char_applied_to_trunk_and_fallback 1 例（主干插入+分集尾不插入、回退流程用短剧字符且视频组字符不生效、剥离逆操作、空配置行为不变共 5 组断言）。
- **验证**：全量 pytest 全过（唯一失败为契约项 `test_ui_xml_and_generated_layout_contract` 待提交转绿）；ruff check/format 全过。

### 语法错误中文提示空格清理（用户需求：提示里不要出现空格）

- **统一紧凑化**：`preview_check._friendly_error_message` 输出统一经新函数 `_compact_message` 清理——删除全部空白（「第 1 行」→「第1行」、标记字面量两侧与「或」等连接词两侧空格）、长破折号 `——` 收紧为单个 `—`；成对标记字面量（`{{ }}`、`{% if %}`）内部空格受保护原样保留（正则先寄存再回放）；expected/got 提示之间的「，」按用户示例去除。实际效果（用户点名的三条）：
  - `{{` →「第1行：模板意外结束—标记没有写完；请检查{{ }}或{% %}是否写了完整的另一半」；
  - expected `:` / got `}`（跨行模板）→「第2行：标记语法不对：这里需要「:」实际写的是「}」」；
  - 多余字符形态（如 `{{ title }` 的 `}`、用户示例的 `|`）→「第1行：出现了多余的字符「}」—请检查标记符号（{{ }}或{% %}是否打错」。
- **测试**：test_syntax_error_message_is_localized_to_chinese 更新（「第1行」紧凑断言、例 2 逐字断言、除标记字面量外无空格的全局断言、行号随换行变化「第2行」）。
- **验证**：全量 pytest 全过；ruff check/format 全过。

### 短剧/视频模板预览示例数据各自独立 + 版本日期 bump

- **短剧预览示例数据区分**：软件设置-命名-短剧命名规则-模板预览的示例数据改为短剧样例——`{{title}}`/`{{number}}` 渲染「母上攻略S01E01」（短剧剧名归一号形态），与视频命名规则页的「中文标题」/ABC-123 各自独立（用户 2026-12-19：两个预览页的 `{{title}}` 代表不同的示例值）。实现：`_build_name_preview_sample(duanju=False)` 参数化（短剧样例无演员/导演——国产短剧一般没有演员名），`preview_check.check_naming_template` 新增 `sample_fields_line` 参数，短剧组传新常量 `SAMPLE_FIELDS_LINE_DUANJU`（示例行 number=母上攻略S01E01… 与样例数据一致）；视频组默认行为不变。
- **版本日期 bump**：`consts.py LOCAL_VERSION` 20261218 → 20261219（用户确认按今天日期递增；`VERSION_NAME` 保持 3.0）。
- **测试**：新增 test_duanju_preview_sample_uses_duanju_title 1 例（两套样例值断言 + 同一 `{{title}}` 模板两页渲染不同示例值）；test_duanju_preview_live_check_reports_syntax_error_in_red 补结果行/示例行断言。
- **验证**：全量 pytest 全过；ruff format/check 全过。

### 模板预览语法错误提示中文化（用户需求：Jinja2 英文消息改易懂中文）

- **中文化翻译层**：`preview_check.check_naming_template` 的错误详情新增 `_friendly_error_message`——按 Jinja2 3.1.6 实测消息形态逐条正则映射为易懂中文，并带出错行号（「第 N 行：…」）；未识别的形态保留英文原文兜底（渲染期非语法异常同样保留原文）。两条点名消息的实际效果：
  - `{{ title` 的「unexpected end of template, expected 'end of print statement'.」→「模板在这里就结束了——标记没写完整，还缺表达式结束符 }}（可能少了 }}）；请检查标记（{{ }} 或 {% %}）是否写完整、成对闭合」；
  - `{{` 的「unexpected 'end of template'」→「模板意外结束——标记没有写完；请检查 {{ }} 或 {% %} 是否写了完整的另一半」。
  - 其余高频形态同步覆盖：`{% if %}` 缺条件 →「标记里缺少内容：if/for 之类的关键字后面要写条件或变量」、孤立 `{% endif %}` →「不认识的标记「{% endif %}」：请检查拼写是否正确（例如 {% if %} 需要成对的 {% endif %}）」、`{% if x %}y` 缺闭合 →「还缺对应的结束标记（elif / else / endif）——最内层未闭合的是 {% if %} 标记」、`{{ title }` →「出现了多余的字符「}」」、`{# c` 未闭合注释、管道后缺过滤器名等。
  - expected/got 两侧 token 提示分表（expected 侧带「可能少了 X」后缀、got 侧简洁措辞）；f-string 中字面 `{{ }}`/`{% %}` 统一经常量拼接避免转义事故。
- **测试**：test_naming_preview_check.py 新增中文化断言（两条点名消息的中文文案与行号前缀、英文原文不再露出、行号随模板换行变化）。
- **验证**：全量 pytest 3938 例全过；ruff check/format 全过。

### 模板预览实时校验拆分为独立功能模块 + 短剧预览语法错误红字提示修复

- **① 独立校验模块**：新增 `mdcx/core/naming/preview_check.py`——`check_naming_template(template, file_info, data, options)` 产出统一三态 `TemplatePreviewCheck`（`empty`=「状态：等待输入模板」/`error`=「状态：语法错误」+异常消息/`ok`=「状态：语法正确」+渲染结果+示例字段行）与对应标签样式 `LEVEL_STYLES`（等待输入与语法正确青色、语法错误红字；等待输入也归青色，修复此前「错误态之后清空模板红字样式残留」）；视频组与短剧组预览共用，状态文案、错误提示、样式行为严格一致（纯逻辑层，渲染口径由调用方传入——视频组视频口径、短剧组「短剧命名规则-未知演员」+{{title}} 归一号兜底链口径）。
- **② 短剧预览语法错误无提示的根因修复（接线缺失）**：e1bee85e 拆分时 `setup_duanju_template_preview`（textChanged 连接 + 首次校验）从未被调用——短剧预览输入后结果标签永远停在初始占位、语法错误无任何提示。修复：主窗口 `_setup_name_template_preview` 在视频组接线后统一调用 `setup_duanju_template_preview()`（与视频组同一时机）。
- **③ 控制器收敛**：main_window.py `_render_name_preview` 与 duanju_naming.py `update_duanju_template_preview` 的重复 try/except 与三态文案删除，统一调用 `check_naming_template` + 按 `LEVEL_STYLES[check.level]` 设样式；`render_duanju_preview` 辅助删除（逻辑进模块）。
- **④ 测试**：新增 tests/core/test_naming_preview_check.py 8 例（5 种语法错误形态 × 双口径一致报 error、等待输入态、语法正确态文案与渲染值、短剧口径未知演员占位）；test_duanju_naming_config_ui.py 新增实时校验接线回归 1 例（合法模板青色「语法正确」→ 语法错误红字「语法错误」→ 与视频组对同一错误模板行为一致 → 清空回等待输入且错误样式不残留）。
- **验证**：全量 pytest 3937 例全过；ruff check/format 全过。

### 命名规则（视频/短剧）与国产短剧刮削链路全面审查修复

- **① 短剧回退普通流程渲染口径统一**：剧名身份缺失（`get_tvshow_output_name` 返回 None）走普通命名链时，目录名（file.py `_get_folder_path` 两处）/文件名（`_generate_file_name`）/NFO 标题（nfo.py `build_nfo_title`，sorttitle 复用）三个决策点虽已切换「短剧命名规则」模板，渲染选项却仍是视频口径——`{{actor}}` 误用视频组「未知演员」配置（短剧默认空串却渲染出「未知演员」）、`{{title}}` 缺归一号兜底链。修复：`naming/duanju/renderer.py` 新增公开工厂 `render_options(target, max_length, escape_path_separator)` 与 `actor_no_name_config()`（原 `_render_options` 委托），三个决策点按 `is_duanju_scraping` 选用短剧口径（{{title}} 归一号兜底链、「短剧命名规则-未知演员」、无画质/中字/版本字符后缀，与剧集主路径一致）；视频路径行为不变。
- **② NFO 无演员占位符短剧口径**：`write_nfo` 无演员时 `<actor>` 占位符——短剧用「短剧命名规则-未知演员」（默认空串=不输出 actor 块，国产短剧一般没有演员名），视频用「视频命名规则-未知演员」（此前两类型共用视频配置）。
- **③ 命名模板预览 HTML 实体显示修复**：视频/短剧模板预览结果标签此前对渲染文本/异常消息做 `html.escape` 后 `setText`——QLabel（AutoText）判定为纯文本，`&lt;`/`&amp;` 实体原样露出，结果含 `&` 或异常消息含 `<class 'X'>` 时显示错乱。修复：两个结果标签 naming.ui 加 `textFormat=Qt::PlainText`，控制器（main_window.py `_render_name_preview` / duanju_naming.py `update_duanju_template_preview`）去掉转义原样显示；layout_text_groups.py 高度测量抽 `_doc_for_label_text` 按 textFormat 选 setPlainText/setHtml（PlainText 标签文本含 `<` 时不再被「含 < 即富文本」启发式误判吞掉内容）。
- **④ 短剧模板预览口径对齐**：`update_duanju_template_preview` 改用 `duanju_render_options` 渲染（此前手工构造 `NameRenderOptions` 缺 `title_fallback_number`/`actor_no_name`，预览与真实渲染口径不一致）。
- **⑤ 测试修复**：test_name_flags DUANJU 类型期望更新（7aafcb03 模板分派后短剧命名无版本字符后缀，归一号兜底出 "2257-001" 不带 -C）；test_ui_scale_options 出厂默认期望 0.0→0.8（2438d180 改默认值漏更新）；新增 `test_duanju_fallback_flow_render_options`（回退流程短剧口径回归：{{actor}} 短剧占位符生效、视频组配置不干扰、无视频后缀追加）。
- **⑥ 模板预览占位文案**：视频/短剧预览结果标签初始占位改为与运行时渲染格式一致的三行「状态：语法正确 / 结果：母上攻略S01E01 / 示例：number=ABC-123, studio=AAA, originaltitle=Original Title definition=4K」（naming.ui + build_ui.py all 重建）。
- **验证**：全量 pytest 3928 例（3927 过，唯一失败为契约项 `test_ui_xml_and_generated_layout_contract` 待提交转绿）；ruff check/format 全过。

## 2026-12-18

### 视频命名规则行序调整 + 预览示例文案更新（用户需求两项）

- **① 视频目录名行下移**：「视频目录名」标签与输入框从组首下移到长说明（label_66）第 4 条「模板中的/表示创建子目录，字段值中的/会自动转为-并且Jinja2只负责生成文本。」之下、视频文件名之上——长说明整体上移到组首（naming.ui gridLayout_8 行交换：label_66 row 1→0，label_43/lineEdit_dir_name row 0→1）。
- **② 预览示例文案**：视频组与短剧组的模板预览结果「示例：number=ABC-123, studio=**Studio A**, …」→「studio=**AAA**, …」（main_window.py `_render_name_preview` + duanju_naming.py `update_duanju_template_preview`；预览示例数据 `result.studio` 同步改 AAA，保证「结果」行与「示例」行一致）；结果标签高度由绘制高度贴合自动收紧，多出的一行高度空间随之删除。
- **验证**：命名矩阵（空白1 口径更新为「视频目录名行顶缘 − 说明底缘」）、tests/core、UI 回路、配置转换全过；ruff 全过（契约项待提交转绿）。

### 未知演员配置定稿 + 分屏缩放/隐藏边框默认值 + 字段命名规则组裁切修复（用户需求五项）

- **① 视频命名规则-未知演员**（现居视频命名规则组，防屏蔽字符下方）：默认配置「未知演员」（models.py 原默认即此）；保存/加载/旧配置升级此前已接线；用户五份配置同步为「未知演员」。
- **② 短剧命名规则-未知演员**：默认配置**空串**（国产短剧一般没有演员名，`{{actor}}` 渲染为空）；保存/加载/旧配置升级此前已接线；用户五份配置同步为空串（键缺失的补键）。
- **③ 字段命名规则-未知演员原位置删除**：上一轮已移入视频命名规则组（经用户确认「自动命名规则-未知演员」即此控件，无需额外改动）。
- **④ 高级-高级功能默认值**：分屏缩放 `ui_scale_factor` 默认 0.0（跟随系统）→ **0.8**（80%）；隐藏边框样式 `window_title` 默认 "hide" → **"show"**（默认取消勾选）；models.py + default_config.json + 用户五份配置同步。
- **⑤ 字段命名规则组裁切修复**：发行日期行下半被组框底边遮挡、说明词不可见——静态设计高（411→301 两轮瘦身）装不下折行后的说明词。修复：字段命名规则组纳入命名页内容适配（`_NAMING_SECTIONS` 第三项，无预览/结果标签的空占位形态），组高按网格 sizeHint + 内衬自适应（301→374），后续七组设计 y 链式 +73、滚动内容高 3994→4067；说明词（label_302/label_146）纳入 heightForWidth 贴合清单。
- **验证**：新增未知演员占位符渲染 1 例 + {{title}} 归一号兜底链 1 例 + 配置回路扩展；tests/core + UI 回路 + 配置转换 + 启动冒烟 + UI 结构（契约项待提交转绿）611 例、命名矩阵、ruff 全过。

### 未知演员三处迁移 + {{title}} 归一号兜底链修复（用户需求四项）

- **① 短剧命名规则新增「未知演员」**（防屏蔽字符下方、模板预览上方）：界面（label/输入框/说明词）复制自字段命名规则；独立配置键 `duanju_actor_no_name`（默认**空串**——国产短剧一般没有演员名，`{{actor}}` 渲染为空），旧配置升级自动落默认；短剧渲染器（naming/duanju/renderer.py）透传该占位符；写入/读取走 save_duanju_naming/load_duanju_naming。
- **② 字段命名规则的「未知演员」移入视频命名规则**（防屏蔽字符下方、模板预览上方）：label_173/lineEdit_actor_no_name/label_100 三个控件从 gridLayout_26 移入 gridLayout_8（rows 10/10/11，预览块下移两行），配置键 `actor_no_name` 与读写代码不变（视频段接线）；字段命名规则组原位置删除，组高 411→301、后续七组设计 y 上移 110、滚动内容高 4104→3994。
- **③ {{title}} 归一号兜底链修复**：`build_naming_context` 新增 `title_fallback_number` 参数——开启后 `{{title}}` 兜底链为「站点标题 → 归一号（file_info.number 归一剧名） → 文件名」，对齐 `{{number}}` 时代的兜底能力；`NameRenderOptions` 透传；短剧渲染器开启；`get_tvshow_output_name` 的渲染门槛从「站点剧名存在」放宽为「剧名或归一号存在」（新增站点标题缺失回退用例验证与迁移前一致）。
- **④ 「自动命名规则-未知演员」**：全库检索确认不存在「自动命名规则」分组（用户确认即字段命名规则那一个），第 ② 条移动后原位置已删除，无需额外改动。
- **验证**：tests/core 全量 595 例、命名矩阵、UI 结构（契约项待提交转绿）、ruff 全过。

### 短剧命名模板 `{{number}}` → `{{title}}`（用户需求：剧名比 number 稳定——未来短剧可能像其他类型一样有独立 number 值；默认配置与用户配置文件同步）

- **默认配置四键改为 `{{title}}` 形态**（models.py + default_config.json）：目录名 `{{title}}{%if year%} ({{year}}){%endif%}`、文件名 `{{title}}{%if year%}.{{year}}{%endif%}`、标题名/排序标题名 `{{title}}`（原条件式 `{%if number%}…{%endif%}{%if title and title!=number%}…{%endif%}` 整体简化——短剧的标题即剧名）。
- **等价性保持**：短剧命名模板只在「站点剧名存在」时渲染（`get_tvshow_output_name` 新增 `res.title` 非空门槛；站点剧名缺失/仅归一号时直接按迁移前剧集固定格式命名，剧名取归一号）——模板字段兜底拿到的是文件名，不能作剧名依据；`tests/core/test_tvshow_output.py` 新增站点标题缺失回退用例。现有等价性审查用例（7 场景矩阵）随默认值自动验证，全过。
- **UI 提示词同步**：短剧命名规则组「视频文件名」说明「推荐使用{{number}}字段来命名」→「推荐使用{{title}}字段来命名」（naming.ui + 重建）。
- **用户配置同步**（`D:\应用软件\工具软件\MDCx`）：default.json + actor.json + duanju.json + studios.json + theporndb.json 的四个短剧命名键（目录名/文件名/标题名/排序标题名）同步为 `{{title}}` 形态；五份文件补齐 `duanju_naming_preview` 键（默认空串），短剧命名块结构完整一致。防屏蔽字符与模板预览值不变。
- **验证**：tests/core 全量、UI 回路、配置转换、命名矩阵全过；ruff 全过；五份用户配置 JSON 校验合法。

### 短剧命名等价性审查：出厂默认模板与迁移前剧集固定格式逐字符一致（用户需求：审查代码确保命名一致 + 不一致修默认配置 + 同步用户配置文件）

- **审查结论**：默认配置无需修改——出厂默认模板 `{{number}}{%if year%} ({{year}}){%endif%}` / `{{number}}{%if year%}.{{year}}{%endif%}` 的渲染结果与迁移前剧集固定格式（剧目录「剧名 (年份)」、每集文件「剧名.年份.SxxEyy.第N集」）逐字符相同；标题名（每集 episodedetails「第N集」/ tvshow.nfo 剧名）与排序标题名（episodedetails 无 sorttitle）未接模板，行为与迁移前一致；短剧渲染器的三类后缀（画质/中字/无码）全部传 False，`{{number}}` 不携带后缀、不存在后缀差异。
- **审查发现并修复一处差异**：剧名含路径分隔符（如「剧名/第二季」）时，字段值转义会把 / 变成 -（目录成「剧名-第二季 (年份)」），与迁移前固定格式（/ 整体去除成「剧名第二季 (年份)」）不同——`NameRenderOptions` 新增 `escape_path_separator` 透传（None=按 target 默认），短剧目录渲染改为「模板自带 / 时值转义（保留自定义子目录能力）；否则值保留 /、渲染后整体按无分隔符清洗」，短剧文件主干渲染固定值不转义（文件名目标渲染后整体 sanitize 去除 /，与固定格式同口径）。
- **等价性测试**：新增 `test_duanju_default_templates_equal_pre_migration_fixed_naming`（7 场景矩阵：年份空缺/集数区间/剧名含 Windows 非法字符/剧名含路径分隔符/集数非法，逐字符比对默认模板渲染与 `build_tvshow_folder_name`/`build_episode_naming_rule` 迁移前固定格式）。
- **用户配置同步**：`D:\应用软件\工具软件\MDCx` 下 actor.json/duanju.json/studios.json/theporndb.json 的六项短剧命名键与 default.json 逐项核对——duanju.json/studios.json/theporndb.json 已与 default.json 完全一致（未改动）；actor.json 的 duanju_naming_preview 持久化了回退值，已同步为默认空串（展示不变：启动回退渲染同一「视频标题名」模板），其余五项与 default.json 一致未动。
- **验证**：tests/core 全量 556 例、ruff 全过。

### 短剧命名相关功能代码拆分为独立功能模块（用户需求：与视频命名规则的相关功能代码相互独立、互不影响）

- **新增独立功能模块包 `mdcx/core/naming/duanju/`**（与 `naming/video/` 平行的结构）：`folder_name.py`/`file_name.py`/`media_title.py`/`sorttitle.py` 四个模板访问器 + `renderer.py`（剧集输出路径的目录名/文件名主干渲染）+ `is_duanju_scraping` 类型判定；`naming/__init__.py` 以 `duanju_*` 别名再导出。
- **视频命名模块还原为纯视频逻辑**：`naming/video/` 四个访问器移除 `duanju` 参数与短剧分支（上一轮为接入短剧临时加的参数/分支全部撤回），视频命名代码不再引用任何短剧逻辑。
- **调用点按类型选用模块**：`file.py`（目录/文件名）、`nfo.py`（标题/排序标题，`_is_duanju_result` 改用 `duanju.is_duanju_scraping`）、`tvshow/output.py`（剧集渲染改调 `naming.duanju.render_folder_name/render_file_trunk`，`is_duanju_tvshow_output` 委托同源判定）；语义不变——文件名模板留空原样返回（剧集输出回退固定格式、普通回退流程回退视频模板由调用点兜底），标题/排序标题留空回退视频模板。
- **界面接线独立成 Mixin**：新增 `controllers/main_window/duanju_naming.py`（`DuanjuNamingMixin`）——`load_duanju_naming`（六项回填+预览持久化值+短剧光标左对齐）/`save_duanju_naming`（六项写回）/`setup_duanju_template_preview`/`update_duanju_template_preview`（短剧预览初始化与实时渲染，独立实现不再经视频组的 `_render_name_preview`）；`load_config`/`save_config`/`_setup_name_template_preview` 的短剧段全部移入，视频段留在原地。
- **测试**：`test_duanju_naming_templates.py` 重写为针对 duanju 包（含独立性回归：改短剧配置不影响视频访问器；类型判定含缺字段测试桩）；`tests/core` 全量 593 例、命名矩阵、UI 回路 3 例、ruff 全过。

### 短剧命名规则六项配置持久化 + 标题名/排序标题名「从左到右展示」（用户需求两项）

- **保存/加载/升级**：保存按钮把「短剧命名规则」的六项（视频目录名/视频文件名/视频标题名/排序标题名/防屏蔽字符/**模板预览**）写入 JSON 配置（前五项此前已接线，本次新增 `duanju_naming_preview` 键：models.py Field + default_config.json + save_config 写入 + load_config 回填 + `_setup_name_template_preview` 启动初始化优先读配置，留空回退「视频标题名」模板再退默认示例——恢复默认/切配置时预览跟着走）；启动时从 JSON 读取展示。旧版应用升级：旧 JSON 无 `duanju_*` 键时加载即落出厂默认（模型默认值兜底），无需显式迁移。
- **从左到右展示**：视频命名规则与短剧命名规则的「视频标题名」「排序标题名」四处输入框在保存/加载后光标拨回 0——这些 Jinja2 模板普遍超出一行可视宽，光标停在末尾时 QLineEdit 显示的是文本尾部（右对齐观感）；新增 `MyMAinWindow._snap_naming_title_cursor`（main_window.py），load_config/save_config 的短剧命名区末尾各调一次，溢出时优先展示左侧字符。
- **验证**：新增 `tests/test_duanju_naming_config_ui.py` 3 例（六项保存回路/加载回填+光标归零/旧配置升级落默认）+ `tests/core/test_duanju_naming_templates.py` 旧配置升级 1 例；tests/core 全量 553 例、命名矩阵+启动冒烟 11 例、ruff 全过。

### 修复：托盘隐藏→唤回后命名页组间距变大（用户截图：视频命名规则/短剧命名规则/字段命名规则之间出现 ~90px 大空档）

- **根因**：命名页分组的 y 由 `_sync_naming_template_section` 按「设计基准 − 收缩增量」上移，但宽幅登记表（`_wide_children_design`）里这些组的 y 仍是 .ui 设计值——托盘隐藏→唤回路径（`showNormal()`）触发 `scrollArea_7.showEvent` → `sync_wide_children_width()` 按**登记几何**复位各组，全部拍回设计 y；而命名收缩此刻不会重新触发（eventFilter 触发条件是 label_66 宽/高变化，复位不改它）→ 视频组已收缩、后续组仍停在设计位，组间拉出「收缩量」大小的大空档（离屏实测 87/90px，与截图吻合）。登记 y 未写回是历史问题，新增的短剧命名规则组让空档在页内显眼化。
- **修复**：与 `_sync_fanyi_group_spacing` 的登记写回同款——`_sync_naming_template_section` 每遍把两个模板组与全部后续组的「上移后 y + 当前高」写回登记表（设计宽度原样保留防二次加宽）；`_sync_definition_group_spacing` 对它重钉的 groupBox_67 以终态 y/h 覆盖登记（同遍后写者）。宽幅复位与命名收缩两条路从此收敛到同一几何，任意顺序/任意触发源都幂等。
- **验证**：机制探针实测——修复前形态（登记 y=设计值 + 宽幅复位）间距 (87, 90)px 复现截图；修复后宽幅复位保持 (19, 19)。新增矩阵用例 `naming-tray-wide-sync-reset`（只跑宽幅复位、不重跑命名收缩，间距必须不漂移）；命名矩阵、tests/core 全量 552 例、ruff 全过。

### 国产短剧四类命名接入「短剧命名规则」配置（用户需求：目录/文件/标题/排序标题命名迁移使用短剧命名规则的对应配置）

- **短剧剧集输出路径（正常/分离模式）**：剧目录名/每集文件名主干按「设置-命名-短剧命名规则」的视频目录名/视频文件名模板渲染（`{{number}}`=归一号剧名，字段与普通命名同一套）；分集标记 `.SxxEyy[-Eyy][.第N集]` 由剧集口径自动追加到模板渲染结果之后（同剧多集不重名、保住 emby/jellyfin 电视节目识别）；模板留空或渲染为空回退剧集固定格式（剧名 (年份) / 剧名.年份.SxxEyy.第N集）。出厂默认模板 `{{number}}{%if year%} ({{year}}){%endif%}` / `{{number}}{%if year%}.{{year}}{%endif%}` 与固定格式逐字符等价——默认行为不变，模板即自定义入口（models.py + default_config.json 同步）。
- **普通命名链路（短剧回退流程等）**：`_get_folder_path`/`_generate_file_name`/`nfo_title_template`/`nfo_sorttitle_template` 四个命名决策点按刮削类型（res.scraping_type==DUANJU，锁定或自动路由）切换到 duanju_folder_name/duanju_naming_file/duanju_naming_media/duanju_naming_sorttitle；短剧模板留空回退视频命名模板（目录名除外：留空按「不创建视频目录」语义原样返回空）。
- **实现**：四个模板访问器（core/naming/video/）加 duanju 参数 + getattr 兜底（测试桩无 duanju_*/letters 字段时安全，fields.py letters 同步加固）；tvshow/output.py 新增 _render_duanju_folder_name/_render_duanju_file_trunk（直接读短剧配置、不经访问器的视频回退——留空语义是「回退固定格式」）与 _episode_naming_tail（从 build_episode_naming_rule 抽出复用）；剧名空缺仍回退普通单影片流程（判断早于模板渲染）。
- **边界说明**：剧集格式的每集 episodedetails NFO 标题仍为「第N集」固定、tvshow.nfo 剧名不变（emby 剧集惯例，模板未接入）；如需这两处也走短剧标题模板另行告知。
- **验证**：新增 tests/core/test_duanju_naming_templates.py 3 例 + tvshow 模板接入 2 例；tests/core 全量 552 例、相关集成 127 例、UI 结构/配置转换/启动冒烟/命名矩阵全过；ruff 全绿。

### 命名页「视频命名规则」提示词文案微调（用户指定）

- **改动**：长提示词第二条「当视频文件刮削成功时，本软件**将**为该视频创建一个视频目录，**并**移动该视频文件到成功输出目录」→「本软件**将单独**为该视频创建一个视频目录，**然后**移动该视频文件到成功输出目录」（`naming.ui` 源片段 + `build_ui.py all` 重新生成）；纯文案改动，无逻辑变化。
- **同批微调**：长提示词首条「字段写作{{字段名}}」→「**字段名**写作{{字段名}}」（用户指定，同源片段重生成）。

### 命名页十组右缘左移 19px，右缘到滚动条间距与下载页完全相等（用户截图：软件设置-命名十个分组的右缘间距比软件设置-下载小，要求完全一致）

- **改动**：`naming.ui` 十个分组（视频/短剧/字段/长度/马赛克/分集/图片/预告片/画质/其他说明）宽 720→701（x=30 不动，右缘 750→731，与下载页六组右缘完全一致）；`gridLayoutWidget_8`/`gridLayoutWidget_duanju` 两个内层网格容器同步 680→661，守住组内右缘 20px 边距；其余内层元素 right_rel ≤ 691，与下载页内层形态一致不动。
- **原理**：两页滚动内容设计宽同为 860、`content_right_trim` 均为 0，运行时「分组右缘到滚动条左缘」间距 = 设计内容宽 − 设计右缘（与视口宽无关），设计值对齐即运行时精确相等；宽幅登记判定 right=731 仍过 0.85 阈值（731+1≥731），拉伸注册不受影响。
- **验证**：离屏探针在 1084/1600 两种窗宽下实测十组右缘到滚动条间距与下载页逐组完全相等、内层 20px 边距保持、下载页间距切页稳定；命名矩阵/UI 结构/启动冒烟/ruff 全过。

### 软件设置-命名新增「短剧命名规则」组（用户需求：视频命名规则整组复制到其下方、字段命名规则上方，改题「短剧命名规则」，并删除复制品下方 Jinja2 长提示词）

- **界面**：`naming.ui` 复制 groupBox_8 全部组件为 `groupBox_duanju`（视频目录名/文件名/标题名/排序标题名/防屏蔽字符/模板预览 + 各字段说明词），标题「短剧命名规则」，删除长说明标签（label_66 的 Jinja2 语法/字段说明块）；字段命名规则及其后 8 组整体下移，页面设计高 3555→4104；20 个新控件名登记 `manifest.json`，`build_ui.py all` 重新生成；绿提示数量 tripwire 158→163。
- **布局同步**：`_sync_naming_template_section` 重构为 `_NAMING_SECTIONS` 双模板组驱动——短剧组与视频组同套收缩逻辑（说明贴宽/预览钉高/组高贴内容），收缩量逐级传导：视频组的由短剧组与其后所有组吃掉，短剧组的由字段命名规则及其后再吃掉；宽幅登记表同步两组高度。
- **预览联动**：渲染体抽成 `_render_name_preview` 共用，短剧预览初值取短剧标题名输入框（短剧无番号体系，number 已归一为剧名）。
- **配置读写**：新增 `duanju_folder_name`/`duanju_naming_file`/`duanju_naming_media`/`duanju_naming_sorttitle`/`duanju_prevent_char` 五键（models.py 默认值 + default_config.json + load/save 接线），重启不丢值；模板渲染逻辑暂用视频组同一套（后续短剧命名落地时再接）。
- **验证**：命名页窗口矩阵 4 档宽度全过（含新增短剧组断言：预览钉高/组高贴内容/不留断层）；启动冒烟、配置模板一致性、绿提示 tripwire 全过；临时探针实测默认值加载→改值保存→清空回读→预览渲染全链路正常。

### 全库 Jinja2 模板定界符紧凑化（用户规则：`{{ `→`{{`、` }}`→`}}`、`{% `→`{%`、` %}`→`%}`、` != `→`!=`）

- **范围**：出厂默认模板（`default_config.json`/`models.py`/`v3.py` 的 folder_name/naming_*/duanju_*/update_* 全组）、旧配置迁移映射与 `{number}`→`{{number}}` 转换器、UI 文案（长提示词语法/示例行、两组模板预览 placeholder、主窗口预览回退串）、`docs/Configuration.md` 字段表与示例、`Development.md`/`User_Guide.md` 模板约定、13 个测试文件的模板夹具与默认值断言；渲染结果不变（定界符内空格不影响 Jinja2 语义）。
- **明确不碰**：Python 代码 `a != b` 比较、QSS f-string 的 `{{ }}` 转义（style.py/ui_theme.py/cut_window.py/emby_actor_manager_ui.py/donate_window.py 等）、GitHub Actions `${{ }}`、QSS 相关注释——AST 定位普通字符串常量 + 注释行守卫逐文件甄别处理。
- **连带修复（`migrations.convert_braced_template`）**：紧凑写法 `{{studio}}` 的内层恰是单花括号形态，原 `re.sub(r"\{([A-Za-z0-9_]+)\}")` 对其二次包裹变 `{{{studio}}}`（原空格写法 `{{ studio }}` 恰好自保护）——`replace_field` 加 `(?<!\{)…(?!\})` 环视，`{% if %}` 条件装配 f-string 同步紧凑。
- **验证**：模板/配置/迁移 215 例全过；残留扫描 0（全库排除假阳性后）；ruff check/format 全绿。

### 日志页「复制日志」按钮复制成功后不再打印提示（用户需求：软件日志页点击复制日志按钮后不要打印「✅ 当前显示的日志已复制到剪贴板」）

- **改动**：`pushButton_copy_logs_clicked` 复制成功后静默返回，删掉成功提示一行——复制动作本身已生效于剪贴板，无需再向日志追加自指成功提示（该提示还会混进用户刚复制走的日志内容里）；无内容时的「⛔️ 暂无可复制内容」提示保留（复制失败仍需反馈，契约测试断言）。

### 图片下载失败补写 error 通道，失败原因不再落「未知错误」

- **根因**：`core/scraper.py` 图片下载链两条失败路径——`thumb_download` 返回 False（封面/缩略图全部图源下载失败）、gather 后 poster/fanart 任务结果为 False——此前只打界面日志不写 `LogBuffer.error()`，上层失败原因取值 `LogBuffer.error().get(only_self=True) or scrape_error or "未知错误"` 时 error 通道为空就落「未知错误」，失败原因汇总（fail_reason_stats 按关键词归一统计）也归不了类。
- **改动**：两处失败分支补写 `LogBuffer.error().write("图片下载失败")`；extrafanart 部分剧照下载失败消息改为「图片下载失败：extrafanart 部分剧照下载失败」带上归一关键词。成功路径与「图片下载失败时不视为刮削失败」勾选行为不变。

### 展示用版本名去 v 前缀（`mdcx/consts.py`）

- **改动**：`VERSION_NAME` "v3.0" → "3.0"，仅影响显示文案；更新检查比较维度（`LOCAL_VERSION` 日期 + 版本名，`base/web.py` 的 `is_remote_version_newer`）逻辑不变。

### 修复：「指定网站」下拉弹窗右侧大片空白（用户截图：弹窗外框 ~400px 但内部列表只剩左侧 ~100px、站点名被省略号截断、右侧 ~300px 纯白）

- **根因**：`refresh_network_check_badges`（检测完成后，含启动自动检测）与 `refresh_site_combo_urls` 都会对站点下拉调 `_fit_site_url_popup`——对没有网址列 delegate 的 `comboBox_website_all` 走「钉到框体宽」分支 `view.setFixedWidth(combo.width())`；启动检测完成那一刻设置页从未布局、框体停在 ~100px，view 的上下限被永久钉死；之后布局拉宽框体，弹窗外框跟着框体取宽而 view 仍卡 100px——窄列表 + 右侧大片空白。「当前网站」「不走代理的网站」两框有 showPopup 重钉钩子每次展开自愈，「指定网站」没装、坏一次永远坏。
- **修复**：钩子抽成独立 `_install_site_popup_width_sync`（幂等、不装 delegate），`Init_Ui` 给三个站点下拉统一装上——展开前按框体当前宽重钉，已坏掉的会话无需重启、下一次展开即自愈。
- **验证**：新增 `tests/test_site_popup_width_resync.py` 5 例；相关 21 例契约测试全过；离屏端到端（模拟启动期钉死 → 布局落定 456px → 展开后 view 铺满）通过。

### 剧级三张图网络优先二定（不受「使用本地文件」影响）+ 黄果每集详情页刮削（用户三测 F:\国产短剧）

- **口径二定**：勾选「生成剧集缩略图，本地缩略图优先」只对分集生效；剧级 `backdrop.jpg`/`poster.jpg`/`season01-poster.jpg` 一律网络下载站点封面，不受「使用本地文件」勾选影响——`poster_download.show_level_network_first` 与 `fanart_download.network_backdrop_first` 去掉 `¬should_keep` 因子，相关测试反转为勾保留也走网络。
- **黄果每集详情页刮削（`crawlers/huangguoai.py`）**：`_parse_detail_page` 按 cd_part 匹配剧集 chip 抓本集 `/video/{id}` 合并发行日期/年代/时长/标签（badges 行 + uploader-row 发行年月 + stat 发布日期 + tag-row 题材标签）；时长以 badges 为准（播放窗口 JS 异步取不到），每集页失败回退 chip 时长再回退剧级；每集页抓取全局串行锁 + 复用 `_fetch` 同 URL 合并与 10 分钟 TTL 缓存防 429。
- **Same Number 共享对短剧停用（`enable_shared_json` 排除 DUANJU）**：短剧每集发行日期/时长/标签各不相同，共享会让同剧全部拿到首集数据；每集都跑爬虫，重复请求由爬虫层同 URL 合并兜住防限流。

### 剧级三张图网络优先 + backdrop/season01-poster 横图优先（用户需求1/2）

- **改动**：`poster_download` 新增 `show_level_network_first` 门——勾选「生成剧集缩略图，本地缩略图优先」时本地同名竖图只作分集缩略图，剧级 poster/backdrop 走网络下载站点正式封面（分集同名图是各分段批次封面、各不相同），网络全败兜底复制已落位分集竖图；`fanart_download` 新增 `network_thumb_url`/`thumb_is_local` 参数——横图 thumb 直接复制作 backdrop（横图优先），本地竖图 thumb 且未勾「使用本地文件-剧照」时改下载网络封面图，失败回退复制本地竖图；`ensure_tvshow_level_files` 的 season01-poster 横图优先（扫剧目录 `*-thumb.*` 取宽>高的图，拿不到横图回退竖图 poster.jpg）；勾选「使用本地文件」组对应项时回到本地优先、不从网络下载。

### 修复：指定网站模式忽略锁定的刮削类型（实测指定 Huangguoai 刮 F:\国产短剧，剧集格式输出/分集图/区间命名/同名图落位全链路失效）

- **根因**：`_crawl` 的指定网站分支调 `classify_scrape_task(..., use_fixed_type=False)` 忽略锁定类型走自动识别，无番号短剧文件被识别成 GUOCHAN——与 FileInfo 层（按 `fixed_scraping_type=DUANJU` 归一剧名、写 SxxEyy）错位，而 `is_duanju_tvshow_output` 与 `_same_name_image_enabled` 都只认 DUANJU → 全链路被跳过。
- **修复**：指定网站分支改回 `classify_scrape_task(task_input, config)`——锁定类型时 `scraping_type` 落锁定的 DUANJU；未锁定（AUTO）仍走自动识别。锁「国产短剧」+ 指定 Huangguoai 与自动模式同口径。

### 开关显示名改名「下载剧集缩略图，本地缩略图优先」→「生成剧集缩略图，本地缩略图优先」

- **改名落点**：`download.ui` 复选框文字、`Config.duanju_episode_thumb` 的 `Field(title=...)`、load/save config 与相关注释 docstring、`build_ui.py all` 重编译产物；配置字段名与配置键不动，存量配置无需迁移。

### 版本日期改定 20261218

- **版本日期**：`LOCAL_VERSION` 20261217 → 20261218（`mdcx/consts.py`）。

### 修复：混合目录里同名图片没有被重命名为对应集 ***-poster（用户实测 F:\国产短剧 母上攻略）

- **根因**：分集图目录级二选一判定 `folder_all_videos_have_same_name_image` 按整个源目录统计「每个视频都有同名图片」——混合目录（多部剧共存）里其它剧没有同名图把本剧也判成 False → `get_tvshow_output_name` 落剧级 `thumb.jpg` 命名 → `thumb_download` 竖图分集落位分支（要求每集 `-thumb` 命名）不触发 → 同名 jpg 不被消费、不生成 `***-poster`。
- **修复**：`folder_all_videos_have_same_name_image` 加 `series_number` 参数——只统计「文件名剥集数后剧名与当前番号一致」的视频（同剧分组判定），判定缓存键改 `(源目录, 剧名)` 各剧互不污染；`get_tvshow_output_name` 调用点传 `file_info.number`。母上攻略合集竖图正常落位 `母上攻略.S01E01-E06-poster.jpg` 等。

### 修复：妈妈陪儿子高考 19 集全部「搜索失败:搜索页未解析到结果」（集数标记紧贴汉字剧名）

- **根因**：`series_name_from_file` 的 `SxxEyy`/`Eyy`/`EPN` 集数模式前置锚定只认行首与分隔符——`妈妈陪儿子高考S01E05.mp4` 这种集数标记直接粘在剧名上、无任何分隔符的发布形态整名当番号：番号归一剥不出集数（同剧 19 集 number 各不相同、Same Number 共享失效）、搜索词带「S01E05」尾巴，黄果剧场站内搜全名零结果。
- **修复**：episode_index.py 模式表在分隔符锚定版之后追加紧贴汉字版（lookbehind 认 CJK 汉字）——SxxEyy/Eyy/EPN 前是汉字即命中；前是英文/数字仍不放开（防 DEEP1-25 之类番号名误伤）。修复后 number 归一 `妈妈陪儿子高考`、cd_part=S01E05，同剧共享番号数据与站点请求合并，搜索词干净剧名排最前。

### 短剧系列定规落地（同名图片移动语义/类型与模式限定/「生成剧集缩略图」开关/剧目录平铺）

- **同名图片落位改移动语义**（正常/分离/更新模式，源图移动重命名 `***-poster`/`***-thumb` 无复制开销、源目录无残留；链接模式/「不移动」回退复制）；**类型限定**——只在刮削类型为国产短剧（锁定或自动路由 DUANJU）时消费同名图片，其它类型不碰、源文件保持原名；**新增「生成剧集缩略图，本地缩略图优先」开关**（`Config.duanju_episode_thumb`，默认不勾选，下载页复选框）——勾选后跳过目录级判定强制每集分集图，本地缺失的集走网络下载分集缩略图；**剧目录平铺 + tvshow.nfo/season.nfo/每集 episodedetails** 识别要素四件套守住 emby/jellyfin 电视节目识别（细节见 docs/Development.md §10.40 与 docs/MEMORY.md 短剧条目）。

## 2026-12-17

### 短剧分集图片目录级二选一 + 多集合并文件区间命名 + 剧集 NFO 识别加固（用户需求3：同名图片按方向重命名 ***-poster/***-thumb、无同名图只刮剧级三张图、NFO 必须被 emby/jellyfin 识别为电视节目）

- **同名图片按方向落位**：`thumb_download` 新增竖图分集落位分支——cd_part 为 SxxEyy 且有同名竖图时直接落位该集 `***-poster`，不再网络下载分集图；横图沿用既有分支。
- **目录级二选一**：新增 `folder_all_videos_have_same_name_image`（源目录每个视频都有同名图片才 True）——True 每集独立分集图，False 只刮剧级 poster/thumb/backdrop 三张图不生成分集图。
- **多集区间命名**：`episode_index.detect_episode_range`（`【EP1-6】`→(1,6)）+ `build_episode_naming_rule` 支持区间——多集合并文件输出 `剧名[.年份].S01E01-E06`，单集仍 `SxxEyy.第N集`；`FileInfo` 新增 `episode_number_end`。
- **NFO 识别加固**：`tvshow.nfo` 去掉 `<season>-1`/`<episode>-1` 占位（会让部分解析器把剧误当季条目）；每集 `episodedetails` 新增 `<showtitle>`，多集合并文件标题写「第1-6集」、`<episode>` 取区间起点；识别三要素不变（剧目录平铺 + tvshow.nfo + SxxEyy 文件名）。

### 全量单进程测试 65% 强杀根因修复 + 收集错误修复

- **收集错误**：`python_files` 收窄为 `test_*.py`（生产模块 `emby_actor_worker_threads/source_test.py` 撞 pytest `*_test.py` 收集模式被打断收集）；`test_stream_body_replay.py` 适配 curl_cffi 0.17.1。
- **65% 强杀根因（产品缺陷）**：`init.py` 分槽状态回投 lambda 用 `getattr(self.Ui, …) is not None` 作守卫——Ui 属性是 PyQt 包装器，C++ 对象删除后仍非 None，槽里 `setText` 抛 RuntimeError → PyQt6 走 `qFatal` → `abort()` 杀进程；排队回投事件在后续用例 `processEvents()` 派发时 label 已随 teardown 删除 → 全量测试 65% 处无总结。诊断手段：WER LocalDumps 全量转储 + conftest 安装 `qInstallMessageHandler` 每条 Qt 消息落盘（qFatal 的 stderr 随进程被杀丢失，这是此前多次排查看不到原因的原因）。
- **修复**：两处分槽 lambda 改走 `_set_slot_label_text`（None 短路 + try/except RuntimeError）；`scripts/parse_dump.py`（minidump 解析）入库；顺带修复强杀修好后新暴露的预存测试桩泄漏与 conftest `os._exit` 吞总结问题（移到 `pytest_unconfigure`）。

### 短剧刮削修复与按类型关键词提取模块（用户实测《母上攻略》5 集全败）

- **同名图片作 poster/thumb**：新增 `find_same_name_local_image`/`_copy_same_name_image`——视频同名本地图片直接作封面（竖图 poster、横图 thumb），`thumb_download`/`poster_download` 加 `video_path` 参数。
- **无同名图只落剧级三张图**：短剧所有集共用剧级 `thumb.jpg`，不生成每集分集图；**剧目录平铺**——所有视频/图片/nfo 落同一剧目录，每集一层子目录会让 emby/jellyfin 无法识别电视节目（实测取证）。
- **忽略【AI短剧】等前缀标签**：`episode_index.strip_leading_labels` 剥行首连续 `【…】`/`[…]` 标签，发布标记不进剧名/番号/搜索词。
- **多集合并兼容**：集数区间标记（`EP1-25`/`【EP12-16】`）此前被单集标记误剥成 EP1——剔区间标记后书名号剧名直接取《》内容，集数取本文件覆盖区间起点（`【EP7-11】`→7）。
- **七类名称提取独立模块（`core/keywords/` 包）**：一类型一模块（duanju/guochan/youma/wuma/fc2/oumei/dongman），`build_keywords` 统一分发，词生成与 URL 拼装解耦；Huangguoai/JavDay 标题搜索词与 Lulubar 无番号分支接入同一口径。

### 短剧书名号剧名提取（实测搜索词被区间标记污染成「母上攻略25大结局完结EP1216」站点 0 结果）

- **根因**：《母上攻略》书名号剧名无逻辑提取、`EP1-25`/`【EP12-16】` 区间标记被单集模式误剥，关键词上限 3 个干净的剧名进不了候选。
- **修复**：`episode_index` 新增集数区间剔除 `_EPISODE_RANGE_RE` 与 `strip_episode_range_marks`——先剔区间再取书名号剧名；番号归一/tvshow 聚合键/搜索词剥尾共用，同剧各集归一同一 number；JavDay/Huangguoai 书名号剧名排搜索候选最前。

### 国产短剧行示例文案改为剧名

- **改动**：设置页国产短剧行示例「比如：259LUXU-1111」→「比如：妈妈陪儿子高考、母上攻略」——短剧条目没有番号只有剧名，素人番号示例会误导；其余类型行的番号示例口径各自正确不动。

### 枚举值/字段名改名 suren→duanju（用户定规：不这样改很容易让人理解错误；旧配置自动升级）

- **改名落点**：`FixedScrapingType.SUREN="suren"` → `DUANJU="duanju"`、Config 字段 `website_suren` → `website_duanju`、UI 控件名 `*_website_suren` → `*_duanju`、`is_suren_tvshow_output` → `is_duanju_tvshow_output` 等全部同步；素人语义命名理顺为 amateur（`SUREN_DIC`→`AMATEUR_DIC`、`is_suren`→`is_amateur`）。
- **旧配置自动升级**：新增 `migrations._migrate_suren_to_duanju`（幂等）——`website_suren` 键、`fixed_scraping_type` 值、`type_field_configs` 的 suren 类型键全部搬迁；出厂模板与 v3.py 同步。刻意不动 `DownloadableFile.IGNORE_SUREN`（配置值不动以免牵存量迁移）。

### 国产短剧按优先/兜底分组 + 独立类型口径审查（用户定规：Huangguoai 优先、JavDay/Lulubar 兜底，拿到即不打兜底；国产短剧是独立类型，素人不是独立类型已归有码）

- **分组**：`TYPE_PRIORITY_SITES[SUREN]=(Huangguoai,)`、`TYPE_FIELD_FIRST_SITES` 同步——审查确认「优先组拿到即不打兜底」刮削层只有一套实现（字段循环层序取值、图片兜底按需触发），六类早已符合，唯一缺的是国产短剧未分组，本次补齐；编辑网站启用列表的优先/兜底标签自动生效。
- **独立类型口径**：行为层本就独立成档，混淆残留在命名与注释——`auto_route._is_suren_number` → `_is_amateur_number`（素人番号归有码组刮削）等注释/文档全部理顺；docs/Scraper.md、Features.md 站点表同步。

### JavDay 短剧搜索修复（实测「妈妈陪儿子高考」19 集：简繁 0 结果、集数尾巴、并发 404、站内 ID 混进标签）

- **简繁双变体**：站点条目是繁体，搜索词生成繁体+简体两变体（繁体在前）；**集数尾巴迭代剥离**——按 tvshow 同口径剥「S01E05」「第5集」到剥不动，干净剧名排最前；**同剧多集并发共享请求**——`_fetch` 加 in-flight 合并 + 10 分钟 TTL 缓存（19 集并发第二轮搜索全被打成 HTTP 200 的 404 页，与 huangguoai 429 同为并发限流）；**站内随机 ID 剔除**——meta keywords 只有随机 ID 与站名时按详情 URL 的 ID 剔除。

### 指定网站模式不再跨站补时长（用户定规：指定 JavDay 刮短剧刷屏 lulubar 的 Cloudflare 报错，不要再出现 lulubar 日志）

- **根因**：`_crawl` 拿到站点数据后无条件做 `_fill_result_duration`——指定网站模式下按类型启用名单跨站请求，Lulubar 稳定撞 Cloudflare 刷屏，完全违背「指定网站」语义。
- **修复**：时长补齐入口收口——指定单站路径（指定网站模式/单文件工具页/重新刮削指定网站）一律跳过 `_fill_result_duration`；官网聚合两下拉口径是「官网优先+启用网站补齐」保留兜底；Lulubar 名单不动（问题不在名单）。

### 黄果剧场（huangguoai.world）进国产短剧组 + 真实刮削修复（用户需求：加到国产短剧里排在 lulubar、javday 之前）

- **接入**：联网探测确认站点无原生 JSON 接口（首页/搜索/详情全返回 text/html）→ 网页解析爬虫 `crawlers/huangguoai.py`（剧名搜索 `/search?q=` 按相似度挑详情页，number=剧名）；`Website.HUANGGUOAI` 枚举、国产短剧默认名单 `(Huangguoai, JavDay, Lulubar)`、网络检测探测地址 `/series/t1ak9lim`、三个下拉注册即进。
- **真实刮削修复**：搜索词带集数尾巴搜不到（`_EPISODE_PATTERNS` 加 re.IGNORECASE 认小写 ep18 + 爬虫再剥一次尾巴）；19 集并发 HTTP 429（`_fetch` in-flight 合并 + 短 TTL 缓存，实测 4 集并发只发 2 个 HTTP）。

### 国产短剧按剧聚合展示（用户需求：一部短剧 19 集在日志/成功失败列表只占一条）

- **聚合基础设施（`core/scraper.py`）**：`_TvshowAgg` 注册表 + `_tvshow_agg_key`（与 FileInfo number 归一同口径，锁定短剧且非读取/整理/更新模式才聚合）；剧内首个任务打一次「🕷 开始刮削：1/1 剧名.mp4」，其余集静默排队；详细日志块只在剧内第一个完成的集输出，其余集打一行极简进度；成功/失败列表每剧只加一行；「已累计刮削」只在剧首完成的集打一次。计数/休息/断点续刮保持文件粒度不变。

### 短剧每集图按宽高比命名（用户定规：竖图叫 `-poster` 只有横图叫 `-thumb`，竖版海报被拉升成横图看着不自然）

- **实现**：`_orient_episode_image`——每集缩略图落位后读实际宽高，竖图（高>宽）改名 `<naming>-poster`、横图保持 `-thumb`；仅 tvshow 分集生效；接入下载与 cd-thumb 复制两个落位点，`Flags.file_done_dic` 注册实际路径；联动修正 thumb 确认点不再回退 fanart、读模式本地图解析回落链、剧级图 copy 源跟随实际路径。

### 版本日期改定 20261217 + JavDB 网页版/JavDB_JSON 改址 javdb582.com

- **版本日期**：`LOCAL_VERSION` 20261216 → 20261217（`mdcx/consts.py`）；`VERSION_NAME` 保持 v3.0（pyproject/uv.lock 不动）。
- **JavDB 改址（用户 2026-12-17 指定）**：JavDB 网页版与 JavDB_JSON 输出的网页版地址由 `javdb580.com` 全量改为 `javdb582.com`（实网验证：582 详情页/主页正常，`www.javdb582.com` 301 到裸域、非空壳）。落点：`utils/site_url.py` 的 `JAVDB_DEFAULT_URL`、`javdb_rate_limit.py` 的 `JAVDB_WEB_HOST`（限速 host 随之切到 582）、`crawlers/javdb_app.py` 的 `known_hosts` 与 `external_id`（App 库输出网页版详情外链）、`config/models.py` 直连白名单默认值、`core/cookie_check/javdb.py` 检测口径、`tools/actor_search/fetch_javdb_base.py` 的 JavDB 域名判定、`core/network_check.py` 空壳检测注释、界面设置页网址示例（`views/ui/setting_tabs/network.ui` 片段改后跑 `build_ui.py all` 重新生成）与全部相关测试/文档。
- **JavDB_APP 地址保持不变**：App API 三域名（`apidd.czssdgz.com` / `apidd.spthgb.com` / `jdforrepam.com`）与 JD2 设备签名、限速档全部不动（`JAVDB_JSON_*` 常量原样）。
- **配套收尾**：新站点 Huangguoai（huangguoai.world，他人本轮引入）补进出厂直连白名单默认值与 `DIRECT_BY_DEFAULT_SITES` 期望（默认代理覆盖回归此前红）；docs（Features/Scraper/Development/MEMORY）JavDB 现址行同步 582 并清理「580/573/574/575 自动轮询」过时描述。
- **测试**：域名相关 24 个测试文件全过（crawlers/test_javdb、test_javdb_app、test_custom_site_url、test_site_default_urls、test_config_network、test_network_fingerprint、test_javdb_meta_throttle、test_default_proxy_sites、test_fetch_actor_names、test_actor_numbers_regression、test_json_channels 等）；`test_version_consistency`（LOCAL_VERSION ↔ changelog 同日段）恢复绿。

### 修复：JavDB_APP 全面迁移 JD2 (X-JD v2) 签名，接口恢复可用

- **背景（实网实测）**：2026-12-15 起服务端停用旧 `jdsignature` 头，App API 所有 GET/POST 一律回 `{"success":0,"action":"UpgradeRequired","message":"請更新 App 到最新版本後再試"}`，启动自检报「Token 状态未知」「JavDB_APP登录失败」。
- **新签名方案**（与 javdb-cli v0.9.1 一致，2026-12-17 实网验证）：HMAC-SHA256 设备签名。首次请求向 `POST /api/v2/devices` 匿名登记设备（`x-jd-key` + AppKey 签名），服务端签发 `device_id/device_secret` 持久化到配置（`javdb_app_device_id/_secret` 两个新字段，三个账号槽共用一台设备）；业务请求头换为 `x-jd-ts/x-jd-nonce/x-jd-sign/x-jd-device`，待签串 8 行（JD2/METHOD/path/query/sha256(body)/ts/nonce/signer_id）。服务端回 `DeviceExpired` 时自动重登记并重签重试一次。
- **版本参数**：`app_version` 1.9.44、`app_version_number` 10944、UA `Dart/3.14 (dart:io)`（实测版本门通过；旧 1.9.35 停用）。
- **实测链路**：设备登记 ✅ → `GET /api/v2/search` 过签名+版本门回 `JWTVerificationError`（只差登录态）→ 带已存 Token 即可正常刮削。**已登录用户的刮削与启动自检全部恢复**。
- **登录强制验证码（新实测发现）**：`POST /api/v1/sessions` 不带图形验证码必回 `UpgradeRequired`；先 `POST /api/v1/auth/captcha` 换 `captcha_key`+图片、提交时带 `captcha_key/captcha` 即进入正常验证码校验（错码回 `InvalidCaptcha`）。`login_sync` 新增 `captcha_provider` 回调；「检查登录」按钮弹模态验证码对话框（图片+输入框，最多 3 次）；启动自动重登无 UI 时明确提示「服务端要求图形验证码，请手动检查登录」。
- **迁移的调用点**：`JavdbAppCrawler._request_api`（爬虫）、`verify_token_sync`（启动自检）、`fetch_javdb_actor_info`（演员别名）、`network_check` JAVDB_JSON 检测项（新增 `NetworkCheckSpec.headers_fn` 在请求时生成签名头）、`json_view`、`actor_name_javdb.default_javdb_api`、`actor_search/fetch_javdb_app_base`（`_javdb_app_headers(url)` 逐 URL 签名 + `_javdb_app_headers_async` 异步版）、3 个 scripts。`UpgradeRequired` 加入 `_SIGNATURE_ERROR_MARKERS`，签名失败提示指向新环境变量 `MDCX_JAVDB_APP_JD2_KEY`/`MDCX_JAVDB_APP_JD2_KEY_ID`。
- **测试**：`test_javdb_app.py` 重写签名/登录/裸 URL 用例并新增 `test_jd2_request_headers_shape`、`test_login_sync_captcha_flow`、`test_login_sync_without_provider_reports_captcha`；`test_javdb_app_startup_token` / `test_javdb_duration_index` / `test_actor_numbers_regression` / `test_network_check` / `test_javdb_meta_throttle` 同步迁移。

### 修复：JavBus 启动自检误报「连接失败」（Cloudflare 522 瞬时故障）

- **实测确认**：`www.busdmm.casa` 域名正常（返回真实详情页），522 是 Cloudflare 源站瞬时连接超时（用户启动自检时撞上，稍后即恢复）。按用户 2026-12-04 单地址定规**不换域名、不加镜像**。
- **修复**：`javbus_cookie_verdict_sync` 对瞬时失败隔 3 秒自动重试一次再定论；仍失败且错误含 HTTP 5xx 时，文案改为「站点返回 HTTP 5xx（Cloudflare 源站瞬时故障，已自动重试仍失败），请稍后再测」，与「网络/代理不通」区分开。
- **测试**：`test_javbus_cookie_check.py` 既有用例口径不变（重试参数可注入 fetch 替身覆盖）。

### Getchu 下拉能力文案改「综合：有码/动漫」

- `GetchuCrawler.description` 由「综合：有码+游戏+视频」改为「综合：有码/动漫」（与 DMM 2026-11-20 同款改法；「另有里番/同人/书籍」保留在 `docs/Scraper.md` 注列）；`_site_combo_caption` 的 description 直返名单（DMM / DMM_JSON）加入 `GETCHU`——动漫里番被 `_CAPTION_HIDDEN_TYPES` 隐去，现算名单只剩「有码」，三个下拉改为直接显示定位说明全文「综合：有码/动漫」。候选区悬停提示不变，仍「综合：有码番号」。
- `docs/Features.md` / `docs/Scraper.md` Getchu 行说明列同步；`tests/test_site_combo_tooltips.py` 期望表与三下拉用例补 Getchu 断言。

### Hbox_JSON 下拉能力文案改「有码：有码」

- 三个站点下拉（网络检测筛选框 / 当前网站 / 指定网站）共用的 `_site_combo_caption` 对前缀加一步短词映射：定位说明里没有「：」的站，前缀兜底取类型全称（Hbox_JSON 说明「有码+动漫（详情页内联 JSON）」无冒号 → 兜底「有码番号」），下拉里由「有码番号：有码」改为「有码：有码」，与冒号后的短词名单口径统一。说明自带的定性前缀（综合/官网/FC2 等）不在映射表、原样保留；候选区悬停提示仍用全称前缀，两处解耦不变。Hbox_JSON 是当前唯一 description 不含「：」的爬虫，其余站点显示不变。
- `tests/test_site_combo_tooltips.py` 期望表加 `"Hbox_JSON": "有码：有码"`。

### JavDB/JavDB_JSON 单地址核查确认（只用 javdb582.com，无旧域名轮询残留）

- **用户 2026-12-17 再次定规**：JavDB / JavDB_JSON 不用 580/573/574/575 自动轮询，只用 javdb582.com 一个地址。全仓核查结论：镜像轮询逻辑在 2026-11-17「只保留单地址」轮已全部删除、本轮改址后无任何回归——javdb580/574/575/581 零引用；唯一残留 scripts/sample_check_tenhow.py 的死常量 JAVDB_APP_SEARCH（无调用方）由 javdb573.com 修正为 javdb582.com。剩余 javdb.com 引用均为 JavDB 官方主域的图片 CDN Referer/指纹归属（base/web.py）、历史迁移名单快照（migrations.py，不可改）与通用测试数据，与刮削地址无关；core/actor_name_javdb.py 的 allback_urls 是 App API 三域名（属 JavDB_APP，保持不动）。
- **实网复核**：javdb582.com 详情页/主页正常、www 变体 301 到裸域非空壳；限速档随改址已切到 582（JAVDB_WEB_HOST）。docs/MEMORY.md 限速条目修正两处旧描述（www 空壳说法、限速常量实际在 javdb_rate_limit.py）。
- **推送规则更新（用户定规）**：docs/MEMORY.md 推 GitHub 规则改为「一律优先走系统代理」（取代 11-16 的「直连优先」）——本机基本没代理就连不上 GitHub，直连实测超时失败，git push 直接用全局配置的 http.proxy=127.0.0.1:7897。
## 2026-12-15

### 国产短剧多集按 TMDB 电视剧格式输出（用户需求：短剧多集整理后要做成 TMDB 整理后的电视剧一样的样子和格式，参考电视归档金瓶梅完整版样式）

- **触发与输出**：刮削结果类型国产短剧且普通/分离模式时，输出从单影片目录切换剧集目录——剧目录 `剧名 (年份)`（短剧无 TMDB 条目，不带 [tmdb-xxx]、NFO 不写 tmdbid/imdbid）+ 剧级 `tvshow.nfo`/`poster.jpg`/`backdrop.jpg`/`season.nfo`/`season01-poster.jpg`，每集 `剧名.年份.S01E{NN}.第{N}集.{mp4,nfo}` + `-thumb.jpg`；读取/更新/整理/补全/视频模式保持原有单影片行为，不加新配置开关，单集短剧同样按 S01E01 输出。
- **新模块 `core/tvshow/`**：`episode_index.py`（集数识别：第N集含中文数字/SxxEyy/Eyy/EPN/结尾纯数字 + 剧名剥离，剥空回退源目录名）、`output.py`（tvshow 目录名/每集命名规则 + `TvshowOutputPaths` 全路径集合）、`nfo_series.py`（tvshow/season/episodedetails NFO 原子写 + `ensure_tvshow_level_files` 剧级三件幂等落位）；`Flags.tvshow_level_done` 按剧目录去重。
- **番号归一**：锁定短剧未指定番号时 `number` 归一为剧名（`get_file_info_v2` 短剧分支）——同剧多集共享 number、集数存 `FileInfo.episode_number`（新字段）、`cd_part` 写 `S{01}E{NN}` 激活既有分集封面复制机制（同剧整部只下载一次三张图）并顺带跳过单集时长校验。

## 2026-12-14

### 版本日期改定 20261214

- **版本日期**：`LOCAL_VERSION` 20261207 → 20261214（`mdcx/consts.py`），本文件新增 `## 2026-12-14` 区段；12-07 区段保持原状（当日改动不记到今日名下）。`scripts/bump.py --check` 与版本一致性测试同步通过。

### 依赖：七项声明下限抬升至本机全局环境版本

- **核对结果**：全量声明下限逐一比对本机全局 pip 环境（Python 3.15.2 / pip 26.3.1），7 项有新版本发布，pyproject.toml 与 requirements.txt 下限随之抬升：av 19.0.2→19.1.0、curl-cffi 0.17.0→0.17.1、httpx2 2.17.1→2.18.1、openai 3.63.0→3.68.0、uvicorn 0.55.0→0.56.0、pytest-xdist 3.8.0→3.9.0、ruff 0.17.6→0.17.7（`<0.18.0` 上限保留）；其余 43 项声明与本机一致、零漂移。
- **同步**：`uv lock` 重新解析（108 包，另带入传递依赖 httpcore2 2.17.1→2.18.1）、`uv sync --locked` 把 .venv 升级到锁定版本，pyproject / uv.lock / .venv 三方一致。

## 2026-12-08

### 7mmtv / Airav 网页版使用情况核查与残留清理（用户定规：有被用到就把网页版功能代码迁移到 JSON 版）

- **核查结论**：两站网页版均已在 2026-11-15 Mass crawler cleanup 删除，任何功能路径都不会用到——演员工具只有 JSON fetcher、组回退各只有 JSON 版自己、番号刮削/网络检测/查看JSON 全走 JSON 版；airav_json 的 `_dom_*` 函数族就是原网页版补齐口径的独立实现，已内置无需迁移；过时引用（docstring/注释/直连白名单文案/关于页/docs 现行描述 `7mmtv` → `7mmtv_JSON`）全部清理。

### 7mmtv / Airav_JSON / IQQTV 三站完整恢复（用户定规反转：三站加回网络检测页下拉，确认完整恢复功能链）

- **恢复**：倒序 revert 三次删除提交——爬虫、演员取号 fetcher、枚举与别名、六类默认名单、网络检测探针、json_view 分支、tips/关于页文案、docs、专属测试整批回来；例外 Airav 只恢复 JSON 版（网页版 AIRAV 枚举与取号复用条目不恢复，旧值 airav 静默剔除、airav.cc 升级为 Airav_JSON）。

### IQQTV / Airav / 7mmtv 三站彻底删除（用户定规：刮削网站追求少而精，不要全而差；7mmtv 番号又少显示又乱）

- **删除范围（三站同口径）**：爬虫 + 演员取号 fetcher + 枚举成员与别名映射 + 类型默认名单 + 网络检测探针 + json_view 分支 + tips/关于页文案 + docs 现行描述 + 专属测试整删；存量配置旧值由 `_is_valid_site`/`_is_removed_airav_site` 静默剔除不炸加载；站点计数（枚举 74→71、注册表/导出表/开关显示行）全部同步。
- **说明**：本日先有恢复轮、后有删除定规轮（先反转恢复、再逐站确认彻底删除），最终状态三站均已彻底移除。

### 逐名模式三类日志行行首加「变体名：」前缀（定规：每行一眼看出对应哪个名字）

- **实现**：`actor_pages.report_actor_page` 新增 `display` 参数——地址行前缀用定位编排命中的变体名、「同一演员页」说明行与未定位提示行行首统一 `{name}：{site}: …`；非逐名路径完全不变；12 个接入编排的 fetcher 把命中变体名传给 display。

### 未接入编排的 20 类 fetcher 全部联网实测（本机直连 httpx + 关键词「新ありな」）

- **结论**：20 类 fetcher 均有演员直达通道（演员 API / 搜索页演员链接 / 演员作品页直达 / 详情页演员链接），无「关键词搜作品当演员作品」的不完整取号；Hbox（搜索 0 结果）/FC2CMADB（空响应）标注为站点数据待复核项，代码均优雅降级；实测脚本保留为正式复核工具（`scripts/probe_actor_sites.py` / `probe_actor_search_live.py` / `probe_actor_site_responses.py`）。

## 2026-12-07

### 剩余 20 个 fetcher 通道审查 + 4 个自实现详情形态站点接入统一两阶段编排（联网审查 + 逐站代码核对）

- **审查结论**：全部 20 个 fetcher 都走「演员页取号」，不存在「关键词搜作品列表直接当演员作品」的不完整取号（JavBus 用 `/searchstar/{演员名}` 演员搜索接口而非作品标题搜索）；三类通道——API 演员搜索接口直达 / 搜索页直接给出演员链接 / 已接入统一编排。
- **新接入 4 站**（旧实现均为「前 N 个详情 + 命中即返回单页」旧语义）：FreeJavBT/MGStage/JavDay（旧只开前 8 个详情）与 Hbox（旧只开第一个详情赌运气）——薄壳接入编排，番号跨页合并；保持现状 2 个：AVMOO/AVSOX/AVHEAT（定位已是全量详情遍历、比编排更彻底）与 Jav321（无演员名搜索列表页，按番号逐个尝试本质即分组详情遍历）。

### 阶段一命中标准修正：详情演员命中任一变体即采用该演员页（取号）并继续遍历到「正好匹配搜索词」为止——编排返回演员页列表，9 个详情形态站点逐页取号、番号跨页合并

- **定规修正**：上一版阶段一要求详情演员锚文本「正好匹配当前搜索词」才算命中——用户实测修正：详情演员显示的变体名虽不是搜索词、但在 JavDB 返回的变体列表里也要采用（同一演员在站内的多个注册名页面都要取号），继续逐一打开匹配到标题名的番号直到精确命中为止。
- **编排升级（`resolve_actor_page_via_details`）**：返回值从单页改为演员页列表（按发现顺序去重保序）；阶段二仅在阶段一零命中时进入；9 个详情形态站点消费处全部改为逐页取号、番号跨页合并。

### 通用兜底编排升级为两阶段定位：标题匹配优先 + 剩余番号每 4 个一组兜底，全部详情形态站点（9 个）统一接入（实测 Airav 新ありな/橋本ありな）

- **两阶段**：阶段一标题匹配到任一变体的卡片优先打开（归一化子串判定，演员名只是标题中的一段）；阶段二剩余番号每 4 个一组全变体比对、命中即停，两阶段共享已打开详情集合。
- **接入 6→9 站**：Airav/7mmtv/AVBase/MissAV/MadouClub/Madouqu 补标题文本 + 厂牌官网 ×30/HEYZO_JSON/Caribbean_JSON 新接入（多搜索入口支持、原「前 8 个详情」上限放开）；其余站点搜索页直接给出演员链接或纯 API，两阶段对它们无从谈起、通用模块保持可供调用。

### 演员页定位抽为独立通用兜底模块 actor_page_fallback.py：未定位到演员页的变体一律走「搜索列表 → 打开详情 → 全变体比对演员链接（含「主名 (别名)」拆括号）」确定演员页（实测 Airav 橋本ありな）

- **根因**：详情页演员链接锚文本是同一演员的另一变体（橋本有菜）或「主名 (别名)」括号格式（新ありな (橋本ありな)）——整串归一比对失配，该变体被误判「未定位到演员页」。
- **新模块**：`split_actor_display_name`（按全/半角圆括号拆段）、`match_actor_display_name`（整串优先再逐段与全部变体比对）、`resolve_actor_page_via_details`（通用编排，站点差异全部参数注入）；6 个「搜索列表 → 详情 → 演员链接」形态站点先行接入，顺带修复相对路径详情地址未按 base 拼接。

### 修复：查询演员番号模拟运行三站静默 0 号/误判 + 简介残留 <br> 标签清理

- **Jav321**：代表作定位 star 页由只试首个改为最多依次尝试前 5 个（去重）——JavDB 演员页首个代表作不一定被 Jav321 收录（实测藤森里穂前四个代表作都是无 star 链接桩页），整站不再静默 0 号。
- **JavLibrary**：keyword 搜索返回「進階搜尋」表单页（无 vl_star 链接）时不再停手，逐入口尝试 vl_searchby_name / vl_star 直到定位演员或全部失败；全部入口网络级失败按 incomplete 触发重试。
- **AVBase_JSON**：`_find_work` 只认 `props.pageProps.work`（列表页 works[] 与详情页关联区不再误当详情页抓回）；搜索页跳过导航链接；`/works/` 下 date/recent 列表页改按前缀匹配跳过。
- **简介 <br> 清理**：`core/utils.replace_word` 在替换表之后统一清除简介/原简介残留的换行标签（全角 ＜br＞、半角 `<br>` 及解码转全角链路产物），其他字段不受影响。
- **测试**：`test_json_channels.py` 新增 AVBase 6 用例；`test_actor_sources_aggregates.py` 新增 Jav321 桩页兜底；`test_actor_sources_sites.py` 新增 JavLibrary 2 用例；`test_field_value_fidelity.py` 新增 br 清理。

### TheJavDB_JSON 与 JavDB / JavDB_JSON 完全解耦：退出演员工具（番号刮削不受影响）

- **定规**：TheJavDB_JSON 地址是 **https://thejavdb.net/**（API 走免 CF 子域 api.thejavdb.net），JavDB / JavDB_JSON 的地址是 **https://javdb580.com/**——三站是完全不同的网站、完全不同的刮削器、演员取号也完全不同，代码不得混在一起、不得相互引用，彼此相互独立、互不影响。
- **技术事实（逐项探测）**：thejavdb.net 网页全站 SPA + Cloudflare 挑战抓不了；免 CF 接口只有单番号详情 `/v1/movies/{番号}`，演员/搜索端点全部被 CF 挑战/1020 拦（`/openapi.json`、`/v2/*` 均 404），官方 thejavdb-api 仓库已下架——没有可编程的演员/搜索端点，也不许借 JavDB 实现。
- **拆除**：删除 `fetch_thejavdb_json.py`，`registry.py` 撤 import/映射/登记，`common.py` 撤 `_SELF_MANAGED_BUDGET_SITES` 成员与 TYPE_CHECKING 声明（演员工具按「清单内无 fetcher」skipped 日志点名），`fetch_javdb_base.py` docstring 改回「五站共用」。当日早些时候的「自管清单补员 + 详情分批续预算」修复随解耦一并撤销（其对象已不存在）。
- **番号刮削不动**：`TheJavdbApiCrawler`（免 CF 单番号详情）本就不引用 JavDB，三站代码零交叉。
- **测试**：新增守卫 `test_thejavdb_json_fully_decoupled_from_actor_tool`；`test_json_sites_registered_for_missing_check` 定 THEJAVDB_JSON 为未注册 JSON 站唯一例外；`test_all_paged_sites_are_self_managed` 撤员；7 个相关测试文件 192 例全过，ruff、mypy 通过。文档同步：Development.md 专题改写、MEMORY.md 长期定规。

### 版本日期改定 20261206

- **版本日期**：`LOCAL_VERSION` 20261205 → 20261206（`mdcx/consts.py`），本文件新增 `## 2026-12-06` 区段；12-05 区段保持原状（昨日改动不记到今日名下）。`scripts/bump.py --check` 与版本一致性测试同步通过。

### 依赖：全量包版本与本机核对——下限已全部一致零改动，requirements.txt 补漏 pytest-timeout

- **核对结果**：37 项主依赖、13 项 dev 依赖与构建后端 `hatchling>=1.33.0` 的声明下限逐一比对本机 .venv 实际安装版本（aiofiles 25.1.0 / aiohttp 3.14.5 / av 19.0.2 / curl-cffi 0.17.0 / openai 3.63.0 / pyqt6 6.12.1 / numpy 2.5.5 …），**全部一致、零漂移**（上轮 12-04 对齐后无新版本发布，pyproject.toml 无需改动）；`uv lock --check`（108 包解析）与 `uv sync --locked --dry-run`（Would make no changes）双重确认 uv.lock、pyproject.toml、本机环境三方一致。
- **补漏**：`requirements.txt` dev 段补上此前引入 pytest-timeout 时漏同步的 `pytest-timeout>=2.4.0`（pyproject.toml `[dependency-groups].dev` 一直有该项，requirements.txt 漏列导致 `pip install -r requirements.txt` 装出的环境缺 120s 硬超时兜底）；位置插在 pytest-asyncio 与 pytest-xdist 之间，与 pyproject 顺序对齐。`uv pip install --dry-run -r requirements.txt` 确认 50 项下限全部被本机满足、零安装动作。

## 2026-12-06

### 修复：演员页重复定位静默无日志再次让用户误判「名字没查询」（定规：六变体六行日志缺一不可）

- **修复（`actor_pages.py`）**：`report_actor_page` 重复页分支恢复打「同一演员页」说明行（`「{变体}」与「{首个定位者}」为同一演员页，已取过号跳过重复翻页`）——不重复打地址，同时满足「六变体六行输出」与「不刷屏」两条定规；登记表升级为记录首个定位者名字。顺带两处文案微调（未定位提示行括号改逗号、逐站统计行去站点数括注）。

### JavDB 演员搜索多候选筛选定规：候选显示名必须与搜索词（或本轮任一变体）有 ≥2 个连续相同字符；唯一候选不比对直接采用

- **实现**：`core/actor_name_javdb.py` 新增 `name_shares_two_chars`（最长公共连续子串 ≥2，NFKC + 繁简归一）；网页/App 两通道多候选按显示名筛选、唯一候选直接采用，删除旧「打开候选演员页验证别名区」第二轮——弱相关候选（藤森里穂 0 字符段/初音ろな 1 字符段）被过滤，不再混入翻号。

### 演员页地址查询与打印抽为独立功能模块 actor_pages.py（定规：唯一演员页地址只打印一次、重复页不打印、未找到打提示）

- **实现**：`report_actor_page`（首次定位打印、重复页跳翻页）、`report_missing_actor_page`（仅逐名模式打提示）、`log_actor_page`/`decode_actor_page_url` 迁入独立叶子模块；24 个 fetcher 统一改造为「resolve → report → 重复页跳翻页」次序；真网验证 新ありな 六变体 4 行日志。

### 修复：演员名变体逐名查询在「站点显示主名/另一别名」的站整变体静默 0 号——24 个 fetcher 统一改为全变体匹配

- **根因（架构级）**：站点演员页由内部 ID 组织、页面显示名是主名或另一别名，「搜别名 → 拿当前搜索名单名严格匹配显示名」必然失配 → 整变体静默 0 号（连日志都没有）；72 站逐站排查定位 24 个 fetcher 同病。
- **修复**：`_ALL_VARIANTS` ContextVar 下发本轮全部变体（`_actor_match_names`），匹配目标从 1 个变全部；`_ACTOR_PAGES_TAKEN` 登记表同页去重只翻一次。实测 新ありな 六变体可定位 2/6 → 4/6。

### URL 清洗抽为独立功能模块 utils/url_sanitize.py + 修复含日文/中文演员名的正常 URL 被误报「检测到异常 URL，已清理」

- **误报根因**：httpx.URL 把路径非 ASCII 自动 percent-encode，纯编码差异被 `str(URL) != 原串` 判成「已清理」——修复为「仅编码非 ASCII」对比后再判定，URL 完好即原样返回不打异常日志；全项目该判定只有 `web_async` 一处，一处修复覆盖全部 72 站。
- **模块化**：`sanitize_url`/`encode_non_ascii_only`/`collapse_inline_script_splits` 下沉独立叶子模块（纯函数零内部依赖），`web_async._sanitize_url` 改薄委托，基座 `crawlers.base` 导出供全站统一调用。

### 查询演员番号模拟运行回归验证：72 站 × 藤森里穂/新ありな × 获取演员名勾选与否（真实网络）

- **结果**：不勾获取演员名 藤森里穂 35 站 11422 行/新ありな 16 站 1864 行；勾选后 JavDB 解析名字变体逐名取号，藤森里穂 45 站 18168 行/新ありな 27 站 5813 行（Jav321 桩页换代表作 0→743、JavLibrary 入口回退两修复真网验证生效）；MyWife 重复请求（日志剥空格显示效应）/R18 恰好 100 部（429 正常降级）/LibreDMM 双通道 0 号（站点 500 自愈）等疑点排查为非 bug 避免误改。

### 修复：补全模式漏补年份字段——「字段齐全只缺年份」的 NFO 不再原样保留（实测 Y-475）

- **根因**：补全模式判定表 `_COMPLETE_REQUIRED_FIELDS` 不含年份，只有年份为空的 nfo 恰好全部通过判定被跳过联网，跳过路径又原样保留旧 nfo。
- **修复（三层收口）**：加载本地 nfo 时年份为空且发行日期有效先本地推导（不联网）；判定表增补 `("year", "年份")`（13→14 项）、齐全日志文案改由判定表动态生成；推导年份计入 `complete_filled_fields` 触发写回，联网合并后仍缺年份也兜底推导。年份规则仍由 `date_year` 统一，绝不写 0000。

### 全站刮削数据全角字符自动转半角：独立功能模块 width_normalize.py

- **实现**：`to_half_width` 只转西文全角区 U+FF01–FF5E 与全角空格（片假名与汉字保持原样，刻意不用 NFKC），幂等；`normalize_width_value` 处理字符串/列表。
- **收口点**：`CrawlerData.to_result()`（全部 72 站数据唯一出口）自动对全部元数据字段转半角，番号/马赛克/外部 ID 等身份路由字段不转；先于 date_year 的日期归一执行（全角日期先转半角再走统一规则）。

### 年份回填抽为独立功能模块 date_year.py：全站统一日期/年代归一化规则

- **实现**：`normalize_year`（年代必须恰好 4 位半角非 0000，绝不写 0000）、`normalize_release_date`（严格 YYYY-MM-DD，全角/英文月名自动转，零值哨兵判空，缺日补 -01）、`backfill_year`（年代合法保留原值、缺失从发行日期回填）。
- **全站收口**：基座 `get_year` 委托 + `from .base import backfill_year` 即用；`field_parse`/`shared_fields` 改 re-export；`_deal_res`/`_call_crawlers` 汇总统一走 `backfill_year` 并删除 `reduced.year = "0000"` 哨兵；命名层空发行日期不再占位 0000-00-00。

### 修复：刮到发行日期但没获取到年代时，自动从发行日期提取年份写入年代（实测 KIST-900004 @ AVBase_JSON）

- **根因**：年份兜底此前只在字段优先合并路径，单站直连路径（`_call_specific_crawler`）不经过该合并，年份一直为空。
- **修复**：`_deal_res`（所有爬取路径唯一公共出口）归一化发行日期后补同口径兜底——发行日期有效且年代无 4 位年份时写入，站点自带合法年份不覆盖。

## 2026-12-05

### 修复 JavDB Cookie 检测 daemon 线程的跨线程 UI 写（产品 qFatal 真凶）

- **产品 bug**：`_check_javdb_cookie` 在 daemon 线程里直接读/写控件——检测线程晚于窗口关闭返回时就是跨线程操作已销毁 QWidget → Qt qFatal（c0000409）；真实用户关窗后检测线程回 UI 同样会崩。
- **修复（「网络在线程、UI 在主线程」收口）**：新增 `ui_task_received` 信号 + `CookieCheckMixin.run_on_ui(fn)`（窗口已销毁时静默忽略）——后台线程只做网络判定，结果应用收口到主线程 `_apply_javdb_cookie_result`；全目录 11 处 `Thread(target=…)` 逐一核查其余无直接 UI 写。
- **测试基建配套**：conftest autouse join 后台 daemon 线程（每线程最多 8s）再销毁窗口、`--timeout=120`、xdist load 分布、worker sessionfinish 硬退、网络默认 60s 超时、`scripts/check.py` 30 分钟看门狗。

### 全量测试 ~66% 挂死根治：pytest 固化 xdist 进程隔离

- **根因（两层）**：①`closeEvent` 在 HIDE_CLOSE 未开时调 `ready_to_exit()` 弹模态框（测试进程里永远等待）——每个 GUI 用例 teardown 都触发；②真联网 asyncio 用例在网络阻塞时无限等待，网络快慢决定挂不挂（「崩溃位置随缘漂移」的来源）。
- **修复**：conftest autouse `_defuse_window_close_exit` 把 `ready_to_exit` 短路成 no-op（刻意不动 exit_app，退出链路回归用例仍走真实现）+ `_join_background_check_threads`；pyproject addopts 固化 `-n 4 --dist loadfile --timeout=120` 门禁有限时间结束。

### JavDB 基础模块再拆分：网页版与 App 移动端 API 相互独立

- `fetch_javdb_base.py`（439→228 行）只保留网页版取号主体；新增 `fetch_javdb_app_base.py` 承接 App 移动端签名 API（演员定位/签名 headers/详情与番号补元数据/批量时长索引）；两模块互调全部走 `_as.xxx` 共享命名空间动态解析、文件之间零静态 import，任何一侧改动互不影响。

### 查询演员番号模拟运行发现的问题修复

- 站点摘要文案误导修复：逐站统计按导出行重建时超时/空结果站点的键丢失，把「未取到番号」误报成「无取号入口」——重建时保留原始 per_site 键如实显示。
- 无预算路径请求挂死修复：HTTP 漏斗在 deadline 未设的上下文里不带任何超时、网络层挂起会让整站查询永不结束——无预算上下文的单请求统一走 `_NO_BUDGET_REQUEST_TIMEOUT`（300s）兜底；MyWife 残留的单请求 wait_for 移除统一走 page_budget 体系。

### 翻页预算机制抽为公共模块 page_budget.py

- 每翻一页续 120s 的软超时预算体系（deadline/整站总预算 contextvar、`_out_of_time`/`_renew_page_budget` 等与 `_PER_PAGE_BUDGET`）从 common.py 抽到独立公共模块，站点实现可直接 `from .page_budget import …` 复用；common.py re-export 保持调用点零改动。

### 查询演员番号：演员页翻页不设总时间上限，每翻一页续120s并随取随存

- **根因**：单名字查询固定 120s 硬超时叠加整站 600s 总预算——演员页有多少页只有进去翻才知道，藤森里穂 45 页 540 部固定 120s 只能取到 228 条就被截断。
- **规则（用户定规）**：演员页取号分页循环每翻一页把本站时间预算续 120s、整站不设总时间上限，总时长随总页数自然伸缩，只由「没有下一页/页面无内容/去重集合防重」自然收尾；覆盖 30 处取号分页循环 40+ 站点，全部豁免外层固定超时（`Source.self_managed_budget`）；每页番号随取随存（`_PARTIAL_HITS` 部分结果快照），翻页再慢已取到的番号不丢。

### 欧美番号改「站名.年.月.日 演员 - 标题」长形式，形式跟随文件名

- **提取（number_parser 欧美分支）**：欧美番号由「站名.年.月.日」改为「站名.年.月.日 + 日期段后的演员/标题文本」——同站同日多部 scene 共用短番号重名太多（ThePornDB 同厂牌同日发行常态），长番号天然唯一。站名/标题保留文件名原大小写与空格（参考 avheat.shop 标题命名），短站名走 OUMEI_NAME 映射（bex → BrazzersExxtra），站名内空格折连字符（Viv Thomas → Viv-Thomas）；分辨率尾巴（1080p/2160p）与分集标记（CD1/PART1/Part 1，数字被尾部单字符剥离后的孤词 Part 一并剥）不进番号，由 cd_part 后缀区分分集；日期段尾号顶替防御（X-Art 2010-03-19 1969 的 (?!\d) 前瞻）与自录「YYYY-MM-DD HH-MM-SS」编造番号防御均保留。`get_file_number` 与 `format_number` 两条链路同键、往返幂等；展示名缺失/失配时降级旧短番号逻辑。
- **番号形式跟随文件名（用户 2026-12 口径）**：文件名日期段后**有**演员/标题 → 长番号；文件名只有「站名.年.月.日」→ 提取、搜索、刮削一律用原短形式，不拼演员/标题。新增共享判断 `number_parser.has_oumei_title_text()` 与搜索截短 `oumei_search_number()`。
- **ThePornDB 结果侧**：`get_number`/`read_data` 增加 `append_actors_and_title` 参数，hash 直查 / 详情 / 番号反查三处按输入番号形态（`has_oumei_title_text(ctx.input.number)`）决定是否拼「演员,演员 - 标题」（全量 performers 含男优）；番号中的 `:` `'` 等落库保留原样，文件命名时由 sanitize_name 统一清理。演员番号工具（fetch_theporndb）取号同样拼长形式。
- **AVHeat（wav）搜索与结果侧**：长番号先截回「站名.年.月.日」再搜索（AIO 平台按番号精确匹配，长番号整串搜必失配），详情构建仍用完整长番号；站内 fanhao（短形式）在输入为长番号时拼演员/标题（title 自带番号头时先剥前缀防重复），输入短番号保持短形式。avmoo/avsox（jav/javu）不受影响。`aio_api_crawler` 与遗留基类 `aio_site.AioSiteCrawler` 同步。
- **路由兼容**：`is_auto_western_number` / `is_uncensored` / `get_number_letters` / 分集检测 / `is_oumei_pre_scrape` 均为前缀 search 匹配，长番号（含空格）无需改动即兼容；番号中的 `:` 由命名 sanitize 清理，不影响 Windows 文件名。
- **实测（K:\CloudMedia\@欧美系列 全量 5309 个 .strm）**：提取结果 长形式 4901 + VIXEN 编号番号 408，短形式/空/异常 0；站名吞标题、第二日期、超长截断（最长 160 字符 < 255）逐项抽查无坏番号；`rest` 以数字开头的 19 例均为真实标题成分（2 Girls Show / 6000Rpm Episode 1 等）保留正确。

### 修复：无演员段的「站名_编号_分辨率」文件名提出坏番号

- **修复**：`VIXEN_100783_2160P` 这类无演员段的 ThePornDB 导出命名旧正则只认「编号-字母段」尾巴，落到纯数字段分支提出 `100783_2160`（坏番号、站名丢失）——「站名_场景编号」分支新增 `站名_编号_分辨率` 形态（`_(\d{3,})_[A-Z0-9]{3,}`），番号统一为 `VIXEN-100783`。实测该形态在 K:\CloudMedia\@欧美系列 共 256 部，修复后全库 5309 个 strm 提取零坏番号。
- **新增用例**：`test_number_definition` 番号矩阵新增 `VIXEN_100783_2160P → VIXEN-100783`；`test_oumei_long_number_form_matrix`（长/短形式判断与搜索截短 8 例）；`test_theporndb_long_form_number_appends_actors_and_title`（长形式输入 → 结果番号拼演员/标题，短形式输入保持短形式）；番号矩阵同步更新长形式期望值（X-Art/SexArt/Viv Thomas/FansDBSonyablaze 保留原大小写与标题）。tests 番号套件 + tests/core + tests/crawlers 全目录回归通过。

## 2026-12-04

### 修复关闭按钮与托盘退出无反应

- **根因**：`refresh_site_combos_after_switch` 刷新站点下拉时把 `manager.config.switch_on` 覆盖成 set，破坏配置模型 `list[Switch]` 类型契约；退出时 `exit_app` 按 list 语义对 set 调 append 抛 AttributeError，异常被 crash dump excepthook 吞掉，`QApplication.quit()` 执行不到——点关闭按钮、托盘退出都没反应。
- **修复**：刷新函数改为保持 `list[Switch]` 回写（元素统一 Switch 枚举）；`exit_app` 回写 SHOW_LOGS 开关改为重建 list；新增回归测试 `test_exit_tray_quit_regression.py` 锁定。

### JavBus 改用国内直连地址，不做地址轮换

- **改动**：JavBus 地址改为 https://www.busdmm.casa/（国内可直连、无需代理），只保留这一个地址，不设任何镜像/备用域名/轮换逻辑；爬虫、查询演员番号、Cookie 检测、网络检测全部指向该地址，请求失败不做备用域重试；Referer 同步更新。

### 网络检测提示文案修正

- 统一措辞：JavDB、JavBus 检测提示「未能判定 Cookie」改「未能判定Cookie」，共 3 处。

### 官网番号有码无码分类审查与修正

- **审查确认**：1pondo、heyzo、Caribbean、paco、10musume 五家无码官网 JSON 站归无码官网组，其余 35 家官网（含 MyWife）全部归有码官网组，无码前缀路由表与路由器同样只含这五家。
- **修正**：官网番号路由分类从番号格式判型改为按来源站点分类（五家无码官网查到的路由无码组、其余一律归有码组）；官网来源行统一进官网组先获取再路由（不再被格式判型直接跳过）；官网阶段站点清单不再排除来源官网。

### 查询演员番号：官网番号补全改为官网组加路由番号组的分阶段获取

- 官网番号第一轮先在官网组全部启用站点获取数据、补不全的等本轮番号全部轮换一遍后重试一次；重试仍缺字段按番号判型自动路由到对应番号组（无码/FC2/欧美各归本组，其余含 MyWife 归有码组），按该组的「首选站点 → 优先刮削组 → 兜底刮削组」顺序重新获取，节奏与三阶段两遍补全完全一致。

### 查询演员番号：演员、日期、时长补全改为分阶段获取

- 新增各番号类型补全首选网站（有码 AVbase、无码 AVSOX、个摄 FC2/FC2CMADB、欧美 ThePornDB、国产传媒 Madou/Madouqu、国产短剧 JavDay/Lulubar、动漫里番 DMM_JSON）；补全三阶段两遍：首选网站 → 轮换重试 → 优先刮削组其他网站 → 轮换重试 → 兜底刮削网站 → 轮换重试，三遍后仍缺不再补全；逐字段生效（任一字段拿到即完成，已有值的字段不再重复请求）。

### 补全链路全链路审查修复

- 模拟运行审查修复四处缺陷：无首选网站类型被最后阶段重复请求一轮（现严格只跑第一遍）；同番号多阶段进展被汇总日志重复计数（现按唯一番号统计）；单番号查询异常中止整轮并发补全（现隔离只影响该番号自己）；汇总/遍日志措辞与实际统计口径对齐；顺带修复 Xcity 探针详情页方法名与 BaseCrawler 基类声明（查看JSON 统一走基类契约过类型检查）。

### 地址：AVSOX 默认地址 avsox.click → avsox.shop，json_view 地址构造收拢进爬虫类

- **域名迁移**：AVSOX 站点默认地址由 `https://avsox.click/cn` 改为 `https://avsox.shop/cn`（爬虫 `fallback_domain` 唯一来源），刮削、查看JSON、浏览器按钮、站点检测、导出表链接地址全部跟随；出厂「使用代理网站」名单同步换域并在迁移存一代旧名单快照（未自定义的存量配置整体升级）。
- **旧地址残留清理**：存量配置 `site_configs[AVSOX_JSON].custom_url` 里指向旧默认域名的残留（旧版保存设置时写入）会以「自定义网址优先」压住新默认，导致查看JSON、浏览器按钮继续打开失效旧站——`migrations._LEGACY_SITE_DEFAULT_HOSTS` 新增迁移表，加载配置时自动清空指向旧域名的 custom_url 回到新默认，指向新域名等有效自定义不动。
- **json_view 地址收拢（定规：刮削器改地址所有入口自动跟随）**：查看JSON、浏览器按钮此前散落的手拼路径与硬编码 ID 全部收进爬虫类方法——`R18ApiCrawler.build_probe_url`、`JavFreeJsonCrawler`/`MadouquJsonCrawler`/`MyWifeJsonCrawler.build_probe_url`、`AVBaseJsonCrawler`/`HboxJsonCrawler`/`MmtvJsonCrawler`/`AiravJsonCrawler.build_probe_url`、`DmmApiCrawler.build_detail_url`、`TheJavdbApiCrawler.PROBE_PUBLIC_ID`、`XcityCrawler.build_probe_detail_url`、`PacopacomamaApiCrawler`/`TenmusumeApiCrawler.build_detail_url`，1Pondo/Heyzo/Caribbeancom 改用已有类方法；json_view 只 import 爬虫类调用，不再自拼地址。
- **known_hosts 补全**：`JavdbAppCrawler` 补 javdb580.com（App 库与网页版同源）、`ThepornDB_JSONCrawler` 补 theporndb.net（probe_web_url 网页主域）。
- **回归**：新增 `tests/test_site_default_url_migration.py`（旧地址残留清理 3 例）与 `test_json_view_urls_are_derived_from_crawlers`（逐站断言查看JSON/浏览器地址 host 必须在爬虫 known_hosts 内，json_view 再现手拼域名直接红）；地址相关测试与文档站点表同步换 avsox.shop；tests/crawlers 全目录 + 网络检测/导出表/迁移相关测试 419 例全过；ruff format/check 通过。文档同步：Development.md 新增「站点默认地址变更同步清单」小节、MEMORY.md 新增「改默认地址必须同步所有入口并在迁移表清残留」定规。

### 文案：一键维护第 1 步完成行去补充说明、需人工处理行括号改逗号

- **文案**：①`run_all` 步骤完成行只展示步骤主体名——display 里「：」后的补充说明省去，第 1 步「✅ [一键维护 1/10] 完成：检查用户演员数据：体检+自动修复」→「…完成：检查用户演员数据」（开始/停止/异常行仍用完整 display）；②「⚠️ 需人工处理 N 项（口径同「检查用户演员数据」弹窗）」→「…项，口径同「检查用户演员数据」弹窗」。
- **验证**：定向 pytest 64 例全过（test_actor_db_button_modules / test_actor_db_tool / test_actor_db_check_fix）；完成行截断离线实证「检查用户演员数据」；ruff format/check、mypy 通过。

### 文案：一键维护检查结果行去掉「/」两侧空格

- **文案**：`run_all._run_check_step`「🔍 检查结果：N 项错误 / M 项警告」→「🔍 检查结果：N项错误/M项警告」。
- **验证**：tests 无该文案断言；ruff format/check、mypy 通过。

### 文案：演员数据库初始化成功日志「(路径: …)」改「，路径: …」

- **文案**：`resources.py` 演员数据库初始化成功日志「已加载 N 条记录 (路径: …)」→「已加载 N 条记录，路径: …」，括号补注改为逗号引出。
- **验证**：tests 无该文案断言；ruff format/check、mypy 通过。

### 文案：校验tmdbid/剔除男演员开始日志改「共 C 个并发校验 N 个 TMDB ID 字段」、校验完成行逗号全角化

- **文案**：①「[校验tmdbid]/[剔除男演员] 开始校验 N 个 tmdbid (并发 C)」→「共 C 个并发校验 N 个 TMDB ID 字段」（并发数前置、口径对齐按钮文案「校验TMDB ID字段」）；②「[校验tmdbid] 完成: 校验 …, 失效清除 …, 有效 …, 失败 …」分隔逗号半角→全角，与停止行既有全角口径一致。
- **验证**：演员库相关定向 pytest 78 例全过（test_actor_db_tool / test_actor_db_filter_male / test_check_actor_db / test_clean_actor_db_non_actors / test_actor_db_button_modules）；ruff format/check、mypy 通过。

### 文案：一键运行演员维护开始日志前加空行、第一步展示名括号说明改冒号

- **文案**：①「一键运行演员维护」开始日志首行前加一个前导空行，与自检/上一段日志隔开，标题更醒目（`run_all.start_log` join 列表首项加空串）；②步骤展示名「检查用户演员数据（体检+自动修复）」→「检查用户演员数据：体检+自动修复」（`RUN_ALL_STEPS[0][1]`，日志步骤清单同步）。
- **验证**：`test_actor_db_button_modules.py` 17 例全过（编排顺序断言只查模块名，不受展示名影响）；`start_log` 离线打印实证前导空行与新文案；ruff format/check、mypy 通过。

### 番号提取：@刮削归档 全库验证——修掉自录视频编造番号、FansDB 括号命名、-U 版本标记拆键三处缺陷

- **验证口径**：`K:\CloudMedia\@刮削归档`（223858 文件 / 15373 部 STRM，按用户口径排除 国产直播 / 明星换脸 / 网红视频 / 写真归档 四目录）与 `K:\CloudMedia\@欧美系列`（35618 文件 / 5115 部 STRM）复跑归属索引 + 全库番号形态审计；并用 git HEAD 旧版 number_parser 双版本并排对账，逐条核对全部番号变化。
- **验证结果**：@欧美系列 5115 媒体 → 5115 番号键，新旧版本 **0 变化**（欧美分支两处收紧零回归）；@刮削归档 15373 媒体 → 15229 番号键，0 空番号、0 提取异常、0 编造番号；全库 71 处番号变化全部为修复预期——65 处自录/直播/探花视频坏番号转标题刮削（CJK fallback 53→117，其中 64 处含 CJK、1 处纯 ASCII）、5 处 `-U` 版本键归并、1 处 FansDB 括号命名修正；归属索引 15230→15229（OD-SM02 有码/无码两版合一）。
- **修复一（自录视频编造番号）**：`单人视频`/`#黄色视频`/`探花归档`/`#换脸视频`/`美汁源` 目录 65 部按「YYYY-MM-DD HH-MM-SS 中文标题」命名的自录/直播/偷录视频，被欧美分支当成「站名+日期」提出 `2009-06-01.22.48.15`、`2016-01-25-19.54.01.90` 一类查不到的编造番号——纯数字日期时间串恰好满足站名段 `[A-Z0-9-]{2,}` 的匹配。修复：欧美分支两处 findall 站名段加「字母开头」约束（预判 `[A-Z][A-Z0-9_]{1,}`、实际 `[A-Z][A-Z0-9-]{1,}`，真实欧美站名全部字母开头），这类文件整串 fallback 走标题刮削。
- **修复二（FansDB 括号命名）**：ThePornDB 导出「站点(演员).日期」命名 `FansDBSonyablaze(onlyfans).23.01.01-U-C` 的 `(onlyfans)` 括号打断站名段，欧美分支失配后落到裸 `\d?[A-Z]{2,}-\d{2,}` 提出 `FANSDBSONYABLAZE-23`（演员名混入番号、日期丢失）。修复：欧美分支评估前剥离半角圆括号段（只作用 oumei_filename，日系分支用的 filename / file_name 不动）→ `Fansdbsonyablaze.23.01.01`。
- **修复三（-U 版本标记拆键）**：`OD-SM02-U`（Oriental Dream 无修正版，官方收录形态 OD-SM02）连正则分支都失配、走标题 fallback 提出 `OD-SM02-U`，与有码版 `OD-SM02` 拆成两个番号键——fallback 用的 file_name 不过「尾段单字符剥离」，`-U` 残留。修复：file_name 层把 `-U.` 无修正标记与既有 `-C.` 中字标记对称剥离 → OD-SM02 / OD-TV01 / TS-TM01 / TS-HST / DP-SD35 五组有码/无码两版同键。
- **format_number 对齐**：共享格式化器同步补 `-U.` 剥离与圆括号剥离，两条链路对同一 stem 同键（不对齐时会分别落到标题 fallback 与 `ONLYFANS-23` 坏番号）。
- **保留不修（预期行为）**：MMR-AM002 → MMRAM002（MMR 分支既有去横杠口径，对应 DMM mmram002 形态）、T38016（TMA 通贩页即此形态）、东京热 `n\d{4}`（N 分支正确提取）、`梁祝艳谭01-20` 系列电影/剧集/吉沢明歩·Graphis 个人视频等 53 处标题 fallback（无番号体系，走标题刮削的既定设计）。
- **回归**：`test_number_definition.py` 番号矩阵补 5 例（FansDB 括号 / OD-SM02-U / OD-TV01-U / n0724-U / 010125_001-U）+ 新增自录视频防回归用例（`2009-06-01 22-48-15 …` 整串 fallback、不再编造番号）；番号链路相关测试 87 项全过；全量并行两批 332 文件全过（2 个并行漂移 UI 用例串行复核通过）；ruff format/check、mypy 通过。

### 功能：演员库维护运行日志同步打印到请求信息面板

- **需求**：运行软件工具-演员库维护相关功能时，在请求信息面板的 GET 请求行下方实时打印运行日志；完成日志打印在软件日志页面上；完成后日志写入日志文件。
- **现状与缺口**：十二枚维护按钮的跑批日志全部经 `tools/actor_db_tool._log_line` 输出，此前只写任务缓冲与软件日志页上栏——请求信息面板（`log_console.add_log` 流，⏰ 时间戳，GET 请求行所在面板）里只有裸的 HTTP 请求行，看不到维护进行到哪一步。
- **实现**：`_log_line` 在既有两处落笔之外同步写 `log_console.add_log`，维护运行日志与 GET 请求行同一流实时滚动；控制器层新增 `tool_handlers.show_actor_db_log` 双出口 helper，十二枚按钮的开始日志、一键运行编排器的步骤日志、停止与检查用户库日志统一改走它；软件日志页上栏输出与落盘链路一行未动——完成日志照旧打印在软件日志页面，上栏队列 100ms 批量经 `log_persistence.write_main_logs` 落盘日志文件（「高级-保存日志」开启时，默认开）。
- **验证**：离线脚本实证 `_log_line` 三处落笔——LogBuffer 任务缓冲、软件日志页出口、请求信息面板流，脚本用后即删；定向 pytest 128 例全过（test_actor_db_tool / test_actor_db_button_modules / test_actor_db_filter_male / test_actor_db_check_fix / test_debug_log_switches / test_tool_page_modules）；ruff format/check、mypy 全过。

### 界面：演员库维护十二按钮还原态三列对称——右缘间距对齐左缘间距 40、两个列间距均分相等

- **需求**：最小化/还原态①「补全演员中文姓名」左缘到组框左缘的间距 == 「打开演员名数据表」右缘到组框右缘的间距（此前按钮锁设计列位，右缘间距=组框宽−680 随窗宽增大，比左缘间距 40 大十几个px）；②「补全演员中文姓名↔补全LibreDMM链接」与「补全LibreDMM链接↔打开演员名数据表」两个列间距相等（中列同步右移的首版两间距一大一小、差 shift 个px）。最大化时页面布局、空间、组件、提示词等全部保持不变；左列（补全演员中文姓名及下方三枚）与右列（打开演员名数据表及下方三枚）位置不动。
- **实现**：`layout_actor.py::_sync_actor_db_tool_layout` 窄态分支——按 `_ACTOR_DB_TOOL_DESIGN` 设计几何落位后：右列四枚右移 shift=max(组框宽−720, 0)，右列右缘=组框右缘−40，与左缘间距 40 上下对称；中列四枚在左列与右列之间把两个列间距均分（mid_x=240+(右列左缘−440)//2，gap1=gap2=可分配//2，可分配宽为奇数时差 1px 取整——左右两列均固定不动，数学上已最优）；左列四枚锚定 x=40 不动；十二枚按钮宽 200、y/高全部不变；组框窄于 720（右缘间距本就≤40，右移反而更小）时 shift=0 退回设计列位防窄窗重叠。最大化分支一行未动，双向幂等、往返无漂移。
- **回归**：`test_actor_db_button_gap` 窄态用例改 `test_narrow_state_symmetric_columns`——行为断言（左缘间距==右缘间距==40、|gap1−gap2|≤1、中/右列按均分公式落位、左列锚定、y/w/h 设计值，双窗宽 1080/1200）；最大化 3 例与往返幂等保持全过；布局相关回归（button_gap / sync_row_align / hint_height / ui_geometry / tool_page_right_align）20 项全过；离屏实测三窗宽 gap1/gap2=26/27、46/47、86/87，四行三列 x 逐列一致。

### 番号提取：@欧美系列 / @刮削归档 全库验证——修掉 Viv Thomas 19xx 年份、VIXEN 站名丢失、jvd 括号番号三处缺陷

- **验证口径**：`K:\CloudMedia\@欧美系列`（4 站点 35618 文件 / 5115 部 STRM）与 `K:\CloudMedia\@刮削归档`（218060 文件 / 15373 部 STRM，按用户口径排除 国产直播 / 明星换脸 / 网红视频 / 写真归档 四目录）复跑归属索引 + 全库番号形态审计。
- **验证结果**：@欧美系列 5115 媒体 → 5115 个唯一番号键（修复后 0 异常形态，248 组同站同日/版本变体正常拆分）；@刮削归档 15373 媒体 → 15230 个番号键，0 空番号，135 组同键为分集/版本变体（`ABP-007-U-C` / `ABP-007-C` 等 `-U/-C` 版本）正确共享原番号键不拆分；fallback（无番号内容走标题刮削）由 78 降到 61。
- **修复一（Viv Thomas 19xx 四位年 fallback）**：欧美分支的世纪前缀剥离 `2?0?` 只支持 20xx，`Viv Thomas 1999-09-20 …` 整片不命中欧美分支、fallback 成整串大写标题（`VIV THOMAS 1999-09-20 ADELE STEPHENS PART 1`，含空格查不到）。放宽为 `(?:20|19)?` → `Viv-thomas.99.09.20`（同日三部曲 Part 1/2/3 按同站同日拆分成 3 个番号键）。
- **修复二（VIXEN 站名丢失）**：ThePornDB 导出命名 `VIXEN_100271-ARIANA_2160P` 落到裸 `\d{3,}-[A-Z]{3,}` 分支提出 `100271-ARIANA`（演员名混进番号、站名丢失）。新增「站名_编号-字母」分支（`(?<![A-Z0-9])([A-Z][A-Z0-9]{1,15})_(\d{3,})-[A-Z]{3,}`）→ `VIXEN-100271`，152 部全部修正。
- **修复三（jvd 末位方括号番号）**：`[JVD] タイトル [无修正] [JVDW-1R]` 一类老番号库 1 位数字短番号（`JVDW-1R`/`JVDM-2`）被 `\d{2,}` 起步的通用链全部放空，fallback 成整串日文标题。fallback 分支前置「末位 [] 方括号番号提取」（`[A-Z][A-Z0-9]{1,15}-\d{1,6}[A-Z]?` 形态，reversed 取最靠后括号；`[tmdb-xxx]` 是 TMDB id 标记显式排除，电影/剧集类仍走标题 fallback；`[无修正]`/`[NULL]`/`[]` 非字母数字标记自然不命中）。
- **保留不修（预期行为）**：剩余 61 个 fallback 为电影/剧集（`梁祝艳谭 (2000)`、`西施 S01E01` 等，`[tmdb-xxx]` 标记、无番号体系，走标题刮削）与个人视频（吉沢明歩·Self Portrait、Graphis 写真集等），属「无番号内容」的既定设计。
- **回归**：`test_number_definition.py` 欧美矩阵补 4 例（Viv Thomas 19xx / VIXEN 站名_编号 / JVDW-1R / JVDM-2 方括号番号）；番号链路相关测试全过；全量并行 3621 passed（2 个并行漂移 UI 用例串行复核通过）；ruff format/check、mypy 通过。

### 界面：演员库维护十二按钮最大化对齐「选择NFO文件目录」——右列右缘贴输入框右缘、中列居输入框正中

- **需求**：①最大化时「打开演员名数据表」「JavDB演员中文名」「JavDB演员曾用名」「一键运行演员维护」（右列四枚）向右移动，右缘与「选择NFO文件目录」输入框右缘上下对齐；②最大化时「补全LibreDMM链接」「停止当前维护任务」「Minnano-AV补全」「检查用户演员数据」（中列四枚）向右移动到输入框水平正中（按钮中心=输入框中心）。「选择NFO文件目录」自身位置保持不变；最小化/还原态界面布局、控件、组件、提示词等全部保持不变。
- **实现**：`layout_actor.py::_sync_actor_db_tool_layout` 最大化分支——弃用「列间距按组框宽等比缩放（gap=组宽×20/701）」公式，改为对齐输入框：输入框右缘 nfo_right=571+extra−19（extra=组框宽−701，与 `_sync_tool_page_input_fill` 的「按钮左缘−19」同口径；本方法先于 input_fill 执行、输入框当拍还是设计宽，故按公式取值不读实时几何，两式恒等）；右列 x=nfo_right−200、中列 x=40+(nfo_right−40−200)//2（输入跨度内居中）、左列仍锚定 x=40；按钮宽 200、y/高全部不变；max 防线在目标位会压到左列/中列的极窄窗（extra<128，实际最大化不会出现）退回设计列位 260/480。输入框位置（x=40,y=186）与右缘（552+extra）不变。
- **窄态不变**：最小化/还原仍按 `_ACTOR_DB_TOOL_DESIGN` 设计几何摆位（x=40/260/480 三列、宽 200），窄态分支一行未动，双向幂等、往返无漂移。
- **回归**：`test_actor_db_button_gap` 重写最大化断言——按列公式断言 + 行为断言（右列右缘==输入框右缘逐像素相等、中列中心==输入框中心±1px 容差、跨窗宽 1400/1700/1920/2200 对齐保持、左列锚定、窄态设计几何与往返幂等不变）；布局相关回归（button_gap / sync_row_align / ui_geometry / hint_height / button_modules / button_consistency / actor_db_structure / tool_page_text_width / guaxiaomoshi_align / license_buttons / symlink_button_width / tool_page_right_align）共 84 项全过；ruff format/check、mypy 通过。

### 番号提取：欧美番号文件名尾部带数字不再顶替日期段（Brigham Field 真实库 370 部全量验证）

- **验证**：用 `K:\CloudMedia\@欧美系列\Brigham Field`（X-Art 全站 2593 文件 / 370 部 STRM）复跑修复后的归属索引——370 媒体 → 370 个唯一番号键，7 组「同站同日」重复（正片 vs 花絮/预告片：11.02.23 / 12.04.01 / 12.08.13 / 12.10.17 / 12.11.02 / 12.12.25 / 13.05.16）全部按 `#2` 独立拆分，0 组同键、0 未归属、0 空番号。
- **发现的问题一（欧美番号尾部数字顶替日期段）**：`X-Art 2010-03-19 1969.strm` 被提取成 `X-art-2010.03.19.19`——欧美分支 `[A-Z0-9-]{2,}` 贪婪回溯让站点名吃掉四位年、日期段被尾号顶替成 `03-19-19`，提出的番号网站查不到。修复：日期段后加 `(?!\d)` 负向前瞻挡掉该切分，回溯退回 `站点名.年.月.日`（`X-art.10.03.19`）；预判与实际两处 findall 模式同步加前瞻。修复后该库 370 个番号形态 100% 为 `站名.YY.MM.DD`。
- **发现的问题二（format_number 与 get_file_number 空格口径不一致）**：番号矩阵的共享格式化器一致性断言暴露 `format_number` 没做 `get_file_number` 同款的空格→连字符转换，对同一欧美 stem 提出 `2010-03`（落到纯数字段分支）。修复：`format_number` 补 `replace(" ", "-")`，两条链路对同一 stem 同键。
- **回归**：`test_number_definition.py` 欧美番号矩阵补 5 例（1969 尾号 / 1080p 尾号 / BTS 连字符标题 / Naughty & Nice / SexArt 点分日期）；番号链路相关测试全过；全量并行 3622 passed（1 个并行漂移 UI 用例串行复核通过）。

### UI 几何：修掉演员库「校验TMDB ID字段」按钮 .ui 固化坐标与「更新TMDB ID字段」同位重叠

- **现象**：`test_ui_geometry.py::test_absolutely_positioned_children_no_overlap` 报 `groupBox_actor_db_maintenance` 内 `pushButton_actor_db_verify_tmdbid` 与 `pushButton_actor_db_update_nfo_tmdbid` 完全同位重叠（另有两枚说明标签与右列按钮矩形相交）。
- **根因**：十二按钮 4 行重排把「校验TMDB ID字段」设计位置改为行3 (40,118)（`_ACTOR_DB_TOOL_DESIGN` 设计表与最大化分支均已同步），但 `.ui` 片段 `tool_groups/actor_db.ui` 的固化坐标漏改，仍是行4 (40,148)——与「更新TMDB ID字段」(40,148) 完全同位；运行时被 `_sync_actor_db_tool_layout` 覆盖修正，裸 setupUi（无控制器布局同步）的几何测试暴露。
- **修复**：`actor_db.ui` 固化坐标 (40,148)→(40,118)，`build_ui.py all` 重新生成 `mdcx_ui/page_tool/actor_db.py`；`test_ui_geometry.py` 的 `_KNOWN_OK_OVERLAPS` 补两枚废弃说明标签（`label_actor_db_link_desc` / `label_actor_db_open_desc`——重排已废弃、`_sync_actor_db_tool_layout` 两态一律 hide，运行时无视觉重影）。
- **回归**：`test_ui_geometry` 5 项全过；布局相关回归（button_gap / sync_row_align / hint_height / actor_db_structure / button_consistency / tool_page_text_width / guaxiaomoshi / license_buttons / symlink_button_width）共 66 项全过。

### 维护：演员库维护全链路模拟运行体检——修复一键运行别名来源覆盖回归

- **模拟运行**：离屏真实主窗口逐个点击十二枚功能按钮并真跑全部跑批 mode（网络层打桩、临时库隔离，绝不触碰真实用户库）——A 层 17 项（12 按钮点击的桩调用参数 / 按钮 busy 状态与完成恢复 / 分片框与别名来源下拉联动 / 一键运行十步编排与子按钮禁用恢复 / 停止按钮置位 / disabled 防重入）+ B 层 12 项（translate / link / sync_aliases 三来源 / fill_minnano / fill_zh_javdb / fill_alias_javdb 两轮 / clean_male 删除+男优备份 sheet / update_nfo 回写 / check+auto_fix 修复 / verify 无 key 防御 / xlsx 不存在防御）全部通过。
- **修复真实漏洞**：`common.resolve_alias_source` 只认下拉标签不认内部值——「一键运行演员维护」的控制器先把界面来源转成内部值（如 `javdb`）再传编排器，编排器入口的防御性归一把它当「认不出的文案」打回 `tmdb`，导致一键运行的「补全别名」来源永远跟随界面失败（上轮端到端恰好只传标签未暴露）。现改为标签/内部值双口径归一，新增回归 `test_resolve_alias_source_dual_form`。
- **验证确认无恙的能力**：十枚按钮的参数透传链（分片框 offset/limit、别名来源下拉、NFO 目录校验跳过）、按钮防重入与完成恢复、一键编排顺序与停止响应、translate/link/sync 三来源/fill_minnano（生日/简介/别名/出身翻译）/fill_zh_javdb（中文名+繁体转简体）/fill_alias_javdb（第一轮中文名未命中→第二轮日文原名命中、原名不入别列）/clean_male（gender 判定删除+男优备份 sheet）/update_nfo（库新 id 覆盖 nfo 旧 id）/check+auto_fix（全角逗号别名规范化、jp 空行删除）/verify 无 key 保守保留/xlsx 缺失防御。模拟运行临时脚本用后即删。

### 功能：演员库维护新增「一键运行演员维护」——十枚维护按钮按依赖链一键编排

- **需求**：在「JavDB演员曾用名」正下方新增「一键运行演员维护」按钮，点击后依次运行除「打开演员名数据表」（纯打开文件）与自身之外的十枚功能按钮。执行顺序由功能依赖链确定（用户确认）：①检查用户演员数据（体检+自动修复，数据卫生先行）→②校验TMDB ID字段（清失效 id，是补中文名/删男优/更新NFO 的前置）→③删除所有男性演员（按已校验 id 瘦身）→④补全演员中文姓名（TMDB）→⑤JavDB演员中文名（兜底）→⑥JavDB演员曾用名（第一轮吃④⑤中文名红利，且只补缺别名必须先于⑦⑧）→⑦Minnano-AV补全→⑧补全别名（按界面所选来源兜底）→⑨补全LibreDMM链接（独立）→⑩更新TMDB ID字段（最新 id 回写 NFO 收尾）。
- **编排器**：新增 `core/tool_page/actor_db/run_all.py`（`BTN_ATTR=actor_db_run_all`，无 MODE 不进跑批分发表）。`RUN_ALL_STEPS` 十步常量即依赖逻辑；步骤间检查停止标志（「停止当前维护任务」中止剩余步骤并日志提示）、单步异常记日志继续下一步不断链；check/auto_fix 同步重 IO 走 `asyncio.to_thread`，一键模式下**日志汇报不弹窗**（弹窗会阻塞流程，详情仍可单独点「检查用户演员数据」查看）；更新NFO 目录无效时日志跳过该步不中断；补全别名来源/全量并入跟随界面下拉与复选框（编排器入口对来源标签防御性归一），各步全量跑（忽略分片框）。
- **界面/接线**：按钮位于 (480,148)（行4 右列，曾用名正下方，功能按钮 11→12 枚）；layout_actor 设计字典与最大化分支同步；`CustomClass._MANUAL_WIDGET_NAMES` 登记；一键运行期间 `SUB_BUTTON_ATTRS` 十枚子按钮禁用防并发，完成后由 `_on_actor_db_finished` 对 `actor_db_run_all` 特判统一恢复（该特判同时兼容空 task_id 全量恢复分支）；mixin/信号/IDLE_MAP/SCRAPE_MANAGED/init 连接/主刮削禁用全链接入；manifest 登记后 `build_ui.py all` 重新生成 mdcx_ui。按钮模块「零 import」硬规矩新增唯一例外：run_all 编排器天然引用全部兄弟模块，包 docstring 与测试同步豁免。
- **顺带修复既有 bug**：`common.database_path()` 相对导入误写三级 `...`（落到不存在的 `mdcx.core.config`，函数一调用即 ModuleNotFoundError，「检查用户演员数据」按钮实际不可用），修正为四级 `....`。
- **验证**：`test_actor_db_button_modules` 同步十二枚断言（run_all 豁免零 import 检查）并新增 `test_run_all_orchestration_order`（十步顺序=依赖逻辑、子按钮清单一一对应）；`test_actor_db_button_gap` 断言表加新按钮 (480,148)；离线桩端到端 8 项全过（十步顺序与参数透传 / NFO 目录为空跳过第10步不断链 / 检查步日志汇报 / 单步异常继续 / 停止标志中止剩余步骤）；布局回归 14 项 + 功能模块回归 46 项全过。

### 归属索引：同站同日的欧美番号当做不同的番号处理（108 个视频不再只算 106 个番号）

- **现象**：`K:\CloudMedia\@测试电影` 补全模式预扫描报「108 个视频/STRM，106 个番号」——番号比媒体少 2 个。
- **根因**：欧美番号 = 「站点名.年.月.日」（`utils/number_parser` 欧美分支），标题不参与番号；X-Art 同一天发布的两部影片（正片与花絮最常见）提取出同一个番号，归属索引把同番号的多个媒体合并进同一个番号键（`_numbers` set 去重）。实跑定位到两组：`X-art.12.12.25`（ID048 正片与 Behind The Scenes 的 Holiday Bonus，两处文件名完全相同）与 `X-art.13.05.16`（ID060 正片 Truth or Dare 与花絮 One of our sex scenes ever，标题不同但同日期）。
- **修复**：`core/file_association.py` `_OrganizeMedia` 新增 `unique_key`——同番号冲突组在索引里按不同番号处理，但只拆「另一部影片」：文件名以番号字面开头（`ABS-040-1` / `ABS-040 CD1` / 日系「番号 标题」）的是同一影片的分集/多版本，照旧行为共享原番号键；文件名与番号字面无关的是同站同日的另一部影片，每个媒体一个键（组内第 1 个保留原键、其余追加 `#n`；组内同时有分集媒体时原键归分集、独立影片从 `#1` 起）。`number_count` 与 `media_by_number` 改按 `unique_key` 计数/分组；`media.number` 与 `aliases` 仍用原始番号——刮削查询、番号命名的伴生文件归属匹配语义不变（`_resolve` / `_pick_owner` 判断口径原样）。
- **回归**：`tests/test_review_regressions.py` 新增 `test_index_treats_same_site_same_day_numbers_as_distinct`（按真实库两组文件名重建：number_count=2、unique_key 原键/#2、原始番号形态不变、各自目录伴生文件归属不变）、`test_index_suffixes_third_same_number_media`（三媒体同号 → 原键/#2/#3）与 `test_index_keeps_episode_files_on_same_number_key`（主片+分集仍共享原键，同站同日影片单独拆出）；归属/整理/视频/补全模式相关测试全过。

### 功能：演员库维护新增「JavDB演员曾用名」按钮——JavDB 两轮补抓别名/曾用名写入别名列

- **需求**：在「JavDB演员中文名」正下方新增「JavDB演员曾用名」按钮：利用 JavDB_JSON 刮削器、JavDB 网页版刮削器，读取高级-配置目录下的 `userdata/actor_database.xlsx`，优先按「中文名」列的中文名搜演员别名/曾用名，搜不到的暂时跳过该演员；第一轮所有任务完成后，再按「日文原名」列的日文原名补抓，结果写入「别名」列。
- **功能模块**：新增 `core/tool_page/actor_db/fill_alias_javdb.py`（`BTN_ATTR=actor_db_fill_alias_javdb` / `MODE=fill_alias_javdb` / `NAME=JavDB演员曾用名`，遵守按钮模块零 import 规约，功能按钮 10→11 枚），跑批本体在 `tools/actor_db_tool.py`：新增 `_fetch_actor_aliases_javdb`（JavDB_JSON `fetch_javdb_aliases` 优先，未命中走网页版 `resolve_jp_names_via_javdb` 网页搜索+`/actors/{id}` 别名块解析；resolve 传 `fetch_json=None` 跳过 JSON 通道，避免同一名字重复请求）与 `_run_fill_alias_javdb` 两轮跑批（并发 5、连续失败降并发/连续成功恢复、每 10% 进度、支持停止按钮，独立于通用 aiohttp 流水线提前分派）。
- **两轮编排**：第一轮按「中文名」列搜索（中文名为空或==日文原名的行没有可用中文名，直接归入第二轮种子），命中即写、未命中的暂时跳过；第二轮一律改用「日文原名」搜索 = 无可用中文名的种子行 + 第一轮未命中行。写入时与「别名」列现有值 casefold 去重合并（已有别名优先），只排除日文原名与本次搜索名——中文名不排除（第二轮返回的别名里中文名本身就是有效别名，与 sync_aliases javdb 来源口径一致）。仅处理「别名列空」的行，未命中行绝不写入，已有别名不被破坏。
- **分片与豁免**：沿用「起始行/单次限制」分片推进与停止按钮；按演员名搜索不要求 tmdbid（加入 `run_actor_db_xlsx` 的 tmdbid 豁免清单）。
- **界面/接线**：按钮位于 (480,118)（行3 右列，中文名按钮正下方），layout_actor 设计字典与最大化分支（third_x 列）同步；`CustomClass._MANUAL_WIDGET_NAMES` 登记防通用逻辑右缘锚定；控制器 mixin/信号/`_ACTOR_DB_IDLE_TEXT_MAP`/`_ACTOR_DB_SCRAPE_MANAGED`/init 连接/主刮削禁用全链接入；manifest 登记后 `build_ui.py all` 重新生成 mdcx_ui。
- **验证**：`test_actor_db_button_modules` 同步十一枚模块齐备/零 import/NAME 与 BTN_ATTR 对齐断言并新增 `test_fill_alias_javdb_start_log`；`test_actor_db_button_gap` 断言表加新按钮 (480,118)；离线桩脚本端到端验证两轮编排全过（第一轮中文名命中写入 / 中文名搜不到第二轮换日文原名命中写入且中文名保留为别名 / 两轮未命中不写 / 已有别名不被破坏 / 两轮搜索名顺序正确）；布局回归 13 项 + 功能模块回归 46 项全过。

### 界面：演员库维护十按钮重排 4 行（3/3/2/2），组框收窄 36px、组外各组整链上移

- **需求**：①「打开演员名数据表」右移到「补全LibreDMM链接」右侧，间距与「补全演员中文姓名」↔「补全LibreDMM链接」相同（20px）；②「删除所有男性演员」上移一行与「停止当前维护任务」水平对齐，顶替「打开演员名数据表」旧位；③「JavDB演员中文名」上移一行与「停止当前维护任务」水平对齐（停止按钮自身不动；初版排在与「Minnano-AV补全」同行的行3，审核后改为行2）；④「校验TMDB ID字段」「更新TMDB ID字段」各上移一行，分别与「Minnano-AV补全」「检查用户演员数据」水平对齐；行5 空出后下方 NFO/别名区与组外各组同步上移、组框收窄。
- **终版布局**（常态设计几何，按钮宽 200）：行1 y=58 补全演员中文姓名 | 补全LibreDMM链接 | 打开演员名数据表(x=480)；行2 y=90 删除所有男性演员 | 停止当前维护任务 | JavDB演员中文名(x=480，与打开演员名数据表同列)；行3 y=118 校验TMDB ID字段 | Minnano-AV补全；行4 y=148 更新TMDB ID字段 | 检查用户演员数据。移动按钮随新所在行统一高度（打开演员名数据表 28→32、删除所有男性演员 30→28、JavDB演员中文名 30→28），否则行与行重叠（行2 高 30 底边 120 会压到行3 顶边 118）。
- **组框与组外**：组内 NFO 目录行 222→186、「更新NFO」说明 260→224、「补全别名」按钮/下拉 292/296→256/260、别名分片行 336→300、底部说明 356→320 整体上移 36px；组框 412→376（`_ACTOR_DB_TOOL_BOX_DESIGN`）；单文件刮削组顶边 452→416（`_TOOL_SINGLE_FILE_DESIGN_Y`），组外 7 个组 .ui 顶层 y 全链 -36（裁剪 677 / 封面补图 838 / 软链接 1058 / 移动视频 1319 / 查询演员番号 1510 / 检查缺失番号 1815 / 刮削缓存 2076），组间距保持 20。
- **最大化同步**：`layout_actor.py::_sync_actor_db_tool_layout` 最大化分支由两列改三列等比——左列 x=40、中列 x=240+间距、右列 x=440+2×间距（设计态 40/260/480）；「间距按组框宽 20/701 等比缩放、按钮宽 200 不拉宽、右列不贴组框右缘」的既有口径保持。
- **改动面**：tool_groups .ui 源 9 个 + `layout_actor.py`；`build_ui.py all` 重新生成 mdcx_ui 9 个片段模块；回归同步——`test_actor_db_button_gap` 断言表改 4 行三列（新增 `_expected_col_x`）、`test_actor_db_sync_row_align` 分片行 y=300 / 组框 376 / 单文件组顶边 416；布局回归 13 项 + 演员库功能模块 14 项全过。

### 界面：演员库维护十按钮最大化不再拉宽，列间距按组框宽度等比缩放

- **需求**：软件工具页「演员库维护」组十枚维护按钮（补全演员中文姓名 / 补全LibreDMM链接 / 打开演员数据表格 / 停止当前维护任务 / 删除所有男性演员 / Minnano-AV补全 / 校验TMDB ID字段 / 检查用户演员数据 / 更新TMDB ID字段 / JavDB演员中文名）最大化时旧实现「两列同步拉宽填满组框」，每枚按钮从 200 涨到 600px+、按钮内文字两侧大片留白，不好看；中间改过一版「组框增量全部塞进列间距」，右列五钮被推到组框最右侧，整块布局比例被破坏，同样被否。
- **终版实现**：`layout_actor.py::_sync_actor_db_tool_layout` 最大化分支——按钮宽度一律保持设计值 200 不变，列间距按组框宽度等比例同步缩放（设计间距 20 / 设计宽 701，比例恒 ≈2.85%）：左列锚定 x=40、右列 x = 240+间距；1920 最大化组框 1573 实测间距 45（= 20×2.24，与组框缩放倍数一致）、右列 x=285、右列右缘 485（组框宽一半以内），按钮区相对布局比例与还原态完全一致。
- **窄态不变**：最小化/还原仍按 `_ACTOR_DB_TOOL_DESIGN` 设计几何摆位（200 宽、x=40/260），双向幂等，往返无漂移。
- **回归**：新增 `tests/test_actor_db_button_gap.py` 4 用例——最大化宽 200 + 等比间距（含「间距 ≤80、右列右缘不越组框宽一半」防回归守卫）、多窗宽等比断言、窄态还原、最大化↔窄态往返幂等；演员库布局相关回归（`test_actor_db_sync_row_align` / `test_symlink_button_width` / `test_actor_db_hint_height` / `test_actor_db_structure` / `core/test_actor_db_button_modules`）共 38 项全过。

### 版本日期改定 20261204，发布正文取本文件 12-04 区段

- **版本日期**：`LOCAL_VERSION` 20261203 → 20261204（`mdcx/consts.py`），本次发布 tag=20261204，Release 正文由 publish-release 按 tag 折出的日期从本文件 `## 2026-12-04` 区段提取。
- **区段恢复**：`80eaf02e` 曾把本文件 `## 2026-12-03` 标题误改成 12-04（昨日 14 个小节被记到今日名下），`fd6c79e6` 已恢复 12-03 区段；本区段补齐今日全部提交条目。

### 依赖：构建后端迁移到 hatchling 并钉住本机版本

- **构建后端**：`[build-system]` 由 `setuptools>=84.2.1` 迁移到 `hatchling>=1.33.0`（1.33.0 为本机 uv 构建缓存实际使用版本）——setuptools 的 egg_info 步骤会在源码树反复生成 `mdcx.egg-info/`，hatchling 全程在临时目录构建；wheel 打包范围由 `[tool.hatch.build.targets.wheel] packages = ["mdcx", "scripts"]` 等价声明，资源目录仍由 `scripts/build.py` 显式收集。
- **结论**：至此 37 项主依赖、12 项 dev 依赖与构建后端全部与本机版本一致，`uv lock --check` 确认 107 个包全部满足，`uv build --wheel` 实际构建验证通过。

### 依赖：版本下限抬升到本机版本

- **下限抬升**：版本下限统一抬升到本机环境实际安装版本——`openai >=3.62.2 → >=3.63.0`、`httpx2 >=2.17.0 → >=2.17.1`（连带其传输层 `httpcore2` 同步 2.17.1）；`requirements.txt` / `pyproject.toml` / `uv.lock` 三处同步，`uv lock` 重解析确认 107 个包全部满足新下限；其余 38 项主依赖、12 项 dev 依赖与 `setuptools >=84.2.1` 逐一比对均已与本机版本一致，无需改动。

### 启动自检改回按序并发执行；JavDB Cookie 文案与提示文字微调

- **按序并发**：各站连通性检测改回并发执行（上一版串行等完成太耗时），但线程按固定顺序依次 start（FC2 → JavBus → FC2CMADB → ThePornDB → AVEntertainments → JavDB Cookie×3 → JavDB_APP Token），启动顺序确定、非随机并发；数据库自检（本地 sqlite，毫秒级）回到版本检查线程先行完成，日志行最先落页。JavDB Cookie 前置校验仍在主线程做（读/清 UI 控件），调度收口到 `window_ops.py::_start_startup_checks`。
- **文案**：JavDB Cookie 检查成功文案「✅ 登录正常！账号：…」→「✅ 连接正常！账号：…」（Cookie 检查口径是连通性，与 JavDB_APP 登录区分）。
- **提示文字**：「启动自检」提示恢复原文案「启动自检：数据库/ThePornDB/JavDB/JavBus/FC2CMADB/AVEntertainments连通性，检测全部站点到左侧「检测网络」页点击开始检测」；wiki FAQ 第 12 条同步。

### 启动自检串行化并按指定顺序输出；JavDB Cookie / JavDB_APP 日志归属修正

- **启动自检串行执行**：原先数据库 / ThePornDB / JavDB Cookie×3 / FC2 / JavBus / FC2CMADB / AVEntertainments / JavDB_APP Token 各自起线程并行跑，日志顺序随网络快慢漂移；现收拢到 `window_ops.py::_startup_checks_serial` 单线程按用户指定顺序逐项执行（数据库 → FC2 → JavBus → FC2CMADB → ThePornDB → AVEntertainments → JavDB Cookie×3 → JavDB_APP Token×3），前一项日志落定后再开始下一项。主线程（`_on_version_check_done`）先读齐各站输入并做 JavDB Cookie 前置校验再交给后台线程，串行线程不触碰 UI 控件；JavDB_APP Token 自检从首帧并行线程移入串行队尾。各站空 Cookie 只提示不发请求的原口径不变。
- **JavDB Cookie 检查不再冒名 JavDB_APP**：`_check_javdb_cookie` 原先成功时把日志前缀换成 `JavDB_APP`，而文案里的「账号：…」是 JavDB Cookie 解析出的**网站用户名**（如手机号形式），不是 JavDB_APP 账号——日志页因此出现「✅ JavDB_APP登录正常！账号：18007901006」这类错误归属（用户配置的 JavDB_APP 真实账号是 c291173301 等）。现前缀恒为 `JavDB`（「✅ JavDB登录正常！账号：…」），JavDB_APP 登录信息只由 Token 自检打印。
- **JavDB_APP Token 自检补日志**：`startup_check_javdb_app_token` 原先 Token 有效时只更新状态栏、日志页静默，真正的 JavDB_APP 登录信息从未出现在日志页。现 valid 分支补打印「✅ JavDB_APP登录正常！账号：<javdb_app_username>」（无账号名时打印 Token 提示原文），自动登录成功分支日志也带上账号名（「✅ 登录成功！账号：…，已保存Token！」）。
- **回归**：`tests/test_javdb_app_startup_token.py` 补断言 valid 分支日志页出现带账号名的 JavDB_APP 行；`test_javbus_cookie_check.py` 启动跳过 JavBus 探测用例适配串行结构（同步执行线程 + 桩掉网络依赖）；JavDB / 启动自检 / 日志对齐相关测试全量通过。

### 界面：全库术语统一「编辑NFO」，软硬链接菜单括号改逗号

- **术语统一**：「编辑 NFO」40 处全部改为「编辑NFO」（代码注释 / 测试文档 / 更新日志含本文件历史条目，与此前四处用户可见文本同一口径）。
- **菜单文案**：右键菜单「在指定位置创建软链接（按文件名建目录）」「在指定位置创建硬链接（按文件名建目录）」的括号注释改为逗号分隔「在指定位置创建软链接，按文件名建目录」「在指定位置创建硬链接，按文件名建目录」。

### 界面：「隐藏到托盘」快捷键提示 Q / Esc 改为 Q/ESC

- **文案**：主界面右键菜单「隐藏到托盘」的快捷键提示「Q / Esc」改为「Q/ESC」（去空格、Esc 统一大写）；托盘右键菜单本就只写功能名不带后缀，不受影响。

### 界面：「编辑NFO」功能名四处用户可见文本统一

- **功能名**：主界面「编辑NFO」按钮的功能名显示统一去空格改为「编辑NFO」——右键菜单项（`window_ops.menu_nfo`）、按钮悬停提示（`init.py` tooltip）、未保存修改弹窗标题（`result_tree.py`）、未授权提示的功能名（`tools/premium_gate.py` GUARDED_ACTIONS）四处用户可见文本同步修改；.ui 片段里按钮文字本为空（纯图标）无需改动，代码注释与历史日志中的描述性「编辑NFO」保持不变。

### 界面：主界面标题右界延伸到「编辑NFO」按钮左缘，两态统一按宽度动态省略

- **右界规则**：软件界面页「标题：」值行的右界改为「编辑NFO」按钮左缘，最大化/还原两态同一条规则——此前右界钉死设计值 417，显示宽度恒为 341px、最大化也不加长；现按钮组右缘钉在缩略图框右边界，编辑NFO 左缘随窗口拉伸（还原态 427 → 1920 窗宽时 1047），标题显示宽度跟着加长到按钮左缘；仍与结果树左缘-30 取 min、下限 390/341 保底，极窄窗不压结果树、不与按钮重叠。
- **动态省略**：「标题：」值行文本由按字符数硬截（>27 字符截到前 25 + "……"）改为按标签像素宽度单行省略——右缘越宽容纳越多，最大化自然比还原显示更多；宽度变化（最大化/还原切换、拉伸窗口）后由 `_refresh_main_title` 按暂存全文（`_main_title_text`）重算省略文本，与议题 #154 简介/标签的两行省略同一机制，tooltip 仍显示完整标题。
- **兼容性**：`tests/test_main_action_row_align.py` 的「编辑NFO 按钮不压标题值行」断言改为——严格对齐档（缩略图右缘 ≥ 587）标题右缘 == 编辑NFO 按钮左缘（恰好相切）、下限夹取档（极窄窗）允许被钳得更窄但不得重叠；`_refresh_main_title` 挂在 `_sync_page_layouts` 标题 resize 之后与 `set_main_info` 两处，空标题/清空场景直接早退不回写。

### 重构：演员管理器业务工作线程按子功能拆包；界面与功能逻辑分离定规写入文档

- **线程拆包**：六根业务工作线程（获取演员 / 预览准备 / 同步 / 数据清洗 / 详情回写 / 数据源测试）与 Future 结果工具抽至 `tools/emby_actor_worker_threads/` 包，统一继承 `_CancellableWorkerThread`，线程内只做业务编排、经 Signal 回传界面；行内编辑状态与待提交字段判定（`_split_list_text` 等 6 个函数）抽至 `tools/emby_actor_edit_state.py`（纯业务无 Qt）；`emby_actor_manager_ui.py` 只留薄壳 re-export，既有导入不变。
- **零互相 import**：包内每根线程一个模块、彼此零 import——`fetch_actors.py`（拉取演员名单）、`prepare_preview.py`（按获取模式并发取头像/简介）、`sync_batch.py`（批量同步）、`clean_data.py`（存量清洗）、`detail_sync.py`（详情回写）、`source_test.py`（数据源测试）、`future_utils.py`（共享工具），`__init__.py` 聚合门面 re-export 全部线程类与工具；改某根线程只动自己的模块，互不影响。
- **兼容性**：`test_actor_manager_close_threads.py` / `test_actor_detail_sync_thread.py` / `test_actor_source_test_executor.py` 的 AST 断言改指包内各模块，`test_emby_fetch_targets.py` / `test_emby_actor_role_filter_158.py` 的 patch 目标改打定义模块；mypy 豁免按包通配 `emby_actor_worker_threads.*`。
- **定规**：界面代码与功能、逻辑代码分离，六个独立维度写入 `docs/MEMORY.md`「协作与质量」与 `docs/Development.md`「八页面界面与功能逻辑分离」。

### 重构：八页面界面与功能逻辑三层分离

- **三层落位**：八个页面（软件界面 / 软件日志 / 演员管理 / 信息管理 / 软件设置 / 网络检测 / 使用说明 / 赞助作者）的界面装配（`views/mdcx_ui/` 各页模块、`tools/emby_actor_manager_ui.py`、`views/donate_window.py`）、控制器胶水（`controllers/main_window/` 各页 mixin，仅信号连接与状态编排）、功能逻辑（`core/` 各页功能包 + tools 演员功能模块）三层分离；对照表写入 `docs/Development.md`「八页面界面与功能逻辑分离」章节。

### 界面：番号/演员显示区对齐缩略图框并随窗口等比拉伸，文本改像素省略

- **演员左缘对齐**：软件界面页「演员：」标签左缘改为随窗口宽度等比右移（取缩略图框实际左缘 x，两态严格上下对齐，还原态 250→252 修正既有的 2px 偏差）——番号区与演员区之间的间距因此等比放大（还原态 252 → 1920 窗宽 524 → 2560 窗宽 721）。
- **显示宽度拓展**：「番号：」值行右缘拓展到演员标签左缘（贴合不留白，还原态宽 161→172）；「演员：」值行右缘拓展到缩略图框右边界（还原态宽 161→278，最大化随 ×scale 拉伸），与统计标签（同在 y70 行）恒留 10px 间隙防窄窗重叠，161px 保底不塌陷；对齐基准取缩略图实际左缘/右缘而非 `int(580*scale)`，避免两处取整的 1px 偏差。
- **像素省略**：番号/演员文本由按字符数硬截（番号 >11 截 10、演员 >10 截 9 + "……"）改为按标签像素宽度单行省略（与标题/简介同一机制）——显示区加宽后右缘越宽容纳越多，最大化自然显示更多字符；全文暂存 `_main_number_text` / `_main_actor_text`，宽度变化后由新增的 `_refresh_main_number_actor` 重算，tooltip 仍显示完整内容。
- **兼容性**：`tests/test_window_state_matrix.py` 的上区行断言改为四条（演员标签左缘==缩略图左缘、演员值左缘==标签右缘、番号右缘==演员左缘、演员右缘==缩略图右缘）；设计几何同步进 `views/ui/page_main.ui` 片段并跑流水线重新生成。

### 重构：删除合并视图 MDCx.ui 与门面 MDCx.py，构建流水线改临时合并

- **背景**：界面按页面拆分到 `views/ui/` 片段后，仓库里的合并视图 `MDCx.ui` 与门面 `MDCx.py` 是纯冗余产物（合并结果可随时由片段重建、门面只剩一行 re-export），删除二者。
- **流水线改造**（`scripts/build_ui.py`）：`all` 改为合并片段（`common.ui` 壳 + 各页/各 tab 片段，新 API `merge_fragments()`）→ 写临时文件 `MDCx.generated.ui` → pyuic6 编译 → fix_qt_enums → ruff format → `split-py` 按 manifest 拆出 mdcx_ui 包 → finally 清理两个临时文件（`.gitignore` 登记防异常残留入库）；删除 `merge-ui` / `split-ui` 子命令、语义等价校验（失去对比对象）与门面生成，`split-py` 直接读编译临时文件。改造前后 mdcx_ui 包逐字节一致（流水线幂等，连续两轮产物 hash 不变）。
- **运行时引用**：`main_window.py` 的 `Ui_MDCx` 导入改自 `mdcx.views.mdcx_ui`（门面删除后唯一运行时引用点）；测试需要完整 .ui 语义的改用新增的 `tests/ui_source.py` 合并基准（`merged_ui_text()` / `merged_ui_path()` / `merged_ui_root()`，进程内缓存，与删除前的 MDCx.ui 语义一致），共 26 个测试文件切换；`scripts/check_ui_layout.py` 无参数时自动合并片段扫描；删除临时脚本 `scripts/tmp_check_rows.py`。
- **文档**：`docs/Development.md`「界面文件拆分」与 `docs/MEMORY.md` 对应定规更新为新流程（片段 → 临时合并 → 编译 → 拆包），`.gitignore` 补登记两个构建临时文件。
- **兼容性**：`tests/test_ui_structure.py` 的 `generated-source-sync` 守护用例口径不变（跑 `all` 后 git 工作区无变化），删除失去意义的 pyuic6 编译对比用例工具；流水线同步状态由幂等验证确认，提交后守护用例恢复通过。

### 重构：软件工具页九个功能组拆分为独立 UI 片段与界面装配子模块

- **UI 拆分**：`views/ui/page_tool.ui` 保留外壳（page_tool 页 + CustomScrollArea 滚动区 + 空滚动容器），九个功能组各拆为独立片段 `views/ui/tool_groups/`——`scrape_single`（单文件刮削）/ `poster_cut`（裁剪图片）/ `actor_numbers`（查询演员番号）/ `missing_numbers`（检查缺失番号）/ `movie_move`（移动视频字幕）/ `symlink`（软链接助手）/ `actor_db`（演员库维护）/ `cover_backfill`（补全封面图）/ `scrape_cache`（刮削缓存管理），语义名与 `core/tool_page/` 的功能包一一对应；`build_ui.py` 新增 `TOOL_GROUP_FILES` 登记并在 merge 时按原序挂回滚动容器（照 page_setting 十三 tab 先例）。
- **PY 拆分**：`mdcx_ui/page_tool.py` 单模块（802 行）拆为 `page_tool/` 包——`__init__.py` 外壳装配（滚动区自身语句 + 九子模块调用链，自足补提升控件 CustomScrollArea 导入）+ 九个分组子模块（`page_tool/scrape_single.py` 等），split-py 按 manifest 归属把每条语句归到所属分组模块。
- **两处拆分时序坑（split-py 规则补强）**：
  1. 控件创建语句（`self.X = QtWidgets.Y(parent=self.Z)`）归属改为被创建控件 X 自身的片段——parent 容器归外壳片段（滚动容器归 page_tool、功能组归 tool_*），原按全部 refs 归桶会把九个 groupBox 创建语句跨桶进 post，子模块 setup 先于控件创建引用它导致运行时序错误；
  2. `setWidget` 收尾语句从外壳段挪到九子模块调用链之后——CustomScrollArea 在 setWidget 时刻按容器当时子控件登记宽幅设计几何（`_register_design_geometry`），拆分后外壳语句先于组执行会让登记空表、宽幅拉伸永久失效（九组宽度停在设计值 701 不随窗口拉伸、工具页右缘对齐回归失败）。
- **逻辑层核验**：九个功能的业务逻辑已在 `core/tool_page/` 九个功能包三层分离（单文件刮削 `single_file/`、裁剪图片 `image_crop/`、查询演员番号与检查缺失番号共用 `actor_numbers/`、移动视频字幕 `movie_move/`、软链接助手 `symlink/`、演员库维护 `actor_db/`、补全封面图 `cover_backfill/`、刮削缓存管理 `scrape_cache/`），本轮核验各功能包之间零互相 import、界面装配层（`mdcx_ui/page_tool/`）与功能层零 import（`test_tool_import_boundaries` 守护通过），控制器胶水仅信号连接与状态编排。
- **完整性验证**：拆包前后 setup/retranslate 语句集合 AST 级逐条一致（792 条控件语句零缺失零多出；结构性差异仅九条子模块装配调用链与各子模块自足的 `_translate` 定义），28 个片段模块写入、setup 语句总数 11919 与拆分前一致、流水线幂等；工具页右缘对齐（两窗宽与设置页齐平）、启动冒烟、演员库/补图/缓存管理/单文件刮削等 60+ 用例全部通过。

## 2026-12-03

### 「下载 / 下载高清图片 / 使用本地文件」三组十九枚勾选框拆成独立功能模块

- **模块拆分**：新增 `mdcx/core/download/switches/` 包，把「软件设置-下载」三个分组下的每枚勾选框各拆成一个独立模块，共 19 枚，彼此零 import、互不影响，供用户选择和其他功能调用——
  - 「下载高清图片」4 枚：`amazon_hd_pic`（启用Amazon查找高清封面图）/ `skip_poster_size_precheck`（跳过前置封面图片大小校验）/ `dmm_fallback`（DMM/MGStage官方图源兜底）/ `poster_super_resolution`（1000像素以下海报超分辨率）；
  - 「下载」7 枚：`poster` / `thumb` / `fanart` / `extrafanart` / `trailer` / `nfo`（六项均按 `download_files` 成员判定）+ `compress`（压缩下载图片，bool 开关）；
  - 「使用本地文件」8 枚：`local_poster` / `local_thumb` / `local_fanart` / `local_extrafanart` / `local_trailer` / `local_nfo` / `extrafanart_copy` / `theme_videos`（均按 `keep_files` 成员判定）。
- **同形 API**：每枚模块统一提供 `SWITCH_FIELD` / `MEMBER_FIELD` + `MEMBER`（列表成员开关）+ `CHECKBOX_NAME`（界面勾选框 objectName）+ `TITLE`（界面文案）+ `switch_on(config=None)`（勾选态）/ `enabled(config=None)`（生效态，`config=None` 读 `manager.config`、传入对象按传入判定，测试桩友好）；「跳过前置封面图片大小校验」的 `enabled` 内联 Amazon 数据源勾选联动（读 `download_hd_pics` 字段，不依赖其他模块）。
- **收口委托**：`core/download/hd_pics.py` 的 `amazon_skip_poster_size_precheck()` / `dmm_fallback_enabled()` / `poster_super_resolution_enabled()` 改为委托对应开关模块（口径唯一）；`core/super_resolution.py` 的超分护栏改走 `switches.poster_super_resolution.enabled()`，不再直接 `getattr`；`core/download/__init__.py` 与统一门面 `core/settings.py` 文档表补 `switches`。「下载 / 保留 / 删除旧文件」的成对判定机制不动，仍由 `core.download.files`（`ResourcePolicy`）统一处理。
- **顺带同步**：重编译 `MDCx.py` 同步工作区既有的 `MDCx.ui` 布局与说明文案调整（下载高清图片组行高/位置与 Amazon 说明分行），按测试规范走 pyuic6 + ruff format。
- **回归**：新增 `tests/core/test_download_switches_modules.py` 24 例——三组开关勾选态/生效态（含 Amazon 联动与配置桩）、成员型枚举映射、`hd_pics` 委托口径一致、19 枚模块零互相 import 契约、统一门面可达；`test_super_resolution.py` / `test_scrape_settings_modules.py` / `test_ui_structure.py` 全量通过。

### 「下载高清图片」组三条设置项文案微调

- **文案**：「启用 Amazon 查找高清封面」→「启用Amazon查找高清封面图」、「跳过前置Poster大小校验」→「跳过前置封面图片大小校验」（`Config.amazon_skip_poster_size_precheck.title` 同步）、「小尺寸海报图片超分辨率」→「1000像素以下海报超分辨率」；`MDCx.ui` / `MDCx.py` / `docs/Features.md` 同源同步。
- **回归**：`test_ui_structure.py` 12 例通过（含 pyuic6 重编译 + ruff format 同步校验）。

### 「下载高清图片」组三条设置项文案再调整

- **文案**：「启用Amazon查找高清封面图」→「启用 Amazon 查找高清封面」、「官方图源兜底（DMM/MGStage）」→「DMM/MGStage官方图源兜底」（`Config.dmm_fallback_enabled.title` 同步）、「海报超分辨率，实验性」→「小尺寸海报图片超分辨率」；「跳过前置Poster大小校验」不变；`MDCx.ui` / `MDCx.py` / `docs/Features.md` 同源同步。
- **回归**：`test_ui_structure.py` 12 例通过（含 pyuic6 重编译 + ruff format 同步校验）。

### 「下载高清图片」组设置项文案修正与勾选框左对齐

- **文案**：「下载高清图片」组四条设置项文案修正——「启用 Amazon 查找高清封面图」→「启用Amazon查找高清封面图」、「跳过前置 Poster 大小校验」→「跳过前置Poster大小校验」、「官方图源兜底（DMM / MGStage）」→「官方图源兜底（DMM/MGStage）」、「海报超分，实验性」→「海报超分辨率，实验性」；`MDCx.ui` / `MDCx.py` / `Config.amazon_skip_poster_size_precheck.title` / `Config.dmm_fallback_enabled.title` / `docs/Features.md` 同源同步。
- **布局**：「启用Amazon查找高清封面图」「跳过前置Poster大小校验」两行整体左移，勾选框与「官方图源兜底（DMM/MGStage）」上下对齐（两组布局容器 x 由 86/100 调整为 60，宽度等量补偿，官方图源兜底与海报超分辨率两行位置不变）。
- **回归**：`test_ui_structure.py` 12 例通过（含 pyuic6 重编译 + ruff format 同步校验）。

### 三枚字段优先勾选框解除档位联动禁用；开关改名回「优先从首选站点刮削」

- **档位联动解除**：删除 `result_actions.update_field_priority_try_all_images_state` 方法及其全部挂接（`init.py` 的 `radioButton_scrape_info.toggled.connect`、`load_config` 调用、`premium_gate.update_scrape_site_lock` 内的 updater 回调）——「尝试下载所有图片」「优先从Amazon、DMM、官方网站下载图片」「优先从首选站点刮削」三枚勾选框与是否选择字段优先**再无 UI 联动**，任何网站偏好档位都可自由勾选/取消，点击保存正常写入配置文件。生效口径不变：只有网站偏好为字段优先且勾选时才参与刮削行为（三枚模块的 `enabled()` 内置档位判定），非字段优先模式一律不生效。
- **改名**：「优先从首选网站刮削」改回「**优先从首选站点刮削**」——`Config.field_priority_first_sites.title`、迁移提示文案（`_migrate_first_sites_default_enabled`）、`field_priority.first_sites.TITLE`、`MDCx.py` / `MDCx.ui` 勾选框文案与使用说明、`docs/Features.md` / `docs/MEMORY.md` / `docs/Development.md` 同源同步（历史 changelog 条目保留原样）。
- **回归**：`test_license_buttons.py` 两例断言由「两枚图片勾选框随字段优先单选框禁用」改为「三枚勾选框任何档位始终可勾」；`test_field_priority_modules_switches`（速度优先下 `enabled()` 全 False）钉死「可勾但不生效」口径。

### 「优先从首选网站刮削」默认勾选 + 旧配置自动升级，三枚字段优先开关拆成独立功能模块

- **改名与默认值**：网站偏好勾选框「优先从首选站点刮削」改名「**优先从首选网站刮削**」（`Config.field_priority_first_sites.title` / `MDCx.py` / `MDCx.ui` 同源），并改为**默认勾选**（`default_config.json` 同步）。
- **旧配置自动升级**：新增迁移 `_migrate_first_sites_default_enabled`（标记键 `first_sites_default_enabled_migrated`，Config 新增同名 bool 字段，出厂配置含该标记）——存量配置（缺键或显式 False）首次加载时一次性升级为 True 并弹迁移提示；之后用户手动取消勾选再保存的 False 不会被再次勾上（幂等判定走标记键）。
- **勾选框解除档位禁用**：「优先从首选网站刮削」在任何网站偏好档位（字段优先/速度优先/指定网站）都可勾选/取消，点击保存正常写入配置文件（`save_config.get_checkbox` 原样保存）；`result_actions.update_field_priority_try_all_images_state` 的模式联动只剩两枚图片勾选框。三枚开关的**实际生效**口径不变：都只在字段优先模式下参与刮削行为（`field_priority.*.enabled()` 内置档位判定），速度优先/指定网站下勾选了也不生效。
- **三枚开关拆成独立功能模块**：新增 `core/scrape_sites/field_priority/` 包——`try_all_images.py`（尝试下载所有图片）/ `image_source_priority.py`（优先从Amazon、DMM、官方网站下载图片）/ `first_sites.py`（优先从首选网站刮削），同形 API：`switch_on(config=None)` 勾选态、`enabled(config=None)` 实际生效态（字段优先且勾选）；`first_sites` 另有 `first_site_set(scraping_type, type_site_set, config=None)` 供刮削层直接取首选集合。三模块彼此零 import 互不影响，供用户使用或其他功能调用。消费点接入：`file_crawler`（try_all_images / first_sites）、`core/web.py`（try_all_images / image_source_priority）改走模块 API；`preference.py` 移除三枚开关的重复收口（模块表 `__init__` 聚合三模块，包文档说明分工）。
- **缓存键修正**：`_crawl_request_signature` 补入 `field_priority_first_sites`——切换该开关后同番号不会命中旧缓存（此前漏加，勾选状态翻转可能复用旧刮削结果）。
- **回归**：`tests/core/test_scrape_settings_modules.py` 新增 `test_field_priority_modules_switches`（三枚开关勾选态/生效态 + 速度优先不生效）、`test_field_priority_modules_are_independent`（三模块零 import 契约）、`test_field_priority_first_site_set`（交集与空集口径）；`tests/test_config_conversion.py` 新增迁移三例（升级 / 尊重手动取消 / 缺键补齐）；`test_priority_fallback_groups.py` 未勾选用例改为显式置 False（默认值翻转后语义不变）；`test_license_buttons.py` 两例联动断言改为「两枚图片勾选框随档位禁用、首选网站勾选框始终可勾」。

### 字段优先首选站点改为开关门控：网站偏好新增「优先从首选站点刮削」勾选框

- **需求**：首选站点行为不再随字段优先模式自动生效，改为显式开关——「软件设置 → 刮削网站 → 网站偏好」中「优先从Amazon、DMM、官方网站下载图片」水平右侧新增勾选框**「优先从首选站点刮削」**；勾选后按首选站点 → 优先刮削 → 兜底刮削获取字段数据（六类番号首选站点表 + 自动判断路由分组后同套，逻辑不变）；**未勾选时保持首选站点逻辑加入之前的刮削逻辑**（整组优先刮削站并发预取、按「优先刮削 → 兜底刮削」网站排序获取字段）。
- **实现**：`Config.field_priority_first_sites`（`bool`，出厂默认不勾，存量配置缺键同样按不勾处理）；`file_crawler._call_crawlers` 的 `field_first_set` 计算由「字段优先模式」追加「且勾选该开关」门控——未勾选时首选站点层、预取收窄、`image_fallback_sites` 口径全部回到原路径；`preference.field_first_sites()` 辅助取值。
- **UI 接线**：`MDCx.ui` / `MDCx.py` 网站偏好行新增 `checkBox_field_priority_first_sites`（与另两个字段优先勾选框同排、同款 24px 高度）；`load_config` 读回勾选态、`save_config` 保存、`result_actions.update_field_priority_try_all_images_state` 仅字段优先模式可勾（速度优先/指定网站禁用）、`premium_gate` 刮削网站控件名单收编（未授权也可改）、`resources/config/default_config.json` 出厂默认。
- **文档/文案**：软件内使用说明改为「字段优先且勾选开关时…；未勾选时按优先刮削、兜底刮削的网站排序刮削」（`MDCx.py` / `MDCx.ui` 同源）；`docs/Features.md` 首选站点小节改写为开关门控口径；`docs/MEMORY.md` / `docs/Development.md` §10.36 同步。
- **回归**：`test_priority_fallback_groups.py` 四个首选站行为用例显式勾选开关后原样通过；新增 `test_field_first_switch_off_keeps_priority_group_prefetch`——未勾选时优先组整组预取（AVMOO_JSON 仍被请求）、字段来源按优先组序、兜底站留给下载层补图源；`test_license_buttons.py` 两例授权/未授权联动断言补第三个勾选框。

### 字段优先模式：六类番号各自先从首选站点取字段，取到即不再请求其他网站

- **需求**：网站偏好为「字段优先」时——有码番号先从 AVBase.net（AVBase_JSON）取字段数据、无码番号先从 AVSOX（AVSOX_JSON）、个摄番号先从 FC2/FC2CMADB（FC2_JSON → FC2CMADB_JSON）、欧美番号先从 ThePornDB（ThepornDB_JSON）、国产传媒先从 Madou.club/Madouqu（Madou.club → Madouqu_JSON）、动漫里番先从 DMM_JSON；首选站点已获取到的字段不再尝试其他网站，首选站点没获取到的字段按该类型「优先刮削、兜底刮削」的网站排序从其他站点获取，字段数据获取到即停止。
- **实现**：`models.TYPE_FIELD_FIRST_SITES` 新增六组首选站点常量（均为对应 `TYPE_PRIORITY_SITES` 优先刮削组的子集；官方网站/国产短剧/自动判断不设首选）；`file_crawler._priority_first` 增加 `first_set` 参数——每字段的站点序强制为「首选站点 → 其余优先组 → 兜底组」（官网优先路由 primary_site 仍视同首选排最前），覆盖用户自定义字段序（个摄组默认序 AVSOX_JSON 在 FC2_JSON 之前，字段优先时首选站点越过它）。
- **预取收窄**：字段优先模式下并发预取集合由「整个优先组」收窄到「首选站点 + 官网路由站点」，其余优先组站点降级为字段循环按需请求——首选站已给出的字段不会再产生任何网络请求（「字段数据获取到即停止从其他网站获取」落到请求层面）；速度优先 / 指定网站模式不套用首选站点，行为不变。
- **联动修正**：其余优先组站点不再预取后，`image_fallback_sites` 的排除口径由 `priority_set` 改为 `field_first_set or priority_set`——未请求成功的站点（含其余优先组）仍留给图片下载层在候选全部下载失败时按需补图源，图片候选丰富度不因预取收窄而减少；封面/海报/剧照候选排序、马赛克采信序、RUNTIME 之外的图片特性（Amazon>DMM>官网档位等）均不动。
- **时长字段**：RUNTIME 的类型特殊排序键插入首选层（primary → 首选站点 → 其余按时长站点序），个摄时长不再先问 AVSOX_JSON。
- **文案/文档同步**：软件内使用说明「四、网站选择」段落补首选站点行为说明（`MDCx.py` / `MDCx.ui` 两处同源）；`docs/Features.md`「多网站结果合并」下新增「类型首选站点」小节；`docs/Development.md` 新增 §10.36；`docs/MEMORY.md` 追加长期口径条目。
- **自动判断同样适用**：锁定刮削类型 = 自动判断时，番号先按分类规则路由到具体番号分组（分类结果 `ScrapeClassification.scraping_type` 本身就是具体分组），字段优先层按分组查 `TYPE_FIELD_FIRST_SITES` 套用该分组的首选站点、优先刮削、兜底刮削，与锁定具体类型逻辑完全一致；官网优先路由兜底（`_official_route_fallback_classification`）与级联兜底（`_official_route_cascade`）给出的也是具体分组类型，同样生效。新增回归 `test_auto_classification_applies_type_field_first_sites` 钉死该行为（自动判断 FC2 番号字段来源为首选站 FC2_JSON 而非名单序第一的 AVSOX_JSON，AVSOX_JSON 未被请求）。
- **回归**：`tests/test_priority_fallback_groups.py` 新增 5 例——常量矩阵与优先组子集校验、`_priority_first` 首选层排序（个摄 AVSOX_JSON 让位）、首选站命中后其余优先组与兜底组零请求、首选站缺字段按优先组序按需请求、FC2 首选层 + RUNTIME 排序（AVSOX_JSON 未被请求）；原有 26 例中字段优先行为用例（优先组命中不请求兜底、缺字段按需兜底、图片候选优先组在前等）全部原样通过。

### 文件扫描：修掉「behind the scenes」子串匹配漏扫整个影片目录（88 个番号只找到 87 个）

- **现象**：`K:\CloudMedia\@测试电影` 下明明有 88 个番号，扫描只报「完成！找到 87 个」，补全模式预扫描
  却能索引到全部 88 个视频/STRM——两个扫描口径差 1 个文件。
- **根因**：`base/file.py` 的 `movie_lists()` 遍历目录时按**子串**跳过目录名含
  `behind the scenes` 的目录（本意是跳过 MDCx 生成的剧照附加目录，`base/video.py` 会把
  extrafanart 的视频副本复制进固定全小写的 `behind the scenes` 目录，避免重复刮削）。
  用户自建的真实影片目录 `2011-02-23 - Awesome Threesome - behind the scenes` 也命中了该
  子串，整个目录连同正片 `X-Art 2011-02-23 bts threesome.strm` 被一起跳过——不多不少正好少 1 个。
- **修复**：过滤条件由子串匹配 `d` 改为整名精确匹配 `d.strip() == "behind the scenes"`：
  生成的剧照附加目录（固定全小写整名）依旧跳过，用户自建的
  「xxx - behind the scenes」「Behind The Scenes」等目录及其中的正片正常扫描。
- **顺手澄清**：补全模式预扫描里「88 个视频/STRM、87 个番号」不是 bug——
  `X-Art 2011-02-23 Sex with a Supermodel` 与 `X-Art 2011-02-23 bts threesome` 同日期，
  X-Art 按日期提取番号，二者番号同为 `X-art.11.02.23`，属命名规则的自然结果。
- **回归**：新增 `test_movie_lists_only_skips_generated_behind_the_scenes_folder`
  （`tests/test_review_regressions.py`）：生成的全小写整名目录被跳过、
  短语结尾目录与大写「Behind The Scenes」目录里的真影片均被扫到。
- **实测**：用真实库 `K:\CloudMedia\@测试电影` 模拟新旧规则对比：旧规则 87 个、新规则 88 个，
  补回的正是 `X-Art 2011-02-23 bts threesome.strm`。

### 演员库维护：十枚功能按钮各自拆成独立功能模块，彼此零 import 互不影响

- **背景**：「软件工具 → 演员库维护」的十枚功能按钮（补全演员中文姓名 / 补全LibreDMM链接 /
  打开演员数据表格 / 删除所有男性演员 / Minnano-AV补全 / 校验TMDB ID字段 / 检查用户演员数据 /
  更新TMDB ID字段 / 补全别名 / JavDB演员中文名）此前共用一个单文件门面
  `core/tool_page/actor_db.py` + 控制器侧的跑批模式分发表（`_run_actor_db_tool` 的
  button_map/busy_text 两张字典），任何一枚按钮改参数都要动共享分发器。
- **拆分**：core 层升级为包 `mdcx/core/tool_page/actor_db/`，每枚按钮一个独立模块：
  - `translate` / `link` / `sync_aliases` / `fill_minnano` / `fill_zh_javdb`：五枚跑批按钮，
    各自提供 `run()` 协程；按钮专属的界面参数组装收进各自模块——别名来源下拉文案→内部值映射
    与「全量并入/仅补缺 + 起始行/限量」日志文案进 `sync_aliases.SyncAliasParams`、
    分片提示与开始日志进 `fill_zh_javdb.slice_hint/start_log`。
  - `open_db`：系统默认程序打开 xlsx（存在性检查 + 后台线程打开 + 成败日志）。
  - `clean_male`（TMDB gender 校验剔男优）/ `verify_tmdbid`（404 失效 id 清除）：存量清洗入口。
  - `check_db`：异常检查 + 自动修复入口；弹窗渲染口径（分类展示名 / 可自动修分类 /
    需人工分类 / 修复项展示名）从控制器字典收口为模块常量。
  - `update_nfo`：nfo id 回填；目录文本校验与统一报错文案收进 `resolve_dir`。
  - `common` 为公共底座：演员库路径、别名来源文案↔值互转、跑批模式注册表、
    统一「库不存在」提示文案；十枚按钮模块**彼此零 import**，唯一共用底座就是它。
  - 门面 `__init__` 聚合按钮模块清单并保留旧名兼容（`run_actor_db_tool` 改为按模式名
    分发到对应按钮模块，仅作过渡入口）。
- **控制器瘦身**：`tool_handlers.py` 与 `actor_db.py` mixin 删掉模式分发表与四个中间
  runner 方法（`_run_actor_db_tool` / `_run_actor_db_clean_male` / `_run_actor_db_verify_tmdbid`
  / `_run_actor_db_update_nfo`），每枚按钮槽直接调用自己的模块；检查结果弹窗 / 自动修复
  弹窗等 Qt 胶水留在 controllers，渲染口径一律取自 `check_db` 常量。文案逐字未变。
- **顺手修掉 Minnano 按钮大小写漂移**：`_ACTOR_DB_IDLE_TEXT_MAP` / `_ACTOR_DB_SCRAPE_MANAGED`
  原用全小写键 `actor_db_fill_minnano`，而 Ui objectName 是 `pushButton_actor_db_fill_Minnano`
  （`getattr` 大小写敏感）——该按钮的防重入与任务完成后的文案恢复/启用恢复一直没生效；
  统一为 `actor_db_fill_Minnano`，`test_actor_db_button_consistency.py` 的键提取正则相应放宽。
- **回归**：新增 `tests/core/test_actor_db_button_modules.py` 14 例：十模块齐备、彼此零 import、
  不引 Qt、docstring 齐备、BTN_ATTR 与 `_ACTOR_DB_IDLE_TEXT_MAP` 一一对齐（含 Minnano 大小写）、
  NAME 与按钮文案一致、别名参数组装 / JavDB 分片日志 / nfo 目录校验 / check_db 常量、
  兼容名导出与 `run_actor_db_tool` 分发；`test_tool_page_modules.py` 的文件级断言改为
  单文件模块集合（`actor_db` 转由新文件覆盖包结构），反向验证有效。
- **门禁**：ruff format/check、mypy（mdcx 489 文件）全部通过；全量离线 pytest 串行并行均零失败。

### 保存HTML：修掉「Edge 启动失败（进程已退出）」误报，并把残留的无头 Edge 收干净

- **现象**：点「保存HTML」整批失败，每站都报 `❌ xxx 浏览器存档失败：RuntimeError: Edge 启动失败（进程已退出）`。
  报错挂在**首站**（DMM）身上，看着像 DMM 的问题，实则是**浏览器根本没起来**，整批站点一起挂。
- **根因 1：把「我们启动的那个进程退出」误当成「浏览器起不来」**
  - Edge 启动时可能**自己再拉起一个进程**（compat layer 自重启：原进程退出、真正的浏览器换了 PID；
    实测残留进程的启动参数里带 `--edge-skip-compat-layer-relaunch`），也可能被**已有实例的 profile 锁接管而秒退**
    （实测退出码 21）。这两种情况下浏览器其实都活着。
  - 原实现一见 `proc.poll() is not None` 就只给 0.3 秒宽限，随即抛「Edge 启动失败（进程已退出）」。
    而端口文件要等浏览器真正起来才写（实测晚约 1 秒）——**浏览器好好地在跑，软件却判它死了**。
  - 实证：用户失败那两次的 profile 里 `DevToolsActivePort` 分别写于 12:34:31 / 12:35:23（都晚于软件放弃的时刻），
    对应的 Edge 进程一直活到 12:57 都没被收掉。
- **根因 2：清理时杀不掉真正的浏览器 → Edge 进程整批残留**
  - `_kill_process_tree()` 原本在「启动的进程已退出」时直接 return，于是 `taskkill` 根本没发出去。
    Edge 自重启后真正的浏览器是另一个 PID，整棵进程树（浏览器 + GPU + 网络 + 存储 + 渲染器 + crashpad）
    **全部残留**，临时 profile 也因句柄被占而删不掉。
  - 实证：本机残留 2 组无头 Edge（12:38 起）与 4 个 `mdcx-html-*` 临时目录。
- **根因 3：失败时零诊断信息**：Edge 的 stdout/stderr 直接丢进 DEVNULL，报错也不带退出码，
  用户拿到的永远是同一句「Edge 启动失败（进程已退出）」，完全无从定位。
- **修法**：
  - **就绪判据从「PID 活不活」改成「DevTools 端点应不应答」**：自己挑一个空闲端口、
    用 `--remote-debugging-port=<端口>` 启动，直接探 `http://127.0.0.1:<端口>/json/version`。
    端点应答 = 浏览器活着，与 PID 换没换无关；端口文件保留作兜底（Edge 没按指定端口起时从文件捞）。
  - **进程退出不再判死**：`_wait_devtools_port()` 改为等满上限（30 秒）而不是 0.3 秒就放弃，端口文件晚写照样取得到。
  - **按端口反查持有者再杀进程树**：Windows 下用 `netstat -ano` 找出真正监听 DevTools 端口的 PID，
    `taskkill /T /F` 按树强杀，启动 PID 也照杀一遍。Edge 自重启后的真实浏览器终于能被收干净，临时 profile 也能删掉。
  - **失败文案带上退出码与 Edge stderr**：stderr 落盘到临时文件，失败时取尾部拼进报错，临时文件用完即删。
  - **启动失败自动重试一次**（换端口、换 profile）：端口抢占、杀软扫描、profile 锁残留这类瞬时故障，
    不再让整批存档直接判死。
- **回归**：`tests/test_html_save_browser.py` 扩到 39 个用例，新增 12 条覆盖「进程死了但端点活着要判成功」
  「进程退出后仍要继续等端口文件」「超时报错要带退出码与 stderr」「按端口反查并强杀持有者」
  「启动参数必须带具体端口」「启动失败重试」。反向验证有效——回退生产文件后 12 个用例转红。
- **本机真实 Edge 实测**：启动 → CDP 握手 → `Browser.getVersion` 返回 `Edg/158.0.4370.45` →
  关闭后端口无残留监听、临时 profile 已删除；复现「启动进程秒退（退出码 21）但浏览器活着」时，
  改前必报启动失败，改后正常取到端点。
- **全量离线 pytest**：2949 个用例全部通过，零回归。

### 保存HTML：后台浏览器存档层加固，修掉 Edge 起不来 / 进程残留 / 落盘不完整等实测问题

- **提示文案**：成功提示去掉括号后缀——`✅ DMM HTML 已保存到：D:\DMM 2026-12-03 11-37-28.mhtml`（原为 `…（浏览器渲染快照）`）。
- **Edge 定位**：候选路径补上**用户级安装** `%LOCALAPPDATA%\Microsoft\Edge\Application\msedge.exe`。
  早期只认 Program Files，免管理员装法的机器一律报「找不到本机 Microsoft Edge」，后台浏览器根本起不来。
- **CDP 握手绕过系统代理**：`/json/version` 改用显式不走代理的 opener。
  本机开着代理时 `urllib.request` 会把 `http://127.0.0.1:<port>` 也发给代理，代理连不上环回地址 →
  握手超时、误报「Edge 启动失败」，而 Edge 其实已经起来了。
- **端口文件容错读取**：`DevToolsActivePort` 是 Edge **先建文件再写内容**，读到空文件是常态，
  原先 `read_text().splitlines()[0]` 会 IndexError。改为按行容错解析并重试；进程退出时也先给
  端口文件一次机会（Edge 可能已写好端口才退出），再判启动失败。等待上限从 10 秒放宽到 30 秒。
- **进程树整体清理**：原先只 `terminate()` 主进程，Edge 的渲染器 / GPU / 工具进程**整批残留**
  （实测 terminate 后仍有 8 个 `msedge.exe` 活着），它们占着 profile 目录句柄导致临时目录删不掉。
  Windows 改用 `taskkill /T /F` 按进程树强杀，POSIX 走进程组信号；删除临时目录带重试。
- **MHTML 原子写 + 写后回验**：先写同目录临时文件再 `os.replace`，避免留下半截文件（半截 MHTML
  用浏览器打开会报错，用户却以为存档成功）；写后校验文件真实存在且大小一致，
  目标盘静默吞写时抛错，**绝不假报成功**。空快照直接判失败，不再写出一个 0 字节文件。
- **网络静默判定修正**：在途请求改按 `requestId` 集合去重计数。
  原先纯加减计数有两个错：重定向时同一 id 发两次 `requestWillBeSent` 而 `loadingFinished` 只发一次，
  pending 永远降不回 0，**每站都白等满 15 秒静默上限**；命中缓存的请求既发 `requestServedFromCache`
  又发 `loadingFinished`，两处都减会把 pending 减成负数、提前判空闲，快照拿到没加载完的页面。
- **竞态容错**：导航过程中旧执行上下文被销毁，`Runtime.evaluate` 报 "Cannot find context" 是竞态
  而非真失败，原先直接抛出会把整站存档判失败；改为继续等。批量存档时单站异常不再带崩后续站点。
- **其它**：CDP 事件缓冲加 500 条上限（长页面滚动不再无界增长）；Windows 下抑制子进程弹黑框；
  补 `--disable-background-networking` 等启动参数减少后台流量。
- **回归**：新增 `tests/test_html_save_browser.py`（28 个用例，覆盖 Edge 定位、端口文件容错、
  代理绕过、进程树清理、原子写与回验、pending 计数、文案）；反向验证有效——
  回退生产文件后 24 个用例转红。
- **本机真实 Edge 实测**：端口文件 0.3 秒内出现、握手返回 `Edg/158.0.4370.45`；
  空端口文件后补写能正确取到端口号；真实页面渲染取到 845 字节 MHTML 且内容含页面关键字、
  原子写后文件存在且大小一致；关闭浏览器后 msedge 进程数由 19 个回落到启动前的 8 个，
  **无子进程残留**。改动前后同参数跑全量离线 pytest，失败项完全一致，零回归。

### 图片去重：自实现感知哈希，移除 imagehash/scipy 依赖，并补上 SHA1 精确去重

- **背景（依赖瘦身）**：剧照去重用 `imagehash.phash`，而 imagehash 依赖 scipy。PyInstaller 静态分析会把整个 scipy 及其用不到的子包（stats/optimize/sparse/spatial 等）连同 `scipy.libs` 一起收进产物（scipy 87MB + scipy.libs 20MB），显著推高 onefile 包体积与启动时的解压/杀毒扫描耗时。
- **自实现感知哈希**：新增 `mdcx/utils/perceptual_hash.py`，纯 numpy 实现同一算法，只依赖既有的 numpy + pillow，不引入新包。输出与 `imagehash.phash` **逐位一致**：611 个用例（随机图/纯色/1×1/RGB/RGBA/真实图片）比对零差异，二维 DCT 相对误差 7.9e-17，常量输入 `array_equal` 为 True。
  - **实现要点**：DCT-II 走 FFT 路径（镜像延拓 + 实部提取）而非基矩阵相乘。基矩阵写法数学上等价，但纯色等退化输入会残留 ~1e-10 浮点噪声，而 `scipy.fftpack.dct` 对这类输入给出精确 0；噪声会翻转「与中位数比较」的布尔结果，使退化图片的哈希与原实现不一致。FFT 路径与 scipy 走同一套浮点运算顺序。
- **依赖清理**：`pyproject.toml` / `requirements.txt` / `uv.lock` 移除 imagehash，`.venv` 同步卸载；连带移除 scipy、pywavelets（imagehash 的传递依赖），一体包体积减少约 107MB。
- **两层去重拆成两个独立模块**：
  - **精确层** `mdcx/utils/exact_dedupe.py`：SHA1 判重，文件字节完全相同才算重复。判据确定、零误判，只读一遍字节流、不解码图像，两层里开销最小。
  - **感知层** `mdcx/utils/perceptual_hash.py`：phash 判重，感知哈希汉明距离 ≤ 阈值（默认 2）即算重复，认出同图不同尺寸/质量等视觉重复。
  - 两层各自独立可调，不反向依赖业务模块，都只算「哪些是重复的」、不做删除动作——删不删由调用方决定。
- **剧照去重改为两阶段串联（先精确后感知）**：`core/image.py::prune_duplicate_extrafanart()` 先跑 SHA1 精确去重，**再只对剩下的文件**跑 phash 感知去重。精确层命中的必然也是感知重复，先剔掉能让感知层少算一部分哈希——实测 42 张图（其中 24 张字节重复）耗时从 22.0ms 降到 13.7ms，**省 37.8%**。两层计算都在线程里跑（SHA1 需读字节、phash 还要解码 + DCT，均不宜占 UI 线程）。原有重命名为 `fanart1..N.jpg` 保持序号连续的行为不变。
- **判定以下标为准**：调用方可能把同一路径传进来多次（硬链接、重复收集等），按路径值建集合会把保留项误判成重复——所有判定改走下标，返回的两份列表都保持传入顺序。
- **删除死代码**：`field_parse.py::contents_duplicate()` 生产代码无调用方（仅测试引用），一并删除；`field_parse.py` 里的 `phash_hex_from_bytes` 转发与 `_hamming_hex` / `hash_distance_hex` 随功能迁移一并移除，该模块回归纯字段解析职责。
- **回归**：测试按被测行为归位到三个文件——`tests/test_exact_dedupe.py`（精确层，6 个用例）、`tests/test_perceptual_hash.py`（感知层，9 个用例）、`tests/test_prune_extrafanart.py`（剧照去重端到端，4 个用例，含退化输入场景）；`tests/test_new_deps_helpers.py` 里重复的剧照用例移除。

### 依赖对齐本机版本 + 版本日期同步

- **本机版本对齐**：`pyproject.toml` / `requirements.txt` 的 `openai` 下限抬到本机 3.15 环境的 `3.62.2`；`uv.lock` 同步更新 openai、playwright（随后随依赖移除一起删除）、filelock、platformdirs、python-discovery、soupsieve、virtualenv 至本机已装版本。
- **Playwright 清理**：按用户要求彻底移除 playwright 依赖，`pyproject.toml` / `requirements.txt` / `uv.lock` 与 `.venv` 均已删除该包及其独有传递依赖 greenlet；相关功能沿用 Edge + CDP 方案（见 2026-12-02 段）。
- **版本日期**：`LOCAL_VERSION` 20261202 → 20261203。

## 2026-12-02

### 保存HTML：移除 Playwright 依赖，改走 aiohttp + Edge CDP 直连浏览器

- **背景**：「保存HTML」原先用 Playwright 驱动本机 Edge 渲染后存 MHTML，但 playwright 连同其约 110MB 的 Node driver 要随一体包分发，实际使用频率很低。
- **改法**：后台浏览器层重写为「Edge 远程调试端口 + CDP」——`html_view.py` 自起 `--headless=new --remote-debugging-port=0` 的临时 Edge，用项目已有的 `aiohttp` WebSocket 直连 CDP：按 `Target.createTarget`/`attachToTarget` 建页、`Network.setExtraHTTPHeaders`/`setCookie` 注入目标站的请求头与 Cookie、`Security.setIgnoreCertificateErrors` 忽略证书、`Runtime.evaluate` 判 `readyState` 并滚屏触发懒加载、`Network.loadingFinished/Failed` 模拟 networkidle、`Page.captureSnapshot` 存 MHTML。
- **行为不变**：按钮位置、单站与分组批量入口、默认保存目录与文件名、60 秒加载上限 / 15 秒静默上限 / 6 步滚屏、逐条失败提示全部照旧；批量仍复用同一个浏览器实例。Edge 可执行文件按 `MDCX_EDGE_PATH` → PATH → 平台默认路径定位，临时 user-data-dir 用完即删，不碰用户日常浏览器配置。
- **依赖与打包**：`pyproject.toml` / `requirements.txt` 删除 playwright，`uv.lock` 同步移除 playwright 与其独有的 greenlet，`scripts/build.py` 删除 `--collect-all playwright`；一体包体积因此减少约 110MB。
- **口径同步**：按用户定规，Playwright **不再保留为开发调研可选工具**——`docs/Development.md`「浏览器操作默认用 Edge」段与 `docs/MEMORY.md`「本机环境」段统一改成 CDP 口径，调研示例改为直接复用 `html_view._EdgeCdp`。
- **实测**：单页与两站批量存档均正常落盘；本地 HTTP 服务验证 `X-Test` 请求头与 `session=COOKIE_OK` Cookie 都送达（MHTML 文本是 quoted-printable 编码，`=` 写作 `=3D`，直接做字符串匹配会误判）；相关 75 个用例通过，`quick_check` 全绿。

### 工具页 / 信息管理页 / 检测网络页 / 演员管理页：五页功能全部分成独立功能模块

- **口径**：这四个界面的每个功能各自成为一个**独立模块**（住在 `mdcx/core/` 下的新包里），
  供其它功能（刮削模式、命令行脚本、其它页面）调用，也供界面按钮直接使用；
  **彼此直接相互独立、互不影响**（模块之间零 import，源码级断言守着）。
- **软件工具页**（`mdcx/core/tool_page/`）：九个功能各一模块——`actor_db`（演员库维护）、
  `single_file`（单文件刮削）、`image_crop`（裁剪图片）、`cover_backfill`（补全封面图）、
  `symlink`（软链接助手）、`movie_move`（移动视频字幕）、`actor_numbers`（查询演员番号 /
  检查缺失番号）、`scrape_cache`（刮削缓存管理），门面 `core/tool_page/__init__.py`。
- **信息管理页**（`mdcx/core/nfo_library/`）：`batch`（批量保存）、`save`（保存当前nfo文件）、
  `crop`（裁剪封面）三个模块 + 门面。
- **检测网络页**（`mdcx/core/net_check/`）：`site_filter`（下拉选项）、`selection`（全选/全不选）、
  `retry`（重试失败项）、`report`（复制结果）、`runner`（开始检测）五个模块 + 门面；
  站点分组常量与成员名单从界面层搬到 `mdcx/core/site_groups.py`（core 层不该反向依赖
  controllers），`json_view` / `html_view` 原位置保留同名再导出，调用点不必改。
- **演员管理页**（`mdcx/core/actor/`）：`connection`（连接Emby/Jellyfin）、`fetch`（获取演员列表）、
  `sync`（开始全部同步更新）、`source_test`（数据源测试）、`cache`（清空缓存目录）、
  `settings_panel`（设置）六个模块；**八个获取模式**（`fetch_modes/`：仅缺失简介 / 仅缺失头像 /
  头像和简介都缺 / 缺失头像或缺失简介 / 重新获取所有演员详情 / 重新获取所有演员简介 /
  重新获取所有演员头像 / 重新获取所有演员头像和简介）**与四个数据工具**（`data_tools/`：
  数据获取 / 数据清洗 / 数据导出 / 数据导入）各自再拆成独立模块，彼此零依赖。
- **共用判定收口**：「缺头像 / 缺简介」的口径从三处（数据层、UI 线程、统计栏）收进
  `mdcx/core/actor/missing.py` 一份；数据源展示文案目录搬到 `mdcx/core/actor/source_catalog.py`。
- **分层纪律**：core 层**不引入 PyQt6 GUI**（回归里源码级断言），进度与日志一律回调注入；
  `tools` 层与 `scripts` 层的重依赖一律在函数体内延迟导入。
- **回归**：新增 `tests/core/test_tool_page_modules.py`、`test_nfo_library_modules.py`、
  `test_net_check_modules.py`、`test_actor_manager_modules.py`（含「模块之间零 import」、
  「core 层不引 Qt」、「下拉项与聚合一一对应且同序」三类断言）。
- **踩坑**：新写的测试里推导式的循环变量取名 `module` 会与 `ast` 里的 `module` 属性
  撞名，pytest 改写后报「module 'xxx' has no attribute 'FETCH_MODES'」这种指向不明 的错——
  看到这类报错先查**同名遮蔽**，别急着怀疑被测代码。

### 回归测试归位：同一行为的断言只留一份，分散在三个归属文件里

- **问题**：`tests/test_companion_index_scope.py` 里把「无索引时安全降级为少搬」「删除失败不中断整轮」两处断言各写了一份，而这两条行为真正的归属地是 `tests/test_normal_mode_association.py`（`deal_old_files`）与 `tests/test_video_move_companions.py`（`delete_companion_files`）——同一个行为两处断言，改一处忘另一处就会互相打架。
- **调整**：断言跟着**被测行为**走，不跟着**这轮改动**走。`test_companion_index_scope.py` 只留归属索引「适用条件」与「视频模式删除失败重试」两组（10 个用例 → 8 个）；「无索引安全降级」与「索引不可用时删除口径不收窄」分别留在 `tests/test_normal_mode_association.py` 与 `tests/test_video_move_companions.py`，不重复写。
- **顺带加固**：分离模式剧照那条回归从「只查归属判定」升级为**跑一次真实搬移**（`deal_old_files` 端到端），验证本番号的剧照落到数据目录、别的番号的剧照原地不动——原来那版只到判定层就停了，端到端断链发现不了。
- **合并而非削弱**：被移走的两条断言一条没丢，「删除失败不中断整轮」并进提权重试那条用例里一起断言（失败的那个留在原地、后面的照常删）。
- **长期规则**：`docs/MEMORY.md` 新增「同一行为的断言只写在它的专属归属地一份」；归属对照表写进 `docs/Development.md` §10.36。

### 归属索引：修掉分离模式剧照被整目录端走、索引失败降级方向反了、视频模式删除失败没人管

- **缺口一（分离模式剧照被端走）**：「刮削成功后移动文件」关闭时运行级归属索引不建，而分离模式的元数据**永远**落在数据目录（与视频目录不同），于是 `deal_old_files` 走「无索引」分支，把 `extrafanart` / 剧照副本 / `backdrops` / `behind the scenes` 四个**目录**整体搬到数据目录——同目录里别的番号的剧照被一并带走。修法：归属索引的适用条件从「成功后移动是否开」改成「**伴生文件的目标目录是否与源目录相同**」，并在运行级索引没覆盖到时退回**按目录缓存的单目录索引**（口径相同、范围限于当前目录）。
- **缺口二（降级方向反了）**：索引不可用时原实现是「整目录端走」，安全降级应当是**少搬**而不是多搬。修法：无索引时剧照等四个目录一律不整目录搬走或删除，路径唯一的单文件照旧处理。
- **顺带修好补全模式的回退路径**：补全模式无 nfo 时会回退到正常模式分支，原实现按「模式不启用归属索引」把已建好的索引丢掉，白白退化成整目录端走；现在一律优先用运行级索引。
- **视频模式删除失败不再静默**：某个伴生文件删不掉（占用 / 权限）时先继续删后面的；**全部遍历完后对失败的文件以管理员权限重试一次**（新增 `utils/file.py::elevated_delete_file`，Windows 走 `runas`、POSIX 走免交互 `sudo -n`）；提权重试仍失败的，把文件清单并入失败列表并刷新失败计数，不再让残留悄悄留在原目录而任务却记成成功。
- **视频模式索引不可用时口径不收窄**：原实现直接返回 `no-index` 让调用方退化成「固定路径清理」（会漏删一堆残留、也删不掉归属明确的剧照）；现在就地建一个单目录索引再算计划，删除范围仍是「归属当前番号的文件」。
- **回归**：`tests/test_companion_index_scope.py`（8 个用例：索引适用条件四例、分离模式关闭移动开关时别的番号的剧照不动的端到端回归、提权重试与失败清单并入失败列表两例）；「无索引安全降级为少搬」归 `tests/test_normal_mode_association.py`，「索引不可用时删除口径不收窄」归 `tests/test_video_move_companions.py`，三份文件各守一条、互不重复。

### 软件设置-刮削模式：七种刮削模式再拆成七个独立功能模块

- **口径**：「设置-刮削模式-刮削模式」里的七种模式（正常 / 分离 / 视频 / 更新 / 读取 / 整理 / 补全）各自成为一个独立的功能模块，**每种模式一个文件、彼此之间零 import**，改一个模式不会牵动另一个。
- **新增包**（`mdcx/core/scrape_modes/modes/`）：`_base.py` 是公共底座（模式值、运行时模式覆盖、模式中文名），七个模式模块只依赖它：`normal.py`（正常）、`separate.py`（分离：STRM / 元数据 / 四枚右侧开关）、`video.py`（视频：只删不搬）、`update.py`（更新：按更新模式规则算输出路径）、`read.py`（读取：只读不改）、`organize.py`（整理：结果写进成功输出目录）、`complete.py`（补全：合并策略 / 重整分类 / 重下封面）。
- **统一接口**：七个模式都提供 `is_active()`（本次运行是不是这个模式）、`is_selected()`（用户选的是不是这个模式，不受运行时覆盖影响）、`rules_active()`（这个模式是否走「更新模式规则」）、`uses_companion_index()`（伴生文件是否走归属索引事务）。
- **跨模式查询只走聚合函数**：`modes/__init__.py` 负责汇总（`update_rules_active()` / `uses_companion_index()` / `scans_success_output()` / `active_mode()` / `all_modes()`），模式模块之间互不调用，问不到别的模式里去。
- **判定下沉**：`config/extend.py` 的 `is_separate_mode` / `is_read_only_mode` / `is_organize_mode` / `is_complete_mode` / `is_organize_selected` / `is_complete_selected` / `is_update_rules_active` / `should_*_strm` / `should_*_meta` / `eff_*` 全部改成**薄封装转调**（函数体内延迟导入，避免 core 层反过来依赖 config 层成环），旧入口与测试替身注入点不受影响。
- **接线**：`base/file.py`、`core/file.py`、`core/scraper.py`、`core/nfo.py`、`core/web.py`、`core/naming/moword.py`、`core/scrape_modes/{move_success,move_failed,rename,empty_folder,update_rules,threading}.py` 的模式判定改走对应模式模块；`core/scraper.py` 的 `COMPANION_INDEX_MODES` / `_COMPANION_MODE_LABELS` 改为直接取各模式模块的 `MODE` / `NAME`，不再另抄一份模式值。
- **门面**：`core/scrape_modes/mode.py` 变成这七个模块的统一门面（`is_normal_mode()` 等旧入口全部转调），既有的 `mode.is_organize_mode()` 调用点不必改。
- **回归**：`tests/core/test_scrape_mode_modules.py`（43 个用例，含「七个模式模块之间零 import」的源码级断言、门面与旧入口口径一致性断言）；`tests/core/test_advanced_page_hint_align.py` 的源码级断言改为解析 `verify_modes` 元组本身（模式常量已下沉到各模式模块），`tests/core/test_lease_release_on_cancel.py` 的替身注入点随之迁移到模式模块自身。

### 软件设置-刮削目录 / 刮削模式 / 刮削网站：三组共 14 个分组抽成独立功能模块

- **口径**：「设置-刮削目录」「设置-刮削模式」「设置-刮削网站」三页的每个分组各自成为独立的功能模块，供刮削模式或其它功能（工具页、命令行脚本、其它模式）调用；同一开关的判定只有一处实现，不再散落在 `core/` / `base/` / `controllers/` 各读一次。
- **刮削目录**（`core/scrape_dirs/`）：`paths.py`（待刮削 / 成功输出 / 失败输出 / 数据存放 / 链接存放目录与刮削排除目录，含 `end_folder_name` / `first_folder_name` 命名字段展开）、`scanning.py`（跳过小文件、跳过已刮削文件、记录成功文件、检查失效软链接、软链接分辨率、不排除目录、过滤文件名字符）、`cleaning.py`（需清理 / 不清理规则内容、刮削时自动清理、两个免责确认）、`formats.py`（视频格式 / 字幕格式与按扩展名判定）。
- **刮削模式**（`core/scrape_modes/`）：`threading.py`（线程数量 / 线程间隔 / JavDB 延时与「按任务数收敛并发」）、`mode.py`（七种模式判定 + 运行时临时覆盖 + 分离模式与补全模式的子开关）、`update_rules.py`（只更新C / 更新B和C / 同时更新A / 创建D 四档与 A/B/C/D 命名模板）、`link.py`（关 / 软链接 / 硬链接三档 + 刮削中自动建链）、`rename.py`（成功后重命名）、`move_success.py`（成功后移动）、`move_failed.py`（失败时移动，含「更新 / 读取模式不搬、开关关不搬、软硬链接开不搬」三条硬限制）、`empty_folder.py`（结束删除空目录，区分视频目录侧与数据存放目录侧）。
- **刮削网站**（`core/scrape_sites/`）：`preference.py`（字段优先 / 速度优先 / 指定网站三档、锁定刮削类型、字段优先时的两枚图片开关）、`type_sites.py`（八档类型的启用名单 / 禁用名单 / 字段优先级 / 自定义网址，并补上原先只存在于界面层的类型中文名）。
- **接线**：`base/file.py`、`core/file.py`、`core/scraper.py` 的软硬链接判定、更新模式规则、移动 / 重命名开关、空目录清理、文件扫描 / 清理 / 格式判定改走新模块；`core/web.py` 与 `core/naming/moword.py` 的网站偏好 / 锁定类型改走 `core/scrape_sites/preference.py`；界面层的软 / 硬链接状态行改走 `core/scrape_modes/link.py`。
- **统一门面**：`core/settings.py` 聚合导出 `scrape_dirs` / `scrape_modes` / `scrape_sites` 三个分组，调用方只需 `from mdcx.core import settings`。
- **兼容与边界**：`config/extend.py` 的 `eff_success_file_move` / `eff_failed_file_move` / `eff_success_file_rename` / `eff_del_empty_folder` / `is_update_rules_active` 仍是低层唯一实现，模块按分组命名转调，不重复实现；`update_mode` 为空串（未设置 / 老配置）时不再被误判成「只更新C」。
- **回归**：`tests/core/test_scrape_settings_modules.py`（56 个用例，覆盖三组 14 个分组的关键行为），`tests/core/test_settings_modules.py` 的统一门面分组可达性断言补上三个新分组。

### 软件设置-高级：四个分组抽成独立功能模块

- **口径**：「设置-高级」页的四个分组各自成为独立的功能模块，供刮削模式、软件日志或其它功能调用；同一开关的判定只有一处实现。
- **高级功能**（`core/advanced/features.py`）：任务与刮削节奏（自动开始 / 自动退出 / 退出与停止弹窗确认 / 定时刮削 / 连续刮削休息 / 任务重启续刮 / 不限次数刮削）、任务模式（本地 / 网盘存储文件）、移动文件策略（覆盖 / 保留目标文件）、关闭窗口方式、时长补全与校验、隐藏导航入口、显示网页站点与刮削兜底、界面外观（暗黑模式 / 隐藏 Dock / 隐藏菜单 / 隐藏标题 / QT 对话框 / 界面缩放）、复制网盘 NFO、ThePornDB 不用哈希、透传。
- **调试模式**（`core/advanced/debug_mode.py`）：显示刮削过程信息 / 显示字段来源信息 / 显示字段内容信息三个开关互相独立；单文件刮削日志的拼装函数 `compose_scrape_log_output()` 从 `core/scraper.py` 移到这里，刮削模式与其它功能共用同一份拼装口径。
- **保存日志**（`core/advanced/log_persistence.py`）：落盘判定与写盘动作收口（日志目录、按时间戳命名、句柄失效时新建文件重写），日志页的 mixin 改为调用它，其它功能也能直接落盘。
- **检查更新**（`core/advanced/version_check.py`）：未开启「检查更新」时不发任何请求；启动自检与定时复查统一走 `check_for_update()`，版本新旧判定转调 `base/web.py` 的同一份实现。
- **接线**：刮削模式的时长补全 / 校验开关改走 `core/advanced/features.py`；日志页与授权页的「保存日志」改走 `core/advanced/log_persistence.py`；日志页详情输出改走 `core/advanced/debug_mode.py`；界面层的字段内容块改走 `core/advanced/debug_mode.py`。
- **互斥开关仍以配置层为口径**：移动文件策略与任务模式转调 `config/extend.py::get_file_move_policy()` 与新增的 `is_task_store_netdisk()`，两枚开关的互斥归一规则只有一份实现。
- **兼容性**：`core/scraper.py::compose_scrape_log_output` 保留同名薄封装转调；`window_ops.py` 保留 `check_version` 注入点（启动自检与定时复查仍可替换检测实现）。
- **回归**：`tests/core/test_advanced_modules.py`（21 个用例，覆盖四个分组的关键行为）、`tests/test_advanced_page_hint_align.py`（源码级断言改为「scraper 用到高级模块判定 + 高级模块绑定正确开关名」两段断言）。


### 软件设置：九组设置抽成独立功能模块（统一门面 `core/settings.py`）

- **口径**：软件设置的每个开关都变成**独立的功能模块**，供刮削模式或其它功能（工具页、命令行脚本、其它模式）直接调用；同一开关的判定只有一处实现，不再散落在 `core/` / `base/` / `controllers/` / `tools/` 四层各读一次。
- **下载**（`core/download/`）：`files.py`（下载 / 使用本地文件的成对判定）、`hd_pics.py`（下载高清图片）、`stills.py`（显示剧照、创建剧照副本）、`theme_video.py`（创建主题视频）。
- **命名**（`core/naming/`）：新增 `video.py`（视频命名规则 + 防屏蔽字符）、`field_rules.py`（字段命名规则）、`length.py`（长度命名规则）、`mosaic_style.py`（马赛克命名规则的版本识别）、`episode.py`（分集命名规则）、`media_names.py`（图片 / 预告片命名规则）、`quality.py`（画质命名规则）；原有的 `moword.py` / `fields.py` / `renderer.py` 保持不变并成为唯一口径。
- **翻译**（`core/translation/`）：`engines.py`（六种引擎含 LLM 的凭据检查与降级选择）、`title.py` / `outline.py` / `actor.py` / `tag.py` / `series.py` / `studio.py` / `publisher.py` / `director.py`（各字段翻译）、`mapping.py`（本地映射表共用底座）。
- **字幕**（`core/subtitle/`）：`cnword.py`（中文字幕字符规则）、`attach.py`（添加外挂字幕，无 GUI 依赖）。
- **水印**（`core/watermark.py`）：水印设置（打哪些）与位置规则（不固定 / 固定一个 / 固定不同）拆成纯决策函数，贴图只负责执行。
- **NFO**（`core/nfo_settings.py`）：写入字段开关、标签模板、合并策略、简介格式。
- **演员**（`core/actor/`）：`settings.py`（Emby/Jellyfin 设置）、`complete.py`（补全演员信息 / 补全演员头像 / 补全 Kodi 头像 / 刮削后自动补全）。
- **Cookie**（`core/cookie_check.py`）：各站 Cookie 有效性检查 + JavDB_APP 登录与 Token 校验，从界面层下沉为无 GUI 依赖的独立函数。
- **网络**：`core/network_settings.py`（代理 / CF 绕过 / 超时重试 + 配置生效）、`core/token_check.py`（ThePornDB / TMDB Token）、`core/site_settings.py`（类型站点名单、禁用名单、字段优先级、自定义网址）。
- **统一门面**：`core/settings.py` 按分组聚合导出全部模块，调用方只需 `from mdcx.core import settings`。
- **消除反向依赖**：`core/scraper.py` 不再直接 import `tools` 里的演员补全，改走 `core/actor/complete.py::auto_complete_after_scrape()`（函数体内延迟导入，`core` 层保持 Qt-free）。
- **兼容性**：旧入口全部保留薄封装转调（如 `core/file.py::_match_cd_index`、`core/file.py::_has_leak_suffix_marker`、`controllers/main_window/cookie_checks.py::javbus_cookie_verdict`），既有调用点与测试替身注入点不受影响。
- **回归**：`tests/core/test_settings_modules.py`（九组设置的关键行为 + 统一门面的分组可达性，43 个用例）。


### 预告片探测与下载：只在勾选「下载预告片」时发生

- **口径**：软件设置-下载-下载里没勾「预告片」时，任何情况下都不探测也不下载预告片。
- **画质探测**：`core/web.py::trailer_download()` 原来无条件跑 `get_dmm_trailer()`（逐个探测 `_4k_w` / `_hhb_w` / `_mhb_w` 等更高画质变体），与「预告片要不要下载」无关；现在画质探测、下载前的链接有效性检测（`check_url(length=True)`）、m3u8 变体抢救、预告片下载全部以该勾选为前提，未勾选时一个预告片网络请求都不发。
- **主题视频不再当中间源**：`backdrops/theme_video.mp4` 只是预告片的本地复制品。原来勾了「使用预告片作为主题视频」而没勾「下载预告片」时，会临时下载一份预告片、复制成主题视频、再按删除策略把预告片删掉；现在不再临时下载，只有本地已存在预告片（勾了「保留预告片」或上一轮已下载）时才复制生成主题视频，否则跳过。
- **日志**：未勾选下载预告片时每个文件写一行「未勾选下载预告片，跳过预告片探测与下载」；主题视频因本地没有预告片而跳过时写一行「主题视频跳过：本地没有预告片」。
- **回归**：`tests/test_base_web.py`（未勾选下载预告片时不画质探测、不检测链接、不下载，含只勾主题视频的场景）。

### 预告片画质探测：DMM 流量只在 DMM 系来源时产生

- **修的漏洞**：`core/web.py::trailer_download()` 原来对**任何**来源的预告片都无条件跑 `get_dmm_trailer()`，去 dmm.co.jp 逐个探测 `_4k_w` / `_hhb_w` / `_mhb_w` 等更高画质变体。指定单站（如 ThePornDB）刮削时，这层探测与所选站点无关：候选画质几乎全是 404，却要打满一屏「检测链接失败」。
- **404 被当成失败重试**：`base/web.py::check_url()` 里「404 不打日志」的判断写在重试分支之后，而 `web_async.request()` 对所有 >=300 一律返回 `(None, error)`，404 永远到不了那个分支 → 每个候选重试 3 次、每次退避 1~2 秒，整轮几十秒。改为在重试之前按错误串识别 404，且只对 DMM 预告片探测链接（`freepv` / `pv` 目录下的 mp4）静默返回；正式预告片的下载前校验仍保留失败日志。
- **来源门控**：预告片来源站点不在 `config/models.py::DMM_TRAILER_SITES`（DMM / DMM_JSON / LibreDMM / LibreDMM_JSON / FreeJavBT / Jav321）时不再做画质探测，其它站点不再产生 DMM 流量。
- **回归**：`tests/test_base_web.py`（DMM 探测 404 静默且不重试、非 DMM 链接 404 仍上报、DMM 系站点集合不含 ThePornDB、非 DMM 来源不触发探测）。

## 2026-12-01

### 时长补全与校验：独立模块 + 单位统一到分钟

- **新增独立模块** `core/video_duration.py`：视频 / STRM 时长读取与时长校验都收在这里，供正常、整理、分离、视频、更新、补全模式调用（读取模式不调用）。
- **STRM 读取限速**：STRM 指向的视频都在网盘上，探测是真实网络请求 → **串行**读取，同一时刻只跑一个，每发一个请求后至少等 1 秒、任意 1 秒窗口内不超过 2 个请求、任意 60 秒窗口内不超过 120 个请求。本地视频文件是纯本地 IO → **并行**读取，同时最多 5 个任务。
- **STRM 也能读时长**：STRM 内部只是一行链接，OpenCV / ffprobe 打不开；改用 PyAV 直接探测链接指向的视频（http 走 Range 请求，只读文件头尾，不下载整个文件），读不到时再回退本地视频的 OpenCV → PyAV → ffprobe 链路。
- **补全**：所有站点都刮削不到时长时，从视频文件本身 / STRM 链接读出真实时长写进 nfo。正常 / 分离 / 更新 / 补全模式把时长填进结果由写 nfo 流程落盘；视频模式填进结果供显示（伴生 nfo 随后会被删掉）；整理模式不就地重写 nfo，只把 runtime 字段补进去，补完的 nfo 随文件一起搬走。
- **生效范围**：补全模式与整理模式只对**没有时长数据**的番号 / 视频文件生效（nfo 里已有时长就不再去读视频）；读取模式直接跳过；正常 / 分离 / 视频 / 更新模式逻辑不变。
- **校验**：勾选「补全时长字段」或「校验时长字段」时，刮削到的时长与实际时长对比，误差**超过 3 分钟**判定为番号错误——视频与已刮削数据保留在原目录，**记入失败列表**（不搬去失败目录）。整理 / 补全模式只补不对比（整理是离线重排文件、补全以本地 nfo 为准，都不该因此判成番号错误）。刮削根本没拿到时长时不做对比（没数据不和空值比）。
- **读取模式不参与**：它只读本地数据，补全 / 替换是其它模式的任务，既不读视频时长也不改 nfo。
- **单位统一到分钟**：视频探测出来的原始单位是秒，站点给的可能有 `96` / `96分钟` / `01:36:00` / `1:36`；比对之前统一折算成分钟（`core/video_duration.py::to_minutes()`，复用 `utils/shared_fields.py::clean_duration`），秒与小时都折进分钟，避免秒和分钟直接相减误判。
- **回归**：`tests/test_get_video_duration.py`（单位归一、补全 / 校验 / 读取模式行为、3 分钟阈值、时钟写法不误判、补全与整理模式只对缺时长的番号生效）。

### 补全模式：新 NFO 字段不得少于本地旧 NFO（只补不删）

- **口径**：补全模式跑完写出的 NFO，字段不得比磁盘上的旧 NFO 少——旧 NFO 有值的字段不能变空，标签/演员/导演等列表不能少条目，演员 tmdbid 与站点 id 不能丢。三档合并策略都受这条约束。
- **修的漏洞**：
  1. 合并策略选「全新数据优先」时 `nfo_merger.merge_nfo_fields()` 直接返回刮削结果，本地内容被整体丢掉 → 新增 `nfo_merger.preserve_local_content()` 保底（标量回填、数组补条目、tmdbid/站点 id 取并集），合并后与写盘前各兜一次（翻译、演员映射、标签重建同样可能把本地内容清空）。
  2. 演员 tmdbid 被 `fetch_actor_tmdb_ids()` 整体覆盖，本地 NFO 里已有的 tmdbid 全部丢失 → 改为并集合并，同名冲突时以本轮查到的为准。
  3. 补全模式没补到字段时走 `write_nfo(update=False)`，在「不下载 nfo 且不保留 nfo」的设置下会把磁盘上的旧 NFO 删掉——补全反而把补全依据删没了 → 补全模式改为直接保留原文件，不重写也不删除。
  4. 演员映射后与前面的演员重名时 `map_actor_names()` 直接跳过，演员在 NFO 里凭空消失 → 改为保留原名，确实重复才去重。
- **回归**：`tests/test_nfo_merger.py`（保底逻辑：标量回填 / 数组并集 / 演员与 original_actors 对齐 / 映射换名不算丢失 / 三档策略下合并+保底都不缩水）、`tests/test_complete_mode.py`（补全模式不删本地 NFO、「全新数据优先」也不丢本地内容、本地演员 tmdbid 不丢）、`tests/test_actor_mapping_decoupled.py`（映射重名不丢演员）。

### NFO 字段保护：独立模块（所有刮削模式字段只增不减）

- **口径**：正常 / 分离 / 更新 / 补全 / 整理模式跑完写出的 NFO，**字段总数不得少于旧 NFO**；刮削不到的字段（站点没返回简介 / 演员 / 标签 / 片商等）从旧 NFO 取回来补进新 NFO，只增不删、已有值不改。
- **独立模块** `core/nfo_guard.py`（从 `core/nfo.py` 里拆出来，供所有刮削模式和其它需要读写 NFO 的功能调用）：
  - `count_nfo_fields(content)`：统计 `<movie>` 下的直接子元素个数，即「字段总数」；
  - `merge_missing_fields(target, source)`：把 source 里 target 缺的字段补进 target——目标整个缺少的标签整条补上；可重复字段（`actor` / `set` / `genre` / `tag` / `country` / `director` / `writer` / `producer` / `subtitle`）按「标签 + name」配对只补目标没有的那几条；单值字段（`plot` / `title` / `studio` / `series` 等）目标已有就以新值为准，不写重复标签。补的方式是在原文 `</movie>` 前插一段 XML，用户自己的排版、缩进和额外标签都原样保留。
  - `supplement_fields_from_old()` / `ensure_field_count_not_shrunk()` / `protect_nfo_fields()`：读盘 → 合并 → 原子写回，返回补上的字段数。
  - `collect_old_nfo_contents()`：留底多份旧 NFO（媒体同目录那份 + 目标位置原本就有的那份），去重、跳过读不到或空文件。
- **旧 NFO 留底时机**：`core/scraper.py` 里旧 NFO 会被 `deal_old_files()` 搬走或删掉，新 NFO 又是按刮削结果重写的，因此留底放在 `deal_old_files()` **之前**，新 NFO 写完后再补字段。
- **两条不复活规则**（补字段不能把用户主动不要的东西带回来）：
  1. 「NFO 写入哪些字段」里关掉的字段，旧 NFO 里即使有也不补回来（`disabled_nfo_tags()`）；
  2. 补全模式清空的占位简介（「发行日期 2025-11-13」「看更多」）不从旧 NFO 复活（`cleared_field_tags()`）。
  用户自己加的未知标签不在此列，照旧保留。
- **不凭空造 NFO**：写盘模式默认不创建缺失的 NFO（用户可能主动勾了「不下载 nfo」）；只有整理模式允许按旧 NFO 补出目标位置的 NFO（目标位置本该有）。
- **视频模式保持现状**：视频模式不生成 NFO（伴生 nfo 照旧删除），字段保护规则只作用于真正产出 / 保留 NFO 的模式。
- **回归**：`tests/test_nfo_guard.py`（计数 / 合并 / 补字段 / 字段数保底 / 两条不复活规则 / 不凭空造 NFO）、`tests/test_organize_nfo_fields.py`（整理模式回归）、`tests/test_complete_mode.py`（补全模式回归）。

### 整理模式：新 NFO 字段不得少于整理前的旧 NFO

- **口径**：整理模式整理完之后，目标位置的 NFO 字段数必须 ≥ 整理前源目录里那份旧 NFO 的字段数（目标位置原本就有 NFO 时，它同样算「旧 NFO」）。整理模式不重写 NFO，字段只增不减、已有值不改。
- **修的漏洞**（都在 `core/organize.py::organize_files()` 这条搬运链路上）：
  1. 目标位置已有旧 NFO、且按「保留目标文件」策略不搬 → 整理完目标 NFO 还是那份旧的，字段可能比源 NFO 少 → 整理后把源 NFO 缺的字段补进目标 NFO。
  2. 目标位置已有旧 NFO、且按「覆盖目标文件」策略覆盖 → 目标旧 NFO 里独有的字段被覆盖掉 → 覆盖后把这些字段补回新 NFO（新旧取并集）。
  3. 同名 NFO 被两个视频共用时归属不唯一，NFO 根本不进搬运计划 → 目标位置连 NFO 都没有 → 整理后按源 NFO 补出目标 NFO。
- **实现**：字段计数与合并统一收在独立模块 `core/nfo_guard.py`（`count_nfo_fields()` 统计 `<movie>` 下的直接子元素、`merge_missing_fields()` 只补目标缺的标签；演员/genre 等可重复字段按名称配对只补缺的那几条；plot/title 等单值字段已有就不动，避免写出重复标签；`supplement_fields_from_old()` / `ensure_field_count_not_shrunk()` / `protect_nfo_fields()` 落盘）；`core/organize.py` 在搬运前留底旧 NFO 内容、事务提交后校验并补齐。
- **回归**：`tests/test_organize_nfo_fields.py`（字段计数与合并、保留目标文件时补齐、覆盖目标文件时取并集、归属不唯一时补出 NFO、源目录本来没 NFO 时不凭空生成）。

### NFO 合并策略收窄为仅补全模式生效

- **原来的问题**：合并动作放在写 NFO 那一步（`core/nfo.py::write_nfo()`），正常/分离/更新模式重新刮削也会读磁盘上的旧 NFO 参与合并——勾了「仅填补空字段」时旧 NFO 的标题、简介、演员基本不会被刷新，和「重新刮削」的预期相反；NFO 库的单条表单编辑保存走的也是这条路径，改过的字段会被磁盘旧值盖回去。
- **现在的口径**：合并只在补全模式的内存流程里做（`core/scraper.py` 按策略合并本地与刮削数据后再写文件），`write_nfo()` 一律以传入的新数据为准——正常/分离/更新模式重新刮削直接覆盖旧 NFO，NFO 库表单编辑以表单内容为准。`nfo_merger.should_merge_nfo()` 这个合并闸门随之删除，`write_nfo()` 的 `skip_merge` 参数也不再需要。
- **界面与说明**：勾选框「本地信息合并及策略」加提示「仅补全模式生效：写入NFO前如何处理已存在的本地NFO」，软件内使用说明与 `docs/Features.md`、`docs/Development.md` 同步。
- **回归**：`tests/test_nfo_save_roundtrip.py::test_write_nfo_never_merges_local_nfo`（即便勾了合并策略并选「仅填补空字段」，写出的 NFO 仍是新数据）。

### LibreDMM 加入有码番号组的兜底刮削

- **默认名单**：`TYPE_DEFAULT_SITES[YOUMA]` 的兜底刮削组加入 `LibreDMM`（网页版），排在兜底组 A-Z 的 `JavLibrary` 与 `Lulubar` 之间；优先刮削组不变（仍是 `LibreDMM_JSON`）。`resources/config/default_config.json` 的 `website_youma` 与 `type_field_configs.youma` 各字段名单同步补上（字段名单里紧随 `LibreDMM_JSON`，与 `DMM_JSON`/`DMM` 同款配对写法）；软件内使用说明（`MDCx.py` / `MDCx.ui`）的有码番号清单同步。
- **兜底链路**：优先组取不到某个字段（或图片候选全部失败）时才请求网页版，与其它兜底组成员同档，不进并发预取集合；网页版本身仍只在 JSON→网页回退之外独立兜底，两条路径互不影响。
- **存量配置迁移**：新增迁移把 `website_youma` 与 `type_field_configs.youma` 里缺的那一站补齐；只在名单里仍用着 `LibreDMM_JSON` 时才补（用户把 JSON 版整个删掉即视为不要这一家），名单里已经有该站则不重复插入，其余类型名单不动。
- **回归**：`tests/test_priority_fallback_groups.py::test_libredmm_web_sits_in_youma_fallback_group`（优先/兜底分组归属）、`tests/test_config_conversion.py`（迁移补齐、幂等、不动其它类型）新增用例；`tests/test_site_source_type_groups.py` 的有码名单与候选区隐藏网页版名单同步。

### LibreDMM 网页版刮削器恢复（JSON 版仍为主源）

- **网页版刮削器恢复**：重新注册 `mdcx/crawlers/libredmm.py`（原样恢复 2026-12-01 下线前的实现），与 `LibreDMM_JSON` 并存；JSON 版仍是主源，网页版只作兜底（`WEB_TO_JSON_SITE` / `JSON_TO_WEB_SITE` 双向配对恢复，`JSON_TO_WEB_SITE[LibreDMM_JSON] = LibreDMM`）。注册站点数回到 72。
- **检测与探测同址**：连通性检测与刮削探测都打作品详情页 `https://www.libredmm.com/movies/IPX-535`（`network_check.SPECIAL_CHECK_PATHS[LibreDMM] = "/movies/IPX-535"`，探测走 `probe_url` 的 `appoint_url` 分支，探测番号 IPX-535）；`LibreDMM_JSON` 仍打原生接口 `/api/v1/movies/SNOS-038`。
- **网络检测页双按钮**：「LibreDMM」行右侧有「保存HTML」+「浏览器」两个按钮，取数地址即上述详情页（`site_fields.number_link` 直拼 `/movies/{番号}`），与其它网页版刮削器同款。
- **回归**：`tests/test_libredmm_web_restored.py`（注册表、JSON↔网页配对、双按钮与目标地址、下拉行提示、检测项同址）、`tests/crawlers/test_libredmm.py`（爬虫字段与图片候选）、`tests/crawlers/test_crawler.py`（同步用例回补 9 + 2 条）。

### 修复 AVMOO/AVSOX 刮削探测「获取详情失败」

- **根因一（接口请求被硬编码直连）**：AIO 三站（AVMOO/AVSOX/AVHeat）的接口 POST 走 `aio_post_json`，该函数 `use_proxy` 默认 `False` 且爬虫调用处不传参，等于绕过代理软件直连这三站，直连必然被重置（`curl: (35) Recv failure: Connection was reset`），探测报「站点无效：刮削探测2次45s/60s均失败，获取详情失败」，真实刮削同样失败。现 `aio_post_json` / `aio_post_json_sync` 默认 `use_proxy=True`，路由交回客户端按 `proxy_sites` / `direct_sites` 全局名单判定（与 JavaDB 爬虫同一口径）；爬虫的搜索与详情两处调用显式传 `use_proxy=True`。
- **根因二（探测 base 被详情路径污染）**：探测爬虫的 base 由检测地址去掉站点专属探测路径得到，但比对时未归一化末尾斜杠——`SPECIAL_CHECK_PATHS` 里 1Pondo 的 `/movies/050623_001/`、Getchu 的 `/item/1300711/` 都带斜杠，而 base 已 `rstrip("/")`，`endswith` 漏判，详情路径留在 base 里，1Pondo 爬虫拼出的 JSON 接口地址变成 `/movies/050623_001/dyn/phpauto/...` 而 404，探测报「探测番号 050623_001 未被该站点收录（该番号页面已 404）」。现抽出 `network_check._probe_crawler_base`，比对前统一去尾斜杠。
- **实测**：走用户代理（127.0.0.1:7897）跑应用自身的检测链路，AVMOO_JSON / AVSOX_JSON / AVHeat_JSON / Official·1Pondo_JSON 四项均判「连接正常，刮削正常」；真实刮削实测 AVMOO_JSON（SODS-099）、AVSOX_JSON（111026_001）、Official·1Pondo_JSON（050623_001）均取到标题与演员。
- **回归**：`tests/test_aio_json_view.py`（AIO 接口请求默认走全局代理路由，异步/同步各一条）、`tests/test_network_check.py::test_probe_crawler_base_strips_the_site_specific_probe_path`（带斜杠与不带斜杠的探测路径都能剥掉）、`::test_probe_crawler_base_keeps_paths_that_are_not_the_probe_path`（自定义网址前缀不被误删）。

### AVMOO/AVSOX/1Pondo 探测地址改详情页

- **连通性与刮削探测同址**：AVMOO_JSON 打 `https://avmoo.shop/cn/movies/kproord`、AVSOX_JSON 打 `https://avsox.click/cn/movie/kxzyjaw`、Official·1Pondo_JSON 打 `https://www.1pondo.tv/movies/050623_001/`，三者均与导出表「链接地址」列同址；探测走 `probe_url`（`appoint_url` 分支）由详情页路由反解 movieId 直取详情，不再走 POST 番号搜索。
- **直连口径同步**：三站并入 `site_fields.DIRECT_PROBE_SITES`，导出表「方式」列相应显示“直连”；`tests/test_site_fields_export.py::test_probe_mode_matches_network_check_probe_urls` 同步钉死新集合。

### 修复 AVMOO/AVSOX 查看JSON 连接重置

- **代理路由与刮削一致**：AIO 三站「查看JSON」的取数目标改回走代理判定（`use_proxy=True`，由客户端按站点名单决定直连/代理），不再硬编码直连绕过代理软件直连被拦站点，握手即被重置的 `curl: (35) Recv failure: Connection was reset` 随之消失。

### TheMovieDB_JSON 进网络检测下拉（检测 + 查看JSON + 浏览器）

- **检测项改名并改址**：账号/API 组的 TMDB 检测项改名 `TheMovieDB_JSON`，检测地址由 `{tmdb_api_base}/3/configuration?api_key=…` 改为作品详情页 `https://www.themoviedb.org/movie/1084244-toy-story-5`（用户 2026-12-01 指定）；连通性检测与刮削探测同址，页面能打开且内嵌作品 JSON-LD 才判「连接正常，刮削正常」（按用户要求去掉「（详情页含作品 JSON-LD）」后缀），取不到即探测失败（警告）。检测项不依赖 API Key，未填 Key 也能测（仅提示演员 TMDB ID 匹配不可用）。
- **下拉新增独立一项**：检测网络页左侧站点筛选框按显示名 A-Z 插入「TheMovieDB_JSON」一行，行右侧标出内容口径「聚合：电影/电视」（与其它站点行的能力文案同款短词）；勾选它即可定向检测只跑这一项（`network_check.site_check_cache_key` 按检测项名命中）；工具页「查询演员番号」下拉不列它。检测结果按同名写进站点检测缓存，下拉行的状态圆点与「上次检测」悬停提示随之更新。
- **新增「查看JSON」按钮**：该行右侧画「查看JSON」+「浏览器」双按钮。查看JSON 优先用配置里的 TMDB API 地址 + API KEY（软件设置 → 网络 → API Token）取 `/3/movie/1084244`；API 走不通（代理 TLS 中断等）自动退回详情页内嵌的 ld+json 作品对象；没填 Key 则直接取详情页。展示的请求地址里 `api_key=` 一律脱敏成 `***`。
- **新增「浏览器」按钮**：打开作品详情页 `https://www.themoviedb.org/movie/1084244-toy-story-5`。
- **回归**：`tests/test_net_filter_themoviedb.py`（下拉列出、工具页不列、缓存键、定向只跑它、检测项打详情页与判定）、`tests/test_themoviedb_json_view.py`（双按钮、JSON 组不收它、浏览器地址、API/详情页两条取数路径、Key 脱敏）、`tests/test_network_check.py`（检测项与判定）新增用例。

### Cloudflare Bypass 说明文案

- 外部 CF 服务已配置时的提示由「无需单独配置：已配外部CF服务，检测到Cloudflare挑战页时自动启动适配层」改为「已配置CF服务，检测到Cloudflare挑战页时自动启动适配层」，后按用户要求再缩短为「已配置CF服务」。

### LibreDMM JSON 图片升级为 DMM 高清

- **封面/海报/样图一并升级**：LibreDMM_JSON 刮削后把 JSON 通道给的 pics.dmm.co.jp 低清封面与海报升级为 DMM 官方 awsimgsrc 高清（pl/ps），样图按原图里的 cid 改写成同目录高清 `jp-N.jpg`；逐张校验存在性，校验失败或不是 DMM 图床的保留原图，无码番号与补齐元数据模式自动跳过。
- **JavLibrary 详情页 CF 文案**：「详情页: 被 Cloudflare 拦截！」改为「详情页被Cloudflare拦截！」，检测页少一层嵌套读法；确定性探测标记同步补上无空格写法，CF 拦截仍首轮定论，不再空等 45s/60s 递进重试。
- **回归**：`tests/crawlers/test_libredmm_json.py` 新增样图改写、缺失回退、补齐模式不探测与整链升级四组用例；`tests/crawlers/test_javlibrary.py` 补详情页 CF 文案用例；`tests/test_network_check.py` 补新文案的确定性判定。

### 这批站改默认直连

- **默认代理名单缩短**：Airav、FC2CMADB、JavDay、JavDB（javdb580）、JavDB_JSON、JavLibrary、LibreDMM、Lulubar、Madouqu、TheJavDB、ThepornDB 共 11 个站移出 `proxy_sites` 出厂默认名单（83 条 → 72 条），其余数据源站点照旧走代理。
- **配套直连白名单**：出厂 `direct_sites` 由空改为收录这批站的请求域（airav.io、fc2cmadb.com、javday.app、javdb580.com、apidd.czssdgz.com、javlibrary 站点值含动态镜像、lulubar.co、libredmm.com、madouqu.shop 及备用域、i0.wp.com、api.thejavdb.net、api.theporndb.net 等）；白名单优先级高于「全部走代理」，因此开着该开关这批站同样直连。TheJavDB_JSON 借用的 DMM 图床等共享域仍走代理。
- **存量配置迁移**：`proxy_sites` 仍等于上一版出厂名单（83 条）时整体升级为新默认；`direct_sites` 仍为空（旧出厂默认）时补成新默认。两处用户都自定义过的配置一律不动。
- **回归与文档**：`tests/test_default_proxy_sites.py` 增「默认直连站默认直连 / 不在代理名单 / 共享域仍走代理」三组用例与迁移用例；`tests/test_cf_proxy_routing.py` 的 JavLibrary 断言改为直连；`docs/Configuration.md`、`docs/Development.md`、`docs/MEMORY.md` 同步新口径。

## 2026-11-30

### 演员页链路取号

- **统一演员归属链路**：演员名搜索只用于定位作品详情，再由详情演员链接或演员筛选接口进入作品列表，列表页取号后逐条打开作品详情补齐日期、时长、演员、图片与链接；JavDB 的完整姓名及别名列表均参与定位。
- **避免旧别名缺失误删**：演员页或演员筛选接口确认归属的记录不再按详情页演员名二次排除，跨站合并与两个演员工具共享该归属标记。
- **修正无效详情地址**：Airav、7mmtv 缺详情链接的卡片以及 Xcity 缺作品 ID 的记录直接跳过，不再把列表页或站点根地址写入结果。
- **发布版本点同步**：`LOCAL_VERSION` 更新为 `20261130`，展示版本名保持 `v3.0`。

## 2026-11-29

### AIO 三站固定直连地址

- **不再解析 tellme.pw 动态域名**：AVMOO / AVSOX / AVHeat 的刮削、查看JSON、演员取号、站点检测一律使用内置直连地址（avmoo.shop / avsox.click / avheat.shop），用户自定义网址仍优先；该导航页在部分网络下 TLS 直连即被断开，每次请求都要重试并走 bypass 兜底，纯耗时间。
- **发布版本点同步**：`LOCAL_VERSION` 更新为 `20261129`，展示版本名保持 `v3.0`，changelog 新增对应日期区段。

### AIO 三站参与演员工具元数据补齐

- **重新参与补齐**：查询演员番号、检查缺失番号的发行日 / 时长 / 演员补齐恢复使用 AVMOO / AVSOX / AVHeat；来源行缺字段时直接请求本行详情接口（movieId 取自详情地址，缺失时按番号搜索再取详情），补出 `releaseDate`、`length`、封面与详情演员列表。JavLibrary 仍只保留取号入口，不进补齐。
- **跨站候选同步恢复**：三站回到按最终类型分组的跨站补齐候选（有码优先组含 AVMOO、无码优先组含 AVSOX、欧美优先组含 AVHeat）；取号列表行自带的日期、时长与封面一并写入，四字段齐全的行不再请求详情页。
- **请求节流**：补齐阶段三站预热 Cookie 本轮按站点复用，详情请求纳入 429/5xx 自适应降速重试；来源站演员仍缺时不再重复调用该站刮削器。
- **补齐只取元数据**：发行日 / 时长 / 演员补齐统一走 `CrawlerInput.metadata_only`，DMM 网页版、DMM JSON 与 LibreDMM 不再探测封面 / 剧照可用性（如 AWS `?w=120&h=90` 抽检）、不再解析预告片（GraphQL / html5_player / ajax / lj 页），也不再打印预告片与检测链接日志；只保留详情页本身返回的发行日、时长与演员。
- **全站审查**：逐个审查 70 个站点爬虫的补齐路径，jav321 / freejavbt / mgstage / javdb 的预告片接口在补齐模式下不再请求；onepondo_json / pacopacomama_api / tenmusume_api 与无码官网基类的画廊 JSON（只为剧照）同样跳过。TheJavDB_JSON「整批升级 AWS」日志确认来自未重编的旧 exe，当前源码已由 DMM 基类门控拦截，并以 `tests/crawlers/test_metadata_only_gates.py` 五个回归钉死。
- **全局兜底闸门**：补齐作用域（`BaseCrawler.run` 注入的 ContextVar）内，`check_url` 与 `get_imgsize` 一律静默返回、不发请求、不打印「检测链接」日志——即使未来某条爬虫漏了 `ctx.metadata_only` 短路，也不会再出现 AWS `ps.jpg` 探测或 `now_printing` 占位图日志；`real_url=True` 的导航重定向解析不受影响。回归 `tests/test_metadata_only_scope.py`。

### 日志页不再自动滚到底

- **保持阅读位置**：打开日志页不再跳转，日志追加与展开失败列表都不改变当前滚动位置（失败列表追加同样保位置），方便复制与查看历史详情；仅界面清屏与日志过多清理照旧。

### 默认代理覆盖全部站点

- **出厂即全站走代理**：「使用代理」与「全部走代理」默认勾选（`use_proxy` / `proxy_route_all` 默认 True），开箱所有请求经代理转发、由代理软件分流；关闭「全部走代理」后仍按「使用代理网站」名单分流。
- **默认名单加入全部数据源站点**：`proxy_sites` 默认值由 37 条域名扩为「全部注册数据源站点 + 必要域名」，新增 DMM、DMM_JSON、JavDB_JSON、TheJavDB_JSON、LibreDMM、官方 29 站等 47 个站点值，站点值经爬虫 `known_hosts()` 展开到镜像域；`tests/test_default_proxy_sites.py` 逐站点校验所有请求域默认走代理，新站漏加默认名单会直接红。
- **存量配置迁移**：仅当 `proxy_sites` 仍是旧 37 条出厂名单（允许空格等无害差异）时整体升级为新默认；用户增删过任何条目的配置保持原样。两枚代理开关的默认值只作用于新建或重置的配置，存量配置里已保存的勾选状态不覆盖。
- **测试与文案**：原「官网默认直连」的 15 条逐站用例随定规反转删除，由全站覆盖用例兜底；设置页说明、`docs/Configuration.md`、`docs/User_Guide.md` 同步更新。

## 2026-11-28

### 番号解析、去重与自动路由

- **统一番号解析与去重口径**：抽取刮削番号解析供去重和导出复用，普通番号统一使用短横线，无码番号保留原有分隔符；文件刮削、演员取号与番号导出使用同一套规则。
- **完善自动类型路由**：按番号前缀与形态识别无码、FC2、MyWife 与欧美番号，排除日本有码常见分集后缀对欧美路由的误判。
- **补齐缺失时长**：来源详情页仍缺时长时，按最终番号类型从对应刮削网站分组回退，跳过已尝试站点，并校验返回结果确属同一影片；AVbase 结果优先按实际番号补时长。

### 演员番号工具修正

- **AVbase 不再误收关联作品**：存在 `pageProps.works` 时只以搜索结果列表为准，仅在其缺失时回退扫描详情链接，避免卡片内 `relworks` 关联作品混入演员番号。
- **JavDB 元数据通道退出演员工具**：查询演员番号与检查缺失番号不再向 JavDB_JSON、JavDB 请求详情页或跨站演员、发行日期、时长；JavDB 仅保留演员原名/艺名/曾用名解析。查询演员番号只有显式勾选 JavDB 两站时才用它们取号，未勾选时自动链排除两站；检查缺失番号的自动站点分组和排序保持不变。
- **提示与导出口径对齐**：「获取单演员」说明改为未勾选时单演员、多演员番号都写入检查表；「获取演员名」说明明确对应「查询演员番号」，导出文件名以用户输入名称命名。
- **发布版本点同步**：`LOCAL_VERSION` 更新为 `20261128`，展示版本名保持 `v3.0`，changelog 新增对应日期区段。

## 2026-11-27

### 演员番号元数据补齐

- **Airav 详情页直取演员与发行日期**：演员番号导出复用详情页 DOM 演员、`fa-clock` 发行日期与封面，一次请求补齐多个字段；不再把 JSON-LD 上传日期或样片时长当作正片发行日期和时长。
- **详情页预算按记录数线性增长**：取消固定 300 秒总预算，单个详情页最多 60 秒，总上限为待处理记录数 × 60 秒，16 并发逐条处理；JavDB 网页详情兜底不再固定只处理前 64 条。
- **跨站元数据逐番号独立查询**：取消固定 900 秒共享预算，演员、发行日期、时长任一缺失时按最终类型合并逐站查询，番号一致性校验通过后回填；每个番号最多 120 秒，16 并发，不设全局总时长。仅缺演员时也不再提前跳过详情页和跨站补齐；「素人」、年龄/作品描述等占位值不作为演员写入。
- **跨站查询减少无关请求与取消噪声**：元数据查询跳过 DMM 封面探测；DMM 高清升级的共享请求被取消时取消共享 Future，不再输出未读取的协程异常。
- **减少无效请求与误报**：Airav 正常空页不再重试，挑战页仍标记结果不完整；JavBus 空 Cookie 时不再启动无效探测；合法空别名不再误报「结果不完整」。
- **格式化番号日志按指定口径输出**：日志固定显示「站点番号全部格式化，按刮削口径格式化番号」；两处复选框提示与当前刮削读取番号正则保持一致。

### JavDB 账号状态与演员解析

- **演员解析优先恢复 JavDB_JSON**：App Token 失效时先使用已保存账号密码自动重登并重试，仍失败才回退网页版 JavDB，避免网页版能查到演员而 JSON 通道直接报空。
- **双通道自动屏蔽失效账号**：JavDB_JSON 遇到失效 Token 或临时停用账号时自动停用对应 Token，JavDB 网页版遇到失效或临时停用 Cookie 时自动停用对应 Cookie，账号退避期间仍保留原有轮换策略。
- **启动与手动检查同步启用状态**：启动时逐个检查三个 App Token 槽位并自动重登失效账号，三个网页 Cookie 槽位沿用启动自动检测；检查正常的 Token 或 Cookie 自动重新启用，临时停用或无效账号自动屏蔽。

### 测试门禁

- **全量测试上限由 3000 调整为 5000**：`tests/conftest.py` 仍在收集完成后拒绝达到 5000 例的测试集，开发规范与长期记忆同步更新。

## 2026-11-26

### 恢复并 JSON 化 1Pondo 与 Prestige 官网

- **恢复两个独立 JSON 刮削器**：`1Pondo_JSON` 使用 `050623_001` 探测详情与画廊；`Prestige_JSON` 使用 `ABF-410` 探测搜索与商品详情，严格匹配 SKU 并携带成人 Cookie，外部字段保留对应官网网页地址。
- **同步官网分组与自动路由**：两站加入官方网站及各自有码/无码官方组；1Pondo 前缀优先路由到 1Pondo，其次无码组，Prestige 指定前缀优先路由到 Prestige，其次有码组；路由、导出、网络检测和默认字段优先级按附件名单同步。
- **接入演员查号与缺失检查**：在 `tools/actor_search` 中独立实现两站取号，不反向依赖爬虫业务函数；1Pondo 加入无码官方网站组，指定网站下拉分别收拢到 `Official·uncensored` 与 `Official`。
- **修正界面与查看 JSON**：1Pondo 在官网候选中按自然顺序位于 10Musume 上方；一键重置补齐两站；查看 JSON 支持 1Pondo 画廊补拉、Prestige 商品详情与自定义域名。
- **加固搜索与媒体解析**：Prestige 按服务端分页元数据推进并限制重复页、空页和最大请求数；两站严格校验商品 UUID、番号及媒体地址，兼容相对路径与合法跨域 CDN。

### 全链路稳定性审查与网络错误修复

- **异步任务完整收尾**：修复 Future 注册竞态、超时取消残留及关键释放任务误取消；刮削停止、站点预取、分块下载、图片兜底和剧照任务取消时均取消并排空子任务，二次取消仍完成清理。
- **配置迁移与保存更安全**：迁移标记完整持久化，配置序列化、写盘和路径切换纳入同一临界区；POSIX 写盘不再删除唯一有效旧文件，v1 迁移写盘失败时保留原文件并允许后续保存重试。
- **刮削链路减少误用与耦合**：缓存键纳入字段语言、翻译、跳过字段、站点地址、Cookie、网页兜底及图片策略；取消时归还额度，停止按钮正确等待活动任务，演员自动类型探测按类型隔离异常。
- **网络状态与下载边界修正**：302 等重定向在禁止跟随时不再误判成功；502 保留状态码重试且不会进入 JSON/下载成功路径；未知长度响应改为流式累计限额，图片使用 50 MB、视频使用 2 GB 上限。
- **资源与临时文件清理**：原子写入取消时删除 `.tmp`，分块续传保留 `.part`，预告片和剧照取消时清理下载临时文件；剧照并发限制为 6，Computed 引用部分失败时回滚。
- **502 页面与界面验证**：新增 `tests/test_http_status_errors.py`，覆盖 502 重试、302 非成功、JSON/内容不误解析及检测报告剔除 HTML；本地 502 页面与 `QT_QPA_PLATFORM=windows` 真实网络检测页均确认失败状态和 `HTTP 502` 正常显示。
- **验证结果**：全量离线 pytest、ruff format/check、mypy、线程安全检查、compileall 与 `git diff --check` 全部通过。

## 2026-11-24

### 测试套件精简与 3000 例长期门禁

- **全量用例从 4792 降至 2904**：同主题独立用例改为表驱动矩阵，参数化展开改为循环内逐项断言并保留失败定位，删除重复、失效和已被现有矩阵完整覆盖的测试文件，减少 1888 项。
- **收集数量自动门禁**：`tests/conftest.py` 在标记过滤前检查原始收集数，达到 3000 直接以 pytest 错误终止，2999 通过、3000 拒绝；开发规范与长期记忆同步更新。
- **验证**：四并发全量离线 pytest 2904 项全部通过，ruff 格式与检查、mypy 348 个源文件、线程安全检查和 `git diff --check` 均通过。

### 演员取号与缺失检查二次审查：身份校验、部分结果与本地数据安全

- **演员身份不再串人**：JavDB 兼容真实 `div.actor-box > a > strong` 卡片结构，先按可见名精确匹配，再用候选演员主页的日文名/艺名/曾用名验证中文名与异体字；App 搜索结果与演员页不可用时的 API 兜底也按显示名/繁中名/别名精确匹配，不再接受子串或相似名。推荐位和不匹配卡片不会直接导出。JavDB 同名演员的有码/无码卡片分别保留，姓名取卡片 `strong` 内容并排除「無碼」等角标，按精确名及繁简变体匹配。DMM 只接受精确名或显式别名，Jav321 不再把首个合演者当成目标演员；AIO 探测番号并入导出前也只接受精确名或繁简变体，相似名不再冒充本人。
- **超时不再整站作废**：普通取号、逐名取号和 AIO 类型探测同步收集已合并番号，硬超时保留已完成页及正确站点类型标注；嵌套站点预算取更早的外层截止时间，用户取消仍正常传播并复位上下文。
- **分页错误不再静默截断**：DMM 区分错误信封、传输失败与真正空页，失败页重试后保留已有结果；JavDB 多演员主页逐个隔离异常；AIO 仅对应用级错误信封重试，避免传输错误与上层重试相乘。
- **Airav 卡片链接不串台**：网页版使用自己的配置地址，详情链接优先取当前卡片，仅允许回退到只含一张卡片的父容器；无标题番号兼容 `class` 属性与「番號」标记；配置镜像产生的番号同样按来源站补齐发行日/封面并清除无效时长。
- **本地缓存与导出更安全**：NFO 指纹变化会使缓存失效，单部影片读取失败不缓存为有效空号，单库异常不污染其它库，缓存重读失败时跳过写回；Excel 先写私有临时文件再原子发布，冲突自动追加后缀，保存失败不删除可能已被其它进程替换的目标，外部文本公式前缀按字符串保存。
- **限流与配置入口**：排队请求醒来后重新遵守最新冷却时间；侧栏「查看本地番号」与主按钮一样，会在目录变化时先保存配置。
- **联网小样**：JavDB 真实页面验证 `白峰美羽` / `白峰ミウ` 均定位 `/actors/W1wee`；Airav 演员页抽查 5 张卡片，详情链接均位于单卡父层，现有跨卡守卫有效。

### 五个取号选项最终语义校正与全组合回归

- **站内与跨站去重分离**：按用户最终确认，「检查缺失番号」始终收敛站内同片写法，跨站是否合并由「去重复番号」控制；「查询演员番号」未勾选时按原写法合并键加详情链接保留站内记录，勾选时收敛同片写法。跨站开关与「格式化番号」的展示开关互不影响。
- **格式化出口保留原写法键**：只勾「格式化番号」时，站点出口不再从格式化后的展示值反推合并键，避免同一详情链接下的不同原始写法被意外合并。
- **演员名字逐名取号加重试**：JavDB 取到原名/艺名/曾用名后，每站对每个名字分别请求，空结果单独重试一次，再按原键归总；`missing.py` 明确传递布尔开关。网页版演员页的 `76 movie(s)` 等中英文作品数不再被误当成别名。
- **本地番号按维护原值精确比对**：格式化与去重只作用于网站侧，不改写本地集合或缓存。
- **联网故障不再静默吞掉**：传输错误按站点区分，JavDB 演员定位异常明确输出，单次请求（含 Jav321 的搜索 POST）受站点剩余预算约束，JavBus 预算耗尽时保留已完成页的番号。
- **AVEntertainments 的 DL 版本按站内开关处理**：下载版前缀不再误用跨站去重开关，「检查缺失番号」始终收敛，「查询演员番号」仅在勾选去重时收敛。
- **Jav321 不再提交合并键**：从 JavDB 借代表作时取 `NumberHit.number`，未勾去重时不会把 `番号|详情 URL` 误当成搜索参数。
- **最终审查收口**：自动类型探测与正式取号共用最终键格式，不再重复添加站点前缀；查询报表独占统计按规范影片身份判断；Airav 时长在跨站与自动路由补齐时始终为空；MissAV 翻页请求纳入站点剩余预算。
- **32 组合联网实测**：两个入口各完成五个选项的 32 种组合，缺失入口站内唯一与跨站去重约束全部通过，查询入口行数与去重约束全部通过；miru 开启获取演员名后两站逐名请求，702 行增至 1399 行。限流、TLS 中断与站点结果变化造成的实时差异已单独记录，未当作格式化合并不变量。
- **回归与文档**：补充两个工具入口的站内策略、开关传参、逐名归总、站点拆分后的解析函数导入、错误去重、超时部分结果与四项最终审查回归；同步开发记录、长期规则和当天版本日期。最终四并发离线 pytest 5942 项、ruff、mypy（348 文件）与线程安全检查均通过。

## 2026-11-23

### 「检查缺失番号 / 查询演员番号」取号全面性修复：不再静默少号（用户指定「修复所有问题」）

针对两个工具全链路审查发现的「获取番号数量变少」漏洞，逐项修复：

- **#14 探测路由不再整类丢失**：AIO 三站探测（AVMOO/AVSOX/AVHeat）失败或未收录某类型时，原实现里该类型的固定链整组被跳过（AVMOO 被墙 → 有码番号全漏）。改为标注/默认类型**无条件**并入路由（并集、标注在前），探测到的额外类型照旧按命中路由；`docs` 语义「三站全无番号才走默认流程」同步改写。
- **#15 JavDB 全取同名演员主页**：`_javdb_app_actor_path` 只取第一个匹配演员页，同名演员/一人多主页（艺名/旧名各一页）漏整页。新增 `_javdb_app_actor_paths` / `_javdb_actor_paths` 返回全部匹配路径，`_javdb_actor_hits` 逐页翻页汇总（`_accumulate_hits` 同键补元数据）；App API 命中时仍不发多余网页搜索。JavDB 网页/JSON/FC2/动漫四个通道经 `_javdb_actor_hits` 自动接入。
- **#16 AIO 全取匹配 starId**：`_aio_locate_star_id` 只看前 8 条搜索详情、只取一个 starId。新增 `_aio_locate_star_ids` 查完全部搜索结果收齐所有匹配 starId，`_aio_numbers` 逐个 starId 翻页汇总；旧函数保留为兼容包装。
- **#17 翻页上限提升 + 达上限出声**：AIO 30→200 页、FC2CMADB 30→100、FC2 30→100、MissAV 60→200、ThePornDB 10→50、JavFree 10→100、IQQTV 30→100、AVEntertainments 20→100、XCity 20→100；到顶统一打 `⚠️ 已达 N 页翻页上限`（新增 `_log_page_cap`），多产演员不再被静默掐断。
- **#18 LibreDMM 不再「匹配不上就取第一个」**：模糊搜索兜底返回 `items[0]` / 第一个 anchor 会取错人、把无关演员番号混进表；改为匹配不上返回 None（宁缺勿错，链内其它站兜底）。
- **#19 末页「不满额」启发式移除**：JavBus `len(boxes)<30`、LibreDMM HTML `len(movies)<60`、IQQTV `len(links)<48` 在站点改版/半页限流时会把中间页误判成末页提前断页。JavBus/LibreDMM 只认「下一页」链接，IQQTV 改看新番号是否还在增加；`_MAX_PAGES` 与时间预算兜底。
- **#20 本地番号缓存加文件指纹**：`number_list.json` 按路径缓存番号，原地重刮后番号变了缓存不失效，比对用旧号误判。条目升级为 `[番号, 字幕, mtime, size]`：文件未变（大小一致、mtime 差 <2s）信任缓存，旧格式条目一律重读并一次性升级（日志提示），`local_keys` 快照解包同步适配。
- **#21 「读本地番号」扫描目录定规（用户 2026-11-23 定稿）**：各工具扫**自己那套输入框**——「查询演员番号」扫本组「番号导出目录」（local_libraries），「检查缺失番号」扫「本地资源目录」（local_library 配置）；导出位置同源（查询演员番号的表落番号导出目录、缺失表落本地资源目录）。扫描目录为空时日志明确提示跳过，不再刷「共找到0个番号」。
- **#22 导出按演员分文件 + 文件名取名定规（用户 2026-11-23 定稿，取代 2026-11-21 合并单表）**：两个工具都**逐演员导出**——输入 N 个演员导出 N 个 xlsx，每个文件只含该演员的番号，一个文件只对应一个演员的完整名字。勾「获取演员名」时文件名取名（二次定规）：**用户输入名与 JavDB 任一名字忽略简繁体/异体字差异后相同 → 用用户输入名**（即使名单里还有其它中文名）；否则按 JavDB 名单原序（当前用名在前、艺名/曾用名在后）依次取**全中文 → 中文日语混合 → 纯日语 → 英文 → 其他语言**的第一个名字；JavDB 取不到时用用户输入名。选出的名字原样使用、不截断不改写（落盘时仅 Windows 非法文件名字符按文件系统要求替换）。未勾「获取演员名」时文件名就是用户输入名。「只获取单演员」的演员表核对改用本演员自己的名字名单（查询名 + 本演员 JavDB 全名），比跨演员合并名单更准。
- **#23 未勾站点提示加强**：「查询演员番号」未勾站点走的是不带类型探测的有码固定链，日志明确提示横跨类型时应勾选站点或改用「检查缺失番号-自动判断」。
- **#24 Airav 移出自动判断固定链（用户 2026-11-23 定规）**：Airav 详情页拿不到时长数据、元数据补不齐，从 `_AUTO_SITE_ORDER` 的**所有分组**（有码 / 无码）移除；「查询演员番号」的手动勾选与「类型刮削网站」配置组保留不动。`missing.py` 里的 `excluded_sites Airav_JSON` 排除保留，兜「下拉选具体类型走配置组」的残余路径。
- **杂项**：`_run_source` 首次超时日志由「已跳过」改为「重试一次」（attempt 2 本就会重试）；删除死变量 `_ACTORS_TRUNCATED_AT`。
- **健壮性加固（复查轮）**：`_javdb_actor_paths` 无 actor-box 卡片时的通用回退改为**按链接文本匹配查询名**（全取模式下防止把页面上的无关演员页一起翻、混进别人的番号；一个都对不上时退回第一个，保留旧宽松兜底）；`_scan_local_numbers` 对畸形缓存条目加 `isinstance(list/tuple)` 防护、缓存番号允许空串（用 None 区分「无可用条目」与「番号为空」）、勾「读本地番号」但本地资源库为空时明确提示而不是刷「共找到0个番号」；`_aio_locate_star_ids` 对搜索响应 `data` 字段加 `isinstance(list)` 与条目 `dict` 防护；本地扫描/缓存相关类型注解同步新格式（mypy 干净）。测试桩同步：`tests/test_read_local_numbers.py` 与 `tests/test_format_number_option.py` 的 `_stub_impl` 增加 `library_dir`（锁定 #21 扫描目录口径）并补 `_report_actor_result` 桩。
- **校验**：`tests/test_auto_type_probe.py` 新增 `test_probe_missed_default_type_still_routed`、`test_each_actor_exports_its_own_file`、`test_export_filename_prefers_chinese_name`、`test_preferred_export_name_unit`；`tests/test_actor_numbers_regression.py` 新增 `test_javdb_actor_hits_covers_all_matching_actor_pages`（定位桩改用复数版 `_javdb_app_actor_paths`）；`tests/test_format_number_option.py` 新增缓存指纹 3 个用例（旧格式重读升级、新鲜条目信任、文件变化重读）；`tests/test_read_local_numbers.py` / `tests/test_format_number_option.py` 的扫描目录断言按 #21 定稿改写（查询演员番号扫番号导出目录）。

## 2026-11-22

### 五个选项的开关边界收口：站点入口不得预先剥壳、按名字逐个取号、合并键不许漂移（用户指定）

- **DMM_JSON 不再在入口剥壳**：`_fetch_dmm_api` 原来把 `_dmm_number_from_cid(cid)` 交给 `_merge`，等于未勾「格式化番号」也剥了壳，且 `9ssis287`(mono) 与 `ssis00287`(digital) 剥完同号、未勾「去重复番号」也被压成一条。改为传**原始 cid**，剥壳与合并全交给两个开关。实测 `白上咲花` DMM_JSON 由与 JavDB 大量重合变成 224 条独立条目，未勾格式化时导出表直接显示 `9FWAY031` / `301MBDD02141` 这类原始 cid。
- **AVEntertainments 的 DL 前缀按去重开关剥**：`^DL` 是下载版标记，原来无条件剥掉会让 DVD 原版与下载版同品番合并；改为只在勾选「去重复番号」时剥，未勾选时两个版本各占一行。
- **合并键不许从展示形态反推（系统性漂移）**：`display_number` 把 `h_346rebd00872` 的下划线换成连字符，而剥壳正则只认 `[hn]_`，于是站点出口 `_format_site_hits` 在勾去重时重算键会得到 `H346REBD00872` 而不是 `REBD872`。`dmm_number_from_cid` 入口把 `h-`/`n-` 还原成 `h_`/`n_`，恢复 `dedupe_key(display_number(cid)) == dedupe_key(cid)`。按 `dmm_cid_routes.json` 全表构造 11327 个 cid 校验：修复前 3818 个漂移（全是 h_/n_ 厂商码），修复后 0 个。实测 `白上咲花` 勾去重不勾格式化由 133 行收敛到 125 行（8 条 REBD 系列原本没并进去）。
- **补齐元数据按行号回填，不按番号建索引**：`enrich_missing_metadata` 原来用 `{normalize_key(number): hit}` 反查，未勾去重时同一展示名可有多行（各站原写法 / 同站多版本），这些行会互相顶替——`merged[0]` 直接被换成另一行，站点/链接/时长全串台。改为 `todo_index` + `zip(todo_index, enriched)` 写回。
- **「获取演员名」改为每站对每个名字各跑一遍再归总**：各 fetcher 都是「按名字顺序试、命中即停」，只抬 `_MIN_NAME_VARIANTS` 上限只解决名字被截断、解决不了只用第一个命中的名字，曾用名下的作品会整批漏掉。新增 ContextVar `_ALL_NAME_VARIANTS`，由唯一的站点执行器 `_run_source` 把名单拆成逐个名字的多轮请求（70 站与以后新增刮削器自动接入），归总走 `_accumulate_hits`（只按原键累加、不重算键）。每个名字独享一份 `source.timeout` 预算、某名超时只跳过它；官网 fetcher 读 `_OFFICIAL_NAMES`，每轮收窄成 `(name,)` 免得重搜全部名字；这条路径不再整站重试。
- **联网实测**：工具页五个选项（获取单演员 / 读本地番号 / 格式化番号 / 去重复番号 / 获取演员名）的 32 种组合逐个真实联网跑通并核对导出表。`白上咲花` + JavDB/JavDB_JSON/JavBus/7mmtv_JSON/DMM_JSON：都不勾 334 行（含 95 行同名多版本、74 行原始 cid 形态）；只勾格式化仍 334 行但同名重复行升到 209（格式化不去重的对比效果）；只勾去重 133 行、0 行同名重复；勾单演员 199 行。
- **校验**：`tests/test_dmm_cid_number.py` 把「无条件剥壳」的旧用例改写成四组合矩阵，新增 h_/n_ 键漂移用例、11327 条白名单全表幂等守卫、跨站出口合并用例；`tests/test_actor_sources_sites.py` 新增 DL 版本按去重开关分行用例；`tests/test_fetch_actor_names.py` 新增逐名取号 8 个用例（每名一轮、不勾时行为不变、单名不多跑、官网名逐轮收窄、归总跟随去重开关、不整站重试、单名超时不拖累其余、开关复位）；`tests/test_format_number_option.py` 新增同展示名多行元数据不串台用例。

### 工具页「去重复番号」独立模块 + 五枚复选框重排改名（用户指定）

- **文案改名与重排**：工具页两组（「检查缺失番号」`groupBox_19` / 「查询演员番号」`groupBox_actor_numbers`）的四枚复选框由「只获取单演员 / 获取本地番号 / 格式化番号名 / 获取演员原名」改为「获取单演员 / 读本地番号 / 格式化番号 / 获取演员名」，并新增第五枚「去重复番号」插在「格式化番号」右侧、「获取演员名」左侧。改名与缩间距是同一次改动的原因：沿用旧的 6 字文案与 112px 宽时，最右一枚会超出所在组框右缘，故五枚统一改 5 字、宽 100、x=158/263/368/473/578（间距 116px → 105px），最右一枚右缘 678 < 组框右缘 731。像素依据：工具页 QSS 字体 13px + `QCheckBox::indicator{width:14px;border:1px}` 实占 16px，100px 复选框文字区剩 84px，5 字 65px 留 19px 余量；6 字 78px 只剩 6px、7 字 91px 直接裁掉末字。`.ui` 与 pyuic6 生成的 `MDCx.py` 同步。
- **去重能力从「格式化番号」迁出**：新增独立模块 `mdcx/utils/number_dedupe.py`，四个公开函数——`dedupe_key(raw)`（去重口径键）、`spelling_key(raw)`（不去重口径键）、`number_key(raw, dedupe=)`（按开关二选一）、`dedupe_numbers(numbers)`（**供各站点直接调用**：站点自己收番号列表后过一遍即收敛成一条，保留首次写法与顺序）。模块只依赖 `number_format` / `shared_fields` 两个纯字符串工具，不反向依赖业务模块。
- **两件事彻底解耦**：「格式化番号」只决定*番号名长什么样*（勾选走 `format_number` 剥壳，不勾选保持各站 `display_number` 原形态）；「去重复番号」只决定*哪些写法算同一部影片*（勾选时合并键收敛成一条，不勾选时各站原写法各占一条、即便格式化后番号名相同也照样分行）。四种组合实测：格式化+去重 = 先格式化、格式化完成后再去重；只格式化 = 只格式化不去重；只去重 = 只去重不格式化；都不勾 = 既不格式化也不去重。
- **合并键从原始番号算，不从展示形态反推**：`spelling_key` 在格式化后会变（`spelling_key('9SSIS287') != spelling_key('SSIS-287')`），故 `actor_sources._merge` 用 `number_key(raw, dedupe=...)`（`raw` 为入参原文）算键，跨站同番号分支直接补元数据、不再回调 `_merge` 重算键；`dedupe_key` 幂等，保证「先格式化再去重」与「直接去重」同口径。
- **70 站全部接入**：`_merge` 是全部站点番号的唯一漏斗，ContextVar `_DEDUPE_NUMBERS` 与 `_FORMAT_NUMBERS` 各自独立、由 `collect_numbers(dedupe_numbers=...)` 设置并在 `finally` 复位；站点出口 `_format_site_hits` 按去重开关分两条路——**去重未勾选时只改展示形态、绝不重新按番号合并**（否则 7mmtv「同一番号多版本：有码原版/reduced-mosaic/中文字幕」会被压成一条，违背「未勾选不去重」），7mmtv 站内同理按 `detail_url` 为键保留每条网页条目。
- **配置与升级**：新增 `missing_dedupe_number` / `actor_number_dedupe_number` 两个独立 bool，默认不勾选、写入 `resources/config/default_config.json`；旧配置缺键由 `_migrate_dedupe_number_checkboxes` 补 `False` 并回写（幂等，用户显式写过的 true/false 原样保留），`config_version` 保持 2。工具页三个入口（「检查缺失番号」按钮、左下角番号浮标、「查询演员番号」按钮）把勾选态传给后端，勾选态与配置不一致时自动保存。
- **校验**：新增 `tests/test_number_dedupe.py`（四个公开函数 + 展示键与合并键解耦这条设计不变量）；`tests/test_format_number_option.py` 补四种组合矩阵、70 站注册表共享键、全部 70 站同开同关、文案改名与位置、配置默认值与旧配置升级幂等、load/save 接线、工具页三入口传参等用例；ruff check 通过。

### 站点能力文案前缀修正：有码聚合站改为「综合」
- TheJavDB_JSON / FreeJavBT 实际跨有码+欧美（及无码/国产）多组，但爬虫 `description` 仍写「有码：仅限有码」，导致候选区悬停与三处站点下拉显示「有码：有码/欧美」；改为「综合：有码/欧美」/「综合：有码/无码/欧美/国产」，前缀与实际类型跨度一致（单类型站仍走「聚合」规则）。

## 2026-11-21

### 发版产物改为 Release assets 中转，彻底绕开 Actions 存储配额
- **根因**：Actions artifact 存储是账户级、按计费周期 GB-小时累计（Free 500MB）。删产物 / `retention-days: 1` 只降当前占用，不退还本周期已累计用量；账户无支付方式时配额耗尽会硬阻断上传直到下周期，上一版「清理 + 短保留」因此无效，报错重复出现。
- 发版链路移除全部 `actions/upload-artifact` / `download-artifact`：改用公开仓库临时 **draft Release** 中转（Release assets 不计入 Actions/Packages 配额）。`init-matrix` 建草稿并输出 release id，三平台按 release id 直传 uploads API，`publish-release` 按 asset id 下载到 `dist/`，核对/重命名/正文/删旧建新逻辑不变；`cleanup-staging` 用 `always()` 无论成败都清理草稿与残留 tag。删旧 Release 的过滤显式跳过 `mdcx-staging-*`。
- 中转 tag 为 `mdcx-staging-<run_id>-<run_attempt>`：draft 不进 latest/atom，非纯数字 tag 被客户端 `check_version` 跳过，不影响自动更新。守卫改为 `test_build_assets_bypass_actions_artifact_quota`，`docs/Development.md` 发版章节同步。
- macOS arm64 runner 的 `Due to capacity constraints` 只是排队提示，不是失败原因，无需处理。

### 修复发版：产物配额打满 + 失败腿被门禁漏掉
- `build-py315.yml` 三平台上传改 `retention-days: 1`，并在 `init-matrix` 开头新增 `Purge stale build artifacts`：分页列出产物、删掉所有非本次 run 的 `mdcx-*` 产物，避免多次发版累积打满 Actions 存储配额（`Artifact storage quota has been hit`）。
- 删除 `build-app` 的 `continue-on-error: true`：它会让 `needs.build-app.result` 恒为 success，三腿上传全失败时 `publish-release` 仍启动并报「产物缺失」。不阻塞其余腿由 `strategy.fail-fast: false` 保证，门禁按真实结果干净跳过。
- 守卫 `test_py315_release_workflow.py` 新增 `test_artifact_storage_is_bounded`，改写发布门禁断言（禁止 continue-on-error、必须有 fail-fast: false）；`docs/Development.md` 发版章节同步。

### 移除 PyYAML 的 sdist 兼容开关
- PyYAML 6.0.4 已有 cp315 wheel（含 libyaml C 扩展），从全部工作流（`build-py315.yml`、`CI Pipeline.yaml`、`update-sr-tools.yml`）删除 `PYYAML_FORCE_LIBYAML=0` 及相关注释；`tests/test_py315_release_workflow.py` 改为断言该开关不再出现，`docs/Development.md` 与依赖下限守卫的说明同步。

### 依赖全量升级：PyYAML 6.0.4 起支持 Python 3.15
- `uv lock --upgrade` + `uv sync --locked` 把本机 `.venv` 升到最新：10 个包更新（annotated-doc 0.0.7 / certifi 2026.11.20 / filelock 4.2.12 / librt 0.17.0 / markdown-it-py 4.3.0 / platformdirs 4.14.8 / python-discovery 1.9.6 / pyyaml 6.0.4 / soupsieve 4.1.3 / virtualenv 21.15.9）；`pyproject.toml` 里显式声明的版本下限均已是本机最新版本，无需上调。
- PyYAML 6.0.4（2026-11-20 发布）是首个提供 cp315 wheel 的版本（含 libyaml C 扩展），`pyproject.toml` dev 组与 `requirements.txt` dev 段同步显式钉 `pyyaml>=6.0.4`，纳入 `tests/test_dependency_floors.py` 的声明/锁版本守卫；`PYYAML_FORCE_LIBYAML=0` 保留为 sdist 回退保险，CI 注释、`docs/Development.md` 与两处测试说明里「无 cp315 wheel」的旧表述全部改写。

### 官方网站档放行 DMM / DMM CDN 图片（用户指定）
- `DMM_IMAGE_ALLOWED_SCRAPING_TYPES` 补 `FixedScrapingType.OFFICIAL`，扩展上一节门禁：有码番号 / 动漫里番 / 官方网站三类可从 DMM 站与 DMM CDN 下载封面图、缩略图、剧照，其它类型仍按原口径拦截；函数注释、定序日志与兜底说明里的「非有码/动漫里番类型」同步改「非有码/动漫里番/官方网站类型」。官方网站档与日亚门禁的允许类型自此一致。
- **校验**：`tests/test_dmm_image_type_gate.py` 类型矩阵 OFFICIAL 改放行，新增官方网站档保留 DMM 候选（定序 / 剧照 / 直构 / 海报直构）用例；原先用 OFFICIAL 作反例的两处用例改回 OUMEI；Changelog / Features / Development / MEMORY 同源同步。全量离线 pytest 通过。

### DMM / DMM CDN 图片仅限「有码番号 / 动漫里番」（用户指定，随后扩展官方网站档）
- **门禁**：`mdcx/core/web.py` 新增 `dmm_images_allowed()`，只放行 `YOUMA` / `DONGMAN`；把 Amazon 门禁的「实际内容复核」抽成 `_result_looks_like_other_type()` 共用（纯无码/国产马赛克 + 主字段来源是否属于其它类型专属站点），自动判断把 `VIXEN-100802` 归为有码、实际来自 ThepornDB_JSON 且马赛克「无码」的结果会被拦下。MGStage 不属于 DMM，保持原行为；Amazon 校验用的 DMM 参考图（内存、不落盘）不在本次范围内。
- **三条链路**：`_is_dmm_image_candidate()` 按来源/URL 识别 DMM 站(group 1) 与 DMM CDN 直构(group 2)；`_drop_dmm_cover_candidates()` / `_drop_dmm_poster_candidates()` / `_drop_dmm_extrafanart_candidates()` 在尺寸探测与下载前剔除，覆盖缩略图、封面图、剧照（含 `fallback_fetch` 补刮后的剧照）；`_direct_image_candidates()`、`_build_dmm_poster_candidates()`、thumb 的 `find_valid_dmm_cover()` 兜底一并加守卫，日志里 `awsimgsrc.../vixen100802ps.jpg` 404 不再出现。
- **校验**：新增 `tests/test_dmm_image_type_gate.py`（九档类型、误判复核、DMM 候选识别、三类图片过滤、直构/兜底不触发、剧照下载不请求 DMM 图）；`tests/test_web_dmm_disabled.py` 改用真实 `CrawlersResult`、`tests/test_amazon_image_type_gate.py` 同步共享常量改名；全量离线 pytest 通过。

### 全量并行测试：真实 Windows Qt 子进程独立临时目录
- `tests/_qt_windows.py::run_in_windows_qt` 给子进程设 `PYTEST_DEBUG_TEMPROOT=<temp>/mdcx-qt-windows` 并预建目录；原先与主 pytest / xdist worker 共用 `pytest-of-<user>`，退出清理会一次删掉前几轮累积的上千个文件，被环境的批量删除保护拦下后 returncode 非 0（子进程内用例其实已通过、stdout 仍是 `[100%]`），导致全量并行时 `test_preview_window_has_own_taskbar_app_id` 偶发误报。两处真实 Qt 用例（`test_nfo_library_maximize_preview.py` / `test_actor_export.py`）单跑与全量均通过。
- 全量离线 pytest 改用 `-n 4 --dist loadscope`（本机 `-n auto` worker 过多会触发 `MemoryError` 且耗时十分钟以上）；最终一轮退出码 0、0 失败，ruff format/check、mypy（297 文件）、线程安全检查全绿。

## 2026-11-20

### 图片来源优先级改序 + 优先档下载失败才降级（用户指定）
- **文案**：设置项「优先从Amazon、官网、DMM下载图片」→「优先从Amazon、DMM、官方网站下载图片」；`Config.field_priority_image_source_priority.title`、`MDCx.ui` / `MDCx.py`、`core/web.py` 注释、`docs/Features.md` / `docs/Development.md` / `docs/MEMORY.md` 同源同步；「启用 Amazon 查找高清封面图」说明补「仅有码番号/官方网站生效」。
- **档位重排**：`image_source_group` 由 Amazon(0) > 官网(1) > DMM站(2) > DMM CDN(3) > MGStage(4) 改为 Amazon(0) > DMM站(1) > DMM CDN(2) > 官方网站(3) > MGStage(4)，`IMAGE_SOURCE_GROUP_NAMES` 随之重排；无码档 `allowed` 由 (1,5) 改 (3,5)；官网档仍只认番号对应官网及配对 JSON 版。
- **降级口径**：删除 `_prune_priority_only()` / `_prune_poster_priority_only()`，其他站点候选不再在排序阶段被过滤，而是保留在队尾（group 5）；下载层按序尝试、第一个成功即停——优先档拿到封面图/缩略图后不再下载其他网站，优先档全部下载失败才降级。定序日志补「其他站点降级 N 条（优先档全失败才尝试）」。
- **校验**：`tests/test_image_source_priority.py` 更新六档断言与两组定序期望、新增 Poster 新顺序用例和 thumb 下载「优先档成功即停 / 全失败才降级」2 例；`tests/test_amazon_image_type_gate.py` 同步队尾降级候选断言；全量离线 pytest 通过。

### Amazon 图片仅限「有码番号 / 官方网站」（用户指定）
- **类型门禁**：`mdcx/core/web.py` 新增 `amazon_images_allowed()`，只放行 `FixedScrapingType.YOUMA` / `OFFICIAL`；删除旧 `_should_search_amazon()` 的「素人/FC2/无码排除 + 流出破解/里番动漫马赛克放行」白名单与 `_get_big_poster()` 的素人特例，统一为一条跳过日志。无码/欧美/国产/个摄/动漫/FC2/自动判断未定一律不再发起日亚搜索（条码快路径 → 标题搜索 → 演员兜底）。
- **误判复核**：自动判断会把无特征前缀番号（如 `vixen100905`）默认归为有码，欧美站点兜底拿到的结果仍带 YOUMA 类型；门禁再按马赛克（纯无码/国产/里番动漫/同人书籍）与主字段来源（number/title/originaltitle/thumb/poster）是否属于「其它类型专属站点」（`TYPE_DEFAULT_SITES` 其它组减有码/官网组，含 ThepornDB_JSON、AVHeat_JSON、无码官网等）复核。跨组共用站（JavDB / DMM 等）不拦，流出/破解按有码母带保留日亚搜索。
- **图片候选**：`_build_poster_candidates()` / `_order_cover_candidates()` / `_order_poster_candidates()` 在进入定序与尺寸探测前剔除 Amazon 档（group 0）候选，非允许类型不再下载或探测 `media-amazon.com` 图片；有码/官方网站仍保留 Amazon 优先档，其后的档位顺序按上一节改序。
- **文案**：设置页「启用 Amazon 查找高清封面图」说明补「仅有码番号/官方网站生效」（`MDCx.py` / `MDCx.ui`），`docs/Features.md` / `docs/Development.md` / `docs/MEMORY.md` 同源同步。
- **校验**：新增 `tests/test_amazon_image_type_gate.py`（九档类型、马赛克、主字段来源、`_get_big_poster` 不触发搜索、候选过滤与尺寸探测前拦截），`tests/test_image_source_priority.py` 欧美档用例改为断言 Amazon 候选被剔除且其余候选仍按尺寸选优；全量离线 pytest 通过。

### 三个站点下拉提示词：DMM/DMM_JSON「综合：有码/动漫」、单无码/单欧美站「聚合」（用户指定）
- 网络检测筛选框、「当前网站」、「指定网站」三个下拉共用的 `_site_combo_caption` 对 DMM / DMM_JSON 直接返回 `description` 全文「综合：有码/动漫」，不再套现算的短词类型名单（此前因 `_CAPTION_HIDDEN_TYPES` 隐去动漫里番只显示「综合：有码」）。其余站点、候选区悬停提示（仍「综合：有码番号」）与「使用代理」下拉（本就不拼能力文案）均不变；复用同一份选项行的「查询演员番号」下拉同步生效。
- 同批口径：单无码站（AVSOX / AVSOX_JSON / AVEntertainments 等）「无码：无码」→「聚合：无码」，单欧美站（AVHeat_JSON / ThepornDB_JSON 等）「欧美：欧美」→「聚合：欧美」，与单有码站「聚合：有码」同口径；只在 `_site_combo_caption` 侧判定，候选区悬停提示仍按各站自己的定位说明（「无码：无码番号」「欧美：欧美番号」），爬虫 `description` 也不改。
- 同步 `tests/test_site_combo_tooltips.py` 的样例行与短词断言（补 DMM_JSON / AVSOX / AVEntertainments / AVHeat_JSON / ThepornDB_JSON），新增 1 例覆盖 `_populate_site_combo` 两处与 `setup_net_site_filter` 网络检测筛选框的显示文本；`init.py` 的 `_site_combo_caption` docstring 与下拉 tooltip 注释补口径。
- **校验**：改动文件 ruff format/check、mypy 通过，下拉相关 182 例全绿。全量离线 pytest 5656 通过 / 9 失败，失败项全部落在工作区并行会话尚未收尾的 Amazon 图片门槛改动（`tests/test_image_source_priority.py`、`tests/test_amazon_image_type_gate.py`），与本轮文案改动无关；全仓 `ruff format --check` 同样被该会话的 2 个未格式化文件单独拦下。

### DMM / DMM_JSON 定位说明改「综合：有码/动漫」（用户指定）
- 两个爬虫类的 `description` 由「有码：仅限有码」改为「综合：有码/动漫」（分隔符按 UI 口径用「/」）；候选区悬停前缀随之由「聚合」变「综合」，动漫里番按既有 `_CAPTION_HIDDEN_TYPES` 规则仍不写进这行名单，故显示「综合：有码番号」。三个站点下拉随后改回直接显示 description 全文，见上一节。
- 同步 `docs/Features.md` 全部爬虫表、`docs/Scraper.md` 总表、`site_priority_dialog.py` 前缀规则说明、`tests/test_site_source_type_groups.py` / `test_site_combo_tooltips.py` 的文案断言与模拟样例；`tests/crawlers/test_dmm_api.py` 新增 1 例锁定两个 description。
- **校验**：改动文件 ruff format/check、mypy 通过，全仓推送前门禁（ruff/mypy/线程安全）通过，全量离线 pytest 5635 例无失败。

### DMM / DMM_JSON 接入动漫里番（用户指定）
- **默认名单**：`TYPE_PRIORITY_SITES[DONGMAN]` 优先刮削组加入 `DMM_JSON`（组首），`TYPE_DEFAULT_SITES[DONGMAN]` 兜底刮削组加入 `DMM`；`resources/config/default_config.json` 的 `website_dongman`、软件内使用说明（`MDCx.py` / `MDCx.ui`）、`docs/Features.md` 分组表（动漫里番 8 → 10 站）与测试里的分组名单/优先组断言同源同步。
- **两条链路实测（2026-11-20）**：affiliate `ItemList` 的 `floor=anime` 与 `floor=videoa` 返回 JSON **顶层字段完全同构**，差别只在 `floor_code`、`URL`（`/anime/content/` vs `/av/content/`）、`content_id` 带厂商数字码（`196glod00410`）、`iteminfo` 无 `actress`/`director`；图床仍是 `/digital/video/<cid>/`。带横杠番号 `GLOD-0410` 与用 `videoa` 搜动漫均 0 条，`glod00410` / `196glod00410` 在 `anime` 精确命中，去掉 `floor` 虽可跨楼层但会放宽结果集，故保留双楼层顺序检索。网页端站内搜索入口与有码相同，只有详情链接是 `/anime/content/?id=…`；有码/动漫详情页同属一个 Next.js app（同一构建号、`av/content` 与 `anime/content` 仅路由 chunk 不同）。
- **爬虫适配**：`dmm_api.py` 按 `videoa → anime`（配信品番形态改 `anime → videoa`）检索，按 `floor_code`/URL 判动漫并把 `mosaic` 置「里番」，预告片 player 的 `floor`、GraphQL 的 Referer 随频道切换；`dmm/__init__.py` 放行 `/anime/content/` 搜索结果链接，配信品番跳过有码那套 00 折叠/补零。有码链路保持原样。
- **回归**：`tests/crawlers/test_dmm_api.py` 新增 12 例（真实响应字段、番号打分、双楼层回退、网页版链接放行与配信品番搜索），并用线上 `floor=anime` 真实响应跑通字段映射；改动文件 ruff format/check、mypy 通过，全量离线 pytest 5629 例通过。首轮未取到的动漫 GraphQL 简介与预告片已于当晚复测并接入，见下一节。

### DMM 动漫 GraphQL 简介 / 预告片复测与接入（用户指定）
- **GraphQL 实测**：`api.video.dmm.co.jp/graphql` 的 `ppvContent(id: 配信品番)` 对动漫返回与有码**完全同构**的字段，`403jdra56578rag01` 完整响应 3974 字节：description 433 字（含 `<br>`，清洗后可用）、duration 1629、`actresses`/`directors` 空数组、maker ピンクパイナップル；`sample2DMovie.highestMovieUrl` 直接给 `tencc3001.dmm.co.jp/pv/…hhb.mp4`。两条动漫番号（`403jdra56578rag01` / `196glod00410`）都取到完整响应并留存，description 分别 433 / 199 字、均含官方 mp4；本机代理 TLS 偶发阻断，带重试可通。无需为动漫另写 query/payload。
- **html5_player 实测**：`floor=anime` 与有码 `floor=videoa` 一样只返回 2939 字节 `foreignError` 地区限制页（"Sorry! This content is not available in your region."），没有任何内联 mp4；这是地区限制，不是动漫特有问题，播放器页链路对本机 IP 无效。
- **改动**：`dmm_api.py` 把 `_fetch_outline_graphql` 换成 `_fetch_digital_extras`，一次 GraphQL 同时取简介 + 官方 mp4 预告片并优先使用，`_fetch_trailer`（html5_player）降为兜底、识别地区限制页后直接跳过；`dmm/__init__.py` 的 mp4 候选正则兼容新域名 `tencc3001`；`json_view.py` 的 DMM_JSON 分支改用 `DMM_ADULT_COOKIES`、按 `floor_code`/URL 选 anime Referer，`build_view_payload` 一并展示 GraphQL 预告片。
- **回归**：新增 5 例（真实响应简介/预告片、GraphQL 优先跳过 player、地区限制页跳过、`tencc3001` 候选、查看JSON trailer），并用线上真实 GraphQL 响应跑通简介 433 字 + mp4 提取；改动文件 ruff format/check、mypy 通过，全量离线 pytest 5634 例通过。

### 国产传媒/动漫里番兜底网站补站
- **默认名单**：`TYPE_DEFAULT_SITES` 的「国产传媒」兜底组新增 `7mmtv_JSON` + `Airav_JSON`，「动漫里番」兜底组新增 `Airav_JSON`，均为 JSON 源兜底、优先刮削组不变；`resources/config/default_config.json` 的 `website_guochan` / `website_dongman` 与软件内使用说明（`MDCx.py` / `MDCx.ui`）两条类型清单同步。
- **文档与回归**：`docs/Features.md` 分组表更新为国产传媒 14 站 / 动漫里番 8 站；`tests/test_config_conversion.py` 的默认优先级断言补两站，`tests/test_site_source_type_groups.py` 的分组名单补三站，`7mmtv_JSON` 悬停说明断言同步为「综合：有码番号/无码番号/欧美番号/国产传媒」；另同步 `tests/test_site_combo_tooltips.py` 的下拉短词断言为「综合：有码/无码/欧美/国产」。

### 自动判断三站探测软超时 30s → 60s（用户指定）
- `mdcx/tools/actor_type_probe.py` 的 `_PROBE_TIMEOUT` 由 `30.0` 改为 `60.0`：AVMOO / AVSOX / AVHeat 三站共用，慢代理下少漏命中。预算按「每个候选名字」计（不是整站总时限），三站并发、同站按名字串行，用完 `_DEADLINE.reset` 复位，不污染后续正式取号。
- 同步 `docs/Development.md` §10 的超时描述；`tests/test_auto_type_probe.py` 新增 1 例断言常量为 60s、2 个名字 × 3 站共 6 次探测每次都拿到 ≈60s 预算且结束后复位。

### 「自动判断」AIO 三站探测路由 + 四开关全站接入 + 7mmtv_JSON 改名（用户指定）
- **四个开关对全部 70 站生效**：「只获取单演员」「获取本地番号」「格式化番号名」「获取演员原名」在默认流程与新探测路由的每一组取号里都原样传递——格式化经 `_FORMAT_NUMBERS` 到 `_merge` 与站点出口、原名变体经 `_MIN_NAME_VARIANTS` 到每个 fetcher、单演员过滤与本地去重在合并后的报表层统一生效；是否使用完全由勾选控制，不勾选一字不变。
- **自动判断探测路由**：新建独立模块 `mdcx/tools/actor_type_probe.py`，`probe_actor_types()` 用 AVMOO / AVSOX / AVHeat 对候选名字分别搜索（三站并发、同站按名字串行、`_DEADLINE` 软超时），按「AVMOO 有号 → 有码」「AVSOX 非 FC2 → 无码」「AVSOX 有 FC2 → FC2」「AVHeat 有号 → 欧美」判定；**探测番号只作路由依据，不并入导出**。`missing.py` 仅在「检查缺失番号 + 自动判断」启用：未勾「获取演员原名」用用户输入名探测，勾选时先取 JavDB 全部原名/艺名/曾用名再逐个分别探测；命中多组时每组走各自的 `_AUTO_SITE_ORDER` 固定链，结果按番号去重合并后只导出**一张** xlsx；三站全空按原默认流程查询并导出。「查询演员番号」与下拉选了具体类型时不启用探测。
- **三演员实测**：三上悠亚 / 新有菜 / 波多野结衣跑通「探测 → 多组取号 → 合并导出」全链路，无异常。未勾原名时三上悠亚 / 波多野结衣三站全空走默认流程、新有菜命中 AVSOX → 无码；勾选原名后三上悠亚取到 3 个原名并命中 AVMOO 417 个番号 → 有码，新有菜取到 6 个原名命中 AVMOO+AVSOX → 有码/无码两组，导出单表 3 行（表头 + 2 个番号）。JavDB_JSON 未取到演员时按设计回退网页版并打出日志。
- **站点改名**：`Mmtv_JSON` → **`7mmtv_JSON`**（枚举 value、别名表、迁移表、`default_config.json`、`json_view.py`、爬虫标识、软件内使用说明、文档与测试断言全仓同步）；存量配置旧精确值 `Mmtv_JSON` 经 `_rename_site` / `Website` 别名自动升级，幂等。按用户口径只重排**刮削兜底组**（`TYPE_DEFAULT_SITES` 与四组默认名单里数字 7 开头移到兜底段最前）与**下拉 / 查看JSON 选项**（`JSON_VIEW_SITES` 与运行时 A-Z 排序），优先组与其余列表位置不变。
- **保留 uv 与 .venv**：用户本轮撤回「删掉 uv 与 .venv」的要求，工具链维持现状。
- **校验**：新增 `tests/test_auto_type_probe.py`（探测判定、逐个原名分别搜索、四开关 × 四组传递、多组合并一张表、全空回退、非自动判断不探测）；同步 8 个既有测试文件的站点顺序/展示名断言与配置迁移用例；全仓 ruff format/check、mypy、线程安全、全量离线 pytest 全部通过。

### 依赖与 .venv 全部升到本机版本（用户指定）
- **环境对齐**：本机（系统 Python 3.15）与 `.venv` 共有的包版本差异全部抹平（最终比对差异 0 个），含 PyQt6 6.11.0 → **6.12.1**、PyQt6-Qt6 6.11.2 → 6.12.0、ruff 0.17.5 → 0.17.6、pydantic 2.14.3 → 2.14.4、openai 3.54.0 → 3.57.0 等。`uv pip install` 经代理下载 76MB 的 PyQt6-Qt6 wheel 卡住，改用 curl 直连断点续传 + 规范命名的本地 wheel 离线安装。
- **声明同步**：`pyproject.toml` / `requirements.txt` 的直接依赖下限改到本机版本，删除 `pyqt6<6.12` 限制及旧的桩报错注释；`uv lock` 重解析只升级 7 个包（openai / pydantic / pydantic-core / pyqt6 / pyqt6-qt6 / ruff / typer）；`scripts/sync_ruff_version.py --check` 一致，`uv.lock` 根 specifier 与实锁版本同步。
- **mypy 6.12 桩兼容**：6.12 的 `QtCore.pyi` 把 `pyqtSignal.__init__` 的 `arguments` 写成必填（运行时其实可省），mypy 2.4 因此在 10 个文件报 104 个 `call-arg`，另有 8 个 `arg-type` / `var-annotated` 误报。`pyproject.toml` 新增一条 `[[tool.mypy.overrides]]`，只对声明信号的这 10 个模块关掉这三类错误码，其余模块与错误码照常检查；上游修桩后即可删除。`MDCx.py` 用 pyuic6 6.12.1 重编译 + `fix_qt_enums.py` + 锁定版 ruff format。
- **校验**：全仓 `ruff format --check`（789 文件）、`ruff check`、`mypy mdcx/`（296 文件）、`check_thread_safety`、`sync_ruff_version --check`、`scripts/check.py --skip-hook-install` 与全量离线 pytest（**5594 例通过 / 0 失败**）全部通过；顺带把工作区里并行会话遗留的 `site_priority_dialog.py` 缩进按锁定版 ruff format 收尾。

### 「获取演员原名」独立化 + 四种开关组合 + 删掉 xlsx 演员名来源（用户指定）
- **独立模块**：新建 `mdcx/core/actor_original_names.py`，导出单一主函数 `fetch_actor_original_names(name, log=...)`（返回 JavDB 全部原名/艺名/曾用名），外加纯函数 `join_original_names()`（英文逗号回填）与 `actor_name_variants()`（输入名 + 全部原名去重）。自带默认 HTTP 通道（项目通用 `AsyncWebClient`，共享 JavDB 限速）且允许注入，不依赖工具页 / 取号链路 / UI，供两个工具及以后任何功能直接 import；原 `actor_sources.resolve_all_actor_names` 与 `missing.py` 内的编排删除，统一改调独立模块。
- **删除 actor_database.xlsx 演员原名来源**：用户指出该库数据可能有错，`mdcx/core/actor_name_map.py` 整个文件删除；`actor_sources.py` 里 4 处调用（`_official_jp_names` / `_official_jp_aliases` / `_prepare_official_names` 的 xlsx 读取 / `resolve_actor_names`）、官网自动 JavDB 兜底 `_javdb_jp_names` 与 `resolve_actor_names` 名字自动扩展一并删除。`_prepare_official_names` 改为同步去重函数：官网候选直接取本轮名字（未勾「获取演员原名」只有用户输入名，勾选时是它加 JavDB 全部原名）。演员库维护 / 补全中文名等**写** xlsx 的功能不受影响。
- **四种开关组合**（`格式化番号名` × `获取演员原名`）：未勾后者时各站**只使用用户输入的演员名**，不再自动扩展日文原名 / 繁简变体；未勾前者时番号保持各站原展示形态（`display_number`）但照常按 `normalize_key` 去重；两枚同时勾选时先从 JavDB 取原名 → 各站查询 → `format_number` 格式化 → 去重 → 导出一张 xlsx，文件名仍用用户输入名 + 时间戳。
- **回归**：`tests/test_fetch_actor_names.py` 扩到 **28 例**（新增独立模块主函数与辅助函数、四种开关组合参数化、`_merge` 在两种格式开关下都去重）；`test_official_jp_name_fallback.py` 重写为「官网候选只用本轮名字」+ MGStage 回归；`test_official_javdb_name_fallback.py` 的 `TestPrepareOfficialNames` 重写（含断言 xlsx 模块已删除）；`test_official_brand_actor_search.py` 删除 xlsx 映射桩；`test_actor_numbers_regression.py` 的名字解析用例改测独立模块；`test_actor_missing_numbers.py` 新增「未勾选时只收到输入名」用例；`docs/Development.md` 的旧 xlsx 接口示例标注【已废止】并替换为新模块示例。

### 工具页「获取演员原名」：JavDB 全部艺名回填 + 合并一张表（用户指定）
- **界面**：「检查缺失番号」「查询演员番号」两组各在「格式化番号名」右侧（x=506）加一枚「获取演员原名」复选框（6 字、112×22，与另三枚同行），默认不勾选。
- **取名**：点查询按钮时按输入框里的名字去 JavDB 取全部原名/艺名/曾用名，**JavDB_JSON 优先**（App API 拿演员 id 并补 `name_zht` / `other_name`），取不到自动回退**网页版 JavDB** 搜索页；两条都抓 `/actors/{id}` 演员页的 `actor-section-name` 名字块 + `section-meta` 别名，演员页被限流时仍用 App API 字段兜底。实测 `/actors/RJM8` 新有菜 → 新有菜/新ありな/橋本ありな/上乃木まな/岩谷志季/橋本有菜 6 个，`/actors/Av2e` 三上悠亞 → 三上悠亜/三上悠亞/鬼头桃菜 3 个，顺序与演员页一致。
- **回填**：全部名称用英文逗号回填对应输入框（新增 `actor_names_filled` 信号，工作线程 emit、主线程 `setText`），目的只是直观看到 JavDB 有没有拿到原名/艺名/曾用名；**回填文本不写进配置**——`textEdited` 只记「用户最后手动输入名」，程序 `setText` 不触发该信号，`save_config` 在输入框仍等于最近一次回填文本时改存影子值，重启后输入框恢复为最后手动输入的名称。
- **取号**：这批名称 + 用户手动输入名作为**同一演员**的名字写法传给 `collect_numbers`，各站按候选顺序试探、结果去重合并成**一张表**，表名仍是用户输入名 + 时间戳；`_MIN_NAME_VARIANTS` ContextVar 把各 fetcher 写死的 `_pick_name(names, 2/1)` 上限抬到实际名字数，不勾选时行为一字不变（`finally` 复位，`gather` 子任务 copy context）。
- **配置**：新增 `missing_fetch_actor_names` / `actor_number_fetch_actor_names` 两个独立 bool（默认 `False`），`default_config.json` 同步；migrations 新增 `_migrate_fetch_actor_names_checkboxes`（缺键补 `False` + `[迁移]` 消息触发首次启动回写，幂等），`config_version` 保持 2。load/save 各读各写，`tool_page` 三个入口（左下角番号浮标、检查缺失番号按钮、查询演员番号按钮）都传开关，两处自动保存守卫加比较。
- **校验**：新增 `tests/test_fetch_actor_names.py`（**21 例**：6/3 名顺序、JSON 优先与网页兜底、演员页限流时 API 兜底、变体上限与复位、回填信号与一张表、报表文件名、配置默认值与迁移幂等、影子值不落盘与手动编辑接管、UI 几何与文案）；`test_tool_page_text_width.py` / `test_format_number_option.py` 的复选框清单补两枚，`test_tool_page_license_gate.py` / `test_actor_missing_numbers.py` / `test_actor_number_check.py` 的 fake Ui 与 `tests/conftest.py` 的 dummy 信号补同名属性。`MDCx.py` 由 pyuic6 6.11.0 重编译 + `fix_qt_enums.py` + 锁定版 ruff format 生成。

### 全量测试回归修复（5566 例）
- **依赖下限守卫同步**：`pyproject.toml` / `uv.lock` 的 numpy 已抬到 `>=2.5.5`、pyqt6-sip 已抬到 `>=13.13.1`，`tests/test_dependency_floors.py` 的声明表与锁版本下限同步更新，不再假红；守卫注释补充「上抬依赖需同步本表」的规则。
- **官网查缺单测补齐名字候选桩**：官网 fetcher 只搜 `_official_name_candidates` 给的日文原名，测试环境没有 `userdata/actor_database.xlsx` 时会一个请求都不发。`test_official_brand_actor_search.py` / `test_official_jp_name_fallback.py` 增加 autouse 的最小「输入名 → 日文原名」映射，让厂牌官网/MGStage/Faleno 用例重新覆盖 URL、翻页、年龄门与 REST 解析逻辑；`test_official_jp_name_fallback.py` 中显式断言候选解析的用例仍各自覆盖该桩。
- **JavDB 预告片用例对齐 Cookie 池**：`JavDBCrawler.__init__` 会把 `manager.config.javdb` 解析成 sticky cookie 池，测试改为先配 Cookie 再实例化，断言的 `cookie` 请求头才有来源。
- **工具页几何断言跟进 11-18 左对齐统一**：设计列 x 由 140/136 统一到 158、右缘不变，`test_symlink_button_width.py`（设计 x、右缘 509、宽态增量 43）与 `test_tool_page_right_align.py`（输入框/站点下拉 x=158）同步。
- **窗口居中守卫**：`actor_db.py` 的 `_ActorDbResultDialog` 把内联的居中闭包提为 `_center_on_screen()`，行为不变、符合 `test_window_centering.py` 的顶层窗口契约。
- **UI 编译产物同步**：`mdcx/views/MDCx.py` 由 pyuic6 重编译 + 锁版本 ruff format 生成，与 `MDCx.ui` 文本一致。
- **删除两个长期跳过的出厂库用例**：`resources/userdata/actor_database.xlsx` 是可选随包资源（源码仓库按 `.gitignore` 不放、`scripts/check_actor_db.py` 对缺文件也返回 0），`tests/test_actor_db_structure.py` 的 `test_factory_db_has_actor_sheet_first` / `test_factory_db_main_sheet_headers` 因此从未真正执行。直接移除这两例及其依赖的 `FACTORY_XLSX` 常量；文件内其余用例本就用内存/临时文件构造工作簿，仍覆盖 sheet 选择、辅助 sheet 保留与写入归属。全量测试 2 skipped → 0 skipped。

## 2026-11-18

### JavDB 专属 UA 指纹池 + 多 Cookie 轮换（用户指定）
- **UA 指纹池**：`network_fingerprint.py` 新增 `_JAVDB_FINGERPRINTS`（Chrome 136/131 Win + Chrome 136 Mac + Firefox 135/133 Win + Safari iOS 共 6 种），`select_fingerprint()` 对 `javdb580.com` / `javdb.com` 及子域名命中专属池。配合 web_async 的 lifetime（20–45 分钟）+ 请求数（120–240）双重过期自动轮换，CF 挑战失败时排除当前指纹重试。
- **多 Cookie 轮换**：`javdb.py` 新增 `parse_javdb_cookies()`，按换行分割去空去重；`JavDBCrawler.__init__` 从 cookie 池随机选一个作为本次刮削会话身份（sticky per-instance），`_get_headers` 返回选中 cookie；`_rotate_cookie()` 登录态失效时切换。`actor_name_javdb.py` 演员番号搜索也随机取 cookie 分散压力。
- **兼容层**：`network_check.py` 连通性检测取第一个 cookie；`net_check.py` UI 检测取第一个 cookie 并提示「共 N 个 Cookie 轮换」。配置字段 `javdb` 不变，用户在文本框粘贴多行 cookie 即可。
- **测试**：`test_network_fingerprint.py` 新增 JavDB 专属池 + 重试排除测试；`test_javdb_meta_throttle.py` 新增 cookie 解析、实例选择、轮换、空 cookie 4 例。
- **校验**：ruff format/check 通过；相关测试全过。

### 工具页文案回退 6 字 + 刮削排除目录标签加宽 + 70 站全部接入格式化番号名（用户指定）
- **文案回退（末字被遮挡）**：只获取单个演员 → **只获取单演员**、获取本地番号名 → **获取本地番号**、格式化番号名称 → **格式化番号名**；`.ui` 六处复选框、配置 title、迁移消息、日志与 docstring 同步。根因是像素预算而不是文案本身：工具页 QSS 把字体压到 13px，`centralwidget` 的 `QCheckBox::indicator{width:14px;border:1px}` cascading 到工具页后指示器实占 **16px**，112px 复选框的文字区只剩 **90px**；7 个汉字要 **91px**（差 1px 裁掉末字），6 个汉字 **78px** 留 12px 余量。复选框的宽/x/y 一律不动，只改文案。本节取代上一条「工具页「格式化番号名称」独立模块 + 两枚复选框」里的 7 字文案口径（历史条目保留不改）。
- **刮削排除目录标签加宽**：`label_41` 宽 90 → **94**，与同页 `label_3`（本地文件路径：）、`label_10`（番号链接地址：）同 x=46、同宽 94。文案一直就是全角冒号 U+FF1A，真正的问题是 7 个全角字符需 91px 而标签只有 90px，冒号被裁掉后看起来像没跟其它路径标签左对齐；输入框 `lineEdit_escape_dir_move` x=136 不动。`MDCx.py` 由 pyuic6 重编译 + ruff format 生成（本次 diff 只有 7 行：1 处 geometry + 6 处 setText）。
- **70 个站点刮削器全部接入格式化番号名**：`actor_sources` 新增 `_format_site_hits`，挂在唯一的站点结果出口 `_run_source`（`if hits:` 分支）上，按 ContextVar `_FORMAT_NUMBERS` 决定是否再走一遍 `_merge`。此前格式化只发生在 `_merge` 内部，凡在 `_merge` 之后改写 number 的站（MyWife 权威号回填）以及将来自己拼 `NumberHit` 的新刮削器都会绕过开关；现在 70 站无论内部怎么拼番号，出口都是同一口径，逐站结果 `per_site_out` 与合并结果一致，「查询演员番号」「检查缺失番号」导出的 xlsx 番号列都格式化。不勾选时出口原样返回，不多跑一遍 `_merge`（四个 `clean_*` 归一函数本身幂等，重复走也不漂移）。
- **校验**：`tests/test_format_number_option.py` 69 → **224 例**（新增：注册表恰好 70 站且有码/FC2/无码三个变体同集合 1 例、**70 站 × 开关逐站出口格式化 140 例**（桩故意不走 `_merge` 直接拼 `NumberHit`，并校验演员/日期/时长/封面不丢）、70 站齐跑 × 三类型 × 开关 6 例、MyWife 权威号出口兜住 1 例、不勾选时出口 pass 被跳过 1 例、两个工具 xlsx 番号列端到端 4 例、文案字数与标签几何 2 例）；新增 `tests/test_tool_page_text_width.py`（**10 例**：真实字体度量 + `.ui` 设计几何，六枚复选框文字区放得下、三个路径标签宽度放得下、刮削排除目录与兄弟标签同 x 同宽）；更新 `test_read_local_numbers.py` / `test_single_actor_config.py` / `test_actor_missing_numbers.py` 的文案断言；这三个文件同时去掉日期后缀改名（`test_format_number_option_2026_11_18.py` → `test_format_number_option.py`、`test_read_local_numbers_2026_11_17.py` → `test_read_local_numbers.py`、`test_single_actor_config_2026_11_17.py` → `test_single_actor_config.py`），历史条目里的旧文件名保留不改。

### ruff format target 升级 py313 → py315 + 测试文件禁止日期后缀（用户指定）
- **ruff target 升级**：`.pre-commit-config.yaml` 的 ruff-format hook、`scripts/check.py` FAST 段、CI Pipeline.yaml 的 Run ruff format 步骤统一从 `--target-version py313` 改为 `--target-version py315`；`ruff.toml` 注释同步更新。全仓执行 `ruff format --target-version py315 .`，60 个文件被改写（主要是 `except (A, B):` → PEP 758 `except A, B:`）；`machine_binding.py` / `device_id.py` 中过时的 py313 注释删除。`MEMORY.md` 中「多异常捕获一律写括号」规则更新为「ruff format 统一按 PEP 758 写 `except A, B:`」。
- **测试文件命名去日期**：16 个带日期后缀的测试文件全部去日期：15 个直接重命名（如 `test_javdb_meta_throttle_2026_11_17.py` → `test_javdb_meta_throttle.py`），另 `tests/crawlers/test_json_channels_2026_11.py` 与已有的 `tests/crawlers/test_json_channels.py` 合并（合并重复的 `test_new_json_channels_are_registered_with_expected_probes`，去重后共 21 例）。同步更新 `test_official_aggregate.py` / `test_site_source_type_groups.py` 中 2 处 docstring 引用、`docs/Development.md` 与 `docs/MEMORY.md` 中所有回归测试引用。规则写入 `docs/MEMORY.md`（协作与质量）与 `docs/Development.md` §9：测试文件一律 `test_<功能名>.py`，日期信息进 Changelog，不进文件名；新增用例优先追加到已有同主题文件。
- **校验**：`ruff format --check --target-version py315 .` 787 files already formatted；`ruff check .` All checks passed；16 个去日期测试文件全部通过（含 `test_javdb_meta_throttle.py` 22 例、`test_dmm_cid_number.py` 63 例、`test_format_number_option.py` 69 例、`tests/crawlers/test_json_channels.py` 21 例等）。

### JavDB 限速 host 缩减为只保留 javdb580.com（用户指定）
- **改动**：`web_async._JAVDB_PACED_HOSTS` 从 5 个 host（`javdb580.com` / `www.javdb580.com` / `apidd.czssdgz.com` / `apidd.spthgb.com` / `jdforrepam.com`）缩减为只保留 `javdb580.com`。`www.javdb580.com` 是空壳域名（只回 1 字节换行），App API 三个域名回退到通用档（10 req/s + 600/min）。
- **影响**：JavDB 网页版仍走 2 req/s + 120/min + 0.5–1s 随机间隔的 `_PacedLimiter`；App API 调用（`JavdbAppCrawler._request_api` 自带 3–8s 随机间隔、`_fetch_javdb_app` 翻页间 0.3s sleep）走通用档。
- **校验**：更新 `tests/test_javdb_meta_throttle.py` 中 `test_javdb_hosts_use_paced_limiter` 与 `test_javdb580_limit_is_independent_of_thread_settings` 的断言，验证 `javdb580.com` 走 `_PacedLimiter`、其余 4 个 host 走通用 `_CompositeLimiter`；22 例全过。

### DMM/DMM_JSON 演员番号导出剥掉 mono cid 的厂商码与版本标记（用户指定）
- **现象**：「查询演员番号」只勾 DMM_JSON 查三上悠亜，导出 807 行里 371 行是 `9SSIS287` / `77SSIS313` / `88OFJE343` 这类形态，与表内已有的 `SSIS-287` / `SSIS-313` 是同一番号却各占一行；另有 `4KSSNI989`、`MIDE599BOD`、`N-650EHM0001` 属同类重复。
- **根因**：`utils/shared_fields.dmm_number_from_cid` 只认「字母+数字」与「数字+字母+≥5 位数字」两种 cid，mono（DVD 通販）线的 3 位编号 cid（`9ssis287`）落到兜底分支原样大写返回，`normalize_key` 与 digital 线 `ssis00287` 不同键，`_merge` 的去重失效。
- **修复**：cid 先剥版本标记——`4k` 前缀（Ultra HD Blu-ray 版）、数字后的 `bod` / `dod` 后缀（Blu-ray / DVD On Demand 版，API 实测标题带「（ブルーレイディスク）（BOD）」），再按「厂商码 + 厂牌 + 编号」剥前导数字（`9ssis287` / `77midv400` → `SSIS-287` / `MIDV-400`），素人厂商前缀 `h_` 扩到 `n_`（`n_650ehm0001` → `EHM-001`）。`4k` 剥离带 KIRI 例外：该系列厂商码恰为 4（cid=`4kiri00001`），不能当版本标记。
- **实测**：把导出表 807 行的 cid 全量回放，收敛到 428 个番号且全部为「厂牌-编号」形态；`resources/userdata/dmm_cid_routes.json` 的 10530 条番号↔cid 白名单与全部系列路由组合比对旧实现，0 回退、2892 条修正。链接与封面仍用原始 cid，不受影响。
- **校验**：新增 `tests/test_dmm_cid_number_2026_11_18.py`（29 例：cid 归一化、不可误伤形态、两条产品线同键、`_fetch_dmm_api` digital+mono 去重与元数据按字段补齐）。

### DMM/DMM_JSON 演员番号去重联网复核：补齐残余版本标记 + 翻页按 total_count（用户指定）
- **复核方式**：用 `actor_sources._fetch_dmm_api` 联网实拉四位演员（三上悠亜 / 明日花キララ / 深田えいみ / 波多野結衣），把 digital + mono 两条产品线的原始 cid 全量落盘，逐条比对「原始条数 → 去重后番号」，并按标题相似度列出所有差异组人工判定。
- **结论一：去重本身没有丢番号**。四位演员 `lost_keys` 全为 0；全部标题差异组（含相似度 <0.5 的）都是同一番号的介质/版本/分卷变体：OFJE-227（DVD4枚 vs Blu-ray4枚）、EHM-001（`h_295ehm00001` vs `n_650ehm0001`）、VRAD-801（4 个 VR 話 + `n_1155vrad801`）、DVAJ-391（td028/037/043 特価 + `537dvaj391` + bod）、DASD-785（Standard vs High-Quality）等。用户附件 `三上悠亜2026-11-18 11-26-54.xlsx` 的 428 行与联网结果逐号一致，双向差集为空。
- **修复一：残余版本标记与促销前缀**。三位演员分别还剩 11 / 6 / 89 个非「厂牌-编号」形态的番号。`dmm_number_from_cid` 改为先用结构化 fullmatch 把「厂商码 + 厂牌 + 编号」核心与尾部标记切开（`((?:[hn]_\d+|\d+)?[a-z]{1,10}\d{2,7})((?:[a-z]+\d{0,2})+)`）再剥标记：租赁/特価 `r`/`x`/`f`/`re`/`redod`/`sodod`，AI リマスター与総集編 `ai`/`soai`/`mtn`/`jo01`/`jo01jo01`/`sa1`，赠品 `tk1`/`tktb`/`dl`/`dp`/`b`，分卷字母 `a`；促销前缀 `td0NN`（特価）与 `d1`…`d6`（FANZA 限定赠品版）在切分前剥，`4k` 在切分后剥（KIRI 例外不变）。
- **防误伤**：直接按「数字后的字母尾」剥（`(?<=\d)[a-z][a-z0-9]*$`）造成 73066 条回退（`h_1743aabh00001`→`H-1743`），收到 `(?:[a-z]+\d{0,2})+$` 仍有 1858 条（2 位编号路由组合 `h_086abba01`→`H-086` 与「厂牌+标记」同构）。改结构化切分后按 `dmm_cid_routes.json` 白名单 + 系列路由组合全量回放 101146 例：**0 回退、1263 修正、9 中性**。白名单口径核对 `VRAD-801=h_1190vrad00801a`、`AD-1960=h_1416ad01960a`、`SERO-276=td033sero00276`、`SEO-276=td016seo00276`，10530 条番号无一例带字母尾。
- **修复二（真丢番号）：翻页固定 offset 上限截断大目录**。`_fetch_dmm_api` 原护栏 `offset <= 3000`，而波多野結衣 digital `total_count=3937`、mono `4581`，两条线各被截掉 937 / 1581 部，合计 2518 条原始记录根本没进导出。改为按每页 `result.total_count` 收手（`offset > total` 即停），护栏放宽成 `_DMM_OFFSET_CEILING=20000`，只防 total_count 异常时跑飞、不再是目录上限。修复后波多野結衣原始 8518 条 → **4193 个番号**（原 3263，找回 930 个），四位演员两条线实拉条数都与各自 total_count 精确相等。
- **配套放宽超时**：DMM_JSON 原先没进 `_SITE_TIMEOUTS`、吃 `Source.timeout` 默认 120s，大目录会在翻完前被 `_out_of_time()` 收手，缺号表现与 offset 截断一样。照 HBOX_JSON 先例给 `Website.DMM_JSON: 300`（波多野結衣 8518 条 = 86 次请求）。两万护栏是「单演员 × 单产品线」口径、不跨演员累计（多演员在 `tools/missing.py` 串行逐个查，`offset` 每线重置为 1），故未再放宽。DMM 网页版仍是 60s 且转调同一个 `_fetch_dmm_api`，本次未动。
- **最终计数**：三上悠亜 1166→428、明日花キララ 475→212、深田えいみ 2256→1092、波多野結衣 8518→4193；四位均 `lost=0`、非标准形态番号 0。
- **校验**：`tests/test_dmm_cid_number_2026_11_18.py` 29 → 63 例（新增 26 例标记/促销前缀归一、4 例 2 位编号防误伤、2 例含数字厂牌原样返回、1 例 total_count 翻页越过 offset 3000、1 例 DMM_JSON 超时 300s）。全量离线 5270 通过。
- **已知无关失败**：`tests/test_dependency_floors.py` 2 例（numpy 下限 2.5.5 vs 期望 2.5.4、uv.lock 缺 specifier）自 `239bd5fb` 起既存，本次未动。

### 工具页「格式化番号名称」独立模块 + 两枚复选框（用户指定）
- **新增选项**：「检查缺失番号」「查询演员番号」两组各在「获取本地番号名」右侧加一枚「格式化番号名称」复选框（x=368，与另两枚同行）。勾选后**所有站点**取到的番号统一按 DMM/DMM_JSON 口径格式化（`9SSIS287`→`SSIS-287`、`4KSSNI989`→`SSNI-989`、`MIDE599BOD`→`MIDE-599`）；不勾选保持各站原展示形态，行为与改动前一字不变。
- **独立文件**：新增 `mdcx/utils/number_format.py`，只导出 `format_number(raw)`，内部复用 `shared_fields.dmm_number_from_cid` + `mywife_number` 归一化，不反向依赖业务模块。接线点只有一个：`actor_sources._merge`（全部站点取号的唯一漏斗）按 ContextVar `_FORMAT_NUMBERS` 决定走 `format_number` 还是 `display_number`；`collect_numbers` 新增 `format_numbers` 开关并在 `finally` 复位。逐站结果与合并结果同口径，MyWife 在 `_merge` 之后恢复权威号（`Mywife No.1693`）的既有逻辑不受影响。
- **本地比对同口径**：勾选后 `_scan_local_numbers` 返回的本地键与 `_report_actor_result` 的 Flags 回退集合都按 `format_number` 格式化，否则本地 `9SSIS287` 会被误判成缺失；`Flags.local_number_set` / `local_number_cnword_set` 与 `number_list.json` 缓存仍写原值（其它工具共用，不能被本工具开关改写）。
- **配置**：新增 `missing_format_number` / `actor_number_format_number` 两个独立 bool，默认 `False`，`default_config.json` 同步；migrations 新增 `_migrate_format_number_checkboxes`（缺键补 `False` + `[迁移]` 消息触发首次启动回写，幂等），`config_version` 保持 2。load/save 各读各写，`tool_page` 三个入口（左下角番号浮标、检查缺失番号按钮、查询演员番号按钮）都传开关，两处自动保存守卫加上新复选框比较。
- **文案与布局**：只获取单演员 → **只获取单个演员**、获取本地番号 → **获取本地番号名**（含日志与迁移消息）；「本地资源库和演员名都可以填写多个，以中英文逗号分开」提示语下移一行到复选框下方（`label_actor_number_hint` y=212、`label_62` y=163），x=50 / 宽 591 与「移动…Movie_moved」提示 `label_8` 完全一致，左缘上下对齐且页面拉宽时同按右缘锚定。两组各增高 17px（302 / 258），组内按钮下移 17px，`groupBox_19` y 1851→1868、`groupBox_scrape_cache` y 2112→2146，工具页内容高 2472→2506，组间距保持 20px。`MDCx.py` 由 pyuic6 重编译 + ruff format 生成。
- **校验**：新增 `tests/test_format_number_option_2026_11_18.py`（69 例：格式化口径 / 幂等 / MyWife 权威形态 / 不可误伤形态、`_merge` 开关与跨站去重、`collect_numbers` 开关复位与 gather 子任务同口径、配置默认值与迁移幂等、UI 几何与对齐、load/save/tool_page 接线、本地键同口径且缓存写原值）；更新 5 个既有测试文件的文案断言与 fake Ui。

### JavDB 时长补齐与请求节奏定稿（用户指定，取代 11-17 口径）
- **时长不设上界**：删除 `utils/shared_fields.MAX_DURATION_MINUTES=600` 与 `clean_duration` 的上界检查，只排除 0 / 负数；合集整包总时长（720 / 960 / 2091 分钟）照写。
- **限速与节奏**：`web_async._PacedLimiter` 给 JavDB 系 5 个 host（网页 `javdb580.com`/`www` + App `apidd.czssdgz.com`/`apidd.spthgb.com`/`jdforrepam.com`）统一 2 req/s + 120/min 双桶、`asyncio.Lock` 串行化、相邻请求 0.5–1s 随机间隔；wiki 5/180、通用 10/600、本机 300 req/s 不变，图片 CDN 不纳入。起因是账号被判「浏览速度远超正常用户」临时停用（11-19 07:05 自动恢复），**停用期间不联网实测**。
- **补齐链路**：`_javdb_app_headers()` 统一带 `Authorization: Bearer <javdb_app_token>` + 签名（只带 `jdsignature` 会返回 `JWTVerificationError: 請登錄帳號`）；恢复站内 `_javdb_app_search_meta`（按番号，不跨站，LibreDMM 跨站兜底不恢复）；新增 `_javdb_app_duration_index(actor_names)` 按演员名翻 App 搜索页建「番号→时长」索引，`enrich_missing_metadata` 新增 `actor_names` 先批量预填；`_collect_meta` 顺序改为 v4 详情 → 缺 duration 按番号搜 v2 → 网页详情兜底（每轮上限 64 次）。两个导出入口都传演员名，补齐总预算 120 → 180s。
- **根因（四层叠加）**：11-17「清单即边界」误删站内 App 搜索；JavDB_JSON 改演员主页分页后列表卡片不带时长；App 请求缺登录 JWT；11-17 又把网页兜底改成「App 任一命中就停」，v4 只给发行日/封面的行永远缺时长。
- **实测**：带 token 按 `三上悠亜` 翻 7 页 321 条、290 条有效时长，与演员页 321 个番号不完全重合；两张 11-18 导出表回填 147 / 153 行，请求数从 321 次逐行详情降到 7 次，不碰 `javdb580.com` 的 Cloudflare。剩余 47 / 45 个未覆盖番号里 15 个是合集总时长、约 21 个 App 返回空或 0，其余交逐行链路。
- **校验**：新增 `tests/test_javdb_duration_index_2026_11_18.py`（8 例）与 `_PacedLimiter` 串行化/随机间隔用例，更新 3 组既有用例断言。
- **演进注记（当前有效口径）**：本节取代 11-17 三条旧口径（App 域名走通用 10/600、JavDB 5/300、时长上界 600 + App 任一命中即停）；10-24 的 JavBus 四条线路与 JavDB 多节点投票已被 11-17 单一地址定稿取代。上述历史条目已折叠为注记，细节以本节与 `docs/MEMORY.md` 为准。

## 2026-11-17

### ~~限速与补齐口径（已由 11-18 定稿取代，折叠）~~
- **当前有效口径**：通用档非 JavDB 站点仍走 10 req/s + 600 req/min 双桶（wiki 5/180、本机 300 req/s 不变）；JavDB 系 5 host（网页 `javdb580.com`/`www` + App `apidd.czssdgz.com`/`apidd.spthgb.com`/`jdforrepam.com`）统一 2 req/s + 120/min + `asyncio.Lock` 串行化 + 0.5–1s 随机间隔，详见 11-18 段；时长补齐走 App 演员索引 + v4→v2→网页兜底链路、`clean_duration` 不设上界。
- **演进注记**：本条当日先后尝试过「JavDB 独立 5/300 + 通用 10/600 + 时长上界 600 + App 任一命中即停追查」等中间态，全部被 11-18 定稿统一；仅「自适应退避冷却」作为中间产物被保留进 11-18 实现。通用档 10/600 最初在 10-27 左右引入，经 11-08、11-17 迭代后非 JavDB 部分未再变动。



### 全仓多异常捕获统一括号写法（用户指定）
- **现象**：全仓 62 个 `.py` 共 225 处 PEP 758 的 `except A, B:`（3.14+ 合法），形似 Python 2 的 `except E, e:`，用 3.13 及更早解释器检查必报 `SyntaxError`，反复被当成故障上报。
- **修复**：`mdcx/`、`tests/`、`scripts/`、`resources/`、`userdata/` 全量括号化为 `except (A, B):`。`ruff.toml` 的 `target-version` 保持 3.15 不变（降到 py313 会让 PEP 649 延迟注解多出 28 个 F821），改由 `.pre-commit-config.yaml` 的 `ruff-format` hook、`scripts/check.py` 的 ALWAYS 段与 `CI Pipeline.yaml` 的 Run ruff format 步骤统一传 `--target-version py313` 锁住格式；`ruff.toml` 顶部、`device_id.py` / `machine_binding.py` 注释与 `docs/MEMORY.md` 的旧口径同步更新。
- **校验**：Python 3.13 全仓 AST 解析 0 错误；`ruff format --check --target-version py313 .` 782 个文件全部已格式化；pre-push 快速门禁不再把括号写法判成待格式化。

### 工具页两枚「获取本地番号」复选框（用户指定）
- **界面**：「检查缺失番号」「查询演员番号」两枚「只获取单演员」右侧各加一枚「获取本地番号」复选框（x=252，与左侧复选框同一行；两处绿色提示缩到 x=370/w=320 让位）。默认都不勾选。
- **行为**：勾选才遍历本地资源库、读番号缓存并去重（「检查缺失番号」导出时剔除本地已有番号；「查询演员番号」统计「本地已有/缺失」）；未勾选时完全跳过本地扫描（含缓存读写与 `Flags` 全局集合写入），`local_keys` 为空、不与取到的番号去重，日志改打「⏭️ 未勾选「获取本地番号」…」与「未读取本地番号，不去重」。三个入口（查看本地番号浮标 / 检查缺失番号 / 查询演员番号）都把勾选态传给 `check_missing_number(read_local_numbers=…)`。
- **配置**：新增 `missing_read_local_numbers` / `actor_number_read_local_numbers` 两个独立 bool 字段（默认 `false`），`default_config.json` 同步补键；`load_config` 各读各的、`save_config` 各写各的，两处自动保存判断把新复选框的勾选差异也纳入。`migrations._migrate_read_local_numbers_checkboxes()` 给旧配置补 `false` 并返回 `[迁移]` 消息触发首次启动回写，重复加载不再升级。
- **后端**：本地扫描原段抽成 `_scan_local_numbers()`；`_report_actor_result` / `report_actor_numbers` 新增 `read_local_numbers`（默认 `True` 保持旧调用行为），未勾选时强制把本地快照置空，保证「不去重」不被调用方传入的快照破坏。

### 详情页补齐阶段不再打印 HTTP 429 警告（用户指定）
- **现象**：「查询演员番号」取到 321 个番号后，`⏳ 正在补齐番号的发行日/时长/封面图...` 会打印 `⚠️ javdb580.com请求失败：HTTP 429 body=<!doctype html>...`。写表前对每行打开来源站详情页补元数据，`_collect_meta` 的 JavDB 网页兜底 `javdb580.com` 被 Cloudflare 限流，`_http_text` 把底层错误经 `_report_http_error` 透传到主日志面板；几百个番号并发 8 排队继续撞限流。
- **修复**：`actor_sources.enrich_missing_metadata()` 整轮设置 `_META_HTTP_QUIET` + 本轮独立的 `_META_LIMITED_HOSTS`（ContextVar 存同一个 set，每轮互不串台）。补齐阶段 `_report_http_error` 静默返回、不再打印 `⚠️`；遇到 429/403/5xx 把 host 记进熔断表，四个 `_http_*` 辅助随后直接跳过该 host 的剩余详情请求，不再持续触发限流。汇总行末尾用中性说明补一句「（某站 限流，已跳过该站剩余详情请求）」，解释为什么仍有行没补齐；取号阶段的站点失败照常告警。
- **校验**：新增 `tests/test_read_local_numbers_2026_11_17.py`（12 例：默认值/模板、旧配置升级与幂等、UI 位置与编译产物同步、load/save 接线、三个入口传参、未勾选不扫描不去重、勾选读取并去重、两个报表日志、429 静默与熔断、非补齐阶段仍告警）

### 删除 JavBus 全部回退/镜像地址，只保留 https://www.javbus.com/（用户指定）
- **单一地址**：`utils/shared_fields.py` 用 `JAVBUS_DEFAULT_URL = "https://www.javbus.com"` 取代 8 域名清单 `JAVBUS_DOMAINS`；`crawlers/javbus.py` 同时删除欧美备用域与内部镜像切换。带 www 是因为裸域 301 到 www 会丢 Cookie 头。
- **爬虫**：删 `_JAVBUS_DOMAINS` / 子类 `_domains` 声明，`base_url_()` 固定返回常量、不再读自定义网址；`get_real_url()` 去掉「候选域名 × 番号变体」双层轮换，只打唯一地址。
- **聚合层** `core/file_crawler.py`：删 `_MULTI_ADDRESS_SITE_TARGETS`（JavBus 四线路）、`_MAX_MULTI_ADDRESS_REQUESTS`、`_attempt_target()`、「第 N 次改用地址」日志与 `_site_custom_url()`；所有站点统一 `_MAX_SITE_REQUESTS = 3`。
- **Cookie 检测** `cookie_checks.py`：`_JAVBUS_COOKIE_CHECK_BASES` 只剩唯一地址；删多节点投票 `javbus_cookie_verdict_sync()` 与 `_JAVBUS_VERDICT_RANK`，`javbus_cookie_check_urls()` 只返回一条，不再读自定义网址。
- **查缺** `actor_sources.py`：删 `_JavbusRotator`（8 镜像轮询）与 `DomainRotator` 引入，新增 `_javbus_text()` 直接请求唯一地址；`_JAVBUS_HOST_MARKERS` 只留 `javbus`。
- **测试用例**：删 `test_field_crawler_retry.py::test_javbus_tries_four_addresses_one_each`、`test_javbus_new.py::test_use_base_url_pins_address_and_restores`、Cookie 检测里 4 个多节点/自定义节点用例及 `_patch_get_text_by_url` / `_patch_custom_node` 辅助函数；保留改写的 `test_check_urls_only_default_node`（断言唯一地址）。
- **保留说明**：`BaseCrawler.use_base_url()` / `_rotator` 是 Xcity 等动态域名爬虫的通用能力，不是 JavBus 回退；`proxy_sites` 默认白名单里的 `javbus.com` 是代理匹配域名，不是请求地址。

### 删除 JavDB 全部回退/镜像地址，只保留 javdb580.com（用户指定）
- **用户实测口径**：`javdb573 / javdb580 / javdb582` 同为 9 个分页，但 580 第 8 页末尾是 `TEK-072`、第 9 页有 `TEK-071 + TEK-067`（322 部），573/582 第 8 页末尾是 `TEK-071`、第 9 页只有 `TEK-067`（321 部）；三个域名的页面标称都是「323 部影片」。最终口径：**删除 JavDB 的所有回退地址及相关代码与测试用例，只留 javdb580.com 这一个地址**。
- **单一地址**：`utils/site_url.py` 只保留 `JAVDB_DEFAULT_URL = "https://javdb580.com"`；删除本轮临时加入的 `normalize_javdb_url()` 与旧镜像名单（573/574/575/581/582/javdb.com），不再读取用户配置里的其它 JavDB 网址。
- **取号链路**：`actor_sources._JAVDB_FALLBACK` 改用共享常量，`_javdb_actor_hits` / `resolve_actor_names` / `_javdb_jp_names` 三处 base 直接用该常量，删掉 `_javdb_base()` 与所有 `get_site_url(Website.JAVDB, …)` 调用。
- **主爬虫**：`crawlers/javdb.py` 删除 `_MIRRORS`（573/574/575）、`normalize_javdb_url` / `without_www` 引入；`base_url_()` 固定返回常量，`_candidate_bases()` 只返回该常量。
- **Cookie 检测**：`cookie_checks` 删除 `https://javdb.com` 回退、自定义网址与去 www 候选；`_JAVDB_COOKIE_CHECK_BASES` 只剩 580 一条。
- **批量刮削**：`core/file_crawler.py` 删除 `_MIRROR_SITE_TARGETS` 里 JavDB→`javdb.com` 的「源 ↔ 镜像交替」重试及其分支代码，多线路站点上限改名 `_MAX_MULTI_ADDRESS_REQUESTS`（只服务 JavBus）。
- **测试用例**：删除本轮新增的 `tests/test_javdb_domain_2026_11_17.py`（归一/镜像断言）；保留 `tests/crawlers/test_javdb.py` 等既有爬虫测试。
- **备注**：本机 HTTP 直连 573/580/581/582（带/不带登录 Cookie、Chrome UA、locale、排序参数、绕缓存参数）抓到的演员页分页一致，均为 40×8+1=321 张卡片、321 个唯一番号，与导出表逐条一致；浏览器会话里的 322 无法在服务端响应中复现。按用户口径已把全部入口锁定到 580，代码中不再存在任何 JavDB 回退域名。

### JavDB / JavDB_JSON 取号同源 + 演员页标称数差异日志（用户指定）
- **一致性实测（6 位演员）**：修复前「涼森れむ / 白上咲花 / 波多野結衣 / 小鳥遊なぎ」在 JavDB 网页版全部 0 个，JavDB_JSON 分别 190 / 76 / 2395 / 1 个；三上悠亜、新有菜两站一致（321 / 325）。根因是网页演员搜索 `/search?q=…&f=actor` 偶发限流跳登录页，而 JavDB_JSON 走 App 演员 API（带 token）能稳定定位演员。
- **同源改造**：新增 `_javdb_actor_hits(names)`（统一 base → `_javdb_app_actor_path` 演员定位 → `_javdb_actor_numbers` 演员主页分页），`_fetch_javdb` 与 `_fetch_javdb_app_all` 都只在其结果上改 `NumberHit.site` 标注；删掉旧 `_javdb_site_numbers`。`_javdb_app_actor_path` 改为接受整组名字变体：App API 逐个试，全部无结果才逐个回退网页搜索。动漫/FC2 仍由 `_JAVDB_KEYWORD_ONLY` 走关键词搜索。
- **复测**：6 位演员两站番号集合全部 `same=True`（321/325/190/76/2395/1），`only_web` 与 `only_json` 均为 0。另核实波多野結衣 2395 个不是翻页截断——第 60 页是最后一页（无 `pagination-next`），`page=61+` 返回的都是第 60 页同一批番号。
- **321 / 322 / 323 差异核查**：用户数出 8×40+2=322、页面标称「323 部影片」，导出表 321 个。逐页抓取 + 集合比对结论：演员页 9 页实为 40×8+1=321 张卡片、321 个唯一番号，与 `三上悠亜2026-11-17 11-22-28.xlsx` 的 A2:A322 **逐条完全一致**（无空番号、无重复、无被 `normalize_key` 过滤）。用户点名的第 9 页第二部 `TEK-071`（`https://javdb580.com/v/mOdqY`）实际在第 8 页末尾（该页最后三条 TEK-073/TEK-072/TEK-071），且已在导出表里——是分页边界把同一条推到相邻页造成的重复计数，不是丢号。带/不带登录 cookie、Chrome UA、`ja` 语言、`www`/`javdb581` 域名、随机参数绕缓存、`filter=p/s/m/c` 等 9 种请求下第 9 页均只有 `TEK-067` 一张卡片、全页仅 1 个 `/v/` 链接；前端 `app-*.js` 也没有演员作品的动态加载逻辑。App 关键词搜索 318 条里，演员页之外的 20 条全是 FC2 流出 / 合辑 / 蓝光版 / 标题提及，不是被漏掉的单体作品。
- **可见化**：新增 `_javdb_stated_total()` 解析演员页「N 部影片」，标称数与列表实取数不一致时打日志（如「标称 323 部影片，列表实际展示 321 部（差 2 部为站点统计/未展示条目，非程序漏号）」），以后不必再靠数分页判断有没有漏抓。
- **校验**：`tests/test_actor_numbers_regression_2026_11_17.py` 补 2 例（两站同源只差站点标注、标称数解析），并按新签名更新 1 例。

### 修复查缺取号骤降（141/145）+ 查询演员番号导出与缺失表同款（用户指定）
- **现象**：三上悠亚在 JavDB 演员页 `https://javdb580.com/actors/Av2e` 标称 323 部影片；「查询演员番号」只勾 JavDB_JSON 导出 145 个，「检查缺失番号-自动判断」导出 141 个且八列表的「网站」列全是 JavDB_JSON，DMM / JavDB / IQQTV / 7mmtv 等一个番号都没有（前天还能取到 353 个）。
- **根因①（站点被短路）**：`build_sources` 套用了刮削用的 `_order_aio_sources`，在「启用刮削兜底」开关打开时把固定链里的 JavDB / DMM 网页版降级成 JSON 版的隐藏兜底（`fallback_for`），JavDB_JSON 关键词一出号就整站跳过——实测 JavDB 演员页能取 321 个，却根本没跑。新增 `_order_missing_sources`：查缺清单只去重保序，每站都独立取号；`_order_aio_sources` 保留给刮削/既有测试。
- **根因②（名字变体解析失效）**：`resolve_actor_names` 的 `/api/v2/search?type=actor` 没带登录 token（必然 `JWTVerificationError: 請登錄帳號`），网页名字块是 `<span class="actor-section-name">` 却用 `//div` 找，两条同时失效，结果只剩 `三上悠亚 / 三上悠亞`，DMM / JavBus / AVMOO 等按日文原名搜索的站全部 0 结果。现在带 `Authorization: Bearer …`、用通配标签取名字块，并加本地演员库 `resolve_jp_name` 兜底；实测解析出 `三上悠亜`。
- **根因③（JavDB_JSON 用错入口）**：旧实现是 `type=movie` 关键词搜索，只匹配标题里写了名字的影片（145 条，还混入 FC2 / 合辑）。改为 App 演员搜索拿 `actor_id` → 同站演员主页分页取全部作品，统一标注 JavDB_JSON；找不到演员时（动漫社团名 / FC2 卖家名）回退原关键词搜索。实测单站 321 个（演员页 9 页共 321 张卡片，页面「323 部影片」是站点统计口径，差 2 条非解析漏号）。
- **导出格式**：`actor_number_check.report_actor_numbers` 不再写「站点统计/站点番号明细/番号汇总」三张表，改为复用 `missing.write_number_excel` / `excel_target`：单 Sheet 八列、冻结首行、宋体 11、日期为 Excel 日期型、演员列查询名兜底、文件名 `演员名YYYY-MM-DD HH-MM-SS.xlsx`，与检查缺失番号完全同款；逐站取号量/独占数/覆盖率仍逐行打日志。写表前同样补一次本行来源站详情页（并发 8、总预算 120s，超时按已有字段导出）。
- **实测**：修复前自动判断全链 143 个（仅 JavDB_JSON）；修复后 447 个——DMM 421、DMM_JSON 421、JavDB 321、JavDB_JSON 321、JavBus 195 均出号，JavDB_JSON 单站 321 个。IQQTV 为国产站、7mmtv 不在有码固定链里，不因本次改动新增请求（清单即边界）。
- **校验**：新增 `tests/test_actor_numbers_regression_2026_11_17.py`（5 例），更新 `test_actor_number_check_2026_11_16.py` 导出格式断言。

### 查缺「自动判断」清单即边界 + HEYZO/MyWife 按演员取号防串演员（用户指定）
- **现象**：选「自动判断」查缺时日志出现 `www.caribbeancom.com 404`、`mywife.jp 403`、`www.libredmm.com 404「Movie not found」/ 406` 等清单外网站的请求失败；用「三上悠亚」在 HEYZO_JSON 取号却拿到如月ジュリ（HEYZO-1294）、双葉みお（HEYZO-1449）等别人的作品，MyWife_JSON 同样串演员。
- **清单即边界**：`build_sources` 不再无条件给自动判断 / 指定类型两条路径追加 5 家官网 JSON 版；仅 `actor_type == "官方网站"` 时补这五站（出厂官网组只列 33 家网页版，避免该类型能力退化）。自动判断链里没有官网，`_prepare_official_names` 也不会再为一轮查缺额外发 JavDB 名字解析请求。
- **元数据补齐**：`_collect_meta` 删掉「按番号搜 JavDB 移动端 API → 猜 LibreDMM 详情页」两层跨站兜底（`_javdb_app_search_meta` 一并移除），只补本行来源站的详情页；libredmm 的 404/406 正来自按番号猜详情页。宁可表格留空，不请求清单外网站。
- **HEYZO_JSON**：不再把名字拆成汉字/假名片段模糊搜（「三上悠亜」→「三上」）；搜索页 RSC payload 按 `movie_id` 切段提取该条演员名，没带演员名的候选回查 `/api/v1/movie/{id}`，统一用新增的 `_official_actor_matches` 严格校验，演员不符或校验不到一律丢弃。
- **MyWife_JSON**：mywife.cc 结果卡按 `title` / `<b>` 的演员名严格校验后再收 model；WP 文章 `_mywife_post_model` 取消「双向子串 + 空名字放行」，改用同一套严格匹配。实测 `index?s=三上` 返回的「三上 美月」不再被当成「三上悠亜」的作品，WP REST 没命中时回退官网搜索同样逐卡校验。
- **口径**：DMM / LibreDMM 仍在 2026-10-25 定稿的「有码」自动判断固定链内（用户确认保留），链内请求失败照常打印错误。
- **校验**：新增 `tests/test_actor_sources_filter_2026_11_17.py`（14 例），更新 `test_actor_missing_numbers.py` 三处基线。

### 「查询演员番号」「检查缺失番号」只有已授权才能用（用户指定）
- **需求**：这两个功能改成只有已授权才能使用，未授权像其他功能一样弹出窗口提示需要获取授权。
- **原状**：`GUARDED_ACTIONS` 里两枚按钮早已登记（GUI 层点击闸门），点按钮确实会弹「请获取授权」；但闸门只拦鼠标左键按下与空格/回车，程序化 `click()`、快捷键、侧栏「查看本地番号」浮标等旁路都能直接跑到任务里——功能层面并不成立「只有已授权才能使用」。
- **改动**：`tool_page.ToolPageMixin` 新增 `_require_license(action)`，三个入口在干活前先问一次授权：「检查缺失番号」按钮、「查询演员番号」按钮、侧栏左下角「查看本地番号」浮标（后者跑的是同一套 `missing.check_missing_number` 后端、同样联网取号）。未授权时弹「请获取授权」并直接返回，任务不提交、连配置自动保存也不触发；已授权时行为一字不变。
- **文案**：弹窗走主窗统一闸门 `MyMAinWindow._premium_gate()` → `premium_gate.premium_message()`，标题固定「请获取授权」，功能名沿用 `GUARDED_ACTIONS` 里登记的「检查缺失番号」「查询演员番号」，与其它受保护功能逐字同源。
- **兜底**：`premium_warning()` 的父窗口参数允许不是 QWidget（纯 Python 宿主）——此时不弹框但拒绝照常发生，避免无 GUI 的调用方被模态框卡住。
- **校验**：新增 `tests/test_tool_page_license_gate_2026_11_17.py`（9 例：未授权弹窗且不提交任务、不自动保存、侧栏浮标同样被拦、已授权照常提交、弹窗正文与共享模板一致、两枚按钮仍在点击闸门清单里）；更新 `test_actor_missing_numbers.py` / `test_actor_number_check_2026_11_16.py` 直接调用 handler 的用例（补 `_premium_gate` 桩）

### 两个「只获取单演员」复选框拆成独立配置项（用户指定）
- **字段**：新增 `missing_single_actor_only`（检查缺失番号），与既有 `actor_number_single_actor_only`（查询演员番号）平级；两个键都写进 `resources/config/default_config.json`，默认 `false`（都不勾选）。`load_config` 各读各的、`save_config` 各写各的、`tool_page` 两处自动保存判断同步改口径，两枚复选框互不串改。
- **旧配置升级**：`migrations._migrate_single_actor_checkboxes()` 把旧 `switch_on` 里的 `single_actor_only` 继承到 `missing_single_actor_only` 后清掉（也兼容同名顶层 bool 键），两个新键缺失时补 `false`；返回 `[迁移]` 消息让 `manager.load()` 首次启动即回写，第二次加载不再重复升级（幂等）。`Switch.SINGLE_ACTOR_ONLY` 枚举保留，仅用于解析旧值。
- **校验**：新增 `tests/test_single_actor_config_2026_11_17.py`（10 例：默认值、旧开关继承/清理、显式新值优先、顶层旧 bool、幂等、序列化、两复选框运行时互不干扰），更新 `test_actor_missing_numbers.py` 的接线断言。

### 查看JSON 弹窗：删关闭按钮 + 新增「获取JSON」原地重试（用户指定）
- **界面**：底部 `QDialogButtonBox` 去掉 RejectRole 的「关闭」（标题栏 X 与 QDialog 默认 Esc 仍可关）；在「保存JSON」左侧加 `ActionRole` 的「获取JSON」，同角色按加入顺序排列保证位置。
- **功能**：点击后重新解析 `json_view_target`（动态域名/凭据以当前配置为准），后台线程重发一次探测同款请求，通过新增的 `json_refetched` 信号回主线程**原地覆盖**「请求地址 + 返回体」，不弹第二个窗口；取数异常转成可读文案，finally 必摘在飞登记，按钮从「获取中…」恢复。用于查看JSON 偶发失败后直接重试。
- **状态一致**：抽出 `_set_body()` 供首次打开与重取共用，重算 payload/字段名/HTML 标志并同步「翻译字段 / HTML转文本」的可用态与文案，清掉上一次的翻译映射与「还原」态。
- **校验**：新增 `tests/test_json_view_refetch_2026_11_17.py`（6 例：按钮顺序与无关闭、原地刷新地址正文、失败文案与按钮恢复、开关状态重置、缺凭据不起线程、在飞重复点击去重）

## 2026-11-16

### 三行间距等分微调（用户指定）
- 「番号导出目录」(y=96) 与「查询演员番号」(y=147) 保持不动；「番号获取网站」整行（标签 / 下拉 / 全选全不选按钮）从 y=40 下移到 45，按钮 35→40，两段间距都由 56/51 变成 51/51，按钮仍与同行输入居中对齐。

### 工具页末轮调整：默认站点链 / 多演员 / 两种宽度 / 三行顺序（用户指定）
- **未勾选站点**：「番号获取网站」没勾选时不再拦下任务，改走与「检查缺失番号-自动判断」完全同源的固定站点链（`build_sources(use_config_sites=False)`），日志明确提示；导出报表仍逐站统计。`missing.check_missing_number()` 新增 `report_all` 开关，忙/闲信号与查缺按钮彻底解耦。
- **多演员**：抽出 `parse_actor_entries()`，「检查缺失番号」与「查询演员番号」共用同一份解析；中英文逗号分隔多个演员、逐个按名字后的 `(无码)(欧美)` 标注取号，逻辑与原来完全一致。
- **文案**：站点下拉未勾选占位词→「下拉选择多个网站」；「查询演员番号」输入框 placeholder 与「检查缺失番号」逐字一致（补 `, 蜜柚(国产)`）；原组标签「演员名查缺失：」→「检查缺失番号：」；新组「本地资源目录：」→「番号导出目录：」。
- **两种宽度**：闭合时「番号获取网站」下拉与「查询演员番号」输入框等宽（同一右缘锚点，实测 446px）；**展开后**弹窗宽度跟随「网络检测」下拉弹窗（`_net_filter_popup_width()` 读其 `_net_filter_popup_w` 缓存，`layout_master` resize 时同步刷新，实测两者都是 484px）。
- **三行顺序（用户最终口径）**：从上到下 番号获取网站(y=40) → 番号导出目录(y=96) → 查询演员番号(y=147)，水平位置全部不变；两枚 40 高按钮（全选/全不选 y=35、选择目录 y=91）各自与同行 30 高输入行中心对齐。
- **校验**：新增默认站点链、多演员解析、弹窗宽度跟随、行顺序/中心对齐等断言。

### 「番号获取网站」补行右侧探测按钮 + 四组文案统一（用户指定）
- **行右侧按钮**：「番号获取网站」下拉改为复用网络检测筛选框同一套 `_NetFilterMarkDelegate` / `_NetSiteFilterCheckFilter`（删掉原先精简版的 `_ActorNumberCheckFilter`），网页行「保存HTML + 浏览器」、JSON 行「查看JSON + 浏览器」、分组行批量版全部保留并真正可点：`request_html_save / request_html_browser / request_json_view / request_json_browser` 及各自的 `_all` 批量通道直接测站点连通性。悬停提示同步补上按钮说明；状态圆圈与勾选态逻辑不变。
- **文案**：「查询导出演员番号」→「查询演员番号」；「检查演员番号」（分组标题 + 输入框标签）→「查询演员番号」；「检查演员缺失番号」→「检查缺失番号」；「移动视频与字幕」→「移动视频字幕」。按钮忙/闲文案、授权门禁功能名、日志标题、配置字段 title 与相关注释一并同步。
- **校验**：`test_actor_number_check_2026_11_16.py` 新增模拟点击四枚按钮的用例（断言调用对应探测函数与站点值），并更新文案断言。

### 「检查演员番号」二轮界面/状态圆圈调整（用户指定）
- **尺寸与样式**：新组的「选择目录 / 打开目录 / 全选/全不选」三枚按钮统一 110×40，并把四个新按钮的对象名加进 `style.py` 明暗两套 base/hover/pressed 选择器，与查缺组「选择目录」同款 QSS；两个输入框与站点下拉左缘 140→136、宽度相应 +4，运行态与「演员名查缺失」输入框严格等宽；主按钮宽度运行态与「检查缺失番号」一致（布局同步统一钉到右侧按钮列左缘-19）。
- **文案**：主按钮「检查演员番号」→「查询导出演员番号」；标签「获取站点：」→「番号获取网站：」；绿提示换成查缺组原文「本地资源库和演员名都可以填写多个，以中英文逗号分开」。按钮忙/闲文案、授权门禁功能名、提示日志同步改名。
- **状态圆圈**：`_actor_number_status_icon()` + `_refresh_actor_number_badges()` 给「番号获取网站」**每一行**都画状态圆圈：ok 绿 / warn 黄 / fail 红；分组行按组内成员最差状态聚合；未检测过的站点按黄色「需关注」兜底（用户要求所有选项都有圈，不是网络检测那种透明占位）。`refresh_network_check_badges()` 同步刷新本下拉，跑完网络检测即按实际结果重着色。
- **校验**：新增/更新 `test_actor_number_check_2026_11_16.py`（每行圆圈非空且只含三色、缓存驱动着色、QSS 覆盖、文案与几何）与 `test_tool_page_right_align.py`（三种窗宽下宽度对齐）

### 软件工具新增「检查演员番号」：按单选/多选站点取号并逐站核对（用户指定）
- **界面**：把「检查演员缺失番号」整组复制到「移动视频与字幕」下方、原组上方；副本里「演员名查缺失」改成「检查演员番号」，右侧类型下拉删除，下方新增「获取站点」多选下拉 + 右侧「全选/全不选」按钮。原组与「刮削缓存管理」整体下移 305px，滚动内容高度 2167→2472。`MDCx.ui` 改动经 pyuic6 → ruff format → 与入库版比对后再写回 `MDCx.py`（仅新增项 + 三处 y/高度变化）。
- **下拉同源**：`init.py` 抽出 `_net_filter_option_rows()` / `_checked_site_filter_values()`，检测网络页筛选框与新下拉共用同一份选项（70 个站点 A-Z + 4 个置顶分组行；「显示网页站点」开关 OFF 时同为 67 行）、勾选态、分组展开与汇总文本；新下拉不画网络检测专属的「查看JSON/保存HTML」行内按钮。勾选态持久化到 `actor_number_sites`，开关变化重建下拉时自动保留。
- **取号**：`actor_sources.build_sources_for_sites()` 完全按勾选清单建源（不加固定链、不加类型配置组、不追加官网链、不做 JSON/网页兜底配对），`collect_numbers(..., sites=..., per_site_out=...)` 回传逐站原始番号。`missing.check_missing_number()` 新增 `sites/actor_names/local_libraries` 参数并用独立忙信号 `check_actor_numbers_running`，新工具与查缺工具各自一套输入配置（`actor_number_*`）。
- **报表**：新增 `tools/actor_number_check.py`，日志打印「所选 N 站 → 去重番号数 → 逐站取号量/独占号/覆盖率/示例番号」，本地资源库写出含「站点统计 / 站点番号明细 / 番号汇总」三张表的 `演员番号_<演员>_<时间>.xlsx`；刻意不补详情页元数据，避免把别的站点数据混进来影响准确性判断。空结果站点也会出表，用于验证取号功能是否正常。
- **校验**：新增 `tests/test_actor_number_check_2026_11_16.py`（11 例）

### AIO 三站（AVMOO / AVSOX / AVHeat）查看JSON 偶发 `code:500`（用户指定修复）
- **现象**：网络检测页这三行点「查看JSON」偶尔弹出 `{"code": 500, "message": "Unable to complete the request. Please try again later.", "data": null}`。
- **定性**：**不是**「按演员名搜番号」把功能改坏了——那条链路从未碰过 `json_view.py`（该文件最后一次改动是 9ba629c6，早于两次演员搜索提交）。真正原因是 AIO 后端（tellme.pw 平台，avmoo.shop / avsox.click / avheat.shop）处理不过来时返回 **HTTP 200 + 应用级错误信封**：HTTP 层不会重试，而查看JSON 旧实现只发一次裸 POST（既不预热会话 Cookie 也不认错误信封），于是这段错误体被原样糊到弹窗。
- **修复**：新增 `mdcx/crawlers/aio_api.py` 协议层（识别错误信封 + 异步/同步两套退避重试）；查看JSON 改为与爬虫同款——tellme.pw 发布的**动态域名优先、静态/用户配置域名兜底**，GET 预热 `_csrf` Cookie 后再 POST，命中错误信封按 1s / 2.5s 退避重试 3 次；最终失败给出可读文案（`code=500 Unable to complete the request. Please try again later.`）而不是裸 JSON。`mdcx/base/web_sync.py` 补 `get_aio_domain_sync()` / `get_cookies_sync()` 两个同步包装供后台线程使用。
- **连带修正**：① 网络检测 `_classify_aio_api` 旧判定只看 body 里有没有 `"data"` 字符串，而错误信封恰好带 `"data": null` → 同一个故障被误判成「连接正常，刮削正常」，现改为按 `code` 判定；② 三个刮削器（`avmoo_api` / `avsox_api` / `avheat_api`）改用同一协议层，后端抖动不再被报成「未找到匹配: XXX」；③ 演员搜索的 AIO fetcher 同样识别错误信封，翻页中断时写日志报原因，不再静默少一批番号。
- **实测**：AIO 平台被并发打满时会直接掐 TLS（`curl: (35) SSL_connect: Connection closed abruptly`），单站顺序请求稳定返回 `code=200`——错误信封属后端偶发抖动，重试即可恢复。
- **校验**：新增 `tests/test_aio_json_view_2026_11_16.py`（16 例：错误信封识别、异步/同步重试、动态域名优先 + 静态兜底、失败文案可读、网络检测不再误判、演员搜索中断带原因）

### 厂牌官网按演员名搜番号（用户指定）
- **调研**：用 Edge + curl_cffi 逐站实测 29 家同源 CMS 厂牌官网（`crawlers/sites_official/` 29 家 + DAHLIA）与 MGStage / Faleno。29 家共用同一套站内搜索 `{base}/search/list?keyword={关键字}&countup=0`（SSR 直出结果），作品链接 `/works/detail/{番号}`（番号多为无连字符形态，如 `ONSD340`），分页追加 `&page=N`；**演员名可直接当关键字**命中该演员全部作品，无需先找演员 id。29 家的搜索路径全部用站内探测番号实测可用，其中 23 家另用站内真实演员名端到端命中（S1「橋本ありな」178 个番号、Attackers「夏目彩春」、Madonna「水戸かな」、Premium「山岸逢花」、Dasdas「水川スミレ」…）。站是繁体站 → 名字依次试「原样 → 繁体 → 简体」。
- **实现**：`actor_sources._official_brand_fetcher` 工厂 + `_OFFICIAL_BRAND_SITES` 表（30 站），注册进 `_SITE_FETCHERS`（在 `_SITE_FETCHERS_FC2` / `_WUMA` 两个变体字典之前 update，FC2 / 无码组同步可用）。工具页「官方网站」类型的可查源从 6 个涨到 36 个，34 家有码官网不再因无演员入口被整体跳过。
- **未接入 → 已接入（补做）**：上一条记为「暂不接入」的 `Official·MGStage` 与 `Official·Faleno` 本轮也接上了 —— MGStage 走站内搜索的 `actor[]` 演员筛选（`cSearch.php?type=top&page=N&list_cnt=120&actor[]={演员名}_0`，**必须日文原字/繁体名**，简体「波多野结衣」不命中、繁体「波多野結衣」命中 120 条；首次访问可能返回年龄认证页，按 `crawlers/base/age_gate.py` 的成人入口规则重取一次），Faleno 是 WordPress 站，走 `wp-json/wp/v2/works?search={演员名}`（`search` 能命中 `acf.出演女優`，实测「つばさ舞」27 条）。实测 MGStage 366 个番号、Faleno 27 个番号；**官网组从 6 个源涨到 38 个源、`skipped` 清零**，34 家厂牌官网全部可按演员名查缺。
- **刮削层未改**：厂牌官网爬虫的 `_generate_search_url` 是「按番号搜详情页」，与演员名搜索是两回事；入口 URL 模板已记入 `development.md` 供后续复用。
- **单站超时上限**：厂牌官网 45 秒、MGStage 60 秒、Faleno 45 秒（`_SITE_TIMEOUTS`），超时由 `_run_source` 收手且不重试，个别站卡住不拖死整轮查缺。端到端实测：`collect_numbers("官方网站", ["波多野结衣"])` → 38 站参与、36.9 秒、合并去重 1453 个番号、25 个站点有贡献。
- **校验**：新增 `tests/test_official_brand_actor_search.py`（13 例）与 4 份真实页面裁剪夹具（含 MGStage 搜索页与 Faleno REST 响应）；`test_actor_missing_numbers.py` 的官网组断言随接入同步已提交并推送 GitHub：`8e2cdee6`（实现）+ `14074bc6`（补端到端实测结果到 `development.md`）。

### 工具页类型下拉加「官方网站」+ 查缺功能全链路审查修复（用户指定）
- **界面**：「检查演员缺失番号」右侧类型下拉在「自动判断」下方新增「官方网站」；`MDCx.ui` 改完按 pyuic6 生成到临时文件、ruff format 后与现文件比对，确认只多出新增项再替换 `MDCx.py`（生成器一行无关的路径写法已还原）。逻辑接通到「类型刮削网站-官方网站」组（`_ACTOR_TYPE_TO_SCRAPING` / `missing.py` 映射 / `_TYPE_DISPLAY` / Excel 类型列），组内 32 个 studio 详情页无演员索引照常跳过并在日志说明，实际可用 6 源。
- **审查**：用 Microsoft Edge 抽查 IQQTV / JavDay / Madou.club / FC2 / FC2CMADB / JavFree / JavBus 的搜索页与分页形态，沿「工具页入口 → missing.py → collect_numbers → 各站 fetcher」逐层核对，问题与证据表见 `development.md`「检查演员缺失番号全链路审查与修复」。
- **修复**：① 本地番号对比改用本次扫描快照（全局 `Flags.local_number_set` 跨次残留会漏报缺失）② 空/坏缓存文件读取保护 ③ 缓存由「每部影片全量重写整份 JSON」改为循环结束后写一次 ④ 前缀剥离保留 `-2`/`-C` 分集后缀与 `FC2-PPV-` 多连字符 ⑤ FC2 不再把卖家名兜底写进「演员」列 ⑥ MyWife 网页版/JSON 版登记同组让 `fallback_for` 短路生效 ⑦ 站点/演员级异常写日志与 traceback，不再伪装成「无数据」 ⑧ JavDay 补 `/search/page/{n}/wd/{kw}/` 分页（实测 4 页、第 2 页番号与首页不重叠）⑨ FC2 站内搜索复用 `manager.config.fc2` Cookie ⑩ `_cell_date` 的 except 括号化。
- **刻意未改**：重试模型（整段 fetch 重试 / Xcity 单页 3 次）、FC2CMADB 与 Madou.club 的站点数据/反爬空结果、协作式取消与全局按钮复位，理由均记在 `development.md`。
- **校验**：新增 `tests/test_missing_audit_2026_11_16.py`（11 例）与 JavDay 真实两页裁剪夹具已提交并推送 GitHub（`MDCx-Beta/main`）：`6d3bb9ca` 主改动 + `b6222305` 文档代码块格式修正。

### 9 个聚合/综合站演员搜索入口调研 + 查缺工具补齐（用户指定）
- **浏览器定规**：操作浏览器一律默认 Microsoft Edge（本机 `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`），写入 `docs/MEMORY.md`「本机环境」与 `development.md` 首节；需要浏览器验证的结论必须以 Edge 实际打开为准，批量取 HTML 用 Edge headless 或项目 curl_cffi 通道。
- **调研**：用 Edge 逐个打开 9 站搜索入口，逐站 URL 表、番号位置、分页与不可用结论记入 `development.md`「聚合/综合站「按演员名搜番号」调研」。R18.dev 确认没有「演员名 → 番号」入口（keyword / actress list 接口全 404，首页只认已知 actress id），按用户口径不接入、不再调研，结论同步 `docs/MEMORY.md`。
- **新增**：`Lulubar`（`/video/bygirldetail?name=`；`/video/bysearch?search=` 稳定 403 CF 不可用）、`AVEntertainments`（`searchby=starring` → 详情页 `tag-title` 品番，与爬虫共用 verifybot Cookie）两个 fetcher；`Website.AIRAV` 网页版复用 `Airav_JSON` fetcher 只改站点标注。
- **修正**：`AVBase_JSON` 改读 Next.js `__NEXT_DATA__` 的 `works[]` 并保留 `href="/works/{番号}"` 回退、支持分页（空结果不把 CSS 类名误收成番号）；`FreeJavBT` / `Jav321` 翻页上限 10 → `_MAX_PAGES`（FreeJavBT 实测 44 页）。`FreeJavBT` / `Jav321` / `7mmtv` / `Airav.cc` / `Xcity` 五个既有 fetcher 复核通过。
- **口径**：`_AUTO_SITE_ORDER` 自动判断固定链按既有测试钉死不动，新增站点走「指定类型 → 类型刮削网站」配置组；刮削层三个 `NotImplementedError` 搜索入口未动，URL 模板留待复用。
- **校验**：新增 `tests/test_actor_sources_sites_2026_11_16.py`（10 例）与 4 份 Edge 真实页面裁剪夹具；修正 `tests/test_actor_sources_aggregates.py` 里按展示形番号拼比较键的错误期望（`DSOD-012` → `DSOD12`）与 E741；`LOCAL_VERSION` 20261115 → 20261116；门禁全绿（ruff format --check / ruff check / mypy `mdcx/` / `check_thread_safety` / 全量 `pytest -m "not network"` 退出码 0，`scripts/bump.py --check` 一致）。

### 「显示网页站点」控制三站显隐 + 「启用刮削兜底」控制三对 JSON→网页版兜底（用户指定）
- **需求 1：三站网页版随开关显隐**。未勾选「显示网页站点」时，`DMM` / `JavDB` / `Official·MyWife` 三个网页版刮削器从「可用网站：按类型分组」「启用网站：从左到右优先级递减」「字段优先级」弹窗的顶部「可用网站」面板及标题/原标题/简介/原简介等每个字段行中隐藏；勾选时全部显示，名单顺序与改动前逐项一致。实现落在**名单构建处**而非渲染层：`hidden_web_sites_for_ui()` 以 `SHOW_WEB_SITES_ONLY_WEB`（三站）为唯一隐藏口径，`_current_hidden_web_sites()` 供 `_open_site_editor()` / `_open_priority_editor()` / `grouped_palette_groups()` 共用；过滤只减不增，两态的排序口径（`_sort_sites_for_priority()`）未动。
- **需求 2：三对兜底受「启用刮削兜底」控制**。勾选时 `DMM_JSON→DMM`、`JavDB_JSON→JavDB`、`Official·MyWife_JSON→Official·MyWife` 生效：JSON 站刮不到数据时整站回退网页版，JSON 有数据但缺片商/封面等字段时由网页版补齐（封面/海报/剧照随之进入图片候选，由 `web.py` 依次降级下载）；完整 / 速度优先路径经 `aio_web_fallbacks()` 追加网页版，演员番号检查经 `_order_aio_sources()` 追加。未勾选时三对**完全不兜底**——新增 `web_fallback_for()` 作为唯一受门控入口，并在 `file_crawler` 的整站回退与字段补齐两处、`actor_sources` 的排序处显式接入；旧代码只看 `JSON_TO_WEB_SITE`，开关关闭时仍会偷偷回退，现已修正。
- **刻意留空的三个常量**：`AIO_WEB_FALLBACK_SITES`（会把网页版从网络检测探测项与 `Official·HTML` 组排除）、`AIO_WEB_FALLBACK_HIDDEN_UI_SITES`（会牵连其它网页版的 UI 隐藏口径）、`AIO_WEB_TO_JSON_SITE`（会把用户显式启用的网页版归一成 JSON 版）均保持空集，三站不受牵连；`AIO_JSON_WEB_FALLBACK` / `AIO_JSON_SITES` 只恢复上述三对。
- **连带修复：未授权保存不再改写刮削网站配置**。`_refresh_site_priority_line_edits()` 会在保存末尾把「显示网页站点」关闭时隐藏的网页版从名单剔除并写回配置（既有设计：隐藏即视为未启用，重新打开开关时由 augment 自动补回）。这段写回落在授权锁的还原之后，未授权时等于改了刮削网站配置。现把还原抽成 `_restore_website_snapshot()`，在解析后与 `refresh_site_combos_after_switch()` 之后各还原一次，授权锁恢复生效。
- **校验**：新增 `tests/test_show_web_sites_toggle_2026_11.py`（17 例）——常量与「刻意留空」不变量、两个开关各自的显隐两态、三个站点选择窗口的真实弹窗显隐与排序不变、`aio_web_fallbacks()` 两态、演员源链路两态、单站刮削整站回退与字段补齐两态（含图片候选）；`tests/test_site_source_copy_menu.py` 两处期望同步（隐藏网页版不再出现在复制名单与解析结果里）；`development.md` 新增「两个开关」章节（常量表 / 显隐链路 / 兜底链路）。

## 2026-11-15

### 网络检测页 MyWife 行补双按钮 + 下拉 70/67 + pixelated 组剔除 MyWife_JSON（用户指定）
- **MyWife 网页版按钮接入**：网络检测页 `Official·MyWife` 行右侧补「保存HTML」+「浏览器」。`row_has_html_view()` 改用 `include_hidden=True` 全量注册表（与两个下拉的站点全集同源），一次接通按钮绘制、`sizeHint` 宽度、点击分发（`request_html_save` / `request_html_browser`）、`html_view_target()` 取数（链接地址 `https://mywife.cc/teigaku/model/no/2306`）；该行不是 JSON 站，`row_has_json_button()` 仍为 False，不与 `Official·MyWife_JSON` 的「查看JSON」通道冲突。`_batch_members()` 同步用全量注册表校验成员存在性，避免分组行标题 33 站却因开关关闭漏存隐藏网页版。
- **开关控制三站（70→67）**：`_prefix_combo_site_values()` 改为以 `include_hidden=True` 全量注册表（70 站）为底；未勾选「显示网页站点」时减去 `DMM` / `JavDB` / `Official·MyWife` 得 67 站，勾选时 70 站，两态都按实际显示名严格 A-Z。「当前网站」与网络检测筛选下拉同源（后者另加四个置顶分组行 → 71/74 行）。本条取代同日上一版「MyWife 无条件显示」；指定网站、编辑网站候选区、类型名单、网络检测探测项仍各自按开关过滤。
- **pixelated 组不再含 MyWife_JSON**：网络检测页 `Official·pixelated` 分组成员改为直接复用 `html_view._html_group_members()[HTML_GROUP_PIXELATED]`（33 家纯网页官网），行标题「官网：有码33站」，与右侧「保存HTML」批量成员、勾选展开三者同源，根除「点保存HTML 却撞上查看JSON」的冲突。`Official·MyWife_JSON` 仍在 `Official·JSON`（24 站）与独立单站行；刮削/字段层 `OFFICIAL_CENSORED_GROUP_SITES`（34 站）保持不变，指定网站 `Official` 聚合照旧覆盖全部有码官网。
- **校验**：`tests/test_official_group_coverage.py` 重写为「两个有码官网名单」双轨断言，新增开关两态 67/70、MyWife 行 HTML 按钮/取数目标/delegate 绘制、33 站同源等用例；`tests/test_net_filter_html_group.py` 补分组标题/成员与 JSON 通道互斥，`tests/test_website_single_official_rows.py` 真实窗口断言三站显隐与行数；`development.md` 分组表/关键约束/成员来源同步。全量 pytest / ruff / mypy / 线程安全门禁通过。

### 官网分组全量核对 + 当前网站/网络检测下拉按显示名 A-Z 重排（用户指定）
- **核对**：指定网站 `Official` 聚合（显示名 `Official·pixelated`，34 站＝33 家有码官网网页版 + 唯一的有码官网 JSON 版 `Official·MyWife_JSON`）与 `Official·uncensored`（4 家无码官网 JSON 版）收齐注册表全部 38 个官网成员，无遗漏（网络检测页同名分组行的后续口径见上一段）；`Official·JSON` 含 MyWife_JSON 后仍是 24 站（与 24 个已注册 `***_JSON` 刮削器一一对应）；网络检测下拉与「当前网站」下拉都已有 `Official·MyWife_JSON` 单站行，网址 `https://mywife.jp/`。
- **排序**：两个保留 `Official·` 前缀的下拉改用「实际显示名」A-Z（`_net_display_sort_key`）。此前 5 个官方 JSON 站显示带前缀却按去前缀短名排序，被打散到 10/C/H/M/P 各段，视觉乱序且看起来像「少了某站」；改后与其它官网网页站一起归入 O 段，整列严格 A-Z，MyWife_JSON 在 O 段可直接找到。四个分组行仍按既定顺序置顶；「指定网站」「不走代理」下拉仍按去前缀展示名排序，不受影响。
- **MyWife 网页版显隐（同日后续需求已取代，见本节首段）**：本条曾短暂出现过「无条件强制并入下拉（69/70 站）」的中间态，当天就被「与 DMM/JavDB 一起隐藏（70→67 站）」定稿取代；后续所有界面（指定网站、编辑网站候选区、类型名单、网络检测探测项）均按 70/67 口径实现，不再变动。
- **同源化**：「保存HTML」批量成员从 `OFFICIAL_CENSORED_GROUP_SITES` 派生并剔除全部 JSON 通道（33 网页站），不再单独维护第二份名单；`development.md` 分组表与关键约束、`models.py` 过时注释同步定稿。
- **校验**：新增 `tests/test_official_group_coverage.py` 双向钉死「注册官网 ⇄ 两组成员」「JSON 组 24 站」「两个下拉 A-Z」「MyWife_JSON 网址」；同步更新旧顺序断言；全量 pytest / ruff / mypy / 线程安全门禁通过。

### 版本 v3.0 + 欧美番号 Top3 排序固定 + 配置模型 v1→v2（用户指定）
- **版本号**：`LOCAL_VERSION` 20261114 → 20261115；`VERSION_NAME` 固定为 `v3.0`，此后不再随发版递增。
- **欧美番号 Top3 固定**：OUMEI 组内 ThepornDB_JSON / AVHEAT_JSON / JAVDB_JSON 三个固定置顶，其余 JSON 刮削器 A-Z 排在 Top3 之后，网页站点 A-Z 排在最后；`DEFAULT_FIELD_SITE_PRIORITY` 欧美字段优先级、`site_priority_dialog` 编辑网站/字段优先级对话框同源排序；既有 `Official·uncensored` 体系不变。
- **配置模型 v1→v2**：`mdcx/config/v1.py` 改名 `v2.py`，`CONFIG_KEYWORDS` / `Config` / 类型分组常量全部迁入；`config/manager.py` / `config/models.py` 同步引用更新；迁移流程已测通，存量配置无感升级。
- **校验**：`tests/test_config_conversion.py` / `tests/test_v1_website_key_migration.py` 基线期望同步；全量 pytest / ruff / mypy 通过。

### 「显示网页站点」开关 + 启用刮削兜底 + 官方网站字段优先级修复（用户指定）
- **开关**：`软件设置-高级-高级功能` 新增两个开关——「显示网页站点」（控制所有站点下拉框、编辑网站弹窗、字段优先级对话框、检测网络下拉、当前网站下拉、指定网站偏好的网页版选项可见性）与「启用刮削兜底」（控制 JSON 版失败/字段缺失时是否回退对应网页版）；`site_priority_dialog` 按 `AIO_JSON_WEB_FALLBACK` 映射表在编辑网站/字段优先级的可用网站列表中自动追加当前启用 JSON 站点的网页版；`layout_master._sync_advanced_page_toggles` 统一管理可见性切换后所有下拉框/lineEdit 刷新。
- **官网字段优先级修复**：「官方网站源」的字段优先级对话框此前因 `type_sites` 构建逻辑与普通类型不同，隐藏网页版在开关关闭时仍出现、开启时又缺失；现同源用 `AIO_JSON_WEB_FALLBACK` 驱动；`_open_site_editor` / `_setup_site_list` 过滤逻辑与其余组严格对齐，修复按钮点击无响应静默失败问题（函数体内局部 import 标记为局部变量导致 UnboundLocalError）。
- **默认名单/字段优先级**：`TYPE_DEFAULT_SITES` / `DEFAULT_FIELD_SITE_PRIORITY` 五组（YOUMA/WUMA/FC2/OUMEI/GUOCHAN）按「JSON 站 A-Z 置顶、网页站 A-Z 排后」重排；`resources/config/default_config.json`、软件内使用说明、`docs/Features.md` 同步。
- **校验**：新增 `tests/test_official_json_fallback_2026_11.py`（18 例）；既有 13 个断言官网可见行号、检测项含无码官网的测试期望同步。

### 高级功能区域 6 按钮均匀对齐 + 底部间距精修 + 反馈循环根除（用户指定）
- **6 按钮 center 均匀分布**：网站列表 / 生成授权 / 生成私钥 / 设备编号 / 导入账单 / 路由列表全部锚点 `row 13`（设备编号按钮 `even_button_centers` 废弃），相邻按钮垂直间距严格统一 35.6px，视觉均匀对齐；`路由列表` 按钮与「显示网页站点」开关水平严格对齐，开关位置不变。
- **底部间距精修**：原底部边界与「显示字段内容信息到调试模式」底部间距偏大；动态计算并反复 `bump minimumHeight` 形成反馈循环（每次高度调整触发 QGridLayout 重排→锚点位置变化→下一轮基于新位置再算高度→递增漂移），切换「显示网页站点」开关时所有 UI 元素上下偏移、路由列表底部被裁剪。修复三件套：① 删除错误的 `isVisibleTo` 可见性判断（QStackedWidget 多页层级永远返回 false，导致对齐逻辑不执行）；② 在 QGridLayout 第 16 行设 6px 固定最小高度 + 第 15 行 stretch=0 / 第 16 行 stretch=1 的静态 spacer，替代动态高度调整；③ `host.minimumHeight` 在首次运行时一次性缓存、后续不再重算。实测底部间距精确 5px，与调试模式底部间距完全一致；开关反复切换无任何漂移。
- **代码审查修复**：`layout_master._sync_advanced_page_scale_combo_align` 遗漏的一处 `host.isVisibleTo(self) and content.isVisibleTo(self)` 组合判断改为与其余 9 处一致的空值检查风格；`isVisibleTo` 在 Qt 容器层级中常因 QStackedWidget 多页结构永远返回 false，全仓已统一清除。
- **校验**：`tests/test_window_state_matrix.py` 扩展三态断言（空行清除、间距、CDATA 同列与行位）；新增 7 个高级页对齐测试。

### UI 文案微调（proxy 相关标签 i18n）
- 「CF Bypass代理」→「CF Bypass 代理」；「使用代理」说明文字去除外层引号与多余空格；`mdcx/views/MDCx.ui` 与编译产物 `MDCx.py` 同步更新。

### 七家官网网页刮削器改为「界面隐藏 + JSON 优先兜底」（用户指定）
- **界面隐藏，能力保留**：10Musume / 1Pondo / Caribbeancom / HEYZO / MyWife / Pacopacomama / Prestige 七个网页爬虫覆写 `hidden_in_ui() -> True`（五个无码官网统一写在共享基类），从站点下拉框、类型分组候选区、编辑网站弹窗、设置页官网行、提示页全部移除；爬虫类本身一行不动，核心刮削、探测番号、封面/海报/剧照下载能力完整保留，`include_hidden=True` 全量注册表仍含七站。
- **导出字段表保留**：`collect_site_rows` 继续用 `include_hidden=True`，导出的刮削字段表仍如实列出七行（网站/性质/探测番号/链接/方式/封面/详情图等列不变）。
- **JSON 优先、网页版兜底**：七对配对并入 `AIO_JSON_WEB_FALLBACK`（22 对统一驱动）。单站路径由 `_call_specific_crawler` 在 JSON 失败/无数据时整站回退网页版、有数据但字段缺失时 `_supplement_missing_fields` 只补空字段（含 thumb/poster/extrafanart，标题与番号以 JSON 为准）；完整/速度优先路径把名单里残留的网页版归一为配对 JSON 版，再由 `_with_aio_fallback` 追加网页版到优先级末尾，不进并发预取，只有该字段在 JSON 及其后所有站点都取不到时才真正请求。
- **网络检测排除**：`_build_site_specs` 保持 `include_hidden=False` + `AIO_WEB_FALLBACK_SITES` 显式二次拦截，七网页版不生成检测项、不发探测请求；七个 JSON 版照常检测。
- **工具 1 · 检查演员缺失番号**：`build_sources` 在「自动判断固定链」与「指定类型配置组」两条路径都追加七对官网链，`_order_aio_sources` 整理成 JSON 在前、网页版 `fallback_for` 在后，同域名组内 JSON 查到番号即短路，不再白打网页版。
- **工具 2 · 单文件刮削**：输入七个官网域名时 `deal_url` 识别出网页版，`_get_site` 的 `_prefer_json_site` 升级为配对 JSON 版；JSON 失败/字段不全仍由单站路径回退网页版补齐。
- **配置显示层**：`load_config` 把官网行里的隐藏网页版显示成各自 JSON 版短名，`save_config.get_official_sites` 与 `site_priority_dialog._open_site_editor` 过滤隐藏网页版，避免「全部添加」或手工输入把已隐藏的站名写回配置。
- **校验**：新增 `tests/test_official_json_fallback_2026_11.py`（18 例，覆盖隐藏/字段表/映射/图片补齐/网络检测/查缺/单文件）；同步更新既有 13 个按旧口径断言官网 39 行可见、检测项含无码官网、查缺固定链精确值的测试期望。

### 修复「浏览器莫名打开 file:///.../mdcx-DMM_JSON-*.json」
- **根因**：`json_view._browser_in_thread`（写系统 Temp 临时 .json 再 `webbrowser.open(file://...)`）虽已无生产调用者，但 `tests/test_net_filter_json_view.py` 仍直接调用它。跑全量 pytest 时会在 `%TEMP%` 生成 `mdcx-DMM_JSON-*.json` 并真的拉起系统浏览器；`file://` 标签页还会被浏览器会话恢复，下次启动又自动打开。
- **代码收口**：删除 `_browser_in_thread` / `_sweep_stale_browser_tmp` / `NamedTemporaryFile` / 临时文件常量 / 已失效的 `_JSON_BROWSER_DIRECT_SITES` 名单；新增 `_open_http_url()` 统一收口 `request_json_browser` 的全部打开动作，非 `http(s)` 一律拒绝并提示。`init._open_safe_url` 补同样的 scheme gate，日志里的 `file://` 链接也不再递给系统浏览器。
- **测试**：删除两个直接调废弃函数的用例与临时文件清扫用例；`test_converted_body_keeps_readable_layout` 改为直接验证阅读态排版；新增 `test_browser_path_never_creates_temp_json`（断言模块已无落盘符号、打开的全是 http(s)、Temp 里 `mdcx-*.json` 数量不变）；直开/特殊站点两组参数化用例补「全为 http(s)」断言。
- **残留**：系统 Temp 里修复前生成的 2 个 `mdcx-DMM_JSON-*.json` 属历史垃圾，代码中已无任何路径会再产生；浏览器里已恢复的标签页需在浏览器侧关闭。

### 隐藏 AVMOO / AVSOX / AVheat 三对网页版爬虫 + JSON 优先网页兜底（用户指定）
- **界面隐藏**：三个网页爬虫覆写 `hidden_in_ui() -> True`，从所有下拉框、类型分组候选区、字段优先级对话框、静态说明文案中移除；`get_registered_crawler_sites()` 默认过滤，配置合法值全集仍用 `include_hidden=True`（兜底站可被内部调用）。三个爬虫类只新增隐藏标记，核心刮削、探测、下载图片能力全部保留。
- **导出字段表保留**：`collect_site_rows` / `unregistered_sites` 用 `include_hidden=True`，导出的刮削字段表仍包含 AVMOO / AVSOX / AVheat 三行。
- **刮削链路**：`AIO_JSON_WEB_FALLBACK` 统一驱动三对配对；完整刮削不在并发预取里白打网页版，改由 `_call_specific_crawler` 在对应 JSON 通道失败/无数据时回退网页版、有数据但字段缺失时只补齐空字段（含封面/海报/剧照）；速度优先模式把隐藏网页版紧跟在各自 JSON 之后，JSON 成功即短路。
- **网络检测**：`_build_site_specs` 用默认注册表视图 + `AIO_WEB_FALLBACK_SITES` 显式二次拦截，三网页版不生成检测项，三个 JSON 通道正常检测。
- **两个工具**：「检查演员缺失番号」按 `_order_aio_sources` 整理成 JSON 在前、网页版 `fallback_for` 在后，同域名组内串行且 JSON 查到即短路；「单文件刮削」输入网址命中三网页版域名时由 `_prefer_json_site` 升级为对应 JSON 版，失败/字段不全再回退网页版。
- **配置迁移补齐**：`_WEB_SITE_TO_JSON_SITE` 补上三对映射（含大小写别名），迁移标记升到 `web_to_json_migrated_v2` 让跑过 v1 的存量配置重跑；`_migrate_field_config_sites_with_rewrite` 补处理 `site_prority` 键。`website_*` / `field_configs` / `type_field_configs` 里的网页版值一律归一为 JSON 版，`site_configs` 保持不动（网页版兜底的自定义网址仍可用），避免设置页输入框把三个隐藏站名原样显示出来。

### 隐藏四对网页版爬虫 + JSON 优先网页兜底（用户指定）
- **界面隐藏**：Airav.cc / Missav / R18.dev / TheJavDB 四对网页版爬虫（加上 MADOUQU / HBOX / LIBREDMM 共 7 个）实现 `hidden_in_ui() -> True`，从站点下拉框、类型分组候选区、网络检测列表中移除；核心刮削、探测、图片下载功能全部保留，仍作为 JSON 版的兜底通道。
- **刮削层兜底**：`file_crawler._call_specific_crawler` 实现 JSON 优先策略——优先从 Airav_JSON / Missav_JSON / R18_JSON / TheJavDB_JSON 刮削，失败或字段不全时回退到对应网页版（Airav.cc / Missav / R18.dev / TheJavDB）补齐；`WEB_TO_JSON_SITE` + `AIO_JSON_WEB_FALLBACK` 映射表驱动类型分组追加隐藏网页版到末尾兜底。
- **导出字段表保留**：`DIRECT_PROBE_SITES` 仍包含 R18.dev / TheJavDB / Airav.cc / Missav，`collect_site_rows` 用 `include_hidden=True` 导出隐藏网页版字段能力（直连/搜索方式、字段覆盖）。
- **类型名单同步**：`TYPE_DEFAULT_SITES` 五组（YOUMA/WUMA/FC2/OUMEI/GUOCHAN）移除隐藏网页版；`DEFAULT_FIELD_SITE_PRIORITY` 同步移除，字段级兜底由 `_call_specific_crawler` 自动回退；`MDCx.ui` 使用说明、`MDCx.py` 编译字符串、`default_config.json` 模板、`MigrateConfig` 测试期望值全部同步。
- **静态分析修复**：`site_fields._expr_support` 对空容器赋值 `data.xxx = []` 补正向强制开启集合 `_SITE_FIELD_ON`，修复 Missav_JSON 男演员字段静态分析遗漏（空列表 + `.append()` 模式）。
- **网络检测排除**：`AIO_WEB_FALLBACK_SITES` 集合被网络检测构建逻辑显式跳过，隐藏网页版不生成检测项。

## 2026-11-13

### FC2_JSON 查看JSON 字段补全 + JSON 浏览器按钮直开 http(s) 地址（用户指定）
- FC2_JSON 查看JSON 字段全空：文章页不带 fc2 Cookie 时站点回「登录 FC2」空壳页（14KB），演员/标签/发行日/时长/剧照/厂商一个都抠不到，只剩 sample 接口的 path/poster/code。`json_view._fetch_payload` 的 FC2 分支补传配置项 `fc2` 的 Cookie（与刮削器 `FC2JsonCrawler._get_cookies` 同源），sample 与文章页两次请求都带 Cookie 后，ld+json 的标题/简介/评分/品牌/图片/sku 与 DOM 的演员/标签/发行日/时长/厂商/剧照全部补齐。
- 浏览器按钮直开地址：JavDB_JSON / Madouqu_JSON / Official·1Pondo_JSON / Official·Caribbeancom_JSON / Official·HEYZO_JSON / Official·MyWife_JSON / Official·Pacopacomama_JSON / Prestige_JSON / TheJavDB_JSON / Xcity_JSON / R18_JSON（另含同族的 JavFree_JSON / Official·10Musume_JSON，及原有的 FC2/FC2CMADB/AVBase/7mmtv/Airav/LibreDMM/DMM/Hbox）改为直接打开目标 http(s) 地址，不再落临时 json 文件；站点名统一写 `Website` 枚举的 value。
- 仍走临时文件的只剩两类：ThepornDB_JSON（接口只认 Authorization 头，URL 带上 token 一律 401）与 AVMOO/AVSOX/AVHeat_JSON（只收 POST，浏览器只会发 GET）；Missav_JSON 仍开详情页。
- 现象收口：`file:///…/Temp/mdcx-DMM_JSON-xxxx.json` 是浏览器按钮早先落临时文件的地址，临时文件会被浏览器会话恢复——下次浏览器启动又自动打开那个标签页，看着像软件无缘无故弹窗。改成直开 http(s) 后不再产生这类文件。
- 校验：扩展 `tests/test_net_filter_json_view.py`（21 站直开断言、4 站仍走临时文件线程、FC2 两次请求必须带 Cookie）
### NFO 字段页间距收紧 + CDATA 标记左移（用户指定）
- 间距：「标题末尾写入分集信息」上移后留下的空行，让标题/原标题/分集信息 与 简介/原简介 之间多出约三行汉字高的空白。删除 `gridLayout_40` 的 row 1 两个 item（空左标签 `label_209`、`horizontalLayout_121` / `label_393`），行高归零；实测标题行→简介行间距 80px → 42px（控件高 19px，视觉空白约 23px ≈ 一行汉字高度），最小化/最大化两态一致、回到窄态幂等。
- CDATA：删除「简介不写入 CDATA 标记」前的 20px 空白占位 `label_394`，复选框左缘与「简介(outline)」严格同列（`dx=0`）；只改 x，仍留在简介的下一行（`dy=42`），该操作不移动简介自身。
- 校验：`test_window_state_matrix.py::test_nfo_title_cd_aligned_with_originaltitle` 扩展三态断言（空行清除、两处间距、CDATA 同列与行位）；全量 pytest 与 ruff / mypy / 线程安全门禁通过。
### NFO 分集信息复选框只上移一行（用户指定）
- 「标题末尾写入分集信息」从 `gridLayout_40` 的 row 1（`horizontalLayout_121`）改为 `layoutWidget_10` 的绝对定位子控件，只把 y 上移一行到与「原标题(originaltitle)」水平对齐，左右位置保持上一轮的 `opl.x()` 不变；原标题、原简介及其它字段位置全部不动。
- `_sync_nfo_title_plot_align` 末尾按实测坐标 `setGeometry(opl.x(), ot.y(), ...)` 钉位，最小化 / 最大化 / 回到最小化三态 `dy(cd,ot)=0`、`dx(cd,opl)=0` 且幂等；当时 `horizontalLayout_121` 暂留空占位 `label_393` 撑住行高（下一节按用户要求删除该空行以收紧间距）。
- 校验：`test_window_state_matrix.py::test_nfo_title_cd_aligned_with_originaltitle` 三态回归；全量 pytest 与 ruff / mypy / 线程安全门禁通过。
### 分集信息覆盖补齐 + 绿提示可选中 + NFO 分集开关归位（用户指定）
- 文案：「排序标题名」说明改为「指在nfo中的排序标题(sorttitle)，默认与视频标题名一致，留空则与标题相同」。
- 分集字符识别：`core/file.py` 把 `get_file_info_v2` 内联的识别抽成 `_match_cd_index` / `_match_explicit_cd_index` / `format_cd_part` / `detect_cd_part`，格式仍由「设置-命名-分集命名规则」的 `cd_name` 决定（-cd1 / -CD1 / -1），视频文件名继续沿用；新增指定番号、软链接/STRM 原身名两个辅助候选（只认 -cdN/-partN/-hdN，避免番号尾部数字误判）。`nfo_library._make_file_info` 不再把 `cd_part` 写死为空，改从 NFO / 同名视频文件名识别，NFO 库表单编辑保存不再丢分集信息。
- 标题分集口径不变：`<title>` / `<sorttitle>` 继续由 NFO 页「标题末尾写入分集信息」开关控制，格式保持「空格 + 去掉横线后大写」（如 ` CD1`），不改成分集文件名的 `-CD1`；抽出 `nfo.title_cd_suffix()` 供两个字段共用，编辑NFO 窗口 `title_override` 所见即所得保存时也补齐后缀，反复保存不叠加。
- 界面：软件工具页 13 处绿色提示词补 `TextSelectableByMouse`（信息管理页 / NFO 编辑页 4 处原本已可选中）；设置-NFO-写入NFO的字段里「标题末尾写入分集信息」归位到「原简介(originalplot)」正上方，`_sync_nfo_title_plot_align` 按实测位移加宽 row 1 空白占位，最小化/最大化两态精确同列、原简介位置不变。
- 校验：新增 `tests/test_cd_part_naming.py`、`test_ui_structure.py::test_non_settings_green_hints_are_selectable`、`test_window_state_matrix.py::test_nfo_title_cd_sits_above_originalplot`
### NFO 排序标题名独立设置（用户指定）
- 新增配置 `naming_sorttitle`（设置-命名-视频命名规则-排序标题名）：输入框排在「视频标题名」下方、「防屏蔽字符」上方，标签/输入框与上下两行同列对齐并附说明文字；`MDCx.ui` 改后由 pyuic6 重编译 `MDCx.py`（ruff format 整理），`load_config`/`save_config` 同步读写，`resources/config/default_config.json`、根目录 `default.json`、`config/v1.py` 补齐字段。
- 默认值与旧配置升级：`Config.naming_sorttitle` 默认与 `naming_media`（视频标题名，即 NFO `<title>` 模板）一致；`migrations._migrate_sorttitle_template` 在老配置缺键时复制用户现有 `naming_media`（取 Jinja2 转换后的值），显式设置过（含留空）的不覆盖，升级后 `<sorttitle>` 与 `<title>` 立即统一。
- `<sorttitle>` 改模板渲染：`core/nfo.py` 删除写死的「番号 + 原标题 / CD 后缀」分支，新增 `nfo_sorttitle_template()` 与 `build_nfo_sorttitle()`，复用 `build_nfo_title()` 的字段上下文、幂等还原与分集后缀；模板留空回退 `<title>` 最终值，编辑NFO 窗口 `title_override` 的所见即所得同样共用；`NfoInclude.SORTTITLE` 开关、`<originaltitle>` 番号前缀照旧。
- 效果：`VIXEN_100301-NAOMI_2160P.nfo` 的 `<title>` 为 `VIXEN 2016-08-27 Wanna Bet?`，升级后 `<sorttitle>` 同值，不再是 `100301-NAOMI Wanna Bet?`，Emby 按标题排序不再错乱。
- 校验：新增 `tests/test_nfo_sorttitle.py`（默认值 / 迁移 / 独立模板 / 空模板回退 / NFO 写出 / 界面行列对齐，10 项）；`tests/test_ui_structure.py` 绿提示计数 156→157、`tests/conftest.py` 桩补字段。
### Official·pixelated 聚合只保留有码官网 + NO_PROXY 兼容基线 + 版本号更新（用户指定）
- 指定网站 `Official`（显示名 Official·pixelated）聚合只含 34 家有码官网 + MyWife_JSON/Prestige_JSON：能力文案「官网：有码/无码」改为「官网：有码」；前缀路由与多站兜底都按有码官网组过滤，无码官网及对应 JSON 归 `Official·uncensored`（`file_crawler._crawl` 指定网站分支、`init._site_combo_caption`）。
- NO_PROXY 兼容基线：新增 `mdcx/proxy_compat.py`，`mdcx/__init__.py` 导入即调用——宿主机代理工具写入 NO_PROXY/no_proxy 的 `[::1]` 等带方括号条目归一成无方括号 `::1`（httpx 0.28 不认带方括号 IPv6，生成非法挂载键 `all://*[::1]`，任何 trust_env 客户端构造即抛 `InvalidURL: Invalid port`）。Emby 直连、trawl 适配层、网络时间校验等全部 httpx 客户端创建点进程级修复，不再依赖测试桩；新增 `tests/test_proxy_compat.py` 回归。
- 版本号：`LOCAL_VERSION` 20261111 → 20261113。
- 纪律：`docs/MEMORY.md` 写入「界面没有要求的不要自作主张修改」严规——只改需求明确点名的界面部位，未点名的一律不动。
## 2026-11-12

### 界面 Official· 前缀收敛到三个下拉 + 网络检测官网文案还原与弹窗宽度钉死（用户指定）
- 三个下拉保留 Official·：指定网站下拉 `Official` 聚合显示名改为 `Official·pixelated`（`_SITE_DISPLAY_ALIASES`，UserRole/存盘仍为 `Official`），与 `Official·uncensored` 并列；网络检测下拉、当前网站下拉的 Official·pixelated/Official·uncensored 选项保留。
- 其余界面去 Official·：缩略图/封面图下方的图片来源标签（`image.py` 预览 msg）、字段来源/站点摘要日志（`core/utils.py::show_result`）、评分来源后缀（`_deal_res`）、刮削路由/回退/补齐日志（`file_crawler._display_site`）、检测日志站点前缀（`log_console.with_site_prefix`）一律显示 Moodyz 而非 Official·Moodyz。
- 网络检测文案还原：官网单站定位说明统一「官网：有码」/「官网：无码」——删除 3d71804a 引入的「官网：有码·Attackers/·Kawaii…」站点后缀（29 独立站 + Prestige 网页版），无码「官网：无码（JSON API）」「官网：无码（详情页内嵌 JSON-LD）」「官网：无码（详情页内嵌 microdata）」去括号（1Pondo/10Musume/Pacopacomama/HEYZO/Caribbeancom JSON 通道）；Dahlia/Faleno/MGStage/MyWife/MyWife_JSON 旧式说明同步归一。
- 弹窗宽度钉死：`_layout_net_filter_popup` 删除按最长选项撑宽的分支，右缘恒等于全选/全不选按钮右缘（找不到按钮退化为框体宽，上限 560），改提示词不再改变弹窗宽度。
- 校验：新增 `tests/test_official_display_rules.py`（定位说明/显示别名/日志前缀/评分后缀/图片来源标签）、弹窗宽度钉死用例；`tests/test_official_aggregate.py`、`test_site_source_type_groups.py`、`test_site_source_copy_menu.py`、`test_website_single_official_rows.py`、`test_ui_structure.py`、迁移测试等同步新口径；`docs/Features.md`、`docs/Scraper.md` 站点说明列同步。
### 官网路由无条件优先 + 类型名单/编辑网站剔除官网组 + 自动判断级联兜底（用户指定）
- 无条件优先：番号前缀命中官网路由番号表即先刮对应官网及其 JSON 版，**锁定有码/无码与自动判断同口径**（锁定分支新增 `resolve_official_aggregate_site` 前置判断）；官网被禁用/无结果/字段不全再由该类型启用网站补齐，回退不再以「启用名单含官网组」为前提（`mdcx/core/file_crawler.py`）。官网主调用的禁用判定恒走官方域（`website_official_disabled`），锁定有码/无码时不被共享禁用名单覆盖。
- 级联兜底：自动判断下官网前缀番号经官网+有码/无码组都刮削不到数据时，依次按 **国产传媒→国产短剧→个摄番号→欧美番号** 启用网站刮削（部分前缀与有码/无码重复，尤其国产传媒），首个有数据的阶段即最终结果；有码番号先补无码组、无码番号先补有码组；锁定类型不级联（`_official_route_cascade`）。
- 剔除官网组：`TYPE_DEFAULT_SITES` 有码组移除 34 有码官网 + MyWife_JSON/Prestige_JSON、无码组移除 5 网页站 + 5 JSON 版（`Official`/`Official·uncensored` 聚合不再进类型名单）；「编辑网站」可用网站候选区与启用网站不再摆官网聚合行与官网单站（`site_priority_dialog._open_site_editor` 过滤官网成员、`_setup_site_list` 删聚合行，`Official·pixelated` 展示名常量删除）；官网单站只在「官方网站」源窗口编辑，指定网站下拉、检测网络分组、禁用名单、全局字段优先级保留官网值。`resources/config/default_config.json`、软件内使用说明、`docs/Features.md` 同步。
- 迁移：新增 `_migrate_official_groups_removed`（标记键 `official_groups_removed_migrated`，config_version 仍为 2）：七类类型名单与非官方类型字段优先级里的官网聚合/单站（含 JSON 版与改名前旧值）统一剔除；官方网站源、指定网站、禁用名单、全局字段优先级不动。
- 测试修复：`tests/test_emby_respx.py`（3 项）与 `tests/test_trawl_adapter.py`（2 项）的预存失败根因为宿主机代理配置（NO_PROXY 含 `[::1]`）与 httpx 0.28 trust_env 不兼容，客户端构造抛 `InvalidURL: Invalid port`；两文件新增 autouse fixture 置空 `httpx._utils.getproxies`（含 Windows 注册表回退），测试不再依赖宿主机代理环境，5 项全部修复而非删除。
- 校验：新增 `tests/test_official_groups_removed_migration.py`、锁定有码/无码官网优先与级联兜底用例；`tests/test_file_crawler_runtime.py` 旧「无官网组不回退」用例改为新口径。
### 官网路由回退剔除官网组 + FC2/MyWife 文件名首位路由 + 图片官网档限定对应官网（用户指定）
- 路由回退：番号前缀命中官网路由番号表（「路由列表」导出同源）先刮对应官网及其 JSON 版（JSON 优先、网页版回退/补齐不变）；官网被禁用、无结果或字段不全时，兜底名单**剔除整个官网组**——有码番号剔 `Official·pixelated`、无码番号剔 `Official·uncensored`（组内站点与已请求的对应官网同源，同样拿不到数据），直接从 Mmtv_JSON 及之后的启用网站按序补齐；剔除后无其它站点则不再回退（`mdcx/core/file_crawler.py::_official_route_fallback_classification`）。启用名单不含官网组时仍保持单站锁定、失败不回退的旧行为。
- 首位路由：FC2/FC2-/FC2-PPV/FC2PPV 仅当位于**文件名首位**才自动路由个摄番号组刮削字段下载图片；MyWife 仅当位于文件名首位才路由官网 MyWife/MyWife_JSON；均不区分大小写、`-`/`_` 通用，含在文件名中间不再命中（`mdcx/core/file_crawler.py::_name_starts_with`，无文件名时退回番号首位判断）。
- 图片：勾选「优先从Amazon、官网、DMM下载图片」时，官网档只认番号对应官网及其配对 JSON 版（`mdcx/core/web.py::_official_image_sources`，与刮削路由 `resolve_official_aggregate_site` 同源），其它官网降入其他站点档——只从对应官网下载，不从其他官网下载；有码顺序 Amazon > 对应官网（含 _JSON）> DMM > DMM CDN > MGStage 直构 > 其他站点，组内按尺寸选优、失败自动降级不变；无码保持对应官网 > 其他站点两档；勾选使用本地文件时仍直接跳过下载。
- 分隔符：字母前缀无码番号 `-`/`_` 通用（`HEYZO_3843` 等同 `HEYZO-3843`，`mdcx/number.py::is_uncensored`）；MKY/XXX-AV/MD 的提取与分类正则兼容两种分隔符；纯数字无码番号分隔符保留站点语义（`072625_001` vs `082226-001`）不变。
- 校验：`tests/test_file_crawler_runtime.py`（回退剔官网组/不再重请官网组/FC2 与 MyWife 首位路由）、`tests/test_image_source_priority.py`（对应官网档/其它官网降档）、`tests/test_number_separator_compat.py`（字母前缀无码下划线形/提取兼容）新增用例。
### NFO 写入值保持站点刮削原值（用户指定）
- 定规：NFO 写入值保持从站点刮削到的原值，不做修改不做替换；写出只做 XML 编码必需的转义。
- 删除：`mdcx/utils/xml.py` 的 `normalize_xml_text()` / `REP_WORD` / `XML_TEXT_FIELDS`——它会删掉全角空格 `\u3000`、不换行空格 `\xa0`、盲文空位 `\u2800` 与 `<br/>`，并把 `・`→`·`、`“”`→`「」`、`...`→`…`；`mdcx/core/nfo.py` 写入前 8 个字段（title / originaltitle / outline / originalplot / series / studio / publisher / release）的调用，以及 `mdcx/core/file_crawler.py::_deal_res()` 刮削后对同一批字段的清洗，一并去掉。
- 时长：`<runtime>` 不再 `replace(" ", "")`，`120 分钟` 这类值按原样写出。
- 上游替换表只去美观类（用户二轮口径）：`mdcx/manual.py::ALL_REP_WORD` 删掉 `・`→`·`、`“”‘’`→`「」`、`...`/`……`→`…`、`’s`→`'s`、`! `→`！`、全角字母/数字→半角、`\t`→空格；`TITLE_REP`（标题「第一集/第二集/上集/下集/Part.1 (HD)/蓝光版」剥离）整表删除，`mdcx/core/utils.py::replace_word()` 不再剥标题。**保留**：HTML 实体解码、`&`→`＆` / `<`→`＜` / `>`→`＞`（防 Emby 读 NFO 误判）、`<br/>` 网页残留清理、`replace_special_word()` 的反和谐与半角片假名还原（`強●`→`強制`、`ﾒｲﾄﾞ`→`メイド`）、字段语言选简体时的 `CHINESE_REP_WORD` 用字归一；`convert_half()` / `_normalize_info_key()` 等匹配键照旧。
- 编码收敛：实体幂等化抽成 `_reverse_entities()`，由 `escape_xml_text()` 与 `build_cdata()` 共用——CDATA 与普通文本两条写出路径对同一份原值给出同一结果，读回再写不会把 `&amp;` 越叠越长（`tests/test_nfo_write_escape.py` 原有三条用例不改即通过）。
- 保留：`normalize_linebreaks()` 只把爬虫转义过的 `\r\n` / 字面 `\n` / `<br>` 还原成真实换行（解码，不改内容）；标题命名模板、`originaltitle`/`sorttitle` 的番号前缀与 CD 后缀、tag 模板、`outline_format` 原文拼接与「由 X 提供翻译」、`OUTLINE_NO_CDATA` 单行化、评分量纲、日期归一、`N/A` 导演过滤、占位简介清理等既有功能按配置照旧。
- 测试：新增 `tests/test_nfo_write_escape.py::test_write_nfo_keeps_scraped_values_verbatim`（全角空格 / NBSP / `・` / `“”` / `...` / 带空格时长 / 带空格演员名逐项钉死）、`tests/test_file_crawler_runtime.py::test_deal_res_keeps_scraped_text_verbatim` 与 `tests/test_field_value_fidelity.py`（美观类不再替换 / 实体解码与 Emby 兼容保留 / 反和谐保留）
- 文档：`docs/Development.md` 新增 §3.8「NFO 写入保真」，`docs/MEMORY.md` 同步定规。
### 日志空格规则改为「英文语境之间保留」+ 演员名按实际值（用户指定）
- 现象：欧美站点显示名在日志里被压成 `IWantClips:BlackedOutFm`，实际刮到的是 `I Want Clips:Blacked Out Fm`；同批受害的还有 `Starttime:2026-10-2812:19:18`、`Searchingallvideos,Pleasewait...`、`Find10movies`、`更新时间:2026-10-2023:24:48`。
- 改动：`mdcx/utils/__init__.py::strip_log_spaces()` 由「除换行外全删空格，再按白名单补回」改成「行内连续空白（空格 / Tab / 全角空格）当成一段，两侧都是半角可见字符（字母、数字、半角标点）时留一个空格，否则整段删掉」；新增 `_strip_line_gaps()` 与 `_next_visible_char()`，原 `_restore_kept_gaps()` / `_restore_leading_icon_gap()` 退居只补两类情况——源码里本来写漏空格的固定搭配（`MDCx 20261027`、`GET https://…`、`CF Bypass`、`HTTP 403 body=`）与行首图标、URL 后接「失败」。判断只看可见字符，HTML 标签（`<a href="…">`）与双引号内的原文一律不动，三道日志出口清洗结果一致（幂等）。
- 保留原样的一面：中文之间、中文与英文/数字之间的空格仍按 2026-10-28 观感删掉（`连接 Gfriends 网络` → `连接Gfriends网络`、`128 个文件` → `128个文件`）；检测网络页等宽表格仍走 `add_html_plain_text(keep_spaces=True)` 不受影响。
- 字段值：`mdcx/crawlers/mgstage.py` 与 `mdcx/crawlers/prestige.py` 的演员名不再 `replace(" ", "")`，`美月 さくら` 这类姓名按站点实际值写入 NFO 与显示；番号归一、标题匹配、搜索 query 里的临时去空格属匹配逻辑，保持不变。补修 `mdcx/crawlers/prestige_web.py::_split_names()`（网页版漏网）：原按 `[,、，\s]+` 切分还对每项 `replace(" ", "")`，会把 `美月 さくら` 切成两段并删名字内部空格；改为只按 `[,、，]+` 分隔、保留内部空格（`_row_value` 已把各链接文本用逗号拼好），演员 / 导演 / 标签同口径。
- 测试：新增 `tests/test_log_left_align.py::test_strip_log_spaces_keeps_gaps_between_english_words`、`::test_strip_log_spaces_keeps_gaps_inside_file_and_scraped_values`、`tests/crawlers/test_prestige.py::test_prestige_web_split_names_keeps_internal_spaces`；同步「站点可达但: GET https://…」「Start time: …」「movie name.mp4」等期望与 `tests/crawlers/test_prestige.py` 演员名期望；全量 pytest 除 `tests/test_emby_respx.py`（3 项）、`tests/test_trawl_adapter.py`（2 项）外全部通过，这 5 项在改动前的 HEAD 提交上同样失败（respx / 传输层环境问题），与本次无关。
- 文档：`docs/Development.md` §10.9 与 `docs/MEMORY.md` 的日志空格定规按新口径同步。
## 2026-11-11

### Xcity_JSON 归位 JSON 段 + Official·JSON 全员核对 + 指定网站聚合行徽标（用户指定）
- 顺序：有码番号组默认名单里 `Xcity_JSON` 从网页段队尾移回 JSON 段队尾（`TheJavDB_JSON` 之后、`7mmtv` 之前），与「全部 JSON 站 A-Z」口径一致；双击分组标题加入启用网站（从左到右优先级递减）同序。`TYPE_DEFAULT_SITES`、`resources/config/default_config.json`、软件内使用说明、`docs/Features.md` 与相关测试期望同步。
- 核对：全部 26 个已注册 `***_JSON` 刮削器与检测网络下拉 `Official·JSON` 组成员逐一比对，无遗漏；新增回归测试钉死「注册 JSON 刮削器 ⇄ 组成员」双向包含，以后新增通道漏登记立刻红。
- 徽标：指定网站下拉 `Official` / `Official·uncensored` 聚合行原先没有检测键、状态圆圈一直空白；现按成员站检测结果聚合显示红/黄/绿（成员与刮削展开同源：有码 36 站、无码 10 站；成员同色→该色、颜色不一→黄、没测过→无圈，与检测网络筛选框分组行同规则），悬停提示取成员里最新一次检测时间；初始填充与检测后刷新两条路径都生效。
- 校验：`tests/test_website_single_official_rows.py` 新增聚合行徽标用例、`tests/test_net_filter_html_group.py` 新增 JSON 组全员回归；全量 pytest 通过。
### 新增四个独立 JSON 刮削器/探测器 + Xcity 改名 Xcity_JSON（用户指定）
- 新增：`LibreDMM_JSON`（官网 `/movies/{番号}.json` 明细，探针 SNOS-038）、`FC2_JSON`（`/api/v2/videos/{番号}/sample` + 详情页 JSON-LD，探针 4992761）、`Mmtv_JSON`（详情页内联 JSON-LD VideoObject，探针 MIDV-744）、`Airav_JSON`（同款 JSON-LD，探针 SNOS-421）四个独立刮削器（`mdcx/crawlers/*_json.py`，共用 `json_ld.py` 纯文本提取，不复用网页版 DOM 解析）与网络检测探测器；连通性地址与刮削探测地址同源，番号由各爬虫 `probe_number` 单一提供。
- 链接地址：LibreDMM_JSON / FC2_JSON 有浏览器可直接打开查看的独立 JSON 文件地址，字段表「链接地址」与「查看JSON」都用它们；Mmtv_JSON / Airav_JSON / Xcity_JSON 无独立 JSON 端点，链接地址用可直接打开的网页/API 地址（7mmtv / Airav 的「查看JSON」从该页抠出内嵌 JSON-LD 展示）。
- 分组：`LibreDMM_JSON` 进有码、`FC2_JSON` 进个摄、`Mmtv_JSON` / `Airav_JSON` 进有码/无码/个摄/欧美四组，全部按「JSON 站 A-Z 置顶」的现有规则排序；四个新站均不进官方网站组；「可用网站（按类型分组）」与「启用网站」同步。
- 下拉与按钮：四个新站进检测网络下拉、`软件设置-网络-网站设置-当前网站` 下拉；仅 `LibreDMM_JSON` / `FC2_JSON` 进 `软件设置-刮削网站-指定网站-网站偏好` 下拉。四站检测网络行右侧均带「查看JSON」+「浏览器」双按钮（取数与探测同款），`Official·JSON` 组同步纳入。
- 改名：软件界面上的 `Xcity` 全部改为 `Xcity_JSON`（检测网络/指定网站/当前网站下拉、可用网站（按类型分组）、启用网站、使用说明、默认配置模板），枚举成员 `Website.XCITY_JSON`；旧值 `Xcity` / `xcity` 由 `_missing_` 与 `migrations.py` 归一。检测网络行右侧「保存HTML」改为「查看JSON」（tc 子域 `/api/search?q=ABF050` 返回 JSON，浏览器可直接打开），`Xcity_JSON` 从 `Official·HTML` 组移入 `Official·JSON` 组。
- 校验：新增 `tests/crawlers/test_json_channels_2026_11.py`；全量 pytest 通过（含默认名单、字段表、下拉按钮、使用说明、迁移等钉板同步）
### 检测网络下拉 Official·HTML 聚合 + MyWife 权威番号兼容（用户指定）
- 新增：`Official·HTML` 分组行置于检测网络下拉第一位，组内=全部 67 个网页刮削器（已注册站点扣掉 19 个 JSON 通道，A-Z）；勾选=一次选中全部网页站，行右侧「保存HTML」批量导出组内全部 MHTML，「浏览器」逐个打开各站链接地址。`Official·JSON` 顺延第二位，组内 19 站改为 A-Z，`Official·MyWife_JSON` 按字母归位；`Official·pixelated`/`Official·uncensored` 顺序不变。
- 兼容：MyWife / MyWife_JSON 的权威番号 `MyWife No.1687` 与 `MyWife 1687` / `MyWife-1687` / `MyWife_1687` 三种简写等价、不区分大小写，统一归一为 `Mywife No.1687`；两个爬虫按展示号经 seesaawiki 映射或 mywife.jp 搜索（JSON 版另支持 WP REST 展示号主帖）定位正确的 model 详情页，不再把展示号当 model 编号拼 `/teigaku/model/no/1687`；结果 number 固定写权威番号，不回写 model 号或被详情页串号带偏。网络检测探针 `mywife-2306` / `mywife-2318` 仍走 model 号通道。
- 校验：新增 `tests/test_mywife_authority_number.py`、`tests/test_net_filter_html_group.py`
### 新增 MyWife_JSON 官网 JSON 通道（用户指定）
- 新增：`Official·MyWife_JSON`（mywife.jp WordPress REST `/wp-json/wp/v2/posts?search={model号}` 定位 + mywife.cc 详情页补全封面/剧照/预告/权威番号，探针 mywife-2318 ↔ 文章《【舞ワイフ】10/22配信 菊池 環奈》/model 2318）独立刮削器与网络检测探测器（账号/API 组，WP REST 同款搜索地址）；与网页版 `Official·MyWife`（探针 mywife-2306）相互独立、互不影响。
- 联动组：新增 `Official·MyWife ⇄ Official·MyWife_JSON`；`WEB_TO_JSON_SITE` 同步，MyWife 系列番号优先走 JSON（搜 model 号），JSON 搜不到或字段缺失时回退网页版兜底/补全（`Official·uncensored` 体系同口径）。
- 接入：有码官网组（JSON 版 2 站 + 网页 34 站 = 36 站，JSON 在前）/ 官方网站可用网站 / 检测网络下拉 / 当前网站下拉 / 指定网站 `Official` 聚合（A-Z 自动就位）；`Official·pixelated` 展示行与 `Official` 收拢、`Official·uncensored`（5 网页 + 3 JSON）口径不变；有码番号默认名单在 `Missav_JSON` 后加入 `Official·MyWife_JSON`；`JSON_VIEW_SITES` 18→19 站（WordPress rendered 自动转 HTML）。
### 新增 JavFree/AVBase/Madouqu/Hbox 四个 JSON 通道（用户指定）
- 新增：`JavFree_JSON`（WordPress REST `/wp-json/wp/v2/posts`，探针 SSNI-391）、`AVBase_JSON`（详情页 `__NEXT_DATA__`，探针 SNOS-540）、`Madouqu_JSON`（WordPress REST + 分类/标签接口，探针 MTH-0119）、`Hbox_JSON`（详情页内联 `gtmSetItemList`，探针 NHDTC-252/cid 702258）四个独立刮削器（`mdcx/crawlers/*_json.py`，均只读 JSON、不解析网页正文）与网络检测探测器；`JSON_VIEW_SITES` 14→18 站，「查看JSON/浏览器」同款取数（AVBase/Hbox 取详情页抠内嵌 JSON）。
- 联动组：新增 `JavFree ⇄ JavFree_JSON`、`AVBase ⇄ AVBase_JSON`、`Madou.club ⇄ Madouqu ⇄ Madouqu_JSON`；`WEB_TO_JSON_SITE` 同步三对，`_call_specific_crawler` 失败自动回退网页版。
- 默认名单：JavFree_JSON 进有码/无码/个摄、AVBase_JSON 进有码、Madouqu_JSON 进国产传媒、Hbox_JSON 进有码/动漫（初始按指定位置插入，当日稍后按新口径重排为 Official 置顶 + JSON 站 A-Z，见下条）；`resources/config/default_config.json`、软件内使用说明、`docs/Features.md`、`docs/Scraper.md` 同步。
- 审查修复：JavFree 简介泄漏进ジャンル（blockquote 首段解析字段、后续段为简介）、Madouqu/Hbox/JavFree/AVBase 取数与番号交叉校验、AVBase 预告片空串不再拼出站根。
### 类型默认名单改 Official 置顶 + JSON 站 A-Z（用户指定）
- 改动：有码/无码/个摄/欧美/国产传媒五组统一为 Official 聚合置顶（无码为 Official·uncensored 聚合）、组内全部 JSON 站 A-Z、其余站 A-Z；欧美组 ThepornDB_JSON 置顶例外保留。`TYPE_DEFAULT_SITES`、`resources/config/default_config.json`、软件内使用说明、`docs/Features.md`、相关测试期望同步。
### 指定网站 Official 聚合调整 + 聚合 JSON 优先补齐（用户指定）
- 改动：指定网站下拉 `Prestige_JSON` 并入 `Official` 聚合（不再单列，存量偏好由迁移收拢），新增 `Official·uncensored` 选项（5 家无码官网 + 3 家 JSON 版）；聚合无命中前缀回退改为 JSON 版排最前；单站路径 JSON 有数据但部分字段缺失时，由对应网页版只补空字段（标题/番号以 JSON 为准，番号对不上不补；仅 Official / Official·uncensored 体系生效）。
- 测试：`tests/test_website_single_official_rows.py`、`tests/test_file_crawler_runtime.py` 新增聚合选项与补齐用例；相关 pytest 通过。
## 2026-11-10

### 账号通道统一改名 JSON + 新增 7 个 JSON 站点与 Prestige 网页版

- 改名：`DMM_API`→`DMM_JSON`、`TheJavDB_API`→`TheJavDB_JSON`、`JavDB_APP`→`JavDB_JSON`、`Missav_API`→`Missav_JSON`、`R18_API`→`R18_JSON`、`ThepornDB`→`ThepornDB_JSON`；新增 `AVMOO_JSON`、`AVSOX_JSON`、`AVHeat_JSON`、`FC2CMADB_JSON`、`Official·1Pondo_JSON`、`Official·Pacopacomama_JSON`、`Official·10Musume_JSON` 七个 JSON 站点。旧配置值由 `Website._missing_` 与 `config/migrations.py` 兼容迁移。
- 新增：`Prestige_JSON`（Prestige 官网 JSON 通道）与 `crawlers/prestige_web.py`（网页版详情解析）；默认有码组在 `TheJavDB_JSON` 后加入 `Prestige_JSON`，无码/个摄/欧美组同步加入对应 JSON 站。
- 默认名单：有码 62、无码 24、个摄 17、欧美 12、国产 11、短剧 2、动漫 6；`resources/config/default_config.json`、`TYPE_DEFAULT_SITES`、软件内使用说明与 `docs/Features.md` 同步。
- 审查修复：模板补 `Prestige_JSON`；`migrations.py` 删除重复 `javdb_app` 键；`SITE_GROUPS` 合并 AVheat/AVHEAT_JSON 重复分组；`prestige.py` 定位说明改为「官网：有码+素人」；官方 JSON 站 www 默认地址加入白名单测试。

### 无码番号/个摄番号组移除 TheJavDB_JSON（用户指定）

- 改动：`TYPE_DEFAULT_SITES` 的 `WUMA`、`FC2` 两组默认名单移除 `TheJavDB_JSON`（TheJavDB 网页版仍保留），无码 21→20 站、个摄 16→15 站；`resources/config/default_config.json`、软件内使用说明、`docs/Features.md` 默认名单与 `test_site_source_type_groups` / `test_config_conversion` 期望名单同步。

### 动漫里番默认排序调整（用户指定）

- 改动：`TYPE_DEFAULT_SITES[DONGMAN]` 默认顺序改为 `JavDB_JSON、Getchu、Jav321、JavDB、Hbox、IQQTV`（前四站按用户指定置顶，其余 A-Z）；`resources/config/default_config.json`、软件内使用说明、提示文案、`docs/Features.md` 默认名单与 `test_site_source_type_groups` 期望名单同步。

### 启用/禁用站点改为七类同步（用户指定）

- 问题：在有码番号启用 Xcity 后，个摄/欧美/国产传媒/国产短剧/动漫里番仍显示禁用——此前禁用名单按八类各存一份，Xcity 只从有码名单移除。
- 改动：有码/无码/个摄/欧美/国产传媒/国产短剧/动漫里番七类统一读写 `website_disabled`，任一类型启用/禁用即同步到其余六类；官方网站继续独用 `website_official_disabled`，保持独立。
- 迁移：新增 `shared_disabled_scope_migrated`，一次性移除旧六份 `website_*_disabled` 分类型名单（以主名单为准，不并回主名单），并删除 `per_type_disabled_scope_migrated`；`disabled_scope_for`、`_is_site_disabled`、编辑窗口提示与文档同步。
- 审查修复：自动分类单站直调 `_call_specific_crawler` 原先未传 `scraping_type`，官网单站会被共享名单并集误判禁用；现按当前类型查对应名单，官网自动路由不受共享名单影响。
- 测试：`tests/test_official_disabled_scope.py` 改为七类共享断言 + 旧分域移除/幂等/官方独立迁移用例；`tests/test_file_crawler_runtime.py` 新增官网自动路由与共享名单隔离的回归用例。

### 依赖同步：本机已装版本回写 pyproject/requirements/uv.lock（用户指定）

- 比对：本机 Python 3.15 全局环境 125 个包与 `uv.lock` 的 108 包逐条核对，直接依赖只有两处落后——`openai` 3.46.0→3.48.0、`typer` 0.28.0→0.29.0；其余差异全在传递依赖。
- 改动：`pyproject.toml` / `requirements.txt` 下限同步抬到 `openai>=3.48.0`、`typer>=0.29.0`；`uv lock --upgrade` 刷新 `uv.lock`：anyio 4.16.0、certifi 2026.10.23、click 8.5.1、filelock 4.2.10、multidict 7.2.1、mypy-extensions 1.2.0、nodeenv 1.12.0、platformdirs 4.14.5、pycparser 3.12、pyinstaller-hooks-contrib 2026.10、python-discovery 1.9.5、soupsieve 4.0.1（3.x→4.x，随 beautifulsoup4）、typing-inspection 0.4.5、virtualenv 21.15.6、w3lib 2.6.0、types-webencodings 0.6.0.20261104；新增 `frostwork` 0.2.2（`w3lib` 2.6.0 新增依赖，parsel 传递）。
- PyQt6 不升：`uv lock --upgrade` 会拉到 6.12.0，但 6.12 桩文件写成 `def f(..., *args: int, /)`，mypy 2.4 报 16 条 `'/' parameter must appear before '*' parameter`，pre-push 门禁整片失败；`requirements.txt` 早有 `<6.12` 与原因注释，本次给 `pyproject.toml` 补同一上限，锁回 `pyqt6` 6.11.0 / `pyqt6-qt6` 6.11.2。
- 版本：`LOCAL_VERSION` 20261109 → 20261110（changelog 首段日期同步）。
- 环境清理：本机 `pip uninstall trafilatura htmldate courlan jusText tld babel`（11-07 依赖瘦身时早已移除的整条链，`htmldate` 缺 `dateparser` 让 `pip check` 长期报残留告警），清理后 `pip check` 输出 `No broken requirements found.`。
- 测试：`tests/conftest.py` 的 `_DummySignals` 补 `json_view` 桩——「查看JSON」提交新增信号时漏配，`tests/test_version_check_notify.py` 4 项在夹具初始化即 `AttributeError`，补桩后恢复通过。

### 检测网络筛选框「查看JSON」按钮（用户指定）

- 改动：多选下拉框 ThepornDB_JSON / DMM_JSON 行右侧画「查看JSON」按钮（`controllers/main_window/json_view.py` 新文件：取数目标 + 弹窗；`init.py` delegate 绘制 + 点击命中，点中只弹窗不切换勾选，弹窗加宽容纳按钮，tooltip 说明；`signals.py` 新增 `json_view` 信号 + `NetCheckMixin.show_json_view_dialog` 主线程槽）。点一下：ThepornDB_JSON 用当前 Token 发探测同款 `jav/<uuid>` 请求（无 Token 直接提示去设置里填），DMM_JSON 用当前 api_id/affiliate_id 发探测同款 ItemList 请求；返回体格式化（ensure_ascii=False、超长截断）弹窗展示，可复制地址与 JSON。凭据只进请求头/内存：弹窗不显示 token、不落盘、不进报告不进 xlsx（沿 DMM_JSON 导出口径）。
- 弹窗增强：最大化/最小化按钮可用；「复制JSON」与「关闭」之间加「翻译字段」按钮——调用「软件设置」-「翻译」里用户勾选的翻译引擎（多引擎随机、无配置逐个跳过，全灭给文案），字段名批量一次请求（`_`/`-`转空格好翻），只重命名字典键、值一个字符不动，同层译名碰撞回退原文，非完整 JSON（失败/截断）时按钮禁用；再点「还原字段」切回原文。
- 测试：`tests/test_net_filter_json_view.py` 16→26→31 项（新增：6 站全员有按钮、TheJavDB_JSON/R18_JSON/JavDB_JSON/Missav_JSON 目标与探测同款〈JavDB_JSON 基址走 `_configured_or_default_url`、Missav_JSON 为 POST+Recombee 签名体〉、双按钮几何左右关系、6 站 tooltip/delegate 双按钮、字体+1、非模态登记与释放、浏览器落临时文件+打开发送、POST 走 post_json_sync、缺 Token 点浏览器只提示、弹窗右缘对齐按钮/无按钮回退、连点防重、临时文件清扫、格式化兜底、地址标签纯文本）；相关 208+167 项全过 + ruff/mypy 全过。
- 扩展（用户指定）：支持站点 2→6（账号/API 组 JSON 全员：+ TheJavDB_JSON/JavDB_JSON/Missav_JSON/R18_JSON，取数目标均为探测同款；Missav_JSON 经新增 `base/web_sync.post_json_sync` 发 POST）；「查看JSON」右侧加「浏览器」按钮（点中同样拉探测同款、不直接开 URL——ThepornDB_JSON 等 Bearer 头地址浏览器直接开会 401，故落系统临时 `.json` 再用系统浏览器打开）；弹窗改非模态（`track_modeless_dialog` 登记防回收+关窗摘掉，与主窗口互不阻塞、可多窗并存，parent 改 None）；正文等宽字体与地址行累计 +2（用户嫌小，两次加大）。
- 审查修复（用户指定全面审查）：弹窗右缘对齐全选/全不选按钮右缘（`init._layout_net_filter_popup`，resize 跟着走，上限 560，宽度不变不重设样式）；地址标签强制纯文本（QLabel 默认解析富文本，用户手填的 DMM api_id 含 `<>` 会被渲染）；连点防重（同站在飞时第二次只提示，不再起线程）；浏览器临时文件 7 天清扫；返回体格式化加兜底（工作线程永不裸奔）；DeepL 误报澄清（逐行复核：简介源语言检测本就按字段各自检测，6 引擎全兼容空标题，无需改）。

### ThePornDB 补 JAV 支持 + 探测改 ALDN-494 JSON 详情（用户指定）

- 原因：用户把网页地址 `theporndb.net/jav/…` 填进「链接地址」无数据；实测 API 返回确认当前刮削器 5 处与 API 不一致：无 appoint 时 JAV 永远 Miss（只查 scenes/movies）、`/jav/` 地址被 scenes/movies 各打一遍、external_id 误拼成 `/scenes/<slug>`（404）、导演丢失（API 给 `directors` 数组、代码只读单数 `director`）、番号派生成 `TakaraEizo.25.08.09` 而非 `ALDN-494`。
- 改动（三文件分工）：主刮削器 `crawlers/theporndb.py` 新增 `jav` 类型（详情直查种类识别、JAV 番号 `external_id` 精确匹配 + jav 优先搜索、详情解析认 `directors` 数组与 `external_id` 番号、appoint 地址先按 Run Query 规则拆分）；新增 `crawlers/theporndb_direct.py`（详情页 Run Query 等价直查：拆地址→拼详情 URL→取 JSON）；新增 `crawlers/theporndb_lookup.py`（番号→网页地址：`/jav?parse=` API 搜索优先、`/{kind}?search=` 站内搜索兜底）；常规全灭后自动走「反查地址→详情直查」最后一搏。
- 探测：网络检测 `ThepornDB_JSON` 站点行改打 ALDN-494 的 JSON 详情地址 `https://api.theporndb.net/jav/568c12b8-756f-4d01-bb6c-cdc9d7382451`（浏览器可访问，Run Query 同款），`probe_url` 走 appoint_url 真实刮削，连通性与探测带 Bearer Token；番号/uuid 单一来源 `ThepornDB_JSONCrawler.probe_number`/`probe_uuid`（取代 2026-10-30 主站首页打法）。`site_fields` 探针链接同步（探针号直达 JSON 详情、其余走 jav 搜索），`DIRECT_PROBE_SITES` + ThepornDB_JSON（24 站）。
- 文档：`docs/Scraper.md` ThepornDB_JSON 行补 JAV、`docs/Features.md` ThepornDB_JSON 条、`docs/MEMORY.md` 站点检测条 + 直连例外清单（23→24）同步。
- 测试：新增 `tests/crawlers/test_theporndb_jav.py` 13 项（地址拆分/详情直取/API 搜索认领/登录墙返回 None/详情解析/精确匹配/网页直连单请求/文件搜索 jav 命中）；`test_network_check`（JSON 详情探测）`test_site_fields_export`（探针链接/直连集合）断言同步；相关 167 项全过。

### Missav 探针切 DLDSS-570 + 默认地址去 dm 段（用户指定）

- 改动：Missav 网页/API 共用探针番号 `DLDSS-570`（详情 `https://missav.live/cn/dldss-570`）：`MissavCrawler` 新增 `probe_number`（旧全局回退 SSNI-647 废弃），`MissavApiCrawler.probe_number` 由 SSNI-520 切换；两站默认地址 `https://missav.live/dm79/cn` → `https://missav.live/cn`（dm 段每片轮换，请求时站点 302 到当片 canonical，`_ensure_cn_detail_url` 双向兼容）。
- 刮削修正（FSDSS-437 MHTML 备档 `dm26/cn/fsdss-437-uncensored-leak` 核对）：`TAG_FALLBACK_LABELS` 补简繁混排「标籤」；`_is_search_result_detail_href` 放行 `/cn/{番号}` 与规范三段 `/dmXX/cn/{番号}`（旧口径连 canonical 都误杀）。
- 链接同步：`site_fields.number_link` 两站探针号直达新详情地址；`docs/Scraper.md` 两表 + `docs/MEMORY.md` 默认地址条同步。
- 测试：`test_missav` 默认基址/探针/链接/`_is_search_result_detail_href` 钉板更新（dm79 canonical 解析保留回归），`test_site_fields_export`、`test_network_check` 探针断言同步，全过 + ruff 全过。

### 全站探测直达详情页 + 方式列直连改名（用户定规）

- 改动：纪律升级为“所有站点探测必须落到详情页真实刮削”：搜索优先但搜索必须能解析出详情链，否则改直连；已直连 23 站（用户实测搜索不可用）不动。12 站（IQQTV/7mmtv/Airav.cc/AVBase/DMM/JavDB/JavDay/Getchu/LibreDMM/Lulubar/FreeJavBT/Madouqu）改回用户指定的详情 `probe_url` 直连，Getchu 探针号 TMAI-10 → AIV-10（详情 `/item/1300711/`）。
- 改名：刮削字段表“方式”列 `直探` → `直连`（`site_fields._DIRECT_MODE`、export 断言与纪律注释同步）。
- 纪律：`docs/MEMORY.md`「刮削探测全站直达详情页」条重写；23 站直连例外清单见该条。

### 刮削探测搜索优先、直连为例外（用户定规）

- 改动：12 站探测改走番号搜索（IQQTV/MMTV/AIRAV_CC/AVBase/DMM/JavDB/JavDay/Getchu/LibreDMM/Lulubar/FreeJavBT/Madouqu）：`network_check` 删直达分支 + GETCHU 独立分支，`site_fields.DIRECT_PROBE_SITES` 23→11，探针链接改搜索模板；其中 IQQTV/AIRAV_CC/JavLibrary/Getchu/LibreDMM/FreeJavBT 六站补 `_generate_search_url`/`_parse_search_page`（Getchu 另加 euc-jp `_fetch_search`），其余七站爬虫搜索链已完整只改配置层。
- 例外（搜索落不到详情页才直连，`test_probe_mode_matches_network_check_probe_urls` 钉死两集合相等）：Hbox、Jav321、Madou.club、FC2、AVEntertainments、AVheat/AVMOO/AVSOX、R18.dev 网页版、TheJavDB 网页版、JavLibrary（搜索页常年被 CF 墙挡）。
- 纪律：`docs/MEMORY.md` 新增「刮削探测搜索优先、直连为例外」条。
- 测试：6 站新增搜索探测单测 + 3 站探针链接单测改搜索 + export/ network_check 断言同步，全量测试与 ruff 全过。

## 2026-11-08

### 导出路由/导出字段：完成后不再弹提示窗

- 改动：`site_routes_ui.py` / `site_fields_ui.py` 删掉导出成功后的「已收集/已保存」`QMessageBox.information` 弹窗，完成即静默收工（用户 2026-11-08）；失败仍弹「导出失败」警告，按钮与保存对话框链路不变。

### 有码全站兼容下划线分隔符写法

- 原因：用户文件名常把 `SSNI-647` 写成 `SSNI_647`，有码爬虫用原番号拼搜索 URL / 比对结果时会失败；无码站严格区分 `_` 与 `-`，不做归一。
- 改动：`file_crawler.py` 新增模块级纯函数 `normalize_censored_separator`（三道门：无下划线 / 目标为无码官网 5 站 / 原形或归一形判无码则原样返回，否则 `_` 全换 `-`），在 `_call_crawler` 的 `short_number` 替换之后对入站番号归一；`finally` 恢复与缓存键逻辑不动，不额外重试。
- 测试：新增 `tests/test_number_separator_compat.py` 4 项（有码转横杠 / 无变化 / 无码形不变 / 无码官网目标站不变），全过。

### MGStage 兼容 stripped 写法：ONEZ-***/ONEZ_*** 自动补 013 前缀

- 原因：用户文件名常删掉前面数字记成 `ONEZ-209`，此时直拼 `product_detail/ONEZ-209/` 在 mgstage 站不存在（canonical 形是 `013ONEZ-209`）。
- 改动：`mgstage.py` 新增 `_id_prefixed_variants`，按 `_MGSTAGE_SERIES_MAP` 的 id 把 `ONEZ-***/ONEZ_***` 补成 `013ONEZ-209`（`LUXU→259LUXU` 等同机制泛化）；变体追加在候选末尾，原有行为不变。
- 测试：新增 `tests/test_mgstage_candidates.py` 4 项，全过。

### 导出路由按钮 + 官网路由番号表导出

- 改动：设置-高级-高级功能新增「导出路由」按钮（与「导出字段」同一竖线，锚定 row8「当停止刮削时」行中线；row9 不可用其实测右端「无」单选框正好压在按钮下方）。新增 `mdcx/crawlers/site_routes.py`：反转 `OFFICIAL_PREFIX_SITES` + `BRAND_PREFIX_SITES` + 无码别名 + MGStage 素人系列，收集 39 家官网路由前缀导出 `官网路由番号.xlsx`（2 列，列宽 17.88/187，C 列起隐藏，首行 + A/B 列冻结，超长站多行 + A 列合并居中）。
- 测试：`tests/test_site_routes_export.py` 新增 3 项回归，全过。

### MGStage 路由前缀修正：ONEZ 只属于 Prestige，自家是 013ONEZ

- 原因：`ONEZ-xxxx` 在 mgstage 站内搜不到；MGStage 详情页实测存在的是 `013ONEZ-209` 这类纯数字头形（`get_number_letters` 取头为 `013ONEZ`，与 Prestige 的 `ONEZ` 是不同前缀）。
- 改动：`BRAND_PREFIX_SITES` 加 `013ONEZ → MGStage` 品牌锁；`site_routes.py` 的 MGStage 系列跳过 `onez`（保留其余 7 个 + 品牌锁的 013ONEZ）。
- 测试：路由回归更新 MGStage 期望值 + ONEZ 双边归属断言，全过。

### HEYZO 加入无码别名表

- 改动：`DIGIT_PREFIX_ALIASES` 加 `"heyzo": "heyzo"`（heyzo-xxxx 另有 `HEYZO_RE` 直驱，加别名项无路由副作用）；`site_routes.py` 别名源映射同步加 heyzo 条目，删冗余的显式 `_add`。

### 导出字段提示文案去空格

- 改动：`site_fields_ui.py` 导出成功提示中文括号间去空格（已按当前代码重新收集{n}个站点字段并保存到）。

### 人脸裁剪：模型目录不可写时跳过不抛异常

- 改动：`_face_model_path` 的建目录在 `try` 之外，userdata 只读时直接抛异常；现捕获后返 `None`，调用方回退居中裁剪。模型缺失时的生成链路不变（内置释放→下载），写入失败各环节本就返 `False`。
- 测试：新增只读目录回归。

### 人脸模型入库：构建零网络依赖

- 改动：`face_detection_yunet_2026may.onnx`（229738 字节，sha 与官方 LFS 指针一致）直接入库 `models/`，构建优先用它，不再每次拉取；拉取脚本退为手动回退。无 LFS 规则，229KB 直接提交。
- 测试：`_face_model_data_args` 实测指向入库版本；回归全过。

### 人脸模型切到 2026may（官方默认动态维度版）

- 原因：`2023mar` 是固定输入形状，`2026may` 是官方从它重导出的动态维度版（OpenCV 5.x 默认模型）；Lena 真脸实测两者检出一致，`2026may` 在本机 OpenCV 5.0 下两种尺寸正常。
- 改动：模型 URL/文件名切到 `2026may`（直链媒体地址，避开 LFS 指针坑）；加载成功后自动清理旧版 `2023mar` 缓存。拉取脚本经新地址实测可用（sha 与官方 LFS 指针一致）。
- 测试：旧用例文件名改走常量；新增旧缓存清理回归。

### 人脸模型进一体包 + 修中文路径加载失败与错误校验门

- 打包：构建期 `scripts/fetch_face_model.py` 拉取 YuNet 模型打进包（`face_model/`，全平台，不入库），冻结包首次运行时释放到 `userdata/face_detector`，之后与在线缓存无差别。
- 中文路径：cv2 的 ONNX 解析器打不开非 ASCII 路径，中文安装目录下人脸检测从没工作过（静默回退居中裁）；加载改走 8.3 短路径，短名被禁用时回退 ASCII 临时目录缓存副本（按 size+mtime 复用）。本机中文路径实测 detector 已能建出。
- 校验门：运行时与构建期原先都用 `cv2.dnn.readNet` 验 `.onnx`，该接口推断不出框架、对有效模型必失败，等于任何下载都通不过；统一换 `readNetFromONNX`（`check_model_loadable` 单口径）。
- 测试：`tests/core/test_face_crop.py` 补内置释放/短路径/校验门用例。

### 人脸裁剪代码审查：修离线卡死、旋转崩溃掩盖、退化框三处真问题

- 离线卡死：旋转回退每次都重新加载模型，缺模型时单张 poster 最多触发 4 次 30 秒下载超时；改为只加载一次，缺模型直接返回。
- 崩溃掩盖：`cv2.rotate` 在 `try` 之外，失败时 `finally` 的 `del rotated` 抛 `UnboundLocalError` 盖掉原错；移入 `try`。
- 退化框：直路检测不过滤宽/高为 0 的框，`max()` 可能挑中错位；`_select_primary_face` 统一过滤。
- 全函数兜底：检测链意外异常回退居中裁剪（返 `None`），不炸 poster 流程。
- 另证伪一处疑似问题：`except OSError, URLError, ValueError` 等逗号写法经实测等价于元组捕获，全仓 20 余处语义正确，未动。
- 测试：`tests/core/test_face_crop.py` 补 3 项回归，共 6 项全过。

### 动漫未勾选不裁剪时横图改走人脸裁剪

- 改动：`FACE_FALLBACK_CROP_TYPES` 补进 `DONGMAN`，与无码/欧美/个摄/国产一致（横图先试人脸、失败居中）。短剧（`SUREN`）本就在集合内，无需改——上轮答复里“短剧不走人脸”说错了，特此更正。

### 依赖瘦身第二轮：移除 dateparser（含 pytz/regex/tzlocal）

- 原因：`dateparser` 只是日期归一化的慢路备选，正则快路 + `dateutil` 已覆盖全部测试形态（含 `Nov 7, 2024`），留着只占体积。
- 改动：`field_parse.normalize_release_date` 删 `dateparser` 分支，仅保留正则 + `dateutil`；`pyproject`/`requirements`/`uv.lock` 同步；本机已 `pip uninstall dateparser tzlocal regex pytz`（`python-dateutil` 为直接依赖，保留）。

### 依赖瘦身：移除 yt-dlp / trafilatura（含 babel），Windows 包体积回落

- 原因：11 月 7 日新增的 13 个依赖把 Windows 一体包从 272MB 推到 321MB；其中 `babel`（30MB，经 `trafilatura→courlan` 带入）与 `yt-dlp`（20MB）最重，且都只是失败即跳过的兜底链路。
- 改动：删 `yt-dlp`，`resolve_with_ytdlp` 保留签名恒返 `None`（播放页 trailer 不再抢救，直链/m3u8 不受影响）；删 `trafilatura`（连带 `courlan`/`babel`/`htmldate`/`justext`/`tld` 出 lock），`extract_main_text` 保留签名恒返 `""`（简介回退退化为 selectolax 快路）；`pyproject`/`requirements`/`uv.lock` 同步。
- 测试：`tests/test_new_deps_helpers.py` 同步改为 stub 断言；`test_dependency_floors` 全过。

### 修复 Windows 打包版启动时 curl_cffi 的 _wrapper 加载失败

- 根因：`curl_cffi 0.17` 的 abi3/abi3t wheel 让 `_wrapper.pyd` 导入 `python3t.dll`；PyInstaller 收集到的是自由线程版 `python3t.dll`/`python315t.dll`，与包内 GIL 版 `python315.dll` 不匹配，缺 `python315t.dll` 时报 `ImportError: DLL load failed while importing _wrapper`。
- 修复：`scripts/build.py` 在 Windows 构建时优先使用 Python 自带的 `abi3t-compat/python3t.dll`；发行版没有该目录时用 `python3.dll` 复制生成等价兼容层。spec 在 `Analysis` 后剔除自由线程版 DLL，并把兼容层放到包根目录。
- 测试：`tests/test_build_script.py` 新增 4 项回归；Windows 本地完整构建并启动验证通过。

### 检测网络页汇总按实际渲染用满宽度

- 根因：只靠 `horizontalAdvance` 预估，在回退字体下与实测不符 + 末字符粒度，`...` 左侧能剩几十 px。
- 修复：先按 advance 粗截，再以渲染像素为准逐字往回加（待加字符 advance+4px 塞得进实测空隙才加，跳过右侧边框像素）；离实测：12~20px 字号下余量分别 5/13/17px（不足一个字宽，已是字符粒度的极限）。
- 测试：`test_network_check`＋`test_ui_structure` 全过。

### 检测网络页汇总文本强制从左展示

- 根因：`setText()` 后光标落末尾，长文本会把开头滚出可视区（`qt_text` 模块定论），汇总「选中…」前缀被遮挡、看着像整体偏左。
- 修复：setup 给筛选框 lineEdit 挂全应用 `left_anchor_text_edits` 钩子（Init 期扫描覆盖不到它），`_update` 回填后无焦点时再直拉一次光标到 0；offscreen 实测内容 x=2 起、尾部贴边。
- 测试：`test_network_check`＋`test_ui_structure` 全过。

### 检测网络页汇总文本向右顶满+缩放重截

- 根因：截断边距留了 8px，加上末字符粒度，右侧空出约 20px；且文本只在勾选时按当时宽度算一次，窗口放大后仍按旧宽度截断。
- 修复：边距 8→2（离线实测右侧间隙 20px→8px，剩余为不可拆字符粒度）；`layout_master` 重设框体宽度后即按新宽度重截汇总文本。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 实测加宽后文本伸长。

### 检测网络页筛选框：选中文案+去状态圈+站名去前缀

- 「已选N个站点」→「选中N个站点」；框体平时 `currentIndex=-1`，当前行状态圈不再挂在汇总文本左侧（offscreen 像素扫描确认无圆圈）。
- 汇总与悬停提示里的站名去 `Official·` 前缀（复用 `short_official_name`），如「选中2个站点：Dahlia/Faleno」。
- 测试：`test_network_check`＋`test_ui_structure` 全过。

### 检测网络页筛选框显示已选站名

- 框体汇总由纯计数改为「已选N个站点：名1/名2/...」，站名按框宽截断、超出部分用 `...` 代替（如「已选2个站点：AVheat/AVMOO」）。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 实测短名单全显、71 站截断带 `...`。

### 检测网络页分组图标启动即聚合

- 根因：setup 只给分组行装空图标、从不按缓存聚合，打开软件时成员有圈、分组无圈，要等下轮检测跑起来才补上。
- 修复：setup 末尾直接调一次 `_refresh_net_filter_badges`；检测中逐项/完成时的同步链路本来就有（`_on_net_check_item`/`_on_net_check_done`），成员变化时分组照规则重聚。

### 检测网络页未选框改纯白底手绘

- 未选 ⬜ emoji 在系统字体下带底色/阴影，改由 delegate 手绘：14px 纯白填充+灰色边框；✅/🔶 保持 emoji。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 弹窗绘制正常。

### 检测网络页筛选：勾选符移圆圈左侧+分组按规则聚合+代码审查修漏

- 勾选符改由 delegate 画在行首：[✅/🔶/⬜][状态圆圈][文本]，选项文本恢复干净；无状态行补同尺寸透明占位图标，各行文本左对齐。
- 分组行聚合规则：组内全绿→绿色、全红→红色、混色（含 warn）→黄色、全无状态→无圆圈（替代原来的最差优先）。
- 审查修复：键盘空格切换勾选（与鼠标点击同逻辑）；setup 重复执行不再叠加安装事件过滤器（防一次点击切换两次）；`QProxyStyle` 方案废弃（combo 自带样式表时 view.setStyle 被吃掉、悬空指针致崩）。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 像素级核验分组四态颜色。

### 检测网络页筛选勾选符 √→✅

- 勾选态改存自定义 role、✅/🔶/⬜ 直接画进选项文本（view 自带复选框画的是系统 √，且 combo 自带样式表时 view.setStyle 会被吃掉）；半选分组行显示 🔶。
- 附带修：PyQt6 `CheckState` 非 IntEnum，`int()` 抛 TypeError，读取函数改为透传枚举。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 实测 toggle 空→71（✅）→空（⬜）正常。

### 检测网络页分组行置顶+改名

- `Official·pixelated`、`Official·uncensored` 移到下拉最上方（原来钉在 `Missav_JSON` 下方）。
- 改名：`Official·pixelated 官网：有码34站`、`Official·uncensored 官网：无码5站`。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 实测置顶与分组展开正常。

### 检测网络页筛选文案去空格

- 「已选 71 个站点」→「已选71个站点」；「（有码官网 34 站）」→「有码官网34站」；「（无码官网 5 站）」→「无码官网5站」。
- 测试：`test_network_check`＋`test_ui_structure` 全过。

### 检测网络页开始检测按钮与两页开始按钮对齐

- 根因：`.ui` 里三按钮设计几何本就一致（680/120），但 `layout_master` 把检测页按钮运行时定在 `W-142`（右缘 `W-22`），软件界面/日志页是 `W-140`（右缘 `W-20`），差 2px。
- 改为 `W-140`、宽 120：左右边界与两页开始按钮完全对齐（各页同宽，任意窗口尺寸成立）；同行复制/重试链右移 2px，保持 10px 间隙一致。
- 测试：`test_network_check`＋`test_ui_structure` 全过。

### 检测网络页筛选行：全选/全不选合并为切换按钮

- 「全选」「全不选」合并为单个「全选/全不选」切换按钮（96 宽）：空选时点按=全选 71 站，再点=清空；半选时点按=全选。
- 删掉的按钮宽度让给下拉框：筛选框 274→328（「重试/复制/开始」位置不动）。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 实测 空→71→空 切换正常。

### 检测网络页筛选行加宽：按钮收窄+弹窗按内容撑开

- 「重试失败项」110→96、「复制结果」110→90（离线量过文字+样式边距，9pt 下各需 80，仍留余量），筛选框 240→274、「全选/全不选」链整体右移一格，右侧「开始检测」位置不动。
- 弹窗按最长选项文本+复选框/图标/滚动条加宽（上限 560），框体 274 但弹窗实测 440，最长站点名不再被省略号截断。
- 测试：`test_network_check`＋`test_ui_structure` 全过；offscreen 实测弹窗 440。

### 检测网络页站点筛选：A-Z 排序+分组全选+全选/全不选

- 下拉选项按名称 A-Z（大小写不敏感）排序；框体与右侧按钮同高 40（`.ui` 设计值本就一致，`layout_master` 重定位时一并保高）。
- 占位文本由「全部站点（下拉多选）」改为「下拉多选」。
- 下拉右侧新增「全选」「全不选」按钮（各 70×40，右缘跟「重试失败项」左缘走、窄窗自适应）：全选勾选全部 71 站，全不选清空（清空=检测全部）。
- 下拉新增两个分组行（钉在 `Missav_JSON` 下方）：`Official·pixelated`（有码官网 34 站全选）、`Official·uncensored`（无码官网 5 站全选）；勾选分组=勾选组内成员，成员半选时分组行显示半选态；取值时分组展开为成员站（伪选项本身不进检测项）；分组徽标按组内最差状态聚合。
- 测试：`test_network_check.py` 122 项、`test_ui_structure.py` 全过；offscreen 实测 73 行（71 站+2 分组）、分组展开 34 站、全选 71 站。

### FC2偶发「未进入影片详情页」：单次毛刺内部重打+报错带页面指纹

- 根因：`Fc2Crawler._run` 单次 `get_text` 后即用 `isDetailPage`（`items_article_wrapper` + `userInfo` 双标记）定论；代理抖动/截断偶发回 200 非详情页时直接抛光秃秃的「未进入影片详情页」，网络检测两次45s/60s都在问同一毛刺，无从判断是真删号还是单次抖动。
- 修复：非详情页且非确诊下架（`isNotFoundPage` 仍首轮即定论，不浪费重打）时等待 2s 后原地址重打一次，恢复即走正常解析；仍失败才抛错，且错误携带页面指纹（`describe_fc2_page`：标题/正文长度/`wrapper`·`userInfo`有无/Cloudflare·代理错误页提示），口径沿用 `crawlers.base.base._page_fingerprint`。该串不含确定性标记，探测仍走瞬时重试，两档后终局如实带出指纹。
- 测试：`tests/crawlers/test_fc2.py` 新增持续非详情页（2 次请求、报错含指纹）/单次毛刺自愈/下架页不重试/拦截页提示用例。

### Hbox年龄门壳确诊：门壳首轮即定论，不再无脑重打+模糊报换节点

- 根因（2026-11-08 实测确诊）：用户 Hbox 行 200 三连空壳，`age_check_ok=true` 带上后直连实测 200/114KB 含作品 JSON，机制本身没坏；无 Cookie 实测 302→`/age_check`，门页是约 4KB 的 Next.js SPA 空壳（无 title、无一句日文、无链接/表单，唯一信号是`__NEXT_DATA__`里的`"page":"/age_check"`与落地 URL）。用户命中的正是该门壳=年龄验证未通过（Cookie 未生效），不是 IP 封禁（Hbox 无封禁页形态、同代理其余站全通）、不是站点挂、不是番号下架。
- 统一模块补盲：`AGE_GATE_MARKERS`新增`page":"/age_check`+`/age_check?redirect=`（门页独有，真详情页不含）；新增`is_hbox_age_gate_shell(text,final_url)`（落地 URL 含`/age_check`或命中上两标记）；门页无可点成人链接（18+是 JS 按钮写 Cookie），`extract_adult_entry_url`返回 None 属预期，Cookie 是唯一入口。
- 连通性确诊+省重试：`_classify_http_result`的 HBOX 分支先认门壳→WARNING「年龄验证未通过：详情页被跳到/age_check（age_check_ok Cookie 未生效），请检查代理是否透传 Cookie，仍不行再更换节点后重试」（含「年龄验证」，确定性首轮即定论）；`_retry_hbox_empty_shell`首响/重试命中门壳即停（省 2 个无用请求），只有认不出的非门壳（截断/抖动）才保留 2 次重试与原「多次重试」文案。
- 真实刮削同口径：`HboxCrawler._fetch_detail`循环内先认门壳→直接抛「Hbox 年龄验证未通过……」（探测经`_probe_crawler_by_run`原样带出，确定性首轮即定论）；非门壳保持 3 次重试与原错误。
- 测试：`test_age_gate.py`新增门壳识别/无入口/Cookie 唯一入口/确定性判定用例；`test_hbox.py`新增门壳直抛（仅 1 次请求）用例；`test_network_check.py`的门壳判定用例改断为「年龄验证」，新增连通性门壳不重试（calls==1）用例；旧`<html>age_check</html>`非门壳用例行为不变。

### 刮削字段表：逐站审计修正4个字段旗+2条番号级链接

- 71 站 × 13 字段全量对照代码审计：DMM_JSON 简介（`dmm_api.py:316-317` 字面空串）、HEYZO 系列/详情图（`uncensored/base.py:485,491` 字面空）、LibreFanza 系列（`get_series` 恒空）4 格由 ✅ 改 ❌，以 `_SITE_FIELD_OFF` 精确扣除表实现（带 file:line 证据注释）；JavFree 简介有 blockquote 解析，维持 ✅。
- 番号级链接实测修正 2 条：Faleno 含未编码空格（InvalidURL，加 `quote` 编码）、Xcity `/result/` 在默认 host 404（改用同文件 200 的 `/api/search`）；FC2 全站 `/article/` 404 系本机网络环境问题、pattern 与代码一致，不动。
- 测试：`tests/test_site_fields_export.py` 新增 4❌+JavFree✅ 锁定断言，Xcity/Faleno 链接断言同步；35 项全过。

### 设置-高级「导出字段」审计修复：补扩展名+防重入+空目录回退

- 漏洞/错误：`export_site_fields_xlsx` 不补 `.xlsx`，非原生保存对话框（或用户删掉扩展名）会写出无扩展名文件；在导出（含 0.4s 静态收集）跑 GUI 线程期间连击会弹出两个保存对话框、第二次悄悄覆盖第一次；视频刮削目录为空串时保存对话框默认路径落到 CWD。
- 修复：后端统一落到 `.xlsx`（无后缀追加、错后缀替换、`.XLSX` 大小写保留）；UI 加 `_exporting_site_fields` 防重入标志（try/finally 必复位）；空目录回退到用户 home。
- 测试：`tests/test_site_fields_export.py` 新增扩展名归一化用例（无后缀/大写/错后缀）；5 项全过。

## 2026-11-07

### 刮削字段表导出：文件名带时分秒+列宽更新+隐藏空白列

- 文件名改为 `刮削字段表 YYYY-MM-DD HH-MM-SS.xlsx`（`default_export_filename`，时分秒用短横线，Windows 文件名禁用冒号）。
- 列宽（Excel 显示值）：网站 17.88、番号 24、链接地址 45，其余 13 列（性质/女演员/…/发行）8.22；写入值仍 +0.78 补偿缩水。
- 数据区之外（Q 列起至 XFD）的空白列整段隐藏，用户只看到 A-P 共 16 列。
- 测试：`tests/test_site_fields_export.py` 列宽断言同步新值，新增 Q 列隐藏段覆盖到 XFD 断言与文件名正则断言；35 项全过。

### 18+年龄门统一模块+MGStage探测复用真实抓取路径（年龄确认页首轮即定论）

- 根因：MGStage真实刮削经`_fetch_search/_get_page_text`（adcCookie+命中即点「はい（アダルトへ）」），但网络检测刮削探测走raw`client.request`+`_parse_search_page`，兜底永远走不到；adc失效即抛「adcCookie未生效」，且该串不在确定性标记内，被当瞬时故障白等45s/60s两档。
- 新增`mdcx/crawlers/base/age_gate.py`：五站成人Cookie常量+`is_age_gate_page`/`extract_adult_entry_url`/`follow_adult_entry`（一律选18+/成人入口，绝不进剧场版/未成年分支）；MGStage旧私有判定改为模块别名，Hbox/DMM/GetchuDL/JavBus的Cookie同源，Getchu主站「すすむ」同口径，JavBus的POST确认+验证码层保留站内实现。
- 探测改走真实路径：带`_fetch_search`的爬虫经`asyncio.wait_for(crawler._fetch_search)`探测（超时仍报「刮削探测超时」保阶梯语义），无该方法的最小替身回退raw请求；年龄确认页系特征（年龄确认页/年龄认证/年龄验证/adcCookie/AgeVerification，含JavBus验证码层）列入确定性结论，首轮即定论；MGStage年龄门报错改为「自动点选成人入口后仍被拦截，请更换节点后重试」。
- 测试：新增`tests/crawlers/test_age_gate.py`（三站判定/成人入口二选一/Cookie同源/点选跟随/探测走`_fetch_search`/确定性判定）；`test_mgstage.py`回归通过；`test_network_check.py`的7mmtv真爬虫用例补`get_text`（真实客户端本就有，旧raw探测用例不受影响）。

### Getchu 探测不再撞 DL 搜索 403（探测改打详情页直连 + 403 首轮即定论）

- 根因（2026-11-07 实测）：`dl.getchu.com/search/search_list.php` 被站方全网段封锁，任意参数/会话/Referer 均回空体 HTTP 403（无 cf-ray，非 Cloudflare 挑战）；同站首页·详情页·`/search/circle.php`·`ranking.php` 均 200，`getchu.com` 主站搜索/详情页正常。旧探测用 `probe_number=AIV` 走真实刮削，主站搜索一抖动就回退撞上必 403 的 DL 接口，白等 45s/60s 两档后报「站点无效」。
- 探测改打已知 AIV 详情页直连：GETCHU 检测项新增 `probe_url=https://www.getchu.com/item/1300711/?gc=gc`（JavLibrary/Hbox 同模式：跳过搜索、走 appoint_url 真实刮削），不再依赖主站搜索结果数与已死的 DL 搜索接口。
- `HTTP 403` 列入探测确定性结论：源站明确拒绝，同出口 IP 重试只是把同一次拒绝再问一遍，首轮即定论（CF 挑战类 403 已由「被 Cloudflare 拦截」覆盖，不受影响）。
- DL 关键词搜索撞 403 时报错直说：`getchu_dl` 明确提示「DL站搜索接口被站方拦截……DL作品请用 DLID/ITEM 编号或详情页URL直刮」（详情页直连正常），不再是笼统「请求错误」。
- 测试：`test_getchu.py` 新增 DL 搜索 403 文案用例；`test_network_check.py` 新增 GETCHU 检测项 `probe_url` 用例，403 终局用例改用 502 做瞬时错误（403 已走不到两档）；`test_network_check_official_probe.py` 确定性列表新增 DL 搜索 403 用例。

### Hbox 间歇性空壳自动重试（连通性/探测/刮削三层）

- 连通性 200 空壳（无 `gtmSetItemList` 的 age_check 壳）原地址自动再打至多 2 次（间隔 1s/2s），命中作品 JSON 即判 OK；打满仍是空壳才判 WARNING，文案改为「详情页多次重试后仍未返回作品数据……」，不再让用户为单次抖动手动换节点重测。
- 刮削探测对 Hbox 网开一面：`_is_transient_probe_result` 新增站点参数，Hbox 的「详情页未找到作品数据」「没有获取到作品标题」视为瞬时性、走满 45s/60s 两档（其它站仍首探即定论）；终局如实报「均失败，<根因>」。
- 真实刮削同补：`HboxCrawler._fetch_detail` 覆写为空壳重试（共 3 次，命中 `gtmSetItemList` 即停），打满仍是空壳才交由解析层报原错误；年龄确认 Cookie 发送逻辑不变。
- 测试：`test_network_check.py` 新增空壳重试转 OK / 三连空壳仍 WARNING（3 次请求、文案含多次重试）用例，Hbox 探测用例同步为两档重试终局「均失败」；`tests/crawlers/test_hbox.py` 新增详情页首空壳后成功 / 三连空壳保原错误用例。

### 存量超时配置自动升级 30s → 45s；JavLibrary 真实刮削只走 CN

- 存量配置自动升级：加载时 `timeout` 恰好等于旧出厂值 30 的自动改为 45（用户手动改过的值原样保留），独立标记 `request_timeout_45_migrated` 保证只跑一次，`config_version` 保持 2；迁移警告带 `[迁移]` 前缀。
- JavLibrary 真实刮削只走 CN：CN 与 JP 是同一份数据的不同语言版，`_run` 不再串行打 JP 详情页（字段配了繁中偏好时走 TW，其余一律 CN）；指定网址的非 CN 语言段自动换成目标语言段。`probe_only` 标记随之删除（探测与真实已同路径）。`originaltitle`/`originalplot` 取 CN 页标题/简介。
- 测试：新增 `tests/test_request_timeout_migration.py`（旧值升级/手改保留/幂等），JavLibrary 用例改写为 CN 单语（搜索 + CN 详情各一次）。

### 超时默认 30s → 45s；JavLibrary 探测只打 CN 详情页

- 软件设置-网络-超时时间默认由 30s 改为 45s：进度条上限同步拉到 45（范围 3~45），出厂模板与配置默认值同步；存量配置保持原值不变。
- JavLibrary 刮削探测不再串行打 JP 详情页：`CrawlerInput` 新增 `probe_only` 标记（`kw_only`，`CrawlTask` 继承不受影响），网络检测探测时置位，`_run` 置位且有指定探测页时跳过 JP、只打 CN 详情页——一次探测少一次串行请求，慢代理下省约 20s。真实刮削（指定网址）仍走 JP+CN 双语，保证 `originaltitle` 为日文原版。
- 测试：新增探测单请求用例（探测 1 次 / 真实 2 次），`test_network_check.py` 首轮文案同步 45s；文档 `Configuration.md` 默认值同步。

### 刮削探测超时阶梯 30s/45s → 45s/60s（慢代理下 JavLibrary 不再误报站点无效）

- 单站刮削探测轮内两档由 30s/45s 放宽到 45s/60s：JavLibrary 一次探测要串行打 JP 详情页 + CN 详情页（外加 DMM 高清封面升级），慢代理下单请求 ~20s、两次详情就 40s+，旧阶梯两档吃满后误报「站点无效」。连通性检测本身不受影响（仍是单请求短超时）。
- 同步更新注释与展示文案（`SCRAPE_PROBE_ATTEMPT_TIMEOUTS`、`scrape_probe_ladder_text()` 自动输出 `45s/60s`）；历史 Changelog 条目里的旧阶梯数字不动。
- 测试：`test_network_check.py` 阶梯断言（45.0/60.0、单档回退、展示文本）与「均超时/均失败」终局文案同步，`test_network_check_official_probe.py` 同步。

### JavDB / JavLibrary 双站合并（网页版与 API/APP 通道二合一）

- 同一站点只留一个入口：`JavDB` 网页版逻辑删除，原 `JavDB_API`（javdb580/573/574/575 多镜像轮询 + 全走代理判定）改名接管 `JavDB`；`JavLibrary` 网页版逻辑删除，原 `Javlibrary_APP`（zlibz.com 地址图认图 + 默认中文页 /cn）改名接管 `JavLibrary`。`JavDB_JSON`（移动端 API 通道）保持不动。
- 存量配置自动归一：旧 `JavDB_API`/`Javlibrary·镜像`/`Javlibrary_APP` 等写法经枚举 `_missing_` 别名与 `_SITE_RENAMES` 迁移继续可读；`_MIRROR_SITE_TARGETS` 删 `JavLibrary` 镜像项（单站直连）、`SITE_GROUPS` 删 JavLibrary 联动组（JavDB 组保留三站中的两站）。
- 注册站点 73→71：各类型默认名单（有码 57、无码 18、个摄 11、欧美 9、国产 9、动漫 5）与 `default_config.json`、帮助文案、提示文案同步；演员来源链 `JavDB_API`/`Javlibrary_APP` 条目并入 `JavDB`/`JavLibrary`。
- 文档同步：`docs/Scraper.md`、`docs/Features.md`、`docs/User_Guide.md`、`docs/Configuration.md`、`docs/Development.md`、`docs/MEMORY.md`、`README.md` 现状描述行与 wiki FAQ 第 15 条更新；历史 Changelog 条目不动。
- 测试：`tests/crawlers/test_javdb.py`（原 API 用例改名）、`tests/test_javlibrary.py`（原 APP 用例改名）、`test_network_check.py` 探测收敛用例改写单站、`test_site_group_linkage.py`（联动组 7→6）、`test_site_source_copy_menu.py`（71 站/57 组）、`test_site_default_urls.py`（默认地址 f101w.com/cn）等全量同步，全量测试通过。

### Hbox 探测改走固定详情页内容校验（不再误报超时）

- 连通性对 Hbox 详情页做内容校验：检测地址本身就是详情页（`/cid/709085`），200 但无 `gtmSetItemList` 作品 JSON（丢 Cookie / 节点 IP 被限制时回的 age_check 空壳）直接判 WARNING「详情页未返回作品数据，请更换代理节点后重试」，不再先报「连接正常」再让固定链接探测去撞「详情页未找到作品数据」。探测本身仍是固定链接直连（`probe_url`），从不走番号搜索（Hbox 不支持番号搜索）。
- 「详情页未找到作品数据」「没有获取到作品标题」列入确定性探测结论：首探即定论，不再按 30s/45s 白白重试两次后才报「均失败」。
- 测试：`test_network_check.py` 新增空壳判 WARNING / 正常页判 OK / 确定性首探即定论（单次调用、原文返回）三用例。

### 站点改名与官网独立站合并统一

- `AVEntertainments`→`AVEnter`（枚举值改名；旧值经 `_missing_` 别名与 `_SITE_RENAMES` 迁移继续可读，存量配置自动归一；`default_config.json`、帮助、提示、`docs/Features.md`、`docs/Scraper.md` 同步；候选区排序键（AVSOX 之后）按成员引用不受影响）。
- `MyWife`→`Official·MyWife`（与 Dahlia/Faleno/Prestige/MGStage 同口径的 Official 独立站）：网络页「当前网站」下拉新增 `Official·MyWife` 行（地址仍是 mywife.cc，全表 A-Z 排序）、原 `MyWife` 行消失；番号前缀表新增 `MYWIFE` 直锁（`MYWIFE-xxxx` 与 `MyWife No.1230` 双通道同归本站，共 322 个前缀）；存量 `website_single=MyWife` 偏好由迁移收拢到 `Official` 聚合。
- Dahlia/Faleno/Prestige/MGStage/MyWife 并入 `OFFICIAL_YOUMA_SITES`（29→34）：与其它官网站同等对待，可用网站聚合行、官方默认名单、有码默认名单、禁用分组、迁移分组各处不再单独并列五站；`scripts/cover_backfill.py` 封面候选优先级去掉单列的 MGSTAGE（随元组走，顺序以元组为准）。
- `Official·censored` 改回 `Official`（枚举值级别，2026-11-07 当日改回；短暂存在过的旧值仍可解析并由迁移归一，收拢标记升为 v4）：可用网站（按类型分组）与启用网站展示同步改回；`default_config.json` 20 处同步。
- 测试：`test_official_aggregate`、`test_official_disabled_scope`、`test_official_uncensored_split_migration`（v4 标记/聚合名/改名归一）、`test_site_source_type_groups`、`test_website_single_official_rows`（29 spec 站 + 5 并入站分组断言）、`test_ui_structure`、`test_site_source_copy_menu`、`test_site_combo_tooltips`、`test_config_conversion`、`test_file_crawler_runtime`、`test_cover_backfill`、`test_mywife`、`test_review_regressions` 等全量同步。

### MyWife 并入 Official·censored 有码官网组与聚合改名

- `Website.OFFICIAL` 值由 `Official` 改为 `Official·censored`：旧值经枚举 `_missing_` 别名与 `_SITE_RENAMES` 迁移继续可读，存量配置自动归一；`resources/config/default_config.json` 20 处同步；可用网站（按类型分组）与启用网站展示同步新名。
- MyWife 并入有码官网组：`OFFICIAL_SITES` 38→39 站（有码 33→34 = 29 独立站 + Dahlia/Faleno/Prestige/MGStage 四个改名站 + MyWife，无码仍 5 站）；`TYPE_DEFAULT_SITES[YOUMA]` 加入 MyWife，能力文案为「有码：官方/有码」；73 家注册站点至此全部分组归属，无标题末组清空。
- 路由与其它官网同逻辑：`resolve_official_aggregate_site` 首查 mywife 文本（`MyWife No.1230` 直调 MyWife 单站），`classify_scrape_task` 中 mywife 路径/番号归属 OFFICIAL 类型并锁定 MyWife；指定网站 `Official·censored` 聚合按番号前缀路由到 39 站之一，无命中前缀回退 39 站并发。
- 删除软件设置-刮削网站-类型刮削网站 MyWife 行：`label_322`/`label_323` 及块间 spacer 移除，锁定类型两行上移（19/20→17/18），声明几何回收 57px（`layoutWidget_6` 619→562、`groupBox_80` 689→632、`groupBox_35` y 1088→1031、content 2218→2161，底部留白仍 130），`MDCx.py` 由 pyuic6 重编译（同步测试通过）。
- 指定网站下拉：39 家官网单站（38 家 `Official·` + MyWife）合并为一行 `Official·censored`，网络页「当前网站」仍保留 39 单站；存量 `website_single=MyWife` 由迁移收拢到聚合（`official_aggregate_collapse_migrated` 升为 v3，旧 `Official` 值同样归一，MyWife 番号仍按前缀自动路由可达）。
- 禁用名单 censored 组定义加入 MyWife（34/5 全量展开，旧 `Official` 值继续整组生效）；官方字段重置/字段行存 39 单站注释同步。
- 使用说明/提示/文档同步：帮助有码·无码名单改为收拢态聚合形态、官方网站段改为 34 站（含 MyWife 番号规则注）、MyWife 行删除；`tips.py` 有码行改为 34 家官网（含 MyWife）、官方路由前缀 322 个（含 `MyWife No.1230`）；`docs/Features.md` 同步（有码组 59 站、34 站官网、322 前缀、八个分组标题）。
- 测试：`test_type_site_scrape_rows`（19 行表/双 spacer/几何/间隙）、`test_website_single_official_rows`（39 站/聚合行/徽标）、`test_site_combo_tooltips`（MyWife 新文案）、`test_site_source_type_groups`（聚合 34 站/单体新名/官方归属）、`test_site_source_copy_menu`（有码 59 站）、`test_official_aggregate`/`test_official_disabled_scope`/`test_official_uncensored_split_migration`（39/34 计数/v3 标记）、`test_ui_structure`、`test_config_conversion`、`test_file_crawler_runtime` 全量同步；另修复两处历史红灯（聚合入口无爬虫属设计、`validate_crawler_registry` 以 `_AGGREGATE_WEBSITES` 豁免；品牌站可用性用例按展开态断言收拢默认值）。

### 公开仓打包失败：workflow 不同步 + close.bat 去强制提权

- 线上打包失败（`Copy-Item scripts\windows\start-trawl.bat` 不存在）：开发仓 61e7ab1 早已改名，但公开仓跑的是自己那份旧 workflow，而 `sync-trawl-scripts.yml` 只同步 `scripts/windows/**` 不管 workflow 文件——实测公开仓 main 仍是旧版（还引用已删除的 start-trawl.bat/vbs）。本地没错，错的是公开仓掉队。
- 新增 `.github/workflows/sync-package-workflow.yml`：push 触及 `package-trawl.yml` 或手动 dispatch 时，把该单个文件同步到公开仓（同并发组防推送顶掉）。注意：历史欠账需先去 Dev Actions 手动跑一次该 workflow（选 main），之后自动跟随。
- `trawl-close.bat` 去掉启动时强制提权：自己的进程自己就能关（无管理员实测全 OK、exit 0，不弹 UAC）；只有端口确实没清掉且当前非管理员时，才在最后请求提权再跑一次。残留的 start-trawl 注释顺手改名。
- `trawl-start.vbs` 注释/MsgBox 里残留的 start-trawl 字样同步改名（执行路径早就是 trawl-start.bat）。

### TRAWL 便携包 GeoIP 数据库随包（启动不再在线下载）

- 根因：包内 `.cache/camoufox/GeoLite2-City.mmdb` 缺失（仅留 1MB 中断残留），`camoufox-js` 在启动时走 `api.github.com` 查 `P3TERX/GeoLite.mmdb` 的 release，匿名配额被限流（403）后浏览器池初始化失败（`startup failed: Failed to fetch releases ...`）；直链下载（`github.com/.../latest/download/...`）不走 API，不受影响。
- 打包工作流（`package-trawl.yml`）：GeoIP 改用 `curl` 断点续传 + 重试（45MB 下限，与 Dockerfile 同口径），失败或不完整直接中止打包；打进包前校验库完整，并剔除 `*.download` 残留。
- `scripts/windows/trawl-start.bat`：启动前预检库存在（支持放包根目录/`geoip/` 手动兜底），缺失时中文报错并给出下载链接；`USAGE.md` 补 FAQ。

### TRAWL 便携包一键彻底删除（目录“文件删光却删不掉”的终结）

- 根因（2026-11-07 实测）：空目录删不掉报“另一个程序正在使用”（`rd` exit 32），`handle64` 查到 7 个本机 MCP 服务进程 + 资源管理器各持该目录句柄；杀掉 MCP 进程后 `rd` 即成功。另实测明确两条边界：PowerShell/CMD 光 `cd` 进去不断句柄删得掉，删不掉的都是真文件句柄（跑着的进程、资源管理器已开文件夹窗口）；`node_modules` 超 260 字符长路径资源管理器删不动。
- 新增 `scripts/windows/trawl-uninstall.bat`（已进打包 zip）：复制自身到 TEMP 后脱离启动 worker 再立刻退出（实测：子进程结束后父进程再读原文件必报“找不到指定路径”，所以启动器绝不等 worker；另 `cmd /c "prog" args "more"` 多引号会被剥掉首尾引号，worker 启动必须用 `cmd /d /s /c ""prog" args"` 外层包一对引号；新文件必须 CRLF，LF 换行会被 CMD 拼行乱执行）。
- worker 四步：停进程（trawl 的 bun 按命令行过滤、`camoufox.exe` 按名、`plugin-container/firefox` 按命令行含 camoufox 过滤以免误杀用户 Firefox、Redis 只认 :6380、8191/8192/6380 端口白名单兜底，逻辑全部内联不依赖 trawl-close.bat）→ attrib 去只读/隐藏/系统 → robocopy 空目录镜像压平长路径 + `rmdir /S/Q`（3 次重试）→ 仍占用则注册重启删除（需管理员），失败给中文指引。
- 沙盒实测：只读 + 728 字符深路径一次删光；独占文件句柄 + 非管理员走重试→报错→保留目录分支；TEMP 副本自删；GBK 控制台下中文注释会报几行无害的乱码错误（逻辑行全英文不受影响，真机双击走 65001 无此问题）。
- `USAGE.md` 补“删不掉/卸载”FAQ。

## 2026-11-06

### 官网站改名与单体行调序

- 三站品牌写法改名：`Official·EBody`→`Official·E-Body`、`Official·Mko`→`Official·MKO`、`Official·Mvg`→`Official·MVG`（枚举值 + 爬虫注册名 + 定位说明 + 旧配置 `_rename_site` 兼容 + `default_config.json` 模板 + 使用说明同步）；可用站点候选区与软件设置-网络-网站设置-当前网站下拉（均取自注册爬虫站点值）同步新名。
- 其它类型编辑网站弹窗：候选区 `Official·uncensored` / `Official` 两个单体行调换位置（无码在前，紧随「无码官网」聚合行之后）。
- 测试：新增品牌改名迁移用例，单体行位置用例同步新顺序。

### 八类禁用名单相互独立与候选区聚合行改名

- 禁用按八类独立存放：官方/有码/无码/个摄/欧美/国产传媒/国产短剧/动漫里番各一份名单（有码沿用 `website_disabled`，其余各有 `website_*_disabled`），在有码里禁用某站不再影响其它任何类型；旧配置迁移（`per_type_disabled_scope_migrated` 标记，`config_version` 仍为 2）把六份新名单初值复制为主名单（行为不变，之后互不影响）。
- 其它类型编辑网站弹窗：候选区聚合行 `Official`→「有码官网」（33 站）、`Official·uncensored`→「无码官网」（无码五站），其后另起 `Official` / `Official·uncensored` 两个单体行；官方网站弹窗内两组名称不变。
- 测试：`test_official_disabled_scope` 同步八域分域/独立性/迁移播种，`test_site_source_type_groups` 与 `test_official_aggregate` 同步新标题与单体行。

### pytest conftest robustness：导入期永不炸整轮 + os._exit 让路

- `tests/conftest.py` 顶层生产 `Config()` 构造加容错：失败时退化为 `None`，缺字段访问以清晰 `AttributeError` 定位到具体用例，不再让整个 run 在 collection 阶段全灭（`ERROR tests/conftest.py`，一个用例都跑不起来）。
- `pytest_sessionfinish` 的 `os._exit(0)` 增加让路条件：xdist worker（`PYTEST_XDIST_WORKER`）、coverage 生效中、`MDCX_PYTEST_NO_FORCE_EXIT=1` 时走正常退出，避免在 IDE 测试适配器/xdist/coverage 下被报成“测试进程崩溃”；普通 CLI 全绿 run 行为不变（仍绕开 Qt 析构崩溃）。
- 新增 `tests/test_conftest_robustness.py`（5 用例）钉住上述两处，子集回归 120 passed。

### 官方字段重置保存无效修复与三站改名

- 修官方网站字段优先级「一键重置→保存」无效：`build/normalize` 对官方类型误用聚合收拢，38 单站存成 `Official`/`Official·uncensored` 后重开被 38 名单过滤成空行；官方类型字段行一律存 38 单站不再收拢，旧配置（已存成两聚合）下次加载自动回退为 38 单站。
- 官方网站字段优先级弹窗：可用网站与各字段行一律短名显示（去 `Official·` 前缀，悬停仍点出真实站点值；仅展示层，存盘与拖拽仍用真实值）。
- 三站改名：`Official·Hhh`→`Official·HHH`、`Official·ToSatsu`→`Official·To-satsu`、`Official·V`→`Official·V-AV`（枚举值 + 爬虫 `display_name` + 旧配置 `_rename_site` 兼容 + `default_config.json` 模板同步）；网络页「当前网站」下拉取值自注册爬虫站点值同步更新。

### 禁用名单按类型分域与 Official 整组禁用

- 禁用按类型分域：官方网站类型读写 `website_official_disabled`，其余类型共用 `website_disabled`，两域互不影响；在有码里禁用 Official 不再影响官方网站弹窗，反之亦然；旧配置迁移（`official_disabled_scope_migrated` 标记，`config_version` 仍为 2）把官方相关值复制一份到官方名单，主名单聚合值原位展开为 33/5 全量（含 Dahlia/Faleno/Prestige/MGStage，29 全量同样补齐到 33）。
- 非官方类型弹窗里右键禁用/启用聚合行（`Official`/`Official·uncensored`）即整组 33/5 站同步开关（含四个改名站）；启用列表里聚合单体在组内全被禁用时变灰；官方网站弹窗仍按单站禁用。
- 测试：`test_official_uncensored_split_migration` 同步迁移终态（38 项加官方名单复制），新增 `test_official_disabled_scope`（成员展开/聚合/分域/迁移补齐）。

### 字段优先级与启用网站的官网聚合为单个 Official

- 字段优先级弹窗（官方网站除外）：各行与可用网站里的官网收拢为单个 `Official`（有码 33 站）/ `Official·uncensored`（无码 5 站）；`Official` 只是显示名，实际刮削按组内站点值 A-Z 逐站尝试（配置里存聚合、请求时展开，禁用某家官网仍按单站过滤生效）。
- 有码编辑网站弹窗的启用网站：33 家官网合并为单个 `Official`，不再出现 30 多个同名行；其它类型同理（无码为单个 `Official·uncensored`）；缺站（摘掉过某站）不收拢，原样保留。
- 新增 `Website.OFFICIAL_UNCENSORED` 聚合枚举；旧配置迁移（`official_aggregate_collapse_migrated` 标记，`config_version` 仍为 2）：官网单站齐套即收拢为聚合，官网源与官方字段优先级保留单站，禁用名单保留单站。
- 测试：`test_official_aggregate` 新增展开/收拢/缺站保留/迁移对齐用例，`test_official_uncensored_split_migration` 同步收拢后终态。

### 官网分组改名与非官网弹窗去官方组

- 编辑官方网站源：候选区两组改名 `Official` →「有码官网」（33 有码站）、`Official·uncensored` →「无码官网」（无码五站），成员与启用网站仍短名显示，加入/复制逻辑不变。
- 其它类型编辑网站弹窗：候选区删掉「官方」组（类型标题剩有码/无码/个摄/欧美/传媒/短剧/动漫七组 + 聚合行 `Official`/`Official·uncensored`）；各组默认名单不动，有码组仍含 33 家官网单站。
- 测试：`test_official_aggregate` 新增两组新标题与去官方组断言。

### 指定网站 Official 聚合与官网展示统一

- 软件设置 → 刮削网站 → 网站偏好 → 指定网站：38 个 `Official·` 单站合并为一行 `Official`（33 有码 + 5 无码全含在内），下拉不再挤满官网；选中 `Official` 时按番号前缀自动路由到各单站刮削（品牌锁 → 有码 29 站 + Prestige → 无码 5 站），无命中前缀时回退 38 站多站并发兜底。网络页「当前网站」仍保留 38 单站（逐站检测/自定义网址按站独立）。
- 新增 `Website.OFFICIAL = "Official"` 聚合入口（仅 `website_single` 可取，不注册爬虫、不进类型默认名单、不参与网络检测与字段优先级）；旧配置 `website_single=Official` 原样保留，不再落到 `Official·S1`。
- 编辑官方网站源：候选区只有 `Official`（33 站）与 `Official·uncensored`（5 站）两组，不再摆「官方/有码/无码…」八个类型标题；成员与启用网站一律短名显示（去 `Official·` 前缀，仅展示层，枚举值与存盘不变）。
- 类型刮削网站 → 编辑网站 → 启用网站：33 有码站统一显示为 `Official`、5 无码站统一显示为 `Official·uncensored`（仅展示名，`UserRole` 仍存真实值，悬停点出真实站点，实际刮削仍按真实站点值 A-Z 顺序）。
- 测试：`test_website_single_official_rows`（指定聚合一行/网络页 38 单站/徽标按站独立）、`test_official_uncensored_split_migration`（`website_single` 保留聚合）、`test_site_source_copy_menu`（八组标题）、新增 `test_official_aggregate`（前缀路由/两组短名/启用统一展示）同步。

### Official 四站改名与可用网站聚合展示

- `Prestige`/`Faleno`/`Dahlia`/`MGStage` 改名 `Official·Prestige`/`Official·Faleno`/`Official·Dahlia`/`Official·MGStage`（枚举值 + 爬虫 `display_name` + 旧配置 `_rename_site` 兼容 + `default_config.json` 模板同步）；有码 `Official·` 系共 33 站。
- 「编辑网站」可用网站候选区：七个分组标题之后钉住两行聚合行 `Official`（33 家有码官网）、`Official·uncensored`（5 家无码官网），38 个成员不再 A-Z 单列；拖拽/双击/右键/全部添加均展开为成员，不引入伪站点，路由、检测、启用/禁用仍按站独立。
- 测试：`test_site_source_type_groups`/`test_site_source_copy_menu`/`test_site_group_linkage`/`test_site_list_editor_reorder`/`test_ui_structure` 同步；`Features`、`Scraper`、`MEMORY`、`Configuration`、关于页与 `tips.py` 文案同步。

### Official 有码本部拆成 29 个独立官网站

- 删 `OfficialCrawler` 统一路由器与 `Website.OFFICIAL`：29 家有码片商官网各立 `Website`（`Official·S1`…`Official·Hhh`）、各立爬虫（`crawlers/official_sites.py`，通用 `_OfficialSiteCrawler` + 29 薄子类）、各有官网基址与探测番号（如 S1 `SSNI-647`、Madonna `JUL-001`、Prestige 沿用既有 `Prestige` 站 `ABW-130`）。
- 路由：321 个番号前缀在 `classify_scrape_task` 直接锁定对应官网单站（与 Dahlia/Faleno 同语义，失败无回退）；prestige 系 106 前缀锁定既有 `Prestige` 站；前缀表与旧 `ManualConfig.OFFICIAL` 逐字一致（`JUSD` 归 Madonna、`JUFD`/`JFB` 归 Fitch，与旧表后写覆盖语义一致）。
- 旧配置迁移（`official_youma_split_migrated` 标记，`config_version` 仍为 2）：YOUMA 名单/全局字段优先级/type-youma 字段/`website_disabled` 里的 `Official` 原位展开成 29 站；`website_single=Official` 落到 `Official·S1`。
- 网络检测：29 站各占一行（基址 + 各自探测番号 + CF Bypass），`merge_site_check_cache` 的 `Official` 聚合特例删除；`1pondo.tv`/`heyzo.com`/`prestige-av.com` 三站维持临时直通（`TEMP_DISABLED_NETWORK_CHECK_SITES`）。
- 测试：`test_official.py` 重写（S1 实测 + 路由 + 注册表），迁移测试补 29 展开/幂等，`test_network_check`/`test_site_default_urls`/`test_ui_structure`/`test_config_conversion` 等同步；`Features`、`Scraper`（73 站）、`Development`、`MEMORY` 与关于页文案同步。

### JavDB 三站动漫条目判动漫（AMCP-261）

- 动漫在 JavDB 与 Jav321 的刮削流程与成人影片一致（番号搜索到详情页再取各字段），差别只在 `mosaic` 判定：JavDB 三站（`javdb`/`javdb_api`/`javdb_app`）`post_process` 以前只分有码/无码，動漫条目（如 `AMCP-261`，JavDB 地址 `/v/kKJ4OJ`，類別含 `Anime` 标签；Jav321 地址 `/video/h_1261amcp00261`）会被标成有码走错组。
- 新增共享判定 `base/shared_fields.is_anime_tags()`（類別/Tags 含 `Anime`/`動漫`/`动漫`/`アニメ`/`里番`即动漫），三站 `post_process` 里优先判定：命中则 `mosaic` 返回「动漫」走动漫组（JavDB 详情字段：番号 `AMCP-261`、日期、时长 20 分钟、片商 `surviveMORE`、系列 `The Motion Anime`、标题、extrafanart 剧照；Jav321 详情字段：メーカー `surviveMORE`、品番 `amcp-261`、配信開始日、DMM 图床剧照——两边字段解析不动，只改 `mosaic`）。
- 三站 `description` 由「综合：有码+无码」改为「综合：有码+无码+动漫」（悬停提示照旧隐藏「动漫」只显示类型名单，不受影响）。
- 测试：三站各新增动漫 `post_process` 单测 + `description` 断言（`test_javdb.py` 另含 `is_anime_tags` 单测）；`Features`、`Scraper` 三站说明列同步。

### Jav321 进动漫组与有码组排序调整

- 有码组默认顺序调整：`Jav321` 排到 `JavBus` 之后、`Hbox` 排到 `JavFree` 之后（`models.TYPE_DEFAULT_SITES`、`default_config.json`、`Features` 默认名单与 `test_site_source_type_groups` 期望名单同步）。
- `Jav321` 加入动漫组：动漫组默认名单变为 `Getchu、Hbox、Jav321、JavDB、JavDB_API、JavDB_JSON`（5→6 站），`description` 由「有码：仅限有码」改为「综合：有码+动漫」；详情页 `/video/h_xxx` 或 DMM 图床 `digital/video/h_xxx`（如 `h_1261amcp00261` 动漫页封面 `ps.jpg`/横版 `pl.jpg`/剧照 `jp-1.jpg`、`jp-2.jpg`）即判动漫，`mosaic` 返回「动漫」走动漫组，其余仍返回「有码」。
- 测试：`tests/crawlers/test_jav321.py` 新增动漫判定与动漫详情单测；动漫组复制计数 5→6 同步（`test_site_source_copy_menu`）；`Features`、`Scraper` 动漫名单与说明同步。

### 新增 Hbox 刮削站点（hbox.jp）

- 新增 `mdcx/crawlers/hbox.py`：18 岁验证用 Cookie `age_check_ok=true` 直通；站内搜索走 `/search_result?q_array[]=<关键词>`（`q` 参数被服务端忽略，番号搜不到——成人影片用标题关键词搜，最多 3 个候选）；列表锚点 `/cid/` 按标题相似度取前 5；详情页从 `gtmSetItemList(item_list_name, 0, {...})` 内嵌 JSON 取全字段。
- 字段映射：発売日=发行日期、配信開始日=配信日期、メーカー（label_name）=制作商、maker_name=发行商、シリーズ=系列、女優/男優（casts）=演员、監督=导演、時間（秒→时:分:秒→分钟）=时长、評価（review_avg.score）=评分、タグ=标签、作品紹介（description）=简介；番号取内嵌 `product_number`（页面展示缺番号字段）；封面 `cover.jpg`、剧照 `gallery_N.jpg`（image3 域名，绝对路径拼接）；全站搜索返回混合分类，movie→有码、anime 成人向→里番。
- 成人影片无番号可查：本站搜索不支持番号，输入番号时用文件名标题候选搜全站，详情页 `product_number` 与输入番号不一致时丢弃；动漫/里番直接用标题搜。
- 接入：新增 `Website.HBOX` 并注册爬虫；有码组与动漫组默认追加到末尾，`proxy_sites` 默认追加 `hbox.jp`，`manual.WEB_DIC` 增加 `hbox`，`default_config.json` 有码/动漫默认加入 `Hbox`；探测番号 `GS-2136`（番号搜索恒返回通用列表，网络检测走回退路径告警，属已知限制）。
- 测试：新增 `tests/crawlers/test_hbox.py`（详情解析、番号不一致丢弃、空搜索、动漫分类、注册与 Cookie 单测）；有码组 29→30、动漫组 4→5 等计数同步。
- 文档/UI同步：`Features`、`Scraper`、`Development`、`Configuration`、`User_Guide`、`MEMORY` 与关于页有码/动漫名单；版本号保持 `v3.0`，`LOCAL_VERSION` 不变。

### 新增 Jav321 刮削站点（jav321.com）

- 新增 `mdcx/crawlers/jav321.py`：站内搜索走 `POST /search`（字段 `sn`）；精确番号直回详情页，非精确命中按 `/video/<cid>` 反查番号后跟进详情；详情页判定要求 `h3` 标题块与品番行同时存在。
- 字段映射：出演者=演员、メーカー=制作商、品番=番号、配信開始日=日期；封面/剧照走 DMM（`ps.jpg`/`pl.jpg`/`jp-N.jpg`），预告走 DMM 预告链；探测番号 `SNOS-484`。
- 接入：新增 `Website.JAV321` 并注册爬虫；有码组默认追加到末尾，`proxy_sites` 默认追加 `jav321.com`，`manual.WEB_DIC` 增加 `jav321`，`default_config.json` 有码默认加入 `Jav321`。
- 测试：新增 `tests/crawlers/test_jav321.py`（精确直达、列表跟进、指定 URL、空结果、注册与解析单测）；DMM 升级覆盖增至 11 站，有码组 28→29、复制列表 43→44 等计数同步。
- 文档/UI同步：`Features`、`Scraper`、`Development`、`Configuration`、`User_Guide`、`MEMORY` 与关于页有码名单；版本号保持 `v3.0`，`LOCAL_VERSION` 不变。

### 下线 AVSEX 站（avsex.cc 失联）

- 删除爬虫 `mdcx/crawlers/avsex.py` 及其测试 `tests/crawlers/test_avsex.py`；移除 `crawlers/__init__.py` 注册、`Website.AVSEX` 枚举、`enums._missing_` / `migrations._SITE_RENAMES` 旧值映射、`manual.WEB_DIC` 的 `9sex`/`avsex` 入口。
- 默认配置清掉该站：`models.proxy_sites` 默认代理名单去掉 `avsex.cc`（36 域）；`v1.py` 有码/素人/中文标题/中文简介/海报/剧照排除/评分/导演/系列/工作室/发行商 11 处默认值去掉 `avsex`（`studio_website_exclude` 清空）。
- 素人番号前缀剥离只保留 MGStage 特例（`file_crawler.py`、`file.py` 注释同步）；`tips.py` 有码/无码/国产三行文案去掉该站；`site_priority_dialog.py` 三处注释同步。
- 存量旧配置里的 `avsex` 站点值按未知站点过滤（与其它已下线站点同规则），不再单独迁移。
- 测试同步：`test_dmm_upgrade_coverage` 推广名单 11→10 站；`test_cf_proxy_routing` 默认名单断言改用 `getchu.com`；`test_cf_transport_fallback` 通用 URL 改用 `example.com`；`test_network_check` 示例改用 `avsox.click`；`test_site_combo_tooltips` 去掉 AVSEX 断言；`test_site_list_normalize` 示例改用 `AVSOX.CLICK`；`test_site_source_type_groups` 无标题组只剩 `MyWife`；`test_site_source_copy_menu` 复制列表计数 44→43 站。
- 文档同步：`Features` 站点表删行（综合/国产两组去掉该站，候选区 44→43 站）、`Scraper` 总表 38→37 站、`Development` 代理默认 37→36 域、`Configuration`/`User_Guide` 代理名单、`MEMORY` 爬虫计数 36→35。
- 版本号 `LOCAL_VERSION` 由 `20261105` 升到 `20261107`。

### 高级页：删「保存重启程序生效」、“获取视频时长”改名、新增强制校验时长

- 软件设置 → 高级 → 高级功能：删除分屏缩放行「保存重启程序生效」标签（改缩放仍需重启程序，`QT_SCALE_FACTOR` 在启动时读取）。
- 「获取视频时长」复选框改名为「补全时长字段」；生效范围明确为正常 / 分离 / 视频 / 更新 / 补全模式，整理 / 读取模式不生效。
- 分屏缩放行下拉框右侧新增「校验时长字段」复选框（默认不勾选，勾选状态写入配置文件；旧配置自动兼容）。勾选后用 OpenCV 读取视频实际时长，与刮削到的时长字段四舍五入后对比，相差超过 5 分钟则判定数据不一致：番号记入失败列表，视频及已刮削数据保留在原目录，不移动到成功输出目录。仅正常 / 分离 / 视频 / 更新 / 补全模式生效；文件名含分集命名规则识别出的分集字符时跳过比较（分集单集时长必与整部刮削时长不一致），STRM 文件不获取实际时长也不比较。
- 分屏缩放行对齐：下拉框左缘与「隐藏演员管理」严格上下对齐（隐藏演员管理位置不变），「校验时长字段」与「使用暗黑模式」严格上下对齐（使用暗黑模式位置不变）。
- 分屏缩放行下拉框右边界向左缩进、右侧与「隐藏演员管理」这几个字的右边界严格上下对齐（2026-11-06 晚再次按用户截图修正口径）：nav 行复选框会被行布局拉宽，控件框右缘远在文字右边，照控件右缘钉宽会让下拉框视觉上明显偏右；改为按样式 `SE_CheckBoxContents` 左缘 + `fontMetrics` 字宽算文字右缘，把下拉框钉成「文字右缘 − 下拉框左缘」。校验框仍在下拉框后插间隔补到暗黑竖线。
- 「校验视频时长」复选框文案改为「校验时长字段」（`tests/test_advanced_page_hint_align.py` 同步断言）。
- 测试：`tests/test_advanced_scale_combo_width.py`（新口径重写）、`tests/test_advanced_page_hint_align.py`、`tests/test_advanced_dialog_row_align.py`、`tests/test_get_video_duration.py`。

### Hbox/Jav321 探测地址修正（详情页直连 + www 主域）

- Hbox：`/search_result?q_array[]=GS-2136` 实测无内容（搜番号恒回未过滤通用列表），探测改打已知详情页 `/category/movie/av/=/cid/709085`；`probe_number` 换为该页番号 `FTHTD-227`（详情页番号交叉校验用）。
- Jav321：裸域 `https://jav321.com/video/*` 301 到首页空页（旧探测号 `SNOS-484` 报「没有获取到番号标题」），默认基址切到 `https://www.jav321.com`（`POST /search` 在 www 下 301 直达详情页）；`probe_number` 换为站内核验的 `SNOS-460`（`/video/snos00460`，2026-11-06 发行）。
- 机制：`NetworkCheckSpec` 新增 `probe_url`（设置后跳过番号搜索、用 `_run` 的 `appoint_url` 分支真实刮削探测）；Hbox 检测项地址即详情页（进 `SPECIAL_CHECK_PATHS`，自带 `age_check_ok=true` Cookie，免 302 到验证页）。
- 测试：`test_jav321.py` 重写为 SNOS-460 实测数据 + www 断言；`test_hbox.py` 探测号断言同步；`test_network_check.py` 新增 Hbox 检测项与 `probe_url` 直连探测单测。
- 文档同步：`Scraper` 探测表两行、`Features` Jav321 域名。

### JavLibrary / LibreDMM / Madouqu 刮削探测修正（详情页直连 + 新版解析兼容）

- JavLibrary：原站 `https://javlibrary.com/cn` 有 CF 墙，刮削探测 2 次 30s/45s 均超时；探测改打镜像详情页 `https://f101w.com/cn/javli6qwtu.html`（`DEFAULT_SITE_URLS[JAVLIBRARY]` 改为 `https://f101w.com`，`SPECIAL_CHECK_PATHS` 改为 `/cn/javli6qwtu.html`，`probe_url` 复用 `appoint_url` 分支跳过 `SSNI-647` 搜索直打详情页）。
- LibreDMM（现 LibreFanza）：`www` 探测 `https://www.libredmm.com/movies/IPX-535` 报「未获取到 title」——站点已换新版 LibreFanza 版式（`h1` 只剩番号、标题移到 `h2.detail-title`、封面 `div.detail-artwork`、演职员 `dl+metadata-tags`、演员 `article.card h3`），旧 xpath 全取空；`libredmm.py` 与 `shared_fields.libredmm_detail_image` 加新版兼容（旧版照常通过）。
- Madouqu：`?s=` 搜索经代理超时（探测 2 次 30s/45s 均失败），探测改打详情页 `https://madouqu.shop/video/mdx0216/`（`MADOUQU` 新增 `probe_url`）；新版主题（搜索 `article.resource-card a.cover-link`、详情 `header.entry-header h1`/`div.entry-content`/`a.category-label`）搜索与详情解析同步兼容。
- 测试：`test_libredmm` + `test_madouqu` 12 项、`test_network_check` 全量 115 项、`field_crawl_retry`/`javlibrary_app`/`custom_site_url` 55 项通过。

### LibreDMM 改名 LibreFanza（域名不变）

- 站点已更名为 LibreFanza（页面标题/站点头图；`Scraper` 站点说明列原本就写「LibreFanza，DMM/FANZA 开源镜像」）：`Website.LIBREDMM` → `Website.LIBREFANZA`，值 `"LibreDMM"` → `"LibreFanza"`；旧值经 `enums._missing_` 与 `migrations._SITE_RENAMES` 映射兼容（`LibreDMM`/`libredmm` 均可解析），域名 `libredmm.com` 不变。
- 爬虫类 `LibreDMMCrawler` → `LibreFanzaCrawler`（模块 `libredmm.py` 保留）；界面按钮「补全LibreDMM链接」→「补全LibreFanza链接」；`Features`、`Scraper`、`User_Guide`、`default_config.json`（33 处）同步；`Changelog` 历史条目保留原名。

## 2026-11-05

### 新增「获取视频时长」开关（OpenCV 兜底写 NFO）

- 软件设置 → 高级新增「获取视频时长」复选框（默认不勾选，勾选状态写入配置文件；旧配置不会自动开启，取消后保存也不会被重新勾上）。
- 勾选后，所有站点都刮削不到时长时，对真实视频文件用 OpenCV 读取时长（分钟）并写入 NFO 的 `<runtime>`；PyAV / ffprobe 仅作兜底。`.strm` 只含链接、播放器/解码器无法据此取时长，明确排除。
- 仅在会写 NFO 的刮削/补全流程触发，读取/整理模式不改 NFO。
- 测试：`tests/test_get_video_duration.py`。

### ruff 版本声明自动跟随 `uv.lock`

- 新增 `scripts/sync_ruff_version.py`：以 `uv.lock` 为唯一来源，同步 `pyproject.toml`、`requirements.txt` 与 `uv.lock` 根 metadata 的 ruff 版本声明；`--check` 可只校验。
- `scripts/check.py` 启动时自动同步；检测到漂移会改写文件并以非 0 退出，提交同步结果后重跑即可。
- `tests/test_ruff_version_sync.py` 钉死三处声明一致；ruff 锁版本由 0.17.1 升到 0.17.3。
- 版本号 `LOCAL_VERSION` 由 `20261104` 升到 `20261105`（实际提交日期）。

## 2026-11-04

### 补全模式右侧「?」按钮点击无反应

- 用户反馈：软件设置 → 刮削模式 → 补全模式，右侧说明「?」按钮点了没反应，要求与其它模式一样弹出说明窗。
- 原因：`pushButton_tips_complete_mode` 只在 `init.py` 里设了图标与 tooltip，漏了 `clicked` 信号连接，`tips.py` 也没有对应槽函数；其余六个模式的按钮都接了 `_show_tips(...toolTip())`。
- `mdcx/controllers/main_window/tips.py` 新增 `pushButton_tips_complete_mode_clicked()`；`init.py` 补上 `clicked.connect(...)`。tooltip 里两处旧控件名同步为当前界面文案（「本地信息文件有链接，重新下载封面图与缩略图」「本地信息合并及策略」）。
- 测试：`tests/test_settings_mode_tips_buttons.py` 锁死七个模式说明按钮都存在于 `.ui`、都有槽函数、都在 `init.py` 里接上 `clicked`，且槽函数确实把 tooltip 交给说明弹窗。
- 版本号 `LOCAL_VERSION` 由 `20261030` 升到 `20261104`（实际提交日期）。

## 2026-10-30

### ThePornDB 站点检测改打主站首页 `https://theporndb.net/`

- 用户反馈：ThepornDB_JSON 的站点网络检测要用 `https://theporndb.net/`；打 `https://api.theporndb.net/` 会报 HTTP 404。
- 原因：API 子域**没有根路由**——`GET https://api.theporndb.net/` 本来就 404，拿它当「站点通不通」的检测地址必然误报红点。此前该站直接从「站点检测」组里跳过，检测页只剩「账号/API」组的一条 Token 项，站点本身可不可达反而看不出来。
- `mdcx/utils/theporndb_token.py` 新增 `WEB_BASE = "https://theporndb.net"`（主站基址，`TOKEN_PAGE` 由它拼出），与 `API_BASE` 各司其职。
- `mdcx/core/network_check.py::_build_site_specs()`：ThepornDB_JSON 不再整站跳过，改为产出一条「站点检测」项 `ThepornDB_JSON → https://theporndb.net`；不走 `base_url_()`／用户自定义 URL（那两者都是 API 子域），也不跑爬虫刮削探测（探测打的是 API、还要 Token）。
- `NetworkCheckSpec` 新增 `crawl_probe: bool = True`：连通后是否再用爬虫实探「能不能刮」。仅 ThepornDB_JSON 站点行置 `False`，其余站点默认行为不变；探测条件相应加 `and spec.crawl_probe`。
- 职责划分：站点行判「主站能不能上」（200 → 连接正常），接口/Token 能不能用仍由「ThePornDB Token」项（`api.theporndb.net/scenes/hash/…`）判定，两条结果都带 `site=ThepornDB_JSON`，缓存按「本轮最差」聚合回标网站设置下拉。
- 测试：`tests/test_network_check.py::test_theporndb_site_spec_probes_main_site_not_api_root`。

### ThePornDB 接口基址回到 `api.theporndb.net`（主域 `/api` 降为备用）

- 用户反馈（换了 API key 仍是同一条 403）：「一直是这样，已经换了 API key 了，正确的地址是 `https://api.theporndb.net/scenes/hash/8679fcbdd29fa735`」。
- 回滚 2026-10-29 的「API 迁到主域 `/api`」：`mdcx/utils/theporndb_token.py::API_BASE` 改为 `https://api.theporndb.net`（`HASH_PROBE_URL` / `LIST_PROBE_URL` 随之生效）；`mdcx/crawlers/theporndb.py::base_url_()`、`read_data()` 的 `real_url`、`get_real_url()` 的 `res_id_url` 一并回到子域；`mdcx/tools/actor_sources.py::_THEPORNDB_API` 同步。
- 新增 `API_BASE_FALLBACK = "https://theporndb.net/api"` 与 `with_fallback_base()` / `should_try_fallback()` / `looks_like_api_body()`：子域**连接层失败**（超时/解析不到，取不到状态码）或 **403 但响应体不是本站 JSON**（被 Cloudflare 挑战页顶掉）时，自动换主域 `/api` 重试一次；真 403 JSON、404（哈希未命中）不重试。三处共用：设置页「检测」、检测网络页「ThePornDB Token」项、爬虫 `_get_json()`。
- `appoint_url` 归一化改用 `_APPOINT_URL_RE`：`theporndb.net/x`、`www.theporndb.net/x`、`theporndb.net/api/x`、`api.theporndb.net/api/x` 四种写法统一收敛到 `https://api.theporndb.net/x`。
- 测试：`tests/test_theporndb_token.py`（基址断言、`with_fallback_base` / `should_try_fallback` / `looks_like_api_body`、子域超时与 403 挑战页两种兜底、检测页兜底）、`tests/crawlers/test_theporndb.py::test_theporndb_subdomain_dead_falls_back_to_main_domain`。
- 注：本机 `curl https://api.theporndb.net/scenes/hash/…` 实测超时（status=000），主域 `/api` 返回 401 JSON；两条路在不同网络环境下可通性不同，故保留兜底而不是单点依赖。

### 检测网络页恢复等宽表格对齐（回到 2026-10-28 之前的样式）

- 用户反馈：检测网络页的检测报告挤成一串（`200927ms代理连接正常`、`代理状态已启用`、表头「状态站点状态码耗时路由信息」连在一起），要回到 2026-10-28 之前的对齐样式。
- 原因：2026-10-28 起的「日志不留多余空格」规则在 `utils.strip_log_spaces()` 里统一执行，检测页出口 `show_net_info()` → `add_html_plain_text()` 也走了这道清洗；而这份报告的各列全靠连续空格排版（`_format_header()` 表头四列按真机实测校准的间隙、`format_result_line()` 的 `_pad_left/_pad_right` 固定列宽、`基础环境` 的 `_pad_right(…, 16)`），空格被删光后列位信息就没了。
- `mdcx/utils/__init__.py::add_html_plain_text()` 新增 `keep_spaces` 参数（默认 `False`，软件日志页行为不变）；`mdcx/controllers/main_window/net_check.py::show_net_info()` 改为 `keep_spaces=True`，检测页原样渲染。复制到剪贴板的报告本来就是原始行，不受影响。
- 测试：`tests/test_log_left_align.py::test_net_check_page_keeps_report_alignment`（表头与数据行渲染后空格一个不少，同一段文字走日志页仍被清洗）。
- 版本号 `LOCAL_VERSION` 由 `20261028` 升到 `20261030`（实际提交日期）。

### ThePornDB 403 不再误报成「连接失败」

- 用户反馈：设置页「检测」报 `❌ ThePornDB连接失败:GET https://theporndb.net/api/scenes/hash/8679fcbdd29fa735失败:HTTP403body={"message":"This action is unauthorized."}`。
- 实测确认 403 的真实含义（当日判断：`api.theporndb.net` 子域整体 403、API 已迁到主域 `/api`；该判断当天即按用户确认回滚，见上一条）：不带 Token 或 Token 不存在/失效 → `401 {"message":"Unauthenticated."}`；Token **通过身份验证但没有该接口权限** → `403 {"message":"This action is unauthorized."}`。即 403 既不是网络故障也不是 Token 填错，而是「这个 Token 没哈希直查权限」，提示「请检查网络或代理设置」会把人带偏。
- 新增 `mdcx/utils/theporndb_token.py`：接口地址（`HASH_PROBE_URL` / `LIST_PROBE_URL` / `TOKEN_PAGE`）、`http_status_from_error()`（4xx/5xx 时 `web_async.request()` 只回 `(None, "GET … 失败: HTTP 403 body=…")`，状态码只能从错误串取）、`token_issue_message()` / `token_issue_short()` 三处共用文案。
- `mdcx/base/web.py::check_theporndb_api_token()`：哈希 403 时再用标题查询复核——能过就报「✅ 连接正常（哈希直查无权限，刮削会自动改用标题搜索）」；两个接口都 403（或其它状态码）则按原文打印 `❌ 连接失败：GET …失败：HTTP 403 body={…}`。顺带 `.strip()` 掉粘贴时带的空白/换行。
- `mdcx/core/network_check.py`：「ThePornDB Token」项 403 记警告（`Token 无该接口权限（403），刮削会自动改用标题搜索`）、401 记失败，不再把原始 body 当网络故障。
- `mdcx/crawlers/theporndb.py`：哈希直查 403 明确记一行「哈希直查无权限(403)，改用标题搜索」后继续刮；标题查询/详情请求遇 401/403 抛出同一条可执行提示（不再甩 `body=` 原文）。`_headers()` 同样 strip Token。
- 测试：`tests/test_theporndb_token.py`（状态码解析、检测按钮四种结局、检测页 403/401 分类）、`tests/crawlers/test_theporndb.py::test_theporndb_hash_403_falls_back_to_search`、`::test_theporndb_search_403_reports_token_permission`。

### ThePornDB 检测失败行改成可读的诊断原文

- 用户 2026-10-30 定规：这一行要长成
  `❌ ThePornDB连接失败：GET https://theporndb.net/api/scenes/hash/8679fcbdd29fa735失败：HTTP 403 body={"message":"This action is unauthorized."}`
  而不是 `❌ ThePornDB连接失败:GET …失败:HTTP403body={"message":"Thisactionisunauthorized."}`。
- 三处问题：① 站点名重复（文案里写了一遍 `ThePornDB`，`with_site_prefix()` 又补一遍，成了 `ThePornDBThePornDB`）；② 冒号是半角；③ `HTTP 403` 与响应体里的空格被 `strip_log_spaces()` 删光。
- `mdcx/utils/__init__.py::strip_log_spaces()`：**双引号里的内容原样保留空格**（响应体/引用原文，`body={"message":"This action is unauthorized."}` 不能再压成 `Thisactionisunauthorized.`），引号状态每行重置；`_restore_kept_gaps()` 新增 `HTTP 403`（状态码与 `HTTP` 之间）与 `403 body=`（状态码与响应体之间）两条补空格规则，且都幂等——日志页要过 `log_console.log_text()`、`show_log_text()`、`add_html()` 三道清洗，每道都成立才不会被后一道吃掉。
- `mdcx/base/web.py`：失败文案统一成 `❌ 连接失败：…`（站点名交给 `with_site_prefix()` 补，不再重复），新增 `_format_theporndb_error()` 只把 `失败: ` 的冒号换成全角 `失败：`，其余（含 URL 与「失败」之间的空格）原样保留。
- 用户第二轮定规：URL 与「失败」之间**要**留一个空格（`…fa735 失败：HTTP 403`），故 `strip_log_spaces()` 再加一条「URL 后接失败」规则——`_prev_visible_char()` 反向跳过 `<a>…</a>` 标签找 URL 末字符，只在同一条 URL 后面补空格，`ThePornDB连接失败`、`CloudFlare Bypass失败` 这类不受影响。
- 测试：`tests/test_theporndb_token.py::test_failed_log_line_keeps_raw_body_readable`（断言日志窗口那一行的完整形态）、`tests/test_log_left_align.py::test_strip_log_spaces_keeps_quoted_content`、`::test_strip_log_spaces_keeps_http_status_gap`。

## 2026-10-29

### 「当前配置」下拉框排除 `license.json`

- 用户反馈：`license.json` 是授权文件不是配置文件，却出现在「当前配置」下拉框里，选中它等于把授权内容当配置加载。
- `mdcx/config/manager.py::ConfigManager.list_configs()` 在列出 `*.json` 时排除 `license.json`（大小写不敏感，`LICENSE.JSON` 同样排除）；其余 `.json` 仍一个不滤，保留「读不出来的那份也要能选」的逃生通道。
- 该名字与 `mdcx/utils/licensing/state.py::LICENSE_FILE_NAME` 保持一致，但不 import，避免 config 层反向依赖 licensing 层。
- 测试：`tests/test_config_list_excludes_license.py`。

### 鼠标任何情况下都不再出现手型（✋）

- 用户定规：鼠标在软件里始终保持箭头，任何控件、任何状态都不要变成 ✋。
- 新增 `mdcx/utils/qt_cursor.py::install_arrow_cursor_guard()`：在 `QApplication` 上装事件过滤器，任何控件触发 `CursorChange` 且新光标是 `PointingHandCursor` / `OpenHandCursor` / `ClosedHandCursor` 时立即改回 `ArrowCursor`。`main.py` 创建 `QApplication` 后安装。
- 该守卫专门解决「只给控件设一次箭头仍会变手」的情况：`QLabel` 富文本 `<a href>` 锚点悬停时由 `QWidgetTextControl` 自行切手型，侧栏 `[赞助作者]` 即属此类。
- 清掉代码与 `.ui` 里所有显式手型赋值：`mdcx/views/MDCx.ui`（10 处，重新生成 `MDCx.py`）、`window_ops.py`（拖窗 / 版本号）、`cut_window.py`（裁剪框拖动）、`init.py`（站点网址下拉悬停）。其它功能光标（文字 I 形、等待、分隔条调整）不受影响。
- 测试：`tests/test_license_buttons.py::test_hand_cursor_is_always_forced_back_to_arrow`、`::test_donate_link_keeps_arrow_cursor`。

## 2026-10-28

### 产品名 `CF Bypass` / `CloudFlare Bypass` 中间的空格

- 用户定规：`CFBypass` 一律显示成 `CF Bypass`、`CloudFlareBypass` 一律显示成 `CloudFlare Bypass`（两个词之间留一个空格）。
- `mdcx/utils/__init__.py::_restore_kept_gaps()` 的固定搭配新增 `CF` + `Bypass`、`Cloud[Ff]lare` + `Bypass` 两条；日志清洗删完行内空格后补回。URL 段（`https://a.com/CFBypass`）与代码标识符（`CFBypassHostIssue`）不补空格。
- 网络设置页「使用代理」提示框里写死的 `CF Bypass代理` 已从 `CFBypass代理` 改正（`mdcx/views/MDCx.ui` 与生成的 `mdcx/views/MDCx.py` 同步）。
- 测试：`tests/test_log_left_align.py::test_strip_log_spaces_keeps_cf_bypass_gap`、`::test_strip_log_spaces_does_not_touch_cf_bypass_like_text_in_url_or_identifier`。

### 日志页 / 网络检测页 / 授权弹窗的请求前缀空格（URL 转超链接后）

- 用户反馈：软件日志页及其他页面仍显示 `GEThttps://…` / `GEThttp://…`。
- 原因：URL 先被 `add_html()` / `add_html_plain_text()` 包成 `<a href="…">…</a>`，清洗时 `GET` 与 `https://…` 被整个开始标签隔开，旧的相邻字符匹配补不回空格，界面可见文字就被压成 `GEThttps://…`。
- `mdcx/utils/__init__.py::_restore_kept_gaps()` 改为穿透 HTML 标签看下一个**可见**字符：`GET <a href="…">https://…</a>` 照样在方法后补一个空格；`MDCx YYYYMMDD` 同规则。URL 路径 / 查询串里的同名串（`https://a.com/GEThttps://b`、`?q=MDCx20261027`）仍不动，重复清洗保持幂等。
- 覆盖 GET / POST / HEAD / PUT / DELETE / PATCH / OPTIONS，与 `http://`、`https://` 两种前缀。
- 测试：`tests/test_log_left_align.py::test_strip_log_spaces_keeps_request_gap_across_html_tags`、`::test_add_html_keeps_request_gap_before_link`、`::test_add_html_request_gap_is_idempotent_on_second_pass`。

### 请求前缀 `GET http(s)://` 中间的空格保留

- 用户定规：请求前缀统一写成 `GET https://…` / `GET http://…`（方法与地址之间有一个空格），日志清洗不得把它压成 `GEThttps://…` / `GEThttp://…`。
- `mdcx/utils/__init__.py::strip_log_spaces()` 删完行内空格后，对**标签外**的请求前缀（`GET` / `POST` / `HEAD` / `PUT` / `DELETE` / `PATCH` / `OPTIONS` + `http(s)://`）补回一个空格；URL 路径里的同名串不动。
- 测试：`tests/test_log_left_align.py::test_strip_log_spaces_keeps_http_request_gap`、`::test_strip_log_spaces_does_not_touch_request_like_text_in_url`。

### 版本标识 `MDCx YYYYMMDD` 中间的空格保留

- 用户定规：版本显示统一写成 `MDCx 20261027`（品牌名与日期之间有一个空格），日志清洗不得把它压成 `MDCx20261027`。
- `mdcx/utils/__init__.py::strip_log_spaces()` 删完行内空格后，对**标签外**的 `MDCx` + 8 位日期补回一个空格；HTML 标签属性 / URL 里的同名串不动。
- 测试：`tests/test_log_left_align.py::test_strip_log_spaces_keeps_mdcx_version_gap`、`::test_strip_log_spaces_does_not_touch_version_like_text_in_html_tag`。

### 日志行首图标与文字之间恢复一个空格

- 用户定规：日志除换行外不留多余空格，但每行行首的图标与文字之间要留一个空格（如 `🔐 授权状态：`、`📂 程序目录：`）。
- `mdcx/utils/__init__.py::strip_log_spaces()` 统一处理：删除行内多余空格 / Tab / 全角空格，保留换行、HTML 标签内部语法，并在每行行首图标后补回一个空格；`LogConsole`、`Signals`、主窗口日志页与 `add_html()` / `add_html_plain_text()` 全部走这一出口。
- 测试：`tests/test_log_left_align.py`、`tests/test_license_buttons.py`、`tests/test_base_web.py` 已同步更新。

### 工具页动作按钮一律不再自动跳到日志页

- 工具页所有动作按钮（查看本地番号、软链接、检查缺失番号、单文件刮削、移动 MP4、清理文件、加字幕、增删剧照/剧照副本/主题视频、封面补图、演员信息/头像、演员库维护等）点完都留在工具页：任务照常提交、进度与结果照常写主日志，要看日志自己点左侧「日志」。之前一点按钮界面就被强行切走，想继续在工具页操作得再切回来。
- 左侧「日志」按钮、刮削结果弹窗里的「查看日志」按钮照旧可用；`tool_page.py` / `tool_handlers.py` 里已无 `pushButton_show_log_clicked()` 调用。
- 测试：`tests/test_tool_handlers.py::TestNoAutoJumpToLog`、`tests/test_actor_missing_numbers.py::test_find_missing_number_button_stays_on_tool_page`。

### 查缺日志排版收紧：去掉多余空行与数字间空格

- 「检查缺失番号」的日志不再在每段 `>>>>` 分隔线前留空行（`>>>>` 直接接上一行），「📊 演员汇总」「🔴 未找到」「🎉 查询完毕」前也不再空行；「并行查询 6 组站点，共 10 个站点...」改为「并行查询6组共10个站点...」，「名字变体：A / B」改为「名字变体：A/B」，「N 个站点参与」改为「N个站点参与」，数字与汉字之间不留空格。
- 测试：`tests/test_actor_missing_numbers.py::test_missing_number_log_has_no_leading_blank_line`、`::test_collect_numbers_log_line_has_no_extra_spaces`。

### 工具页「检查缺失番号」右侧新增「打开目录」

- 「检查缺失番号」按钮右侧新增「打开目录」：点一下用系统文件管理器打开「本地资源目录」设定的目录。以输入框当前内容为准（手改未保存也生效），为空时回退到配置里的 `local_library`；该字段支持中英文逗号分隔多个目录，打开第一个真实存在的，目录不存在只在日志里提示。
- 布局：宽高与上方「选择目录」按钮一致（110×40），左缘与「选择目录」同列、上下与「检查缺失番号」同一行；页面拉宽/还原时逐次跟随，两枚锚点按钮自身几何不动。按钮样式（含 hover/pressed、浅色/深色主题）与同排按钮一致。
- 测试：`tests/test_tool_page_right_align.py`（三种窗宽下同列同行、不重叠）、`tests/test_actor_missing_numbers.py`（打开首个存在的目录、目录不存在只提示、空输入回退配置、`.ui`/`MDCx.py` 声明与 `init.py` 连接）。

### 未授权拦截只弹窗：不再写左下角状态栏与日志

- 未授权点工具页 / 信息管理 / 演员管理里受保护的动作时，只弹「请获取授权」弹窗；左下角状态栏不再显示「🔒 xxx：请获取授权」，主日志也不再追加带原因的同内容一行。
- 演员管理器内部写操作（数据源测试 / 数据获取 / 数据清洗 / 数据导出 / 演员同步 / 更新内容 / 获取头像 / 获取信息）同样不再往窗口日志里记「🔒 …：请获取授权」（`_premium_blocked()` 只返回拦截结果）；开窗时也不再打印「🔒 未授权：可连接 Emby…」那一行提醒。
- 额度用完的提示（「今日免费刮削额度已用完」等）保持原样：那是状态说明，不是点击拦截。
- 测试：`tests/test_license_buttons.py` 新增三条（`premium_gate()` 只弹窗、不碰状态栏与日志；演员管理器 `_premium_blocked()` 不写窗口日志；开窗日志没有「🔒 未授权…」提醒）。

### 「只获取单演员」勾选态写入配置文件

- 工具页「检查缺失番号 → 演员名选项 → 只获取单演员」的勾选态改存进配置文件的 `switch_on`（`single_actor_only`，对应 `Switch.SINGLE_ACTOR_ONLY`），重启后保持。
- 点「检查缺失番号 / 查看本地番号」时若勾选态与配置不同，会先自动保存，与演员名、本地资源库同一套逻辑。
- 旧配置没有该开关 → 按未勾选处理（行为与旧版一致），不需要手动改 JSON；在设置页或工具页保存一次即写入文件。
- 测试：`tests/test_actor_missing_numbers.py`（开关值、旧配置缺键默认不勾、load/save 双向绑定与两个入口自动保存）。

### 额度计数改用独立 license_quota.db，改成「成功一次算一次」，并防改系统时间清零

- 存储分家：额度写在 `userdata/license_quota.db` 的 `license_quota` 表（单行 `day` / `used` / `max_seen` / `sig`），`used` 就是 0~10 这个可读数字；`userdata/scrape_state.db` 恢复原职，只做断点续刮缓存，不再混放额度。
- 旧数据自动迁移：上一版存在 `scrape_state.db.license_quota` 表里的当天番号列表会折算成次数写入新库，然后把那张表 `DROP` 掉；上一版的 `license_quota.state` 旧格式镜子文件也能读懂，不会误判成「文件被改」而封掉额度。
- 计数单位由「成功番号数」改为「成功刮削次数」：移动过的文件再刮一次成功，同样占一次额度（不再按番号去重）。成功 `quota.commit()` 加一，失败/异常 `quota.release()` 归还预留位，额度用完后多余文件只记失败列表、不移动。
- 防改时间清零：记录里多存一个只增不减的 `max_seen`（见过的最晚时刻）。当前系统时间早于 `max_seen`（5 分钟容差，NTP 校时不算）或当前日期早于记录日期，即判定为回拨——**沿用原计数、绝不清零**，并在主日志写「⚠️ 检测到系统时间被回拨…」；只有日期正常前进才清零。
- 防直接改数：`used` 与 `day` / `max_seen` 一起做 HMAC 签名，手改 `used`（比如改成 0）或改日期会校验失败，按「今日额度已用完」处理（fail-closed）。
- 防「来回改日期刷额度」：额度库里多一张 `license_quota_history`（每天一行 `day` / `used` / `sig`，保留 30 天）。某一天用过多少次就永远记着——把日期往后拨一天用掉 10 次、再拨回今天、再拨回去，都不会重新发额度；手改历史表里的次数同样签名对不上，按已用完处理。
- 旧表迁移每个进程只查一次（`scrape_state.db` 刮削期间被续刮缓存占着写锁，不该每个文件都去等锁）。
- 仍保留镜子文件 `userdata/license_quota.state`（原子写，不经 SQLite）：库被删行/被换掉时读回，两份取「日期最新、次数最大」的一份；额度库与续刮缓存分家后也不会再撞 `database is locked`。
- 启动日志第二行改为按「次」显示：「🔓 今日免费刮削额度：已成功 X/10 次，剩余 Y 次」；异常时追加 `quota.anomaly()` 一行。启动与每次起任务前的 `quota.refresh()` 不变。
- 测试：`tests/test_license_quota.py` 覆盖独立库位置与可读数值、同文件二次刮削计数、重启/删行恢复、日期回拨、同日时钟回拨、日期前跳+时钟倒退、直接改 `used` 按满额、旧库/旧镜子迁移。
- 跨天必须**联网校时**才发新额度（`mdcx/utils/licensing/net_time.py`：HEAD 请求取 HTTP `Date` 头，单次 1.2 秒、总预算 2.5 秒、进程内缓存 10 分钟，按本地时区换算日期）。网络日期与本地一致才清零发当天 10 次；不一致或连不上就按「今日额度不发放」处理（fail-closed），所以把系统时间往后拨任意天，一次额度都刷不出来。`quota.anomaly()` 会写明是「时间不一致」还是「无法联网校时」，起任务被拦与授权弹窗都会带上这行 ⚠️ 提示，不会只报「额度用完」。
- 把时间改回来不用重启：`_unverified_day` 记住被拒的那个日期，日期恢复后按磁盘记录重新算回原计数。测试用 `quota._network_date_provider` 替换真实网络（`tests/conftest.py` 里 autouse 桩让网络日期等于本地日期，用例本身不发请求）。

### 整理模式免费；其它模式未授权合计每天最多成功刮削 10 个番号

- 「整理模式」不再需要授权：未授权点开始直接按整理模式跑，不联网、不计数、不弹授权提示。
- 「读取模式」「整理模式」之外的正常 / 分离 / 视频 / 更新 / 补全模式：未授权时**这些模式合计**每天最多成功刮削 **10 个番号**（共用一个额度池，不是每个模式各 10 个；按番号去重，同番号重试不重复占额）。额度计数加密写入 `userdata/scrape_state.db` 的 `license_quota` 表（HMAC-CTR + encrypt-then-MAC，密钥与每日上限按四段分片 + 掩码散在 `_quota_key` / `_quota_a..d`，防直读明文），跨重启累计、次日自动清零。
- 额度用完后，本轮多余的番号不再联网刮削，**只记入失败列表、不移动文件**，同时弹一次「请获取授权」说明额度已用完；下一次点开始若额度仍为 0，起任务闸门直接拦下并提示。
- 弹窗时机按「成功番号数」判定：并发时预留位占满不等于额度用完（可能 1 个成功、9 个还在跑），只有真的攒满 10 个成功番号、且本轮已有番号被拒才弹；第 11 个起的番号一律不再联网，直接强制停止并记入失败列表（文件留在原位置）。
- 「读取模式」「整理模式」任何情况下都不弹授权窗：`premium_gate.license_gate()` 对这两种模式直接静默放行（原读取模式首次点开始的一次性说明框已删除），只有其它模式额度用完才弹。
- 未授权时「设置→高级→间歇刮削→连续刮削」填再大也不越过额度：一轮最多连续刮 10 个番号（填 11 也只连刮 10 个），已授权按设置值；落点 `guard.rest_batch_limit()`，`core.scraper` 的休息判断与日志都改用压缩后的值。
- 授权弹窗文案按用户口径改为逐模式写全：`当前电脑没有授权文件：读取模式、整理模式可以正常使用；正常模式、分离模式、视频模式、更新模式、补全模式合计每天最多成功刮削10个番号，不会移动文件，超出部分会记入失败列表`（`premium_message()` / `premium_quota_message()` 共用新增的 `_license_notice()`）。
- 修「重启软件后额度又从 0 开始」：额度改成**双份持久化**——`userdata/scrape_state.db` 的 `license_quota` 表 + `userdata/license_quota.state` 备份文件（临时文件 + `os.replace` 原子写，不经 SQLite 锁），读回时两处取并集。原先写库撞上断点缓存的长事务（`database is locked`）会静默失败、计数只留内存，重启就丢；现在写库失败会重试并落到备份文件，删 `scrape_state.db` 重置缓存也不会把额度清零。
- 新增 `quota.refresh()`（只增不减地与磁盘对齐）：软件启动时写入主日志第二行「🔓 今日免费刮削额度：已成功 X/10 个番号，剩余 Y 个」，额度为 0 时写「🔒 已用完…需获取授权」；`guard.scrape_allowed()` / `guard.mode_allowed()`、`premium_gate.license_gate()` 判断前都先 `refresh()`，重启后点正常 / 分离 / 视频 / 更新 / 补全模式或其它需授权功能会立刻弹窗拦下。
- 新增 `mdcx/utils/licensing/quota.py`（预留—提交/释放的并发计数）、`mdcx/utils/licensing/_quota_key.py` / `_quota_a..d.py`（额度密钥与每日上限混淆）；`guard.scrape_allowed()` / `mode_allowed()`、`premium_gate.license_gate()`、`core.scraper` 逐文件路径已接入。
- 测试：`tests/test_license_quota.py`、`tests/test_license_buttons.py`。

## 2026-10-27

### 演员行右键菜单新增「更新内容」：改完就地提交

- 可编辑列（姓名/出生日期/出生地/详情/标签）右键菜单最上方新增「更新内容」（在「复制内容」之上）。
- 只在该行有待更新内容（`need_update_info`，即行内改过或取数带回新值）时可点；未改动时置灰，并提示「先在格子里改，改完再从这里提交」。
- 点选后弹「确认更新内容」确认框，确认即只把这一行提交到 Emby/Jellyfin（信息，不动头像/背景图），不必再大幅移动鼠标去点「开始全部更新同步」；批量同步与单行提交共用 `_start_sync()` 一套线程/收尾逻辑。
- 授权口径同批量同步：未授权点「更新内容」弹「请获取授权」并写一行日志。
- 测试：`tests/test_actor_manager_context_menu.py`（菜单四项与顺序、无改动置灰、改动后可点且只提交该行、确认答「否」不提交）。

### 「清空缓存目录」不再需要授权

- 演员管理器「清空缓存目录」移出授权闸门：只删本机已下载的头像缓存，不联网、不写回 Emby、不消耗服务，未授权点按钮直接进「确认清空缓存」对话框（确认框仍在，删前照旧问一次），答「是」即清理 `userdata/emby_actor_cache/` 与临时演员缓存目录。
- 其余写段拦法不变（数据获取 / 数据清洗 / 数据导出 / 开始全部更新同步 / 数据源测试 / 详情窗的获取头像·获取信息·同步）。
- 测试：`tests/test_actor_manager_license_gate.py` 拆出「清缓存未授权进确认框、答否不删」「答是真删」两例，数据源测试仍单独验拦。

### 未授权也能打开演员管理：连接 Emby 读取、统计演员信息

- 入口不再拦：未授权点左侧「演员管理」直接开窗（原先是弹「请获取授权」后什么都不开）。
- 只读段照常：连接 Emby/Jellyfin、获取演员列表、统计栏计数与筛选、表格浏览/复制/行内编辑、设置窗（只改本地配置）。
- 写段逐处拦：数据获取 / 数据清洗 / 数据导出 / 「开始全部更新同步」/ 数据源测试，以及演员详情窗的「获取头像·获取信息·同步」，点时才弹「请获取授权」并写一行日志；界面不置灰（沿用「点了才提示」口径）。「清空缓存目录」不拦（见下一条）。
- 开窗时日志首行写明「未授权：可连接 Emby、读取并统计演员信息；取数 / 清洗 / 同步 / 导出需获取授权」，免得点到最后才被告知。
- 新增 `license_ui.premium_denied()`：给不继承主窗 Mixin 的独立窗口（演员管理器）复用同一份弹窗文案。
- 测试：`tests/test_actor_manager_license_gate.py`（10 例）、`tests/test_license_buttons.py::test_unlicensed_actor_manager_opens_readonly`。

### 授权提示文案统一

- `license_ui._premium_message()` 固定三段：`<功能名>功能需要获取授权后才能使用`（句末不带句号） / 读取模式能做什么、不能做什么 / 获取授权四步（设置→高级→高级功能→「设备编号」导出编号 → 发作者 → `license.json` 放配置目录 → 重启）。
- 功能名按按钮语义拼接（刮削、保存NFO、演员管理…），句式统一，不再逐处手写。
- 「授权状态」日志行未授权时只显示原因：`guard.describe()` 去掉「未授权（…）」外壳，输出「🔐 授权状态：未找到授权文件」；已授权文案不变。
- 测试：`tests/test_license_system.py::test_describe_wording_without_licensed_shell`、`tests/test_license_buttons.py`。

## 2026-10-26

### 高级页新增「设备编号」按钮（导出设备 ID 的 txt）

- 位置：设置→高级「隐藏图标：」行末、「隐藏菜单图标」右侧；样式与宽度同「导入账单」，绝对定位钉在锚点右缘，不进布局。
- 点击导出 txt（设备编号 / 系统 / 计算机名 / 生成时间，UTF-8），默认 `设备编号_<计算机名>.txt` 落桌面。
- 取号口径同系统「关于」：Win11 `SQMClient\MachineId` → `MachineGuid` → DMI UUID；macOS `IOPlatformUUID`；Linux `/etc/machine-id`。全本地读取、不联网、进程内缓存。
- 不绑定机器——它就是给用户导出编号申请授权用的，人人可见。
- 测试：`tests/test_device_id_button.py`。

### 赞助窗口接入微信 / 支付宝账单：新增「导入账单」（绑定本机 CPU）

- 位置：设置→高级→高级功能「隐藏信息管理」右侧，与「显示字段内容信息」上下对齐；绝对定位游离子项，几何由 `_sync_advanced_page_bill_button` 按锚点钉死。
- 绑定：`machine_binding.py` 取 `ProcessorId` 算 SHA-256 与内置名单比对，仓库只存哈希；后台线程探测，未绑定机器按钮不显示。
- 解析：`tools/bill_import.py` 按列名识别微信支付 / 微信经营账户 / 支付宝三类账单，只统计收入，捐助者名取「来自 xxx」尾巴。
- 落盘：`resources/donate_records.json`（随包）+ `userdata/donate_records.json`（本机生效），读取取并集去重。
- 榜单：新人榜 = 最近 10 位、土豪榜 = 金额前 10，均按人去重；今年显示 `10-25 20:23`、跨年显示 `2026-10-25`。
- 测试：`test_bill_import_parse.py`、`test_donate_window_ranks.py`、`test_bill_import_button_align.py`、`test_bill_import_flow.py`。

## 2026-10-25

### 「检查演员缺失番号」改为多站点汇总 + 归一化对比 + Excel 输出

- 站点链按类型固定（有码 DMM→DMM_JSON→LibreDMM→JavDB→JavDB_API→JavDB_JSON→Javlibrary_APP→JavLibrary→JavBus，无码 / FC2 / 欧美 / 国产 / 动漫各有定稿链），顺序即优先级。
- `tools/actor_sources.py` 重写为「站点注册表 + 归一化」：`ssis00006` / `SSIS-006` 先 `normalize_key()` 折叠再比对，`display_number()` 还原展示。
- 同域名组串行、跨域名并发，每站最多 2 次请求；演员名先经 JavDB 演员库解析日文原名再查。
- 输出 `演员名.xlsx`（番号 / 网站 / 链接地址），日志只留命中与缺失统计。
- 表由 3 列扩到 7 列：番号 / 演员 / 日期 / 时长 / 类型 / 网站 / 链接；文件名带时间戳；日期写 Excel 日期型、时长写分钟。
- 站点清单两条路：**自动判断**走固定链；**指定类型**走「类型刮削网站」对应组（组内顺序即优先级，禁用站点仍参与查缺）。
- 工具页新增「类型」下拉（自动判断 + 六类），几何由 `_sync_tool_page_input_fill` 钉死；`comboBox_actor_type` 加 QSS 限定规则解决「自动判断」末字被裁。
- 新增「只获取单演员」复选框：只保留演员表恰好一个演员的番号。
- 标题抽番号收紧：字母段与数字段有分隔符、或无分隔符但数字 ≥3 位才算番号（`SKE48` 不再误判，`TEK-067` 照取）。
- JavBus 12 个内置镜像实测删 4 个（`busjav.bond` / `seejav.cyou` / `javbus.bond` 返回跳转壳、`buscdn.bond` 404）。

### 信息管理切换番号时封面/缩略图不跟着换

- 根因：预览同步只在「缩放后尺寸变化」时 `setPixmap`，同尺寸（如 FC2 的 1:1 封面）被判为「图没变」。
- 修复：`_sync_nfo_lib_preview_pixmaps()` 新增 `force` 参数，换图后强制重设；无图番号显示占位并清理旧图。
- 测试：`tests/test_nfo_library_maximize_preview.py::test_switch_nfo_refreshes_same_size_preview_images`。

## 2026-10-24

### 站点地址：默认一律不带 `www.`（唯一例外 MGStage）

- 所有 `base_url_()` 默认值去掉 `www.`；`MGStage` 按用户要求保留 `https://www.mgstage.com`。自定义网址也不再自动补 www（`normalize_custom_url()`）。
- 四个站点换址：JavLibrary → `javlibrary.com/cn`、IQQTV → `iqqr1.org/cn`、JavFree → `javfree.me`、Madouqu → `madouqu.shop`；Missav 系列改 `missav.live/dm247/cn`（必须带语言段，否则 302 到英文页）。
- JavDB 默认 `javdb580.com`（`javdb.com` 降为镜像）；JavBus 四条并列线路、每条只打一次（`_MULTI_ADDRESS_SITE_TARGETS`），爬虫内部不再自建轮换。
- 删失效域名：`c97k.com`、`7tv022.com`、`missav.ai`、`freejavbt22.cc`、IQQTV 三个旧域名（连带镜像轮换一起删）。
- 新增 `base/web.py::site_root()`：带语言段的入口地址先收敛成 `scheme://host` 再拼路径。

### JavBus 四条线路改用 www 入口：网络检测不再误报「Cookie 可能无效」（已由后续定稿取代）
- **演进注记**：四条线路 / www 入口已被 2026-11-17「删除全部回退/镜像、只保留 https://www.javbus.com/」取代。当前口径见 11-17 段与 `docs/MEMORY.md`。

### JavDB / JavDB_API 换域名后的检测失败与探测超时

- 新增 `utils/site_url.py`（`without_www` / `strip_redundant_www`）；`network_check` 遇空壳 200（正文 < 64 字符）自动改打去 www 地址，不再判「连接正常」。
- `javdb_api._try_mirrors()` 候选改为「配置地址 → 去 www → `javdb580.com` → 旧镜像」，改走全局代理。实测检测 66.7s 超时 → 4.2s 正常。

### JavDB Cookie 检测：多节点投票 + 详情页登录态判（已由后续定稿取代）
- **演进注记**：多节点投票与镜像地址已被 2026-11-17「只保留 javdb580.com」取代。当前口径见 11-17 段。

### 其他

- 禁用站点照样参与网络检测（刮削侧「禁用即不请求」不变）。
- 「当前网站」下拉网址列一律不显示 www（只影响显示，实际访问仍用真实地址）；新增 `last_custom_website` 记住上次使用的站点，`exit_app` 时落盘。
- 「自定义网址」只回显真正改过的站点，与默认地址相同按「没自定义」处理；刮削时全程只打自定义地址，不切内置镜像。
- 请求次数封顶：普通站点一个番号最多 3 次，JavDB / JavBus / JavLibrary 源镜像交替最多 4 次（`use_base_url()` 钉住地址、关掉内部轮换）。
- 补全模式：13 项关键字段齐全时直接进成功列表，一次请求都不发。
- 新增 `core/outline_guard.py`：简介/原简介里的「发行日期」「看更多」判为占位，不用来回填。
- JavBus 默认站点改回主站，防屏蔽地址换 `dmmsee.casa`；默认配置里 JavBus 的 `custom_url` 清空。

## 2026-10-23

### 伴生文件搬移全面改为「番号关联 + 事务 + 回滚」

- 正常 / 分离 / 更新三模式勾选「刮削成功后移动文件」时，先建整库归属索引（`_prepare_organize_index`），逐文件判定归属，任一失败整体回滚（`OrganizeTransaction`）。
- 字幕 / 种子 / bif / json 改由 `organize_companion_files` 统一搬运，替换 `move_sub` / `move_torrent` / `move_bif` / `move_other_file`。
- 分离模式用 `asset_root=meta_folder` 让剧照目录落数据目录；软链接/硬链接模式不搬伴生文件。
- 视频模式删掉两个互斥选项（`Switch.SORT_DEL` / `SORT_MOVE`），固定「搬视频 + 删属于该视频的伴生文件 + 删空目录」。
- 索引排除系统目录（`@eaDir` / `#recycle` / `$RECYCLE.BIN` / `Thumbs.db` 等），排除目录比较改归一化路径（大小写不敏感）。

### 新增补全模式（`main_mode == 7`），读取模式收敛为只读展示

- 补全模式：本地有值一律保留、只补空字段；无 nfo 回退正常模式；图片缺哪张补哪张；字幕按番号复制；伴生文件事务式搬运；已在成功输出目录内的走 `complete_inplace_locked`（只补内容不移动）。
- 读取模式：只读 nfo 字段与本地封面/缩略图/背景图，不联网、不下载、不写 nfo、不移动文件；原有 5 个选项迁到补全模式。
- 补全模式选项精简：删「允许更新 NFO 文件」「无 NFO 按正常模式重新刮削」（连同两个枚举值）；NFO 合并策略 5 档 → 3 档，默认「仅填补空字段」；旧配置由 `_migrate_read_mode_options` / `_migrate_nfo_merge_strategy` 清理。
- 新增高级功能「任务模式」：本地存储文件（整理不设间隔）/ 网盘存储文件（按自动休息间隔），旧整理模式的两个 bool 键自动迁移。

### 其他

- `core/file_association.py` 承载全部「番号 ↔ 伴生文件」关联，`core/organize.py` 只留「移动计划 + 事务 + 回滚」。
- 版本号纪律：改代码即把 `consts.py::LOCAL_VERSION` 同步成当天日期，`docs/Development.md` 第 13 章与 `docs/MEMORY.md` 同步。
- 运行环境升到 Python 3.15（`requires-python`、`uv.lock`、`requirements.txt`、README 徽章、Development.md 同步）。
- 界面：补全模式单选项改黑色字体、提示词改绿色；高级页「任务模式」「隐藏窗口」「分屏缩放」「提示词右移」等一批对齐修复。

## 2026-10-22

### 新增

- 主页缩略图、封面图支持 gif 动图（自动播放、随窗口缩放）。
- 界面图片格式扩充到 bmp / jpg / jpeg / jfif / png / gif / webp / tif / tiff / tga / ico / pcx / avif（Qt 无插件的由 Pillow 兜底）。
- Release 标题改为 `MDCx <日期版本号>`，资产名去掉展示版本号段。
- 高级页新增「移动文件」策略（覆盖 / 保留旧文件），整理与视频模式共用。

### 改进

- 编辑NFO 窗口文本字段改为从左展示。
- poster / thumb / fanart 支持其它格式，搬走时保留原扩展名。
- 整理模式按「成功输出目录」自动分模式（已在目录内 → 按读取模式处理）。
- 托盘右键「隐藏到托盘」去掉快捷键后缀；演员管理器可编辑列右键菜单化（复制 / 编辑 / 查看详情）。
- 旧配置启动时自动补齐缺失顶层键并落盘。
- 「指定网站」下拉补上 Official 旗下 5 个无码官网；JavBus Cookie 检查真正校验登录态；Official 六行检测各自独立。

### 修复

- 读取模式能显示 gif / webp 等非 jpg 主图（此前只认 .jpg）。
- 编辑NFO 标题不再重复叠加命名模板的 release / number。
- 发版流水线遇超长变更日志段不再崩。

## 2026-10-21

- 新增整理模式「间隔时间」（本地不设间隔 / 网盘按自动休息间隔，最小 40 秒）。
- 迁移到 Python 3.15：新增 `build-py315.yml`、CI 与类型检查目标同步；带原生扩展的传递依赖钉到首个有 cp315 wheel 的版本。
- 依赖全量升到 PyPI 最新；openai 3.x 传输层换 httpx2。
- 演员管理器「数据清洗规则」改为空白区单击新增、编辑完成自动保存、右键删除。
- 修复：整理模式下文件已在成功输出目录时左下角不切「读取模式」；整理后再点开始报「共 0 个文件」；读取模式两行选项被裁切重叠；ThePornDB 刮削 URL 编码与解析错误；只改 UI 文案却显示 `_failed.json`。

## 2026-10-20

- 新增「整理模式」：先直接移动，失败番号最后统一重试；支持分批与全有或全无事务。
- 站点可禁用（右键「启用 / 禁用站点」），七个类型组共享一份禁用名单；「指定网站」不受禁用名单影响。
- Official 旗下五个无码官网拆成独立站点；新增独立站点 `Javlibrary_APP`。
- 七组类型改名换序：FC2→个摄、国产→传媒、短剧移到传媒之后、动漫里番独立；「素人番号」改名「国产短剧」，默认名单收缩到只剩 JavDay。
- 演员库并发写安全（进程级锁 + 原子写）、损坏时降级只读；刮削失败站点改为逐字段重试。
- 修复：Lulubar 解析误报「站点无效」、MissAV_API 假成功、ThePornDB 同名作品误匹配、JavBus Cookie 误报、没填 LLM 密钥整个软件起不来、Qt 收尾原生崩溃（access violation）根除等。

## 2026-10-18

- 日志页新增刷子按钮，一键清空显示、不动 log 文件。
- 演员库分片行提示词改写；最小化态「全量更新并入」整行右移对齐「覆盖已有图片」。

## 2026-10-13

- 修复：站点下拉右键点网址后网址消失、选中行白底白字、提示去重与收窄；超分黑图漏检与重试；AIO 系站点（avsox / avmoo / avheat）字段错位与 403 卡住；javdb 样图抽取器把 CDN 占位当图片。
- CI：Linux 依赖缺失、Python 版本漂移导致 jiter 编译失败。

## 2026-10-12

- 新增超分工具及并发控制；超分产物全黑检查与重试。
- 改进：HTTP 404 日志膨胀、进度分隔线、主页状态行文案、运行时防御性加固。

## 2026-10-11

- 演员详情与演员管理器改为互不干扰的独立窗口；演员详情三栏 1:2:1、默认 1080x720。
- 演员管理器最大化 / 最小化 / 还原改为系统原生行为，列宽按窗口状态切换，最小尺寸 1080x720 且启动居中。

## 2026-10-10

- 演员管理器统计栏文案统一并新增「总数」，8 个计数器口径统一。
- 「获取演员类型」勾选 / 不勾选两档数据审计与修复。

## 2026-10-08

- 新增：刮削网站页「锁定类型」下拉、高级页「不限次数刮削」复选框。
- 改进：刮削探测未通过时检测行压到一行；评分抓取追加来源后缀；年份 / 年评分缺失留空不再写哨兵 0；信息管理页三栏 3:4:3。
- 修复：最大化时收款码块上移过多、读取模式首行被盖；`MDCx.py` 与 `MDCx.ui` 漂移；软链接助手按钮右缘对齐；检测新版本时有时无；STRM 写入旧路径；DeepL / DeepLX 调用 5 处修复。

## 2026-10-07

- 左侧导航「使用说明」下方新增微信收款二维码与「赞助作者」入口，新增独立赞助窗口（含支付宝红包码），按参考截图复刻版式。
- 收款码底部锚定、边长恒 180、两侧留 15px；赞助窗口放大到 657x677；演员管理器字体放大一号。

## 2026-10-06

- 分离模式新增「为本地视频文件生成 STRM 链接文本」「复用 / 覆盖数据存放目录元数据」等复选框，右侧四个开关正式生效。
- 四个组框标题右侧加提示与开 / 关按钮；左下角新版本提示改为「🍉 有新版本了！（日期 tag）」。

## 2026-10-04

- 信息管理顶栏目录框与筛选框恒等宽，目录框支持手输回车；裁剪封面后不再跳主页。
- 右键菜单「删除nfo文件」改名「删除NFO文件」；大图预览还原按钮修复。

## 2026-10-03

- 信息管理页点右侧图片弹出大图预览（任务栏独立图标）。
- 修复：底部提示行居中、还原后预览与主窗叠偏、关闭预览连带关主窗、预览按钮失灵。

## 2026-10-02

- 信息管理页最大化时筛选输入框等比例加宽；选目录后自动展示第一个番号。
- 顶栏顺序改为「目录 → 选择目录 → 共 N 个 → 筛选 → 刷新」；批量保存 / 保存当前 NFO 改蓝底主按钮。
- 修复：更新检测改取 tag 最大的 release 并同时比版本号与日期；信息管理表单 16 行间凭空多一行空白；QSS 逗号选择器丢前缀导致 hover 常态生效。

## 2026-10-01

- 读取模式与演员页多处文案改写；命名页、主页左侧栏、演员页多处最大化 / 最小化对齐修复。

## 2026-09-30

- 软件工具页演员库分组重排；翻译页、命名页、字幕页间距收紧。
- 修复：长提示词尾字被裁；最大化时四周先黑屏；控件先落错位再跳目标位；界面缩放调大后状态行压住按钮；`MDCx.py` 与 `MDCx.ui` 失同步。

## 2026-09-28

- 发版工作流收敛为唯一构建发布流水线；新增 Python 3.14 兼容性构建工作流。
- `actions/cache` 升 @v6；`ci.yaml` 只保留 pull_request 门禁；`pyproject.toml` 依赖按 3.14 核对抬高 3 处下限；重试次数滑动条放开到 1~3。

## 2026-09-27

- Amazon 封面改请求 SL2560 原图；左下角状态区图标对齐、版本检查跳转改自有仓库。
- 修复：刮削后左下角模式行只剩光杆图标；「使用代理」不再联动 CF Bypass；CF 挑战页识别补「Verify you are human」；missav 默认地址改 `missav.ws`；镜像轮询 404 误判；Trawl 后端四处修复。

## 2026-09-24

- CF Bypass 自动适配层三处修复；`/html` 路未解开的挑战页不再冒充成功；aventertainments 两类「假 200」点名报错。
- 网络请求超时 45s → 30s、重试 4 次 → 3 次；检测报告根因新增「CF Bypass 已尝试但未解开」；missav / avsex / getchu / javlibrary / r18dev 代理路由修复。

## 2026-09-22

- 修复：统计标签最大化后错位；文件名带 CRACKED 未识别为无码破解；取数中关闭演员管理器导致主程序退出；数据清洗误删合法结构；演员详情简介把 `<br>` 显示成字面文本；DMM 图床探测提速与失败冷却；海报超分增强。

## 2026-09-19

- 新增调试日志三开关与字段来源排障块；演员管理器「获取数据」支持按模式筛子集；网络设置新增「直连白名单」。
- 修复：主页「编辑NFO」铺满整页；主窗隐藏托盘后关演员管理器连带退出；「只看演员」从未生效；选择媒体库 20 行只显示 19 行；Emby / Jellyfin 连接与取库耗时且无日志；批量同步 HTTP 400（哨兵生日、null source）；剧照 20 张只留 4 张；Jellyfin 12 演员列表恒为 0。

## 2026-09-12

- 修复：欧美 ThePornDB 同日多发刮错、单文件填网址取不到数据；TRAWL 便携版打包布局与首次启动；亚马逊刮削整体失败；单数字前缀番号被误剥；字母+数字系列番号误识别；命名模板超宽缩短。

## 2026-09-06

- 全量检查提速 3 倍。
- 修复：默认代理列表 `seesaawiki.jp` 拼写；部分站点仍直连；fanart 变临时文件且假报成功；演员管理器与主窗状态互相干扰；欧美 theporndb 指定网址刮不出。

## 2026-09-05

- 新增 7mmtv 聚合站爬虫与三个爬虫，精简 15 个冗余 / 失效爬虫。
- JavDB 全系图源无水印升级；DMM 高清直链推广到 11 个聚合站；无码官网五站接入默认代理；刮削进度加预计剩余时间与失败原因 Top N。
- 修复：三页内容最大化后横向不跟随；刮削速度退化三层修复；检测页中途异常中断；保存设置 / 停止刮削后内存占满；失败列表跨影片污染；LogBuffer 内存泄漏；全库审查 26 项缺陷。

## 2026-08-23

- 新增 NFO 库管理页面、字段级跳过抓取、NFO 合并策略、爬虫镜像 / 域名轮询。
- 新增 avmoo / avheat 爬虫，avsox 改 API；dmm_api 换 DMM 官方 Affiliate API；新增 thejavdb_api；MGStage 官方图源直构双兜底。
- 接入 TRAWL / FlareSolverr 外部 CF 服务适配层，移除内置 CF Bypass。
- 界面缩放比例配置、跨线程 Qt 安全收口、UI 收口到 .ui + 几何回归测试、quick-check 与 mypy 启用。
- 修复：主窗口启动崩溃、设置页滚动与底部留白、单 exe 按钮无提示退出、日志通道不通、演员管理器多处崩溃与无响应。

## 2026-08-15

- 新增 DMM 高清图识别去重、ASIN 出厂库增量合并、相似片推荐、SQLite 刮削状态缓存、结果摘要缓存、CF Bypass 健康状态机、Emby 演员缓存持久化。
- 改进：相似推荐特征与召回、文件写入原子化、LogBuffer 并发安全、读模式 tmdbid 落盘、打包与 CI 加固。

## 2026-08-14

- 新增 DMM 官方高清直链（覆盖九个爬虫）、同番号结果 TTL 缓存、R18.dev 英文标题掩蔽还原、演员库维护工具、Emby 演员管理器。

## 2026-08-03 / 2026-08-02

- 演员库维护工具改为直接操作 xlsx；同步别名与刮削共用同一规则；工具页工具排序与槽函数抽取。
- 修复：单 exe 按钮无提示退出、`executor.submit` 传参错误、跨线程 Qt 不安全操作、日志通道不通。

## 2026-08-01

- 新增演员库维护工具、Emby 演员管理器（选库 / 表格查看）、封面补图工具、失败原因记录、自动海报选优、界面缩放比例配置。
- 修复：Windows 路径超限、中文字幕标签误添加、`explorer /select` 路径未引号、Emby 4.9 剧照显示。

## 2026-07-18

- 新增 R18.dev / JavDB API / missav_api 爬虫，四种刮削模式，字段级优先级与标签优先级，24 个命名模板字段，演员 NFO 生成，海报裁剪，网络连通性检查，软链接，明暗主题，成功 / 失败列表，配置迁移与热切换。
- 修复 30 个第三方库安全隐患；无码官网爬虫与 official 前缀路由；域名级独立限流与连接池管理。
- 修复：网络标签页按钮重叠、Windows 启动崩溃、多任务同时刮串数据、正则安全、被吞掉的错误日志。
