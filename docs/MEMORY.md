# 用户指令记忆

只记「以后每次都该怎么做」的规则。技术原理与架构见 `docs/Development.md`，版本变更见 `docs/Changelog.md`。

> **阅读口径**：本文件只留长期规则；一次性事实写 `docs/Changelog.md`，原理与排查过程写 `docs/Development.md`。
> 同一主题只保留一条口径，旧定规被取代时并入新条目、不另起一条。

**主题索引**：协作与质量 · 检查与提交纪律 · pre-push 钩子 · 本机环境 · 议题/GitHub · 排查与本地验证 ·
Qt 生命周期 · 崩溃与内存 · UI 排错 · 并发与网络库 · 站点与网络 · Windows 打包发布 ·
版本号与配置迁移 · 视频模式与伴生文件 · 通用纪律 · 日亚 ASIN 数据库。同一主题只保留一条口径。

---

## 协作与质量

- 一律用简体中文回复；面向小白的说明按「现象和影响 → 原因 → 可执行步骤」三段写；日期时间用北京时间（UTC+8）并显式注明。
- **界面没有要求的不要自作主张修改**（2026-11-13 用户严规）：只改需求明确点名的界面部位（控件、文案、宽度、对齐、配色、字号等），没点名的一律不动——即使觉得「更一致」「顺手可优化」也不许改，下拉框/弹窗宽度与选项文案尤其不许擅自变动。认为确有必要改的，先说明理由征得同意再动手。
- **编写提示词/日志/界面文案时一律不用括号与分号**（2026-11-22 用户定规）：提示词、日志提示、状态提示、菜单项、按钮文案等一律不写括号（`（）`、`()`）与分号（`；`、`;`），需要停顿或分隔用冒号、顿号或句号；括号与分号一律视为冗余。
- **日志与界面文字：英文语境之间的空格照留，中文之间的空格不留，图标后保留一个空格**（2026-10-28 用户定规，2026-11-12 修订口径）：所有可见文字（日志窗口、日志文件、详情日志、弹窗、按钮、菜单、标签等）里的连续空格 / Tab / 全角空格算一段，**两侧都是半角可见字符（英文字母、数字、半角标点）时留一个空格**——英文单词之间 `I Want Clips:Blacked Out Fm`、单词与数字之间 `Start time` / `HTTP 403`、英文标点之后 `videos, Please` 都必须留；**只要有一侧是中文、全角标点或图标就删掉**（`连接 Gfriends 网络` → `连接Gfriends网络`），数字与汉字仍紧贴（如「10个站点」），需要停顿用冒号或顿号。另外保留空格的几处：每行行首的图标与文字之间（「🔐 授权状态：」「📂 程序目录：」）、版本标识 `MDCx YYYYMMDD`（不得压成「MDCx20261027」）、HTTP 请求前缀 `GET http(s)://`（不得压成 `GEThttps://a.com`）、产品名 `CF Bypass` / `CloudFlare Bypass`（不得压成 `CFBypass`）、URL 被 `add_html()` 包成 `<a href="…">` 后同样成立；以及 2026-10-30 定规的四处——诊断串的 `HTTP 403`、`403 body=`、URL 与「失败」之间（`…fa735 失败：`）、双引号内的原文（响应体/引用，如 `body={"message":"This action is unauthorized."}`）。后几组只补「源码里本来就写漏空格」的情况，全部幂等；出口由 `utils.strip_log_spaces()` 兜底，新文案仍不要主动加多余空格。**例外：检测网络页的检测报告**（2026-10-30 用户定规）——那是等宽表格，列间连续空格就是排版本身，`show_net_info()` 走 `add_html_plain_text(keep_spaces=True)` 保留原样，不要给它套空格清洗。**刮削到的字段值按站点实际值走，不单独删空格**（2026-11-12 用户定规）：`mgstage` / `prestige` / `prestige_web` 的演员名不再 `replace(" ", "")`（prestige_web 的 `_split_names` 也只按 `[,、，]` 分隔、不按空白切开），`美月 さくら` 这类姓名按实际保留；番号归一、标题匹配、搜索 query 里的临时去空格属匹配逻辑，不在此列。
- **NFO 写入值保持站点刮削到的原值，不做修改不做替换**（2026-11-12 用户定规）：写 NFO 只做 XML 编码必需的两步——`utils/xml.py::escape_xml_text()`（实体幂等化 + 转义）与 `build_cdata()`（实体幂等化 + `]]>` 转义），字符一个不动。全角空格 `\u3000`、不换行空格 `\xa0`、`・`、`“”`、`...` 一律原样写出，`<runtime>` 不再去空格；`normalize_xml_text()` / `REP_WORD` / `XML_TEXT_FIELDS` 已删除，`core/nfo.py` 写入前与 `core/file_crawler.py::_deal_res()` 刮削后的字符清洗都不再做。**上游替换表只去美观类**（同日用户口径）：`manual.py::ALL_REP_WORD` 不再做 `・`→`·`、`“”‘’`→`「」`、`...`/`……`→`…`、`’s`→`'s`、`! `→`！`、全角字母数字→半角、`\t`→空格，`TITLE_REP` 标题上下集/蓝光版剥离整表删除；**保留** HTML 实体解码、`&`→`＆` / `<`→`＜` / `>`→`＞`（防 Emby 读 NFO 误判）、`<br/>` 残留清理、`SPECIAL_WORD` 反和谐与半角片假名还原、简体字段用字归一。匹配键（`convert_half`、`_normalize_info_key`、番号归一、标题匹配、搜索 query）不在保真范围内。**不算改值的两类要保留**：① 解码——`normalize_linebreaks()` 把爬虫转义过的 `\r\n` / 字面 `\n` / `<br>` 还原成真实换行；② 既有功能——标题命名模板、番号前缀与 CD 后缀、tag 模板、简介原文拼接与「由 X 提供翻译」、`OUTLINE_NO_CDATA` 单行化、评分量纲、日期归一、`N/A` 导演过滤、占位简介清理。细则见 `docs/Development.md` §3.8。
- **测试总量长期控制在 5000 例以下**（2026-11-27 用户定规）：新增或修改测试前先查同主题既有用例，优先合并为表驱动测试并在循环中逐项断言，删除重复和失效用例。不得用 skip、xfail、删断言或改测试名凑数。`tests/conftest.py` 在收集完成后强制执行上限，规则见 `docs/Development.md` §9。
- **界面文件按页面拆分：源片段 + 构建流水线 + 禁改生成文件**（2026-12-03 用户定规；2026-12-04 删除过渡期的 `MDCx.ui`/`MDCx.py`）：界面源是 `mdcx/views/ui/` 下的 .ui 片段（`common.ui` 主窗口框架、`page_main/page_log/page_net/page_tool/page_setting/page_about/page_nfo_library.ui` 七页、`page_setting/` 外壳 + `setting_tabs/` 十三个分组各一片段、`manifest.json` 控件名→片段映射），构建产物是 `mdcx/views/mdcx_ui/` 编译产物 Python 包（`window.py` 编排 common → 七页 → post 跨片段语句；`page_setting/` 十三分组子模块；运行时 `from mdcx.views.mdcx_ui import Ui_MDCx`）。合并出的完整 .ui 与 pyuic6 编译产物只落临时文件（`MDCx.generated.ui`/`.py`，构建结束即删）；需要完整 .ui 语义的测试用 `tests/ui_source.py` 的合并基准。**改界面一律先改 `views/ui/` 片段，再跑 `python scripts/build_ui.py all`**（合并片段 → pyuic6 → fix_qt_enums → ruff format → split-py 按 manifest 把每条语句归到所属片段模块）；**禁止手工编辑 `mdcx_ui/` 生成文件**。流水线同步由 `tests/test_ui_structure.py` 的 `generated-source-sync` 用例守护（跑 `all` 后 git 工作区无变化）。新增页面/分组：先在 `build_ui.py` 的 `PAGE_ORDER` / `SETTING_TAB_FILES` 登记片段与模块，再新增 .ui 片段与 mdcx_ui 子模块，最后跑流水线。片段里的 objectName 是拆分唯一分组依据，新增控件务必命名；`self.Ui.<控件名>` 的既有引用方式不变。演员管理器（`tools/emby_actor_manager_ui.py`）与赞助窗（`views/donate_window.py`）本就是独立文件，不在此流水线内。详见 `docs/Development.md`「界面文件拆分」一节。
- **界面代码与功能、逻辑代码分离，各层之间尽量相互独立、互不影响**（2026-12-04 用户定规）：八个页面（软件界面 / 软件日志 / 演员管理 / 信息管理 / 软件设置 / 网络检测 / 使用说明 / 赞助作者）一律按「**界面装配**（views / tools 界面文件）→ **控制器胶水**（controllers，仅信号连接与状态编排）→ **功能逻辑**（core / tools 功能模块）」三层落位，对照表见 `docs/Development.md`「八页面界面与功能逻辑分离」。**独立维度**：界面与界面（各页 .ui 片段 / mdcx_ui 页模块互不 import）、界面与功能（界面层只经门面或控制器调用功能模块，功能模块不回头引界面）、界面与逻辑（判定 / 持久化 / 网络不写进界面文件）、功能与功能（同一页的子功能模块之间零 import，回归用 AST 源码级断言守着）、功能与逻辑（功能模块的编排与底层判定各归各模块）、逻辑与逻辑（一个判定只允许一处实现，别处转调）。新增 / 修改功能时按此落位：新功能先想清楚三层归属再动手，业务逻辑落在 core / tools 功能模块里，界面文件只留装配与信号收发；单文件长出第二个子功能就拆成包（每子功能一个模块 + `__init__` 门面 re-export 保持既有导入不变，先例 `tools/emby_actor_worker_threads/` 每根线程一个模块）。
- **同一行为的断言只写在「它的专属归属地」一份，别处不重复**（2026-12-02 确立）：断言跟着**被测行为**走，不跟着**这轮改动**走——同一批改动往往会顺手碰到多个模块，把每个被碰到的模块都补一份同义断言，几轮下来就是几百行重复用例，而真正该守的那条行为反而没人守。规矩：**一个行为只有一个归属文件**，例：`deal_old_files` 的行为归 `tests/test_normal_mode_association.py`，`delete_companion_files` 的行为归 `tests/test_video_move_companions.py`，归属索引的「适用条件 + 删除失败重试」归 `tests/test_companion_index_scope.py`。新写用例前先查同主题既有用例，确认它属于哪一份归属文件再动手；改归属文件里的行为时**同步改那份文件**，不要在新文件里另开一份。合并重复用例不算「删断言凑数」——前提是断言本身没丢：合并后仍要逐条断言到位，只是不再在第二个文件里重写一遍。归属对照表见 `docs/Development.md` §10.36。
- **界面功能模块化：core 层不引 Qt、模块之间零 import、进度日志走回调**（2026-12-02 用户定规）：工具页、信息管理页、检测网络页、演员管理页的每个功能各自成为一个独立模块（`mdcx/core/tool_page/`、`core/nfo_library/`、`core/net_check/`、`core/actor/`），**彼此直接相互独立、互不影响**——同一页的模块之间**零 import**（回归里用 AST 做源码级断言守着），跨模块查询只走聚合门面。**core 层不引入 PyQt6 GUI**：读控件、发信号、弹窗一律留在 `controllers/` 与 `tools/`，core 模块的进度与日志走**回调注入**（`log=` / `progress=`），重依赖（`tools/` 会带入 Qt 信号、`scripts/` 是爬虫）一律在函数体内延迟导入。core 层要调 tools 层的纯函数时用**延迟导入**，不做模块级 import（`core/actor/complete.py` 是先例）。**下拉项与聚合函数必须一一对应且同序**（八个获取模式的 `mode_items()` 与 `mode_map()`、四个数据工具的 `tool_items()`），新增选项漏改聚合即红。**写测试时推导式的循环变量别取名 `module`**——`ast` 节点有 `.module` 属性，pytest 改写断言后报错会指向不明（`module 'xxx' has no attribute 'FETCH_MODES'`），见这类错先查同名遮蔽。
- **工作日志与记忆只落两处**（2026-10-23 / 11-16 用户定规）：当天做了什么写进 `docs/Changelog.md` 的 `## YYYY-MM-DD` 段，可复用规则写进本文件；不要另建 `.workbuddy/`、` .workbuddy-ai/memory/`、`docs/YYYY-MM-DD.md` 之类旁路或按日期的记忆文件——「没人会看还占地方」。本文件只记可复用做法，不记一次性事实。
- **已推送的内容一律新开 commit，不要 `--amend`**（2026-11-16 教训）：`--amend` 会改写已推送的提交历史，本地快进不了远端、直接造成分叉。改动已推送的内容就新开一个 commit。
- **推 GitHub 一律优先走系统代理**（2026-12-17 用户新定规，取代 11-16 的「直连优先」）：本机基本没代理就连不上 GitHub，`git push/pull` 直接用全局配置的 `http.proxy=127.0.0.1:7897`（系统代理）即可，不要再先试 `-c http.proxy=` 直连；直连实测超时失败。若代理也不通再排查代理软件本身。
- **多异常捕获由 ruff format 统一按 PEP 758 写 `except A, B:`**（2026-11-18 用户定规，取代 11-17 的括号写法口径）：项目锁 Python 3.15，`ruff format --target-version py315` 会把 `except (A, B):` 改写成 PEP 758 的 `except A, B:`，全仓已统一改写。`.pre-commit-config.yaml` 的 `ruff-format` hook、`scripts/check.py` 的 FAST 段、CI Pipeline 的 Run ruff format 步骤均带 `--target-version py315`；lint 仍按 3.15。手动格式化整仓也要带 `--target-version py315`。核对解释版本一律用 `.venv`（3.15）。
- **HTTP 限速档（唯一口径，2026-11-18 用户定规，2026-12-17 改址后同步）**：JavDB 只保留 `javdb582.com` 一个 host 走 `_PacedLimiter`：2 req/s + 120/min 双桶、`asyncio.Lock` 串行化、相邻请求 `random.uniform(0.5, 1.0)` 秒随机间隔（账号曾被判异常采集，光压总量不够）；App API 三域名（`apidd.czssdgz.com`/`apidd.spthgb.com`/`jdforrepam.com`）走通用档（582 的 www 变体 301 到裸域、不是空壳，与旧 580 时代不同）。wiki 5/180、通用 10/600、本机 300 req/s 不变，图片 CDN 不纳入。限速常量在 `javdb_rate_limit.py`（`JAVDB_WEB_HOST`/`JAVDB_JSON_*`），web_async 从那里 import（`JAVDB_WEB_HOSTS`）。限速器挂在 `AsyncWebClient` 单例按 host 共享，线程数只影响排队不放大速率；界面「javdb延时(秒)」(`javdb_time`) 只存不参与限速，别再拿它换算 req/s。账号停用期间不联网实测。
- **JavDB 时长补齐只认 App 通道，且必须带登录 token**（2026-11-18 用户定规）：`/api/v2/search` 不带 `Authorization: Bearer <javdb_app_token>` 会返回 `JWTVerificationError: 請登錄帳號`，只带 `jdsignature` 不够。演员页列表卡片**没有时长**，所以导出表时长必须靠：① `enrich_missing_metadata(..., actor_names=[...])` 按演员名翻 App 搜索页建「normalize_key(番号)→duration」索引批量预填（实测 `三上悠亜` 7 页共 321 条、其中 290 条带有效时长，与演员页 321 个番号集合不完全重合，实测回填 147 / 153 行）；② 剩余行 `_collect_meta` 走 v4 详情 → 按番号搜 v2 → 网页详情最后兜底（本轮网页兜底上限 64 次）。11-17 被误删的 `_javdb_app_search_meta` 是 **JavDB 站内接口**、不违反「清单即边界」，已恢复；LibreDMM 跨站兜底不要恢复。别再用 321 次逐行详情页去补时长，那是 429 与缺口的来源。**`clean_duration` 不设上界**（2026-11-18 用户定规）：App / 站点给多少写多少，合集总时长 720 / 960 / 2091 分钟照写，只排除 0 / 负数；11-17 的 `MAX_DURATION_MINUTES=600` 已删除，别再加回来。
- **JavDB App API 用 JD2 (X-JD v2) 设备签名，登录强制图形验证码**（2026-12-17 实测定规，取代 11-18 的 jdsignature 口径）：签名实现集中在 `crawlers/javdb_app.py` 的 `jd2_request_headers` / `jd2_sign`（HMAC-SHA256，待签串 8 行），业务请求头是 `x-jd-ts/x-jd-nonce/x-jd-sign/x-jd-device`，旧 `jdsignature` 头已废——服务端一律回 `UpgradeRequired`。设备凭据（`POST /api/v2/devices` 匿名登记）存配置 `javdb_app_device_id/_secret`，三账号槽共用一台，`DeviceExpired` 时失效重登记。签名按 URL 逐请求生成（覆盖 path+query），签名头不能复用于不同 URL；异步路径必须经 `asyncio.to_thread(get_device_credentials)` 取凭据，别在事件循环里同步登记。`POST /api/v1/sessions` 登录**必须带图形验证码**（先 `POST /api/v1/auth/captcha` 换 `captcha_key`+图片），缺了必回 UpgradeRequired——自动重登无法完成，只有「检查登录」按钮经 `captcha_provider` 弹窗输码可登。签名常量轮换时用环境变量 `MDCX_JAVDB_APP_JD2_KEY` / `MDCX_JAVDB_APP_JD2_KEY_ID` / `MDCX_JAVDB_APP_VERSION_NUMBER` 覆盖。
- **大模型输出只给改动片段**（2026-10-27 定规）：默认只返回修改后的片段，不重复输出全文；新建文件、用户明确要求全文、或只给片段会产生歧义时才输出全文。
- 改动前先说明「改什么、为什么」；遇到值得记的内容主动记入，不用等提醒；直接在当前分支操作，不擅自建分支。
- **授权/未授权文案只有三个落点**：弹窗正文 `premium_gate.premium_message()`（`<功能名>功能需要获取授权后才能使用`，句末不带句号）、额度用完正文 `premium_gate.premium_quota_message()`、状态日志 `guard.describe()`（未授权只给原因，不套「未授权（…）」）。功能名由 `premium_gate.GUARDED_ACTIONS` / `_license_gate(action)` 传入，改文案只改这几处。
- **授权弹窗只走 `premium_gate.premium_warning()`**（每日额度用完走 `premium_quota_warning()`）：标题固定「请获取授权」、正文同源，尺寸自然一致。主窗 / 工具页 / 信息管理 / 演员管理 / 机器绑定（生成授权、私钥）都不再自己写 `QMessageBox`。
- **读取模式 / 整理模式任何情况下都不弹授权窗**（2026-10-28 用户口径）：这两种模式只动本地文件，`license_gate()` 直接静默放行——不放提示、不计数、不写「请获取授权」；其它模式（正常 / 分离 / 视频 / 更新 / 补全）只有当天 10 次免费额度用完才弹一次。额度按**成功刮削次数**计（同一文件移动后再刮成功也算一次，不按番号去重），并发预留位占满不算用完；第 11 次起不再联网，直接记失败列表。「间歇刮削 → 连续刮削」设置同样受额度约束：未授权时填多少，一轮也最多连刮 10 个（`guard.rest_batch_limit()`），已授权按设置值。额度存在**独立库** `userdata/license_quota.db`（`used` 是 0~10 明文，带 HMAC 与只增不减的 `max_seen`），`userdata/scrape_state.db` 只做续刮缓存；启动与每次起任务前必须先 `quota.refresh()` 读盘再判断，禁止只凭进程内计数放行。**改系统时间不许清零额度**：时间/日期回拨一律沿用原计数并写 `quota.anomaly()` 日志，只有日期正常前进才清零；直接改库里的 `used` 会被签名校验拦下并按「已用完」处理；同一天只发一次额度（`license_quota_history` 历史表按天签名，往后拨一天用掉再拨回来也刷不出新额度）。跨天发额度前必须**联网校时**（`net_time.network_date()` 与本地日期一致才发），对不上或连不上网就当日按已用完处理——把时间往后拨任意天都刷不出额度；时间改回来按磁盘记录自动恢复，不需要重启软件。
- **演员管理器授权弹窗字号要回落**：演员管理器的 QSS 整体放大一号，授权弹窗会继承；主窗/子窗 QSS 必须拼上 `_premium_popup_qss()`（`QMessageBox, QMessageBox *` 统一用 `_ui_font_pt(0)`），否则弹窗比主界面窄。只改 QMessageBox 自身不够，内部 QLabel 仍继承放大字号。
- **账单导入与授权弹窗分文件**：账单导入只在 `bill_import_ui.py`（按钮、机器绑定轮询、导入流程），不写授权弹窗；未绑定机器的点击由 `premium_gate.MachineBoundClickGuard` 在按钮层拦，`import_bill()` 不再出现授权判断。
- **未授权 ≠ 关掉入口**（2026-10-27 口径，推翻此前「演员管理整窗拦」）：窗口能开、能连 Emby 读取、能统计；只有联网取数 / 写回服务器 / 写本地文件的动作点时才拦。独立顶层窗口（演员管理器）走 `premium_gate.premium_denied()`，主窗走 `premium_gate.premium_gate()`，两者共用同一份弹窗文案。
- **未授权点击只弹窗，不写状态栏 / 日志**（2026-10-28 用户口径）：被拦时只弹 `premium_gate.premium_warning()`，不要再 `show_scrape_info("🔒 …：请获取授权")`，也不要 `show_log_text(...)` 追加一行；演员管理器的 `_premium_blocked()` 同样不写窗口日志，开窗时也不打印「🔒 未授权…」提醒。额度用完的「今日免费额度已用完」状态提示不在此列。
- **受保护功能要拦在功能层，不只拦点击**（2026-11-17 用户口径）：GUI 层的事件过滤器（`premium_gate.GUARDED_ACTIONS`）只拦鼠标左键按下与空格/回车，程序化 `click()`、快捷键、侧栏浮标等旁路都会绕过去——凡是用户要求「只有已授权才能使用」的功能，handler 开头必须再问一次授权（主窗走 `self._premium_gate(action)`，工具页见 `tool_page.ToolPageMixin._require_license`），且被拦时**任务不提交、配置自动保存也不触发**；同一后端的所有入口（例：侧栏「查看本地番号」浮标与工具页「检查缺失番号」按钮共用 `missing.check_missing_number`）要一起拦，不能只拦其中一个入口。

## 检查与提交纪律

- **没写明就不提交**（2026-10-23 明示，细则见 `docs/Development.md` §10.10）：需求里没有「提交 / 推送 / commit / push / 提交到 GitHub / 推到远程」字样时只改工作区；授权只对当次有效，「提交」= commit、「推送」= push。
- **界面改动默认不写 `docs/Changelog.md`**（2026-10-23 定规）：纯界面调整（位置/间距/尺寸/对齐/配色/字号/措辞）不占 Changelog 行；只有用户可观察的行为变了才写。判定表见 `docs/Development.md` §10.7。
- 改代码后跑快速门禁（format + check + mypy），提交前加跑全量 `pytest -m "not network"`；只改 `docs/*.md` 或本文件时只需 `git diff --check`。
- 全绿判定 = 退出码 0，且 `grep -E "\.py:[0-9]+: error|Found [0-9]+ error"` 无输出（mypy 输出可能被 tail 截断）。
- `ruff check` 过 ≠ `ruff format --check` 过；改了 .py 必须 `ruff format` 落地。格式化要用仓库锁定版 ruff，**`uv.lock` 是唯一版本来源**：`pyproject.toml` / `requirements.txt` / `uv.lock` 根 specifier 由 `python -m scripts.sync_ruff_version` 自动同步（`--check` 只校验；`scripts/check.py` 检测到漂移会自动改写并拦截，提交后再重跑）。升版流程：先升级 `uv.lock` 的 ruff → 跑同步脚本 → 全量 format + check；`tests/test_ruff_version_sync.py` 锁死。
- `scripts/` 也在 check 范围内。`check.py` 的 ALWAYS 段 = `ruff format --check --target-version py315` → `ruff check` → `mypy mdcx/` → `check_thread_safety`（**不含 pytest**）；要全量门禁显式加 `--with-tests`：`"C:/Program Files/Python315/python.exe" scripts/check.py --skip-hook-install --with-tests`。CI Pipeline.yaml 的 Run ruff format 步骤同样带 py315 参数。
- **测试文件命名禁止带日期后缀**（2026-11-18 用户定规）：测试文件一律用 `test_<功能名>.py`，**禁止**写成 `test_<功能名>_YYYY_MM_DD.py` 或 `test_<功能名>_YYYY_MM.py`。日期信息写进 `docs/Changelog.md` 的对应日期段即可，不要塞进文件名。已有的 16 个带日期后缀的测试文件已全部处理：15 个直接重命名为无日期版本，1 个（`tests/crawlers/test_json_channels_2026_11.py`）合并进已有的 `tests/crawlers/test_json_channels.py`。**已有功能、逻辑、界面等已有测试覆盖的内容，一般不新增测试用例，优先直接修改原测试用例**（2026-11-24 用户定规）；语义相同或相近的用例应合并，不再使用或已失效的用例应删除。只有新增功能或新边界确实没有既有用例可承载时才新增，并优先追加到已有同主题测试文件，不另起新文件。
- `check_ui_layout` 已移出门禁，只作手工诊断：`-m scripts.check_ui_layout`。xlsx 校验按路径跳过（`check_actor_db` / `check_info_db` 只在对应出厂库或校验脚本有改动时跑）。
- `CI Pipeline.yaml` 的 `on:` 只有 `pull_request: branches: [main]`，**直推 main 不触发 CI**；门禁靠「PR + 本地自检」两道。
- Linux 构建依赖统一走 `.github/actions/install-linux-deps`（`build-py315.yml` / `CI Pipeline.yaml` / `update-sr-tools.yml` 三处共用）：**不装系统 Qt6、不装 FFmpeg 开发库**（Qt 来自 pyqt6-qt6 wheel，FFmpeg 来自 av 的 abi3 wheel），且必须带 `--no-install-recommends`。三处各复制一份大清单会退回「149 个包 / 123MB / 几分钟」的老路。
- `git add -- <具体文件>`，绝不用 `git add -A`；提交前看 `git status` 的未跟踪文件，运行残留不得入库。
- **不改不是自己改的文件**（并行会话可能同时改本仓库）；暂存区里有别人的改动时，用 `git commit -- <自己的文件>` 只提交自己的。
- 提交信息不要手写 `Co-authored-by`（`prepare-commit-msg` 会无条件追加）。
- **推送方式以「协作与质量」章的「直连优先」条款为准**（2026-11-17 更新，取代 10-27 旧定规）：命令行优先直连，仅直连失败才走 7897 代理 + openssl；GitHub Desktop 不再是默认，也不再要求「先确认代理已开」。

## pre-push 钩子

- `hooksPath` 是本地 git config，环境重置后静默失效：先 `git config core.hooksPath` 验证，为空则 `git config core.hooksPath .githooks`。
- 钩子生效时流程 = quick-check → commit → push，钩子自己跑快速门禁，别手动多跑；钩子失效期间推送前手动全量 check 兜底。
- 钩子按 uv → python3 → python 兜底，PATH 里的 `python3` 若是托管版 3.13 会因 PEP 758 语法 SyntaxError 拦下推送 → 造一个 `python3` 垫片（`exec "/c/Program Files/Python315/python.exe" "$@"`）前置到 PATH，**别用 `--no-verify`**。
- `.pre-commit-config.yaml` 是历史遗留，不依赖。

## 本机环境

- **操作浏览器一律默认用 Microsoft Edge**（2026-11-16 用户定规，已按此执行）：本机路径 `C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`（当前 157.0.4341.60，装在非标准路径时设 `MDCX_EDGE_PATH`）。联网调研站点、打开搜索入口、验证页面 DOM、点选/翻页等一切需要浏览器的动作都走 Edge，不用 Chrome、不用系统默认浏览器、不用 `webbrowser.open()` 的隐式默认；浏览器自动化统一走 **Edge 远程调试端口 + CDP**（项目实现 `mdcx/controllers/main_window/html_view.py::_EdgeCdp`，用 aiohttp WebSocket 直连），**不再引入任何第三方浏览器驱动 SDK**——Playwright 依赖与其约 110MB 的 Node driver 已彻底移除，项目里不保留该工具，开发调研也不例外。**Windows 上 `msedge.exe --headless --dump-dom` 实测退出码 0 但 stdout 恒为 0 字节，不能用它抓 DOM**（2026-11-16），要渲染后源码一律走 CDP；不需要渲染的批量取数仍用项目 curl_cffi/httpx 通道，但**需要浏览器验证的结论必须以 Edge 打开为准**。本机联网固定走 `http://127.0.0.1:7897`（CDP 通道用 Edge 启动参数 `--proxy-server=http://127.0.0.1:7897`）。
- Windows；Python 3.15 装在 `C:\Program Files\Python315`，**项目默认 3.15**（`requires-python >=3.15`，版本声明五处同步：`pyproject.toml`、`uv.lock`、`requirements.txt` 头注、README 徽章、`docs/Development.md` 第 8 节，测试里的 `skipif` 守卫同步）。仓库标准仍是 uv，别把 CI 写法改成本机口径。
- 一律用 `python main.py`、`python -m pytest tests/ --tb=short -m "not network"`、`python scripts/quick_check.py`、`python scripts/check.py --skip-hook-install`；脚本自带 `resolve_tool()` 兜底。
- GitHub：直连 TLS 被 reset、5915 代理 502，**Clash 7897 可用**（命令见上）。推送报 schannel「server closed abruptly」先查是否已推上去。
- pytest 成功时 conftest 的 `pytest_sessionfinish` 会 `os._exit(0)` 丢弃 stdout，**判定只认退出码**，要细节加 `--junitxml`。
- **全量 pytest 用 4 并发**（2026-11-21）：`python -m pytest tests/ --tb=short -m "not network and not integration" -n 4 --dist loadscope`；本机 `-n auto` worker 过多会 `MemoryError`、跑十分钟以上无结果，4 并发约 2.5 分钟且退出码可信。真实 Windows Qt 子进程由 `tests/_qt_windows.py` 用 `PYTEST_DEBUG_TEMPROOT` 隔离临时目录根，避免与主进程/xdist 共用 `pytest-of-<user>` 时批量删除保护把「清理失败」误判成用例失败。
- **全量测试不要打开 Qt 窗口**（2026-11-27）：全量 pytest 保持 `QT_QPA_PLATFORM=offscreen` 或沿用测试文件自身的 offscreen 默认值，不再设置 `QT_QPA_PLATFORM=windows`；真实 Windows Qt 窗口只在定向视觉、字体或像素取证时打开，避免全量并发测试卡死。offscreen 字体不足的限制用定向 Windows 验证补足，不反过来把全量测试切到 windows。
- 沙箱陷阱：①直接调系统 python 触发 stdout 捕获异常 → 命令内 `> file 2>&1` 落盘再读；②中文 Windows 子进程默认 GBK，控制台乱码只影响显示；③用 `-m ruff` / `-m mypy` 走当前解释器。
- PowerShell 7.6.7 在 `C:\Program Files\PowerShell\7\pwsh.exe`（曾因 `AppCompatFlags\Layers` 的 RUNASADMIN 报 740，已清除；再报 740 先查这层，别用 `-Verb RunAs`）。5.1 的 `Set-Content -Encoding utf8NoBOM` 不可用；中文 commit message 一律写文件后 `git commit -F <file>`。仓库无 bash（`bash` 命令不存在。

## 议题定性

- 定性前必须看完用户全部证据（尤其每张截图），日志文本不是证据全集；「用户误读」等于断言无 bug，代价很大。
- 报错消息先验证是「真失败」还是「通知被误伤」；版本定性用状态区指纹（配置文件名 + 数值版本）+ 日志/UI 特征串反推构建落点，不信用户自报版本号；先判「待修复」还是「已修复待发版」。
- 「关工具窗连带主进程退出」两条独立根因：①主窗藏托盘后关最后可见窗 → `quitOnLastWindowClosed`；②取数中关 `WA_DeleteOnClose` 对话框 → 工作线程未等齐被拆。带工作线程的对话框 closeEvent 必须 cancel / 等齐，超时 `setParent(None)` 再放行。

## GitHub 议题处理

- 凭据：`TOKEN=$(printf "protocol=https\nhost=github.com\n\n" | git credential fill | sed -n 's/^password=//p')`；议题截图 `curl -sL` 下载后 Read。
- 同一报告人连续多议题先横向看历史。报告人 z291173301 用 Windows 原生边框，几何类议题先问是否默认隐藏边框。
- 回帖逐项回应、礼貌先行、简短坚定并附依据；用 JSON POST（`-d @/tmp/x.json` + `Content-Type: application/json`，勿 `-F`），多行中文用 `json.dump` 生成，发送后验证返回的 `html_url`。
- 采纳以代码/文档证据与根因为准，不以语气或坚持次数为准；**对不尊重开发者的报告人，个性需求一律不采纳，回帖引导 fork**（2026-09-20 明示）。「真 bug」= 现有功能与自身设计/数据语义矛盾或渲染错误；与个人审美不符 = 个性需求。历史上为其偏好已发版的改动不回滚，只把口径应用到新诉求。
- 诉求摇摆 = 高价值返工源：动手前先锁验收口径，同一块代码被改两次以上就停下来对齐需求；施压型 / 纯验证型诉求用实测脚本定量证伪后关单，不改代码。
- 软件内说明文本的主句结构 = 用户眼中的事实清单，覆盖面与例外写成显式注记。
- `wiki/` 是 GitHub Wiki 内容源，每次回帖后把通用答案回填 FAQ（Wiki 仓库需用户先在网页建首页才能克隆）。

## 排查与本地验证

- 仓库根的 `config.json` 是脏配置。验证配置/网络栈用 `Config()` 默认配置写临时文件再指 `manager.path`。
- 行为修复流程：先复现测试跑红 → 修 → 绿 → 反向验证（`git stash push -- <生产文件>` 后必须转红，否则是假测试）→ 反向审查边界与调用点语义。
- 测试必须喂生产形态数据，不手造；网页解析夹具用真实页面快照放 `tests/fixtures/`；结构约束类修复用 AST 哨兵锁位置并反向确认判失败。
- pytest-asyncio strict：文件内全是 async 才用顶部 `pytestmark`；混有同步测试必须逐函数加 `@pytest.mark.asyncio`。
- conftest dummy 双陷阱：实例属性会遮蔽真实 manager 属性；真实 manager 加新方法必须同步给 dummy 加同名，缺了在 Qt 测试里以 qFatal abort 爆。
- 数据质量治理前必须实证全量抽查，不靠代码推断；「功能上可达」≠「正常路径会走到」。
- `CancelledError` 在 task 收集点与 `Exception` 同级软着陆；整轮取消只由 cancel_event 分支负责，`wait_for` 的 cancel 残留不得穿透。
- Emby/Jellyfin 同步：`UpdateItem` 对缺省 `Genres`/`Tags`/`ProviderIds` 空引用，payload 三者恒非 null，日期/年份归一化收口在模型层。**`Taglines` ≠ `Tags`**：UI 的「标签」列一律指 `Taglines`。
- 持久化快照三必备：原子写（tmp + `os.replace`）、按快照比对才清 dirty、停止/退出路径强制落盘；传 `Flags` 全局列表一律 `list(...)` 快照。
- 「日志说成功但文件不存在」第一嫌疑 = 写后无回验；模板：replace 后 exists 校验，不过退直写，仍不落则抛错。
- **起外部浏览器进程一律按进程树收尾**：只 `terminate()` 主进程会留下一整批子进程（实测 Edge 残留 8 个 `msedge.exe`），它们占着 profile 目录句柄导致临时目录删不掉、内存句柄一路堆积。Windows 用 `taskkill /PID <pid> /T /F`，POSIX 用 `start_new_session=True` + 杀进程组；子进程被杀后文件句柄释放有延迟，删临时目录要带重试。
- **连本机环回地址（127.0.0.1）的请求也要显式绕代理**：`urllib.request` 默认读环境里的 `http_proxy`，会把 `http://127.0.0.1:<port>` 也发给代理，代理连不上环回地址 → 握手超时、误报「浏览器启动失败」，而进程其实已经起来了。须显式挂 `urllib.request.build_opener(urllib.request.ProxyHandler({}))`。同理，**CDP 这类本地调试端口不要从系统代理环境里推导配置**。
- **多进程协议的「在途计数」按 id 去重，不做加减**：重定向时同一 `requestId` 会发两次 `requestWillBeSent` 而 `loadingFinished` 只发一次，纯加减会永久算多、等空闲永远等不满；命中缓存的请求既发 `requestServedFromCache` 又发 `loadingFinished`，两处都减会算少、提前判空闲。两种错都表现为「每站白等满静默上限」或「快照拿到没加载完的页面」，用 `set` 记 id 才对。
- **导航期的执行上下文销毁是竞态不是失败**：页面跳转会销毁旧执行上下文，此时 `Runtime.evaluate` 报 "Cannot find context" 属正常，直接抛出会把整站存档判失败；改成继续等。批量任务里单站的这类异常也不该带崩后续站点。
- WinError 123 先实测真实失败串：常因云盘/映射盘文件名超长，出路是降 `folder_name_max` 或先刮本地盘；番号识别第一锚点是日志 `[number]` 行。
- 「开关组合不生效」先画清每个开关的写入端与读取端。
- 测试耗时诊断：`--durations=15` → 单测 profile → 打桩计数；两大真凶 = 生产节流真实 sleep、单测偷跑网络。
- **pytest 临时目录别落在仓库里**（2026-12-03 定规）：pytest 9 的临时根由 `--basetemp` / `PYTEST_DEBUG_TEMPROOT` 决定，**给相对路径时按 cwd 解析**——cwd 就是仓库根，于是会在仓库里建出 `.pytest_tmp*` 目录；而 pytest 只清理 temproot 下的**编号目录**，**显式指定的 basetemp 本身不删**，跑完就一直留着污染 `git status`。本仓库已在 `tests/conftest.py::pytest_configure` 把相对 basetemp 重定向到系统临时目录（`mdcx-pytest*`），`.gitignore` 也加了 `.pytest_tmp*` 兜底。**改法要选在 `pytest_configure` 而不是收尾时删目录**：收尾删除会撞上 xdist——worker 的 basetemp 是 master basetemp 的子目录，master 收尾时删掉它，正在跑的 worker 随即拿不到自己的 tmp_path，**直接把用例跑红**（实测挂 3 个）。
- 大范围撤回用 `git revert --no-commit <多提交>` 合并成单撤销提交；同域测试文件归一。
- 打包布局与启动脚本入口假设必须端到点对账（发版前用解压后的真实布局实测一次启动）。
- cmd/bat 在 chcp 65001 下中文注释会字节错位，注释用 `rem`。
- ruff B010/B009 与 mypy attr-defined 组合写法：`obj._x = v  # type: ignore[attr-defined] # noqa: SLF001` + `getattr(obj, "_x", None)  # noqa: B009`。
- 还原/回程类回归用「三态对比探针」定性（fresh → 最大化 → 还原，并排 dump 几何）；复现 UI 几何时不得 stub QSS。
- `edit` 工具会静默忽略缩进差异，改完立刻 `read` 复核。

## Qt 生命周期

- `MyMAinWindow.closeEvent` 由 `WindowOpsMixin` 提供且末尾恒 `a0.ignore()`：要加清理绝不能新写同名方法（会遮蔽 mixin），应加在 mixin 内部（新增 `hideEvent` 安全）。查归属用 `"closeEvent" not in MyMAinWindow.__dict__`。

## UI 开发与排错

- 改 UI 先改 `.ui`（唯一权威源）→ `"C:/Program Files/Python315/python.exe" -m PyQt6.uic.pyuic`（相对路径）→ `scripts/fix_qt_enums.py` → `ruff format` → `tests/test_ui_structure.py`。禁止手工改 `MDCx.py`。
- 布局问题先写最小复现脚本验证 Qt 原生行为。常见根因是 BoxLayout / QGridLayout 缺末尾 Expanding 间隔（`setVisible(False)` 管不到 QSpacerItem）；末尾 Expanding 的 `sizeHint` 必须写 `0x0`，否则末行下方留死空白。
- 富余高度被吃掉两种：①灌给该行唯一控件（wordWrap 标签，表现为文字垂直居中留白 + 后续行被下推）→ .ui 补垂直 Expanding + 运行期把容器高钉成 `layout.sizeHint().height()`；②在顶/行间/底均分 → 把行首留白折进 `contentsMargins`，组高按「容器底 + 固定底留白」收紧。
- 通用宽幅同步只改宽不改高：wordWrap 组拉宽后变矮，空白堆在网格底部 → 挂 `_post_wide_sync_hook`，按 `childrenRect().bottom() + 1` 量真实底边并同步平移其后各组，窄态显式复位。
- **凡「通用宽幅同步 + 页面定制对齐」两层叠加的滚动区，定制对齐必须挂 `CustomScrollArea._post_wide_sync_hook`，不能只写在 `_sync_page_layouts` 里**（2026-11-21 工具页输入框缩小事故）：滚动区自身 resizeEvent/showEvent 会单独跑 `sync_wide_children_width()`，不经过主窗全量同步；只写在全量同步里的对齐会在那一拍被通用拉伸覆盖，留下「控件停在窄/错位中间态、切页或重启才恢复」的幽灵 bug。钩子内按拉伸落定后的实时锚点重算绝对几何（幂等），并在 `_sync_page_layouts` 显式拉伸后调用**同一个**收口方法，两个入口不许各写一份；顺带留一条「摘掉钩子用例必红」的回归守护。详见 `docs/Development.md` §10.20。
- **绝对定位控件改宽前先算 `_classify_inner` 阈值**（2026-11-21 清理按钮）：`sg.width() >= inner_w*0.5` 判 `_STRETCH`、`右缘+1 >= box_w*0.9` 判 `_DOCK_RIGHT`、都不满足才是 None（通用同步完全不碰，宽度只能定制方法运行时 `setGeometry` 给）。把按钮设计宽从 321 直接写进 `.ui` 改成 405 会跨过 340.5 阈值变 `_STRETCH`，宽态被拉成 `405+extra`——用户要的「宽态保持窄态宽度」立刻破功。对齐 `_STRETCH` 输入框右缘时差值随 `extra` 变，一律运行时 `mapTo` 实测、不写死；宽态要冻结宽度就记录非宽态基准，判态门限与同页其它按态换列逻辑共用一个常量。详见 `docs/Development.md` §10.21。
- 重影/重叠先问「渲染层还是定义层」：定义层同 cell 多控件用 .ui 文本级哨兵 grep 该 grid 全部 `<item row=` 确认严格递增。实机截图是最终判据。
- 行首「空 QLabel 做缩进」是对齐的隐形敌人（grep 文案搜不到，最小宽改 0 也不行——spacing 还会留 6px）：要左对齐直接从 .ui 删那枚 item。
- 把末位项右移到锚点竖线：在前插 `Fixed` `QSpacerItem`，宽度 = 锚点 x − 前导右缘 − spacing，并夹到 `[0, slack]`；收到 0 仍偏右再逐像素压 `row.setSpacing()`（每遍先复位设计值）。别用 `_pin_row_lead_width` 钉前导控件（下拉框被撑成几百像素、复选框吞掉留白区）。
- 间隔插在前导控件之前时，禁止用实测坐标反推同一行后续间隔（那一拍还挂着上一遍的宽间隔），必须用本遍刚算出的 gap，并写进产生 gap 的那个方法内部。
- 位置类需求判据只用锚点 `sizeHint()`，**不要加「不裁字」下限**：`max(锚点宽, minimumSizeHint())` 在 80% 界面缩放下会右出约 20px。宽度小于 minimumSizeHint 是用户自己选的取舍。
- 「文字右缘」≠ widget 右缘：QCheckBox 用 `style().subElementRect(SE_CheckBoxContents, opt, box).x() + horizontalAdvance(text)`；QLabel 用 `x + horizontalAdvance(text)`。
- QBoxLayout 的 spacing 不在 spacer 相邻侧生效（4 枚复选框 = 3 段），按 `count()-1` 算会把行撑破。
- 删 `.ui` 控件 = 删代码里的 `ui.<name>`：先 grep 控制器 / `_snapshot` / 行内最小宽算式，删完重跑 pyuic 与 `test_ui_structure`；参与「行内最小宽」的项要同步去掉它的 sizeHint。
- 删某行唯一可拉伸项前先确认该行还有伸展能力，否则整列被压到 sizeHint、整页右移（补一枚 0×0 Expanding 间隔）。
- 主窗最小尺寸是动态的（`_adaptive_window_sizes` 按屏幕可用区算）：矮窗几何测试先 `setMinimumSize(0, 0)`，断言裁切用 `win.height()` 而非目标 resize 值。
- 要真机字体度量别用 offscreen（`QFontDatabase.families()` 返回 0 字族）：按 `test_window_state_matrix.py` 的 `win` fixture 思路 monkeypatch 掉启动自检再 `grab().save(png)` 对拍。
- 窗口状态汇聚点审计：grep `setWindowState|activateWindow|showNormal|show|hide` 全库枚举，逐一加「可见且未最小化」守卫；配置保存/加载等业务函数不得操控窗口状态；托盘隐藏后 eventFilter 不得自动 `show()`。
- PyQt6 测试纪律：含 Qt 的文件顶部（PyQt6 导入前）自持 `os.environ.setdefault("QT_QPA_PLATFORM", "offscreen")`；fixture 构造后立即停全部 QTimer；qFatal abort（栈无 Python 行号）查 QTimer 槽与 dummy 桩缺方法；隔离配置目录用 `monkeypatch.chdir(tmp_path)`。
- 极窄窗宽下的对齐判据写「不劣于关掉本功能的基线」，不要写绝对 `width >= sizeHint`（会得到永远红的假用例）。
- 造「本需求之前」的基线：把该需求的唯一落点入口桩成 no-op 最省；入口被多处共用时要同时断言「目标确实被搬走了」。
- **程序回填输入框的内容不许写进配置，也不许回流成查询输入**（2026-11-20「获取演员原名」定规）：用 `textEdited` 记「用户最后手动输入名」（`setText()` 不触发该信号），`save_config` 仅当输入框文本恰好等于最近一次回填文本时改存影子值，用户手改后 `textEdited` 清掉该槽标记即按当前文本正常保存；查询提交同样取影子值，否则逗号分隔的展示文本会被 `parse_actor_entries` 拆成多个演员、各出一张表。跨线程回填一律走 Qt 信号到主线程 `setText`。

## 并发与网络库

- curl_cffi 0.16 流式关闭 = `quit_now.set()` + `await aclose()`（单独 aclose 会拉满响应体阻塞，单独 close 后 cleanup 抛 TypeError）。同步 `close()` 只是发起 abort。
- 「Task was destroyed」第一怀疑 = 某个 cancel 没人消费或内部任务没人等（shield 模式 cancel 后必须 gather）。
- 内网/自建服务（Emby/Jellyfin）不得复用爬虫重型指纹栈（只对 127.0.0.1 免检）；控制面 API 用轻量 httpx 直连客户端，返回形状对齐 `(data, error)`。
- 「取消打断收尾」租约泄漏：双残留 = Computed 级、单残留 = CrawlerProvider 级；防护三件套 = 释放路径 shield / try-finally 恒释放 / 逐实例 suppress。
- LogBuffer 任务树归因：写入按 `_ROOT` contextvar，`process_one_file` 入口 `new_root()` 切断兄弟继承。
- 后台线程跑异步一律走全局 `AsyncBackgroundExecutor`，禁用 QThread 内自建一次性 loop（curl_cffi 定时器注册到死 loop → Windows 弹 Python-CFFI error）；AST 哨兵锁方法内不得出现 `new_event_loop` / `run_until_complete`。
- 并发范式：文件间 `asyncio.wait(FIRST_COMPLETED)` 滑动窗口，文件内多站点 `gather`；后台协程走 `utils/qt_thread.py::run_in_background`，结果经 Qt signal 回主线程；新增后跑 `scripts/check_thread_safety.py`。
- `AsyncBackgroundExecutor` 的 default executor 与主 loop 是两个池，「嵌套 to_thread 死锁」先实测两池是否同一个。devbox 代理 127.0.0.1:7890 可能无进程。

## 站点与网络

- 各站探测番号与收录依据见爬虫类注释；JavDB 仅 FC2 系列需要 Cookie。
- **查缺站点入口按实测表改，不凭猜**（2026-11-16）：9 个聚合/综合站的搜索 URL、番号位置、分页与不可用结论都记在 `docs/Development.md` 第 18 章「聚合/综合站「按演员名搜番号」调研」，新增或修改 `actor_sources.py` 的 fetcher 前先按该表复核；URL 变更要用 Edge 实际打开验证，HTTP 200 不等于入口可用（AVBase 会回 200 但 `works` 为空、Lulubar `bysearch` 稳定 403 CF）。自动判断固定链由 `test_auto_site_chains_match_user_spec` 精确钉死，新增站点走「指定类型」配置组，不要顺手改固定链。
- **查缺主流程三条硬口径**（2026-11-16 审查定稿）：① 本地番号对比只用**本次扫描的 `local_movies` 快照**，绝不用跨次不清空的全局 `Flags.local_number_set`；② `number_list.json` 只在**扫描循环结束后写一次**，不在每部影片里全量重写整份 JSON；③ 番号前缀只削开头数字（`_strip_number_prefix`），保留 `-2`/`-C` 分集后缀与 `FC2-PPV-` 多连字符。站点级异常必须写日志，不能压成空结果后照常打印「查询完毕」。
- **厂牌官网查缺入口**（2026-11-16 实测）：29 家同源 CMS 厂牌官网 + DAHLIA 统一用 `{base}/search/list?keyword={关键字}&countup=0`，番号在 `/works/detail/{番号}` 末段（**站内多为无连字符**，`normalize_key` 能与本地库对齐），分页追加 `&page=N`；演员名可直接当关键字。**另两家独立系统**：MGStage 用 `search/cSearch.php?type=top&page=N&list_cnt=120&actor[]={演员名}_0`（**必须日文原字/繁体名**，简体不命中；首次可能撞年龄门，走 `crawlers/base/age_gate.py` 的成人入口），Faleno 用 `wp-json/wp/v2/works?search={演员名}`（WordPress，命中 `acf.出演女優`）。三处站都是繁体站，**名字要试原样/繁体/简体三种**。改这些站点的入口前先按 `docs/Development.md` 第 18 章「厂牌官网按演员名搜番号」复核。
- 站点 API 坑：missav_api 的 Recombee 仅 POST；DMM Affiliate v3 必需 site/service/floor 且 keyword 用 content_id 形态；madouqu 域名动态维护（24h 缓存）；madou_club 番号无横杠；parsel `Selector.get()` 纯 JSON 返回 dict（解析兼容 str/dict/Selector 三态）。
- 站点收录边界：AVEntertainments 只在无码组；Getchu 大陆 IP 过不了 CF 故从六组移除；Official·有码 29 站只在有码组、无码五站只在无码组。
- **类型默认名单排序**（2026-11-12 用户口径）：有码/无码组移除官网组（见下条「官网路由无条件优先」），其余各组全部 JSON 站 A-Z、其余站 A-Z；欧美组与动漫里番组全组 A-Z。实现只在 `models.TYPE_DEFAULT_SITES` 一处排序，其它名单（`default_config.json`、使用说明、`docs/Features.md`、测试期望）全部同源跟随。
- **Official 聚合成员边界**：`Official` 含 33 家有码网页官网 + `Official·MyWife_JSON` + `Official·Prestige_JSON`，共 35 站；`Official·uncensored` 含 5 家无码 JSON 官网。成员按 `OFFICIAL_CENSORED_GROUP_SITES` / `OFFICIAL_UNCENSORED_GROUP_SITES` 过滤，`resolve_official_aggregate_site` 解析全部 40 站。1Pondo 与 Prestige 均已改为独立 JSON 刮削器，没有网页版回退；MyWife 的网页/JSON 配对仍沿用联动组规则。
- **官网路由无条件优先 + 类型名单剔除官网组 + 级联兜底**（2026-11-12 用户口径；2026-11-26 收窄启用边界）：仅「锁定刮削类型 = 自动判断」时，番号前缀命中路由表（`site_routes.collect_site_routes` 即「路由列表」导出源）即先刮对应官网（含其 JSON 版）；官网被禁用/无结果/字段不全由对应有码/无码类型启用网站补齐（`_official_route_fallback_classification`，不再以「启用名单含官网组」为前提），兜底名单剔除整个官网组（同源不重请），直接从 7mmtv_JSON 及之后的启用网站刮削。自动判断下官网+有码/无码组都无数据时依次 **国产传媒→国产短剧→个摄→欧美** 级联兜底；锁定任何具体类型均不套自动前缀、搜索探测或跨组级联。**有码/无码等七类类型名单与「编辑网站」可用网站/启用网站不再含 `Official`（Official·pixelated）/`Official·uncensored` 聚合与官网单站**：`TYPE_DEFAULT_SITES` 七类默认名单均移除有码 35 站与无码 5 个 JSON 站，`_open_site_editor` 候选区过滤官网成员，存量配置由 `_migrate_official_groups_removed`（标记键 `official_groups_removed_migrated`）剔除；官网单站只在「官方网站」源窗口编辑，指定网站下拉/检测网络分组/禁用名单/全局字段优先级保留官网值。FC2/FC2PPV/FC2-PPV 自动识别个摄组，MyWife 自动识别 MyWife_JSON/MyWife；均不区分大小写。
- **视频自动路由只在自动判断启用 + 独立模块**（2026-11-26 用户定规）：手动下拉选择官方网站/有码/无码/个摄/欧美/国产传媒/国产短剧/动漫里番时，一律直接路由该类型配置网站组，不执行自动规则。自动判断规则集中维护在 `mdcx/core/auto_route.py`：导出路由先官网再对应有码/无码组；MyWife、FC2、纯数字/Tokyo 无码、字母.数字.数字欧美、数字字母-数字有码按特征路由；其余有效番号依次探测 AVHeat→AVMOO→AVSOX，分别对应欧美/有码/无码，三站全空再试 Madou.club→Madouqu 判国产；无有效番号按日文→动漫、中文→国产短剧；未覆盖统一有码兜底。不要把标题当番号搜索，全部规则不区分大小写。细则见 `docs/Development.md` §10.26。
- **字段优先模式类型首选站点**（2026-12-03 用户定规，当日迭代三版）：网站偏好为字段优先（`scrape_like == "info"`）**且勾选「优先从首选站点刮削」**（`Config.field_priority_first_sites`，勾选框在「优先从Amazon、DMM、官方网站下载图片」右侧，**默认勾选**，存量配置由 `_migrate_first_sites_default_enabled` 一次性升级为 True——标记键 `first_sites_default_enabled_migrated`，升级后用户取消勾选不会被再次勾上）时，每个字段先从类型首选站点取字段数据，取到的字段不再请求其他网站；缺失字段才按该类型「优先刮削组、兜底刮削组」排序按需获取。**未勾选开关时保持首选站点逻辑加入前的刮削行为**（整组优先站并发预取、按优先组序合并）。**勾选框在任何网站偏好档位都可勾选/取消并正常保存**（`result_actions.update_field_priority_try_all_images_state` 只禁用两枚图片勾选框，不再禁用它），只是非字段优先模式不参与刮削行为。首选站点表唯一来源 `models.TYPE_FIELD_FIRST_SITES`：有码=AVBase_JSON、无码=AVSOX_JSON、个摄=FC2_JSON→FC2CMADB_JSON、欧美=ThepornDB_JSON、国产传媒=Madou.club→Madouqu_JSON、动漫里番=DMM_JSON、国产短剧=Huangguoai（2026-12-17 起加入，全部是对应 `TYPE_PRIORITY_SITES` 的子集；官网不设首选）。实现要点：`file_crawler._priority_first` 的 `first_set` 参数把首选站排最前（官网路由 primary_site 仍视同首选）；**并发预取集合同步收窄**——勾选后非首选站点（含其余优先组）不进预取，改在字段循环按需请求，所以「其余优先组站点没请求成功也要进 `image_fallback_sites` 留给下载层补图源」（排除口径由 `priority_set` 改为 `field_first_set or priority_set`）；RUNTIME 时长字段的特殊排序键也插入首选层；`_crawl_request_signature` 缓存键包含该开关（切换勾选不会命中旧缓存）。速度优先/指定网站模式与图片候选排序（poster/thumb 候选、马赛克采信）不套首选站点，行为不变。**三枚字段优先勾选框各自拆成独立功能模块**：`core/scrape_sites/field_priority/` 包（`try_all_images` / `image_source_priority` / `first_sites`，同形 API `switch_on`=勾选态、`enabled`=字段优先且勾选），彼此零 import 互不影响，可被用户功能或其他代码单独调用；`preference.py` 不再收口三枚开关。**锁定类型 = 自动判断同样套用**：自动判断按番号分类规则路由出的 `ScrapeClassification.scraping_type` 本身就是具体分组（YOUMA/WUMA/FC2/OUMEI/GUOCHAN/DONGMAN），字段优先层按它查 `TYPE_FIELD_FIRST_SITES`，官网优先路由兜底（`_official_route_fallback_classification`）与级联兜底（`_official_route_cascade`）给出的也是具体分组类型，同样生效——无需为自动判断另设一套首选站点。
- **图片来源优先级 = Amazon > DMM > 官方网站 > 其他（2026-11-20 用户定规，取代 11-12 口径）**：设置项文案「优先从Amazon、DMM、官方网站下载图片」（`Config.field_priority_image_source_priority` / `MDCx.ui` / `MDCx.py` 同源）。字段优先模式下，有码/官方网站的 `web.image_source_group` 档位为 Amazon(0) > DMM 站(1) > DMM CDN 直构(2) > 对应官网(3) > MGStage 官方直构(4) > 其他站点(5)；官网档只认番号路由到的那家官网及其配对 JSON 版（`web._official_image_sources`，与刮削路由 `resolve_official_aggregate_site` 同源），其它官网降入其他站点档——只从对应官网下载，不从其他官网下载。优先档按「档位 → 尺寸」选优后按序下载，第一个成功即停（已下到封面图/缩略图就不再下载其他网站），优先档全部下载失败才降级到队尾的其他站点候选——**不再预先过滤 group 5**（11-12 的 `_prune_*_priority_only` 已删）。无码只保留对应官网 > 其他站点，其它类型不按来源重排、只按尺寸选优；组内选优、失败降级、勾选本地文件直接跳过下载均不变。
- **DMM / DMM CDN 图片仅限有码/动漫里番/官方网站**（2026-11-21 用户定规，当日追加官方网站档）：`web.dmm_images_allowed` 放行 `YOUMA`/`DONGMAN`/`OFFICIAL`（官方网站档与日亚门禁一致），其它类型（含自动判断未定）不下载、不探测、不直构 DMM 站(group 1) 与 DMM CDN(group 2) 的封面图/缩略图/剧照；入口覆盖 `_order_*_candidates`、`_build_poster_candidates`、`extrafanart_download`（主候选与 fallback）、`_direct_image_candidates`、`_build_dmm_poster_candidates`、thumb 的 `find_valid_dmm_cover` 兜底。自动判断误归有码按 `web._result_looks_like_other_type` 复核（纯无码/国产马赛克 + 主字段来源属于「其它类型专属站点」），与 Amazon 门禁共用；MGStage 与 Amazon 校验用的 DMM 内存参考图不受影响。爬虫层 `upgrade_dmm_cover` 生成的 awsimgsrc URL 由下载层统一拦截，不逐站改。
- **Official· 前缀界面显示规则**（2026-11-12 用户口径）：界面仅三个站点下拉保留 Official·——指定网站（`Official` 聚合显示为 `Official·pixelated`，`_SITE_DISPLAY_ALIASES`，UserRole/存盘仍 `Official`）、网络检测、当前网站；其余界面（图片来源标签 `image.py`、字段来源/站点摘要 `show_result`、评分来源后缀、刮削日志 `file_crawler._display_site`、检测日志 `log_console.with_site_prefix`）一律去 Official· 显示短名。官网单站定位说明（crawler `description`）统一「官网：有码」/「官网：无码」，禁带 ·站点名 后缀与（JSON API）/（JSON-LD）括号技术说明——网络检测下拉文案与候选区悬停同源。网络检测筛选弹窗右缘钉死对齐全选/全不选按钮右缘（`_layout_net_filter_popup`），不随选项文案长短加宽缩窄。
- **NO_PROXY 兼容基线**（2026-11-13）：宿主机代理工具（Clash 等）把 IPv6 回环写成 `[::1]` 塞进 NO_PROXY，httpx 0.28 不认带方括号 IPv6 → 非法挂载键 `all://*[::1]` → trust_env 客户端构造抛 `InvalidURL: Invalid port`。修复在 `mdcx/proxy_compat.py::normalize_no_proxy_env`，`mdcx/__init__.py` 导入即把 `[host]` 归一成 `host`（httpx 会自动补回方括号），进程级覆盖全部 httpx 客户端创建点；新增 httpx 客户端无需各自设防，测试桩（`httpx._utils.getproxies` 置空）只作跨机器确定性兜底。
- **指定网站聚合行徽标**（2026-11-11）：`Official` / `Official·uncensored` 不是真实站点、没有自己的检测键，状态圆圈按成员站检测结果聚合（成员名单与刮削展开同源 `OFFICIAL_CENSORED_GROUP_SITES` / `OFFICIAL_UNCENSORED_GROUP_SITES`）：成员同色→该色、颜色不一→黄、没测过→无圈，与检测网络筛选框分组行同规则；悬停取成员里最新一次检测时间。实现 `init._aggregate_site_check_entry`，初始填充与检测后刷新共用 `_site_check_entry` 取条目。
- **联动站点组规则**（2026-11 用户定规；实现唯一来源 `models.SITE_GROUPS` + `models.WEB_TO_JSON_SITE`，界面在「编辑网站」弹窗）：
  1. **定义**：同一数据源的多条访问通道（网页版 / JSON 通道 / 官方 API / 移动端 APP / 镜像站）登记为一个联动组，组内站点互为替代、算同一份数据。
  2. **加入补齐**：在「可用网站（按类型分组）」里加入组内任一站点，同组其余站点一并加入（`expand_site_groups`，候选区里没有的成员不补）。
  3. **移除不复活**：加入后可在「启用网站」手动移除单个站点，移除结果原样保存，不会被再次自动加回。
  4. **排序独立**：启用列表（从左到右优先级递减）里的手动排序对组内站点相互独立，移动一个不带动其余。
  5. **移除只删选中项**：一次只删选中的那几个，不连带同组站点。
  6. **JSON 优先 + 网页版兜底**：组内同时有网页版与 JSON 版时，`WEB_TO_JSON_SITE` 指定 JSON 版优先（`file_crawler._prefer_json_site`），JSON 不可用或字段缺失时按 `JSON_TO_WEB_SITE` 回退网页版。
  7. **一站一组**：`_SITE_GROUP_OF` 由 `SITE_GROUPS` 派生、后写覆盖先写，同一站点只能登记在一个组里（LibreDMM 因此挂在 DMM 组、FC2 与 FC2CMADB 同组）。
  8. **边界**：联动只作用于「编辑网站」的加入/移除，不改类型默认名单 `TYPE_DEFAULT_SITES`、不改检测网络的分组行与勾选展开。
  当前 3 组：DMM⇄DMM_JSON⇄LibreDMM⇄LibreDMM_JSON、JavDB⇄JavDB_JSON、Official·MyWife⇄MyWife_JSON。Official·1Pondo_JSON 与 Official·Prestige_JSON 均为独立 JSON 刮削器，没有保留网页版配对或回退组。
- 「素人番号」已改名「国产短剧」（枚举值/字段名 2026-12-17 由 `SUREN`/`website_suren` 改名为 `DUANJU`/`website_duanju`，旧配置由迁移 `_migrate_suren_to_duanju` 自动升级：名单键、锁定值 suren→duanju、type_field_configs 类型键），默认名单为 Huangguoai + JavDay + Lulubar；短剧无番号格式，只有锁定类型才走这一组。2026-12-17 用户口径：**国产短剧是独立类型**、与素人/有码没有关系；**素人不是独立类型**，素人番号（SIRO-/LUXU-/300MIUM- 等数字前缀形）已并入有码组按有码刮削（`auto_route._is_amateur_number`）。
- **短剧书名号剧名提取（2026-12-17《母上攻略》5 集全败修复）**：短剧发布文件名常为《剧名》EP1-25大结局完结【EP12-16】——《》内容是剧名本体、`EP1-25`/`【EP12-16】`是分段区间标记、行首【AI短剧】【5部】【2.82GB】是发布标签。`series_name_from_file`（tvshow/episode_index.py，番号归一/tvshow 聚合键/爬虫搜索词共用）返回三元组 `(剧名, 集数, 区间终点)`：按序剥离行首标签（`strip_leading_labels`）→ 区间标记（`strip_episode_range_marks`）→ 书名号剧名；集数取本文件覆盖区间起点（`【EP7-11】`→7、`【EP22-25】`→22，单集尾巴优先），区间终点由 `detect_episode_range` 给出（单集标记命中为 0）。**集数标记可紧贴汉字剧名**（2026-12-18 妈妈陪儿子高考S01E05 19 集全败修复：`妈妈陪儿子高考S01E05.mp4` 无任何分隔符——SxxEyy/Eyy/EPN 模式在分隔符锚定版后追加紧贴汉字 lookbehind 版，S/E/EP 前是汉字即命中；前是英文/数字仍不放开防番号误伤）。**同名本地图片（2026-12-17 需求3）**：视频同名 .jpg/.png 直接作封面不网络下载——竖图落 `***-poster`、横图落 `***-thumb`（`core/web.py find_same_name_local_image`/`_copy_same_name_image`；2026-12-18 起限定：只在刮削类型为国产短剧（锁定或自动路由）且正常/分离/更新模式生效，其他类型/模式不消费同名图，详见短剧输出结构口径第④条）；**目录级二选一**：`folder_all_videos_have_same_name_image` 判定源目录里**每个同剧视频**（`series_number` 传当前番号时按剧分组，混合目录里其它剧的有无同名图与本剧无关——2026-12-18 实测 F:\国产短剧 修复）都有同名图片才生成分集图，否则只下载剧级三张图（poster/thumb/backdrop）。**多集合并文件按 emby/jellyfin 口径命名区间**：`【EP1-6】` → `剧名[.年份].S01E01-E06`（不带「第N集」尾巴），竖图随之命名 `剧名.S01E01-E06-poster`。**按类型关键词提取包 `core/keywords/`**：七类各一模块 + `build_keywords(scraping_type, …)` 统一分发，短剧三站（Huangguoai/JavDay/Lulubar）已接入；新网站接入三步见 docs/Development.md §10.39。改集数标记/区间正则时注意：EP 前非字母数字（防 DEEP1-25）、区间尾后非数字（防 EP1-2516）、单集标记 `E` 后必须直接跟数字（EP1 的 E 后是 P 所以 SxxEyy 模式不匹配它）。
- **短剧输出结构口径（2026-12-17 用户定规，2026-12-18 重申，emby/jellyfin 识别关键）**：**国产短剧本来就要按照电视节目进行刮削整理，短剧生成的 nfo 必须确保被 emby/jellyfin 正确识别为电视节目**——识别要素四件套（平铺剧目录 + `<tvshow>` 根 tvshow.nfo + SxxEyy/S01E01-E06 文件名 + 每集 episodedetails 真实 season/episode/showtitle）缺一不可。①**剧目录平铺**——短剧的所有视频、图片、nfo 必须落在同一个剧目录内（`JAV_output/剧名 (年份)/剧名.年份.S01E01.第1集.mp4 + .nfo + poster.jpg + thumb.jpg + backdrop.jpg + tvshow.nfo + season.nfo + season01-poster.jpg`），**每集不建子目录**——每集一层子目录（视频+图+nfo 各自独立目录）emby/jellyfin 无法识别为电视节目（实测 `未知演员/123/` 平铺可识别、`未知演员/黄果剧场/每集子目录/` 不可识别）；②**图片数量（目录级二选一，2026-12-17 需求3；同剧范围 2026-12-18）**——只有源目录里**每一个同剧视频**（按剧分组判定，混合目录里其它剧有没有同名图与本剧无关）都有同名本地图片时才给每个视频生成分集 `***-poster`（竖图）/`***-thumb`（横图），一张都没有或只有部分视频有时**不生成分集图**，只用剧级三张 poster.jpg/thumb.jpg/backdrop.jpg（`TVSHOW_THUMB_NAME`，thumb/poster_download 对剧级共享路径 done==target 直接复用）；③**剧集 NFO 要点**——`tvshow.nfo` 不写 `<season>`/`<episode>`（-1 占位会让部分解析器把剧误当季条目），每集 `episodedetails` 写真实 `<season>`/`<episode>` 数字并带 `<showtitle>` 剧名，多集合并文件标题写 `第1-6集`、`<episode>` 取区间起点；④**同名图片移动语义+类型/模式限定（2026-12-18 定规）**——同名图片落位用**移动**（`move_file_async` 源图改名跟走输出目录，无复制开销）而非复制，且只在**刮削类型为国产短剧**（锁定 DUANJU 或自动判断路由到 DUANJU——两者最终 scraping_type 都是 DUANJU，`_same_name_image_enabled` 判 scraping_type==DUANJU，与 is_duanju_tvshow_output 同源；其他类型有码/无码/个摄/欧美/国产传媒/动漫里番不消费同名图、源文件保持原名）与**正常/分离/更新模式**消费；**整理/读取/补全模式不适用**（不碰同名图、源文件保持原名），视频模式同样不消费；移动前提是「刮削成功后移动文件」勾选且未开软/硬链接（`_same_name_image_use_move`，链接模式视频本体不动回退复制，移动失败自动回退复制）；竖图被 thumb 侧移动落位为每集 -poster 后，poster_download 从已落位竖图复制剧级 poster（只认 thumb_from=local same name，网络 thumb 不受影响）；`folder_all_videos_have_same_name_image` 判定结果按 (源目录, 剧名) 进程级缓存（`_FOLDER_SAME_NAME_IMAGE_CACHE`，各剧互不污染）——源图被移走后同剧后续集复用首判，防「前面的集有分集 -poster、后面的集只剩剧级图」混搭。**「生成剧集缩略图，本地缩略图优先」开关（`Config.duanju_episode_thumb`，默认 False，下载页复选框，2026-12-18 显示名由「下载剧集缩略图」改为「生成剧集缩略图」）**——勾选后 `get_tvshow_output_name` 跳过目录级判定强制每集分集图（本地同名图优先，缺图的集走网络下载分集缩略图）。改 tvshow 输出路径/nfo/同名图片时守住这几条。
- **优先/兜底分组口径**（2026-12-17 用户定规）：国产短剧 **Huangguoai 为优先刮削来源网站、JavDay/Lulubar 为兜底刮削来源网站**，与有码/无码等类型的两段式一致——**从优先组拿到了字段/图片就不再请求兜底组**（省时间）。实现唯一入口 `file_crawler._call_crawlers`：兜底组不进并发预取集合；字段循环拿到有效值即 break；`image_fallback_sites` 只收兜底组未请求站、仅在优先组图片候选全部下载失败时由下载层按需刮削（`fetch_image_fallback_sites`）。七类（有码/无码/个摄/欧美/国产传媒/国产短剧/动漫里番）全部走同一机制；官网聚合不进 `TYPE_PRIORITY_SITES`（官网优先路由 → 官网无结果/字段不全由启用网站补齐，为同义两段）。`TYPE_FIELD_FIRST_SITES[SUREN]=(Huangguoai,)`（字段优先首选 = 优先组唯一成员）；演员工具 `ENRICH_FIRST_SITES[DUANJU]` 仍为 JavDay/Lulubar（按剧名/番号搜得到条目，Huangguoai 落阶段三兜底）。
- 七组名 = 有码番号/无码番号/个摄番号/欧美番号/国产传媒/国产短剧/动漫里番；下拉八项多一个「自动判断」。组名与下拉文案、chip 短名、`PALETTE_GROUP_TYPES` 组序同源；下拉下标↔值映射读 `FixedScrapingType.dropdown_values()`（顺序源 `dropdown_order()`，不能写成类体常量——Enum 会报 TypeError）。
- 下拉能力文案与候选区悬停解耦（严格执行）：候选区悬停用全称（有码番号/无码番号/个摄番号/欧美番号/国产传媒/国产短剧/动漫里番），当前网站/指定网站下拉用短词（有码/无码/个摄/欧美/国产/短剧/动漫）防挤压右侧地址列；类型刮削、指定网站、当前网站三者显示互不影响，改一处不联动另一处。
- 官网能力文案（2026-11-10 用户口径）：官网单站名单里不再写「官方」——有码官网「官网：有码」、无码官网「官网：无码」，候选区全称分别为「官网：有码番号」「官网：无码番号」；Dahlia/Faleno/MyWife/Prestige/MGStage 等改名站也统一用「官网：」前缀。
- 「锁定类型」运行期只有一张真相表 `models.SCRAPING_TYPE_SITE_FIELDS`；保留 `getattr(config, field, None)` 惰性取值；锁定分支只给 `GUOCHAN` 硬塞 `mosaic="国产"`；回退类型名单必须用有序的 `get_type_sites()`，不能用 `list(set)`（Website 枚举 str 的 hash 每进程随机化）。
- 有码官网由 `official_sites.py` 与 `site_routes.py` 统一路由；Dahlia/Faleno/MGStage 保留网页单站，Prestige 使用 `Official·Prestige_JSON`，全部并入候选区 `Official` 聚合行。
- 被墙站测试：`-m scripts.dev_proxy start|status|test <url>|stop`，日本 IP 限制站用 `--port 7891 --regions "jp|日本"`；连通性验证必须用 curl_cffi impersonate；批量探测要校验 `data.title` 防假阳性。
- HTTP 4xx/5xx 错误串必须携带截断响应体（保留 `"HTTP {status}"` 前缀）。
- 番号归一化：前导单数字双重语义（studio 名单数字保留 vs DMM 预约版 `9` 前缀剥掉），改正则前 grep 全部分支。**DMM cid → 番号（`shared_fields.dmm_number_from_cid`）要剥掉厂商码与版本标记**（2026-11-18）：mono 线 `9ssis287` / `77midv400` 的前导数字是厂商码，`4kssni989` 的 `4k` 是 Ultra HD Blu-ray 版，`mide599bod` / `hoiz155dod` 的 `bod` / `dod` 是 Blu-ray / DVD On Demand 版，素人厂商前缀 `h_` / `n_` 同理；剥完才与 digital 线 `ssis00287` 同键，演员番号导出才不会一个番号两行。唯一例外 KIRI（厂商码恰为 4，cid=`4kiri00001`）不剥 `4k`。改这条正则一律拿 `resources/userdata/dmm_cid_routes.json` 的白名单 + 系列路由组合全量回放，比对旧实现确认 0 回退。**尾部标记与促销前缀口径（2026-11-18 联网复核补全）**：必须先用结构化 fullmatch 把核心 `((?:[hn]_\d+|\d+)?[a-z]{1,10}\d{2,7})` 与标记 `((?:[a-z]+\d{0,2})+)` 切开再剥，不能直接按「数字后的字母尾」剥——那样 `h_1743aabh00001` 被切成 `H-1743`（实测 73066 条回退），2 位编号路由组合 `h_086abba01` 与「厂牌+标记」同构会被整段吃掉（收窄成 `(?:[a-z]+\d{0,2})+$` 仍有 1858 条）。标记含 `r`/`x`/`f`/`re`/`redod`/`sodod`（租赁/特価）、`ai`/`soai`/`mtn`/`jo01`/`sa1`（AI リマスター/総集編/まとめ）、`tk1`/`tktb`/`dl`/`dp`/`b`（赠品）、分卷字母 `a`；促销前缀 `td0NN`（特価）与 `d1`…`d6`（FANZA 限定赠品版）在切分**前**剥，`4k` 在切分**后**剥。厂牌本身含数字（`h_1337wvr9c00018`）认不出结构就原样大写返回，不猜。
- **DMM 演员目录翻页必须以 `result.total_count` 收手**（2026-11-18）：`actor_sources._fetch_dmm_api` 的固定 `offset <= 3000` 护栏会静默截断大目录（波多野結衣 digital 3937 / mono 4581，两条线共丢 2518 条原始记录、930 个番号）。改成 `offset > total_count` 即停，`_DMM_OFFSET_CEILING=20000` 只作 total_count 异常时的跑飞护栏、不是目录上限。核验口径：两条产品线实拉条数必须各自等于 total_count。护栏是「单演员 × 单产品线」口径、不跨演员累计（多演员在 `tools/missing.py` 串行逐个查，`offset` 每线重置为 1，传入的 `names` 只是同一演员的名字变体）。**配套超时**：DMM_JSON 在 `_SITE_TIMEOUTS` 单独放宽到 300s（照 HBOX_JSON 先例）——默认 120s 会让大目录在翻完前被 `_out_of_time()` 收手，缺号表现与 offset 截断一样；DMM 网页版仍 60s 且转调同一个 `_fetch_dmm_api`。
- **工具页「去重复番号」是独立模块 + 合并键与展示形态解耦**（2026-11-21 用户定规）：去重实现只在 `mdcx/utils/number_dedupe.py`，四个公开函数——`dedupe_key(raw)`（去重口径键，`normalize_key(format_number(raw))`，同一部影片的各种写法收敛成一条）、`spelling_key(raw)`（不去重口径键，`normalize_key(display_number(raw))`，只归一大小写/分隔符、**不**剥厂商码）、`number_key(raw, dedupe=)`（按开关二选一）、`dedupe_numbers(numbers)`（给站点自己收番号列表时直接调用，返回保留首次写法的去重列表）。模块只依赖 `number_format` / `shared_fields` 两个纯字符串工具，不反向依赖业务模块。**它与「格式化番号」是两件独立的事**：「格式化番号」只决定*番号名长什么样*（勾选走 `format_number` 剥壳，不勾选保持各站 `display_number` 原形态）；「去重复番号」只决定*哪些写法算同一部影片*（「查询演员番号」勾选时合并键按去重口径收敛成一条，不勾选时各站原写法各占一条、即便格式化后番号名相同也照样分行；「检查缺失番号」的站内收敛规则见下）。四种组合的期望行为：格式化+去重 = 先格式化、格式化完成后再对番号去重；只格式化 = 只格式化不去重；只去重 = 只去重不格式化；都不勾 = 既不格式化也不去重。**合并键必须从「传入的原始番号」算，不能从展示形态反推**：`spelling_key` 在格式化后会变（`spelling_key('9SSIS287') != spelling_key('SSIS-287')`），所以 `actor_sources._merge` 用 `number_key(raw, dedupe=_SITE_INTERNAL_DEDUPE.get())`（`raw` 是入参原文），跨站合并的同番号分支直接在 `merged[key]` 上补元数据，不再回调 `_merge` 重算键；`dedupe_key` 幂等是「先格式化再去重」与「直接去重」同口径的保证。ContextVar `_DEDUPE_NUMBERS` 与 `_FORMAT_NUMBERS` 各自独立，由 `collect_numbers(dedupe_numbers=...)` 设置并在 `finally` 复位。**站内策略与跨站策略分离（2026-11-24 最终口径，取代此前「出口按开关分两条路」）**：`_DEDUPE_NUMBERS` 只控制跨站；`_SITE_INTERNAL_DEDUPE` 控制站内，站点入口的预剥壳（如 AVEntertainments 的 `DL`）也必须跟随站内开关，不能误用跨站开关。「查询演员番号」未勾「去重复番号」时按 `spelling_key + 详情链接` 保留站内每条记录，勾选时按 `dedupe_key` 收敛；「检查缺失番号」始终按 `dedupe_key` 收敛站内写法，跨站是否合并只看「去重复番号」勾选。`_format_site_hits` 在站内不归一化时保留 `_merge` 已算好的原键，只按 `_FORMAT_NUMBERS` 改展示，不能从格式化后的番号反推键；站内归一化时才重走 `_merge`，兼容 MyWife 权威号回填。非归一化站内键由 `_merge` 附加详情 URL，避免同号多版本互相覆盖。本地番号按用户维护原值精确比对（2026-11-24 用户定规）：`_scan_local_numbers` 与 Flags 回退集合都不再归一化，网络侧用每行展示形态 `hit.number` 与本地原值对照；`Flags.local_number_set` / `local_number_cnword_set` 与 `number_list.json` 缓存仍写原值。两枚复选框各写各的 `missing_dedupe_number` / `actor_number_dedupe_number`，默认不勾选，旧配置缺键由 `_migrate_dedupe_number_checkboxes` 补 `False`（幂等，用户显式写过的 true/false 一律原样保留），`config_version` 保持 2。**站点入口只准交「站点原样的番号」，任何剥壳/归一都属于这两个开关的职责**（2026-11-22 补）：fetcher 里不许预先 `dmm_number_from_cid` / 剥版本标记再交给 `_merge`——`_fetch_dmm_api` 曾预剥 cid，导致未勾格式化也剥了壳、且 `9ssis287`(mono) 与 `ssis00287`(digital) 未勾去重也被压成一条；`_fetch_aventertainments` 的 `^DL`（下载版标记）同理，只在勾选去重时才剥。**行级回填一律按行号，不许按番号建索引**（同日补）：`enrich_missing_metadata` 曾用 `{normalize_key(number): hit}` 反查回填，未勾去重时同一展示名可有多行，这些行会互相顶替（站点/链接/时长全串台），改为 `todo_index` + `zip(todo_index, enriched)` 写回——行号是唯一稳定身份，番号不是。
- **取号结果的键只有一处最终口径**（2026-11-24）：`collect_numbers` 与自动类型探测都按跨站开关返回键，勾选去重时是规范键，未勾选时已带站点前缀，调用方不得再次拼接。报表行数按保留记录统计，但独占身份按 `dedupe_key(hit.number)` 判断，不能把不同详情 URL 当成不同影片。Airav 不提供时长，入口、跨站补齐与自动路由汇总都不得给它写入别站时长。所有站点单次联网请求统一受 `_DEADLINE` 剩余预算约束，不能绕过 `_http_text` 自建无预算请求。
- **工具页「格式化番号名」是独立模块 + 唯一漏斗 + 站点出口兜底**（2026-11-18 用户定规）：格式化实现只在 `mdcx/utils/number_format.py::format_number(raw)`（内部复用 `dmm_number_from_cid`，MyWife 走 `mywife_number` 权威形态归一化），排查/修改只动这一处，别在各站 fetcher 里各写一份。接线点两处：`actor_sources._merge` 是全部站点番号的唯一漏斗（37 处调用、`NumberHit` 只在此构造），按 ContextVar `_FORMAT_NUMBERS` 决定 `format_number` 还是 `display_number`；`_run_source` 的 `if hits:` 出口再调 `_format_site_hits`（内部复用 `_merge`）兜一次，保证 **70 个注册刮削器**无论内部怎么拼番号都同口径——MyWife 那两处在 `_merge` 之后恢复权威号的逻辑、以及将来自己构造 `NumberHit` 的新站，都靠这个出口接上（`format_number` 对 `Mywife No.1693` 幂等，不会覆盖权威形态）。开关由 `collect_numbers(format_numbers=...)` 设置并在 `finally` 复位。**不要改成「`collect_numbers` 返回后再统一格式化一遍」**：那样 `per_site_out` 逐站结果与合并结果口径不一致，逐站取号量/独占番号统计也会失真。不勾选时出口原样返回，不多跑一遍 `_merge`。`format_number` 必须幂等（补齐阶段会再走一遍）。两枚复选框各写各的 `missing_format_number` / `actor_number_format_number`，默认不勾选，旧配置缺键由 `_migrate_format_number_checkboxes` 补 `False`（`[迁移]` 前缀必须带，否则 `manager.load()` 不回写反而进 `_failed.json` 保护），`config_version` 保持 2。
- **工具页查缺两组复选框文案与提示语对齐**（2026-11-18 用户定规，2026-11-21 三改）：文案是「获取单演员」「读本地番号」「格式化番号」「去重复番号」「获取演员名」，**一律 5 个汉字**，五枚同行、x=158/263/368/473/578、宽 100。缩间距 + 加第五枚是同一次改动：用户要求在「格式化番号」右侧、「获取演员名」左侧插入「去重复番号」，若沿用旧的 6 字文案与 112px 宽，最右一枚会超出所在组框右缘，所以同批把五枚文案改成 5 字、间距由 116px 收到 105px、宽度收到 100px。**5 字是新上限**：工具页 QSS 字体 13px，`centralwidget` 的 `QCheckBox::indicator{width:14px;border:1px}` cascading 下来指示器实占 16px，100px 复选框的文字区剩 84px，5 字 65px 留 19px 余量；6 字要 78px 只剩 6px 余量、加到 7 字要 91px 直接裁掉末字。同理 `label_41`「刮削排除目录：」7 个全角字符需 91px，宽度必须 ≥94（与 `label_3`/`label_10` 同 x=46、同宽 94），90px 会裁掉全角冒号、看着像没跟其它路径标签左对齐。回归见 `tests/test_tool_page_text_width.py`（真实字体度量 + `.ui` 设计几何，不写死字数）与 `tests/test_format_number_option.py`（文案、位置、组框不重叠）。「本地资源库和演员名都可以填写多个，以中英文逗号分开」提示语在复选框**下一行**，x=50 / 宽 591，与「移动…Movie_moved」提示 `label_8` 完全同几何——左缘上下对齐是用户明确要求，宽度也必须一致：`CustomScrollArea` 按右缘比例分类跟随，宽度不同会让两条提示一条右缘锚定、一条保持原位，页面拉宽后对齐就散了。改这两组高度要同步下移组内按钮与后续 `groupBox_19` / `groupBox_scrape_cache` 及内容总高，组间距保持 20px。
- 站点域名优先级与删站属产品取舍，查证给方案不擅动；删站影响面 = 注册表 + Website 枚举 + 默认 proxy 列表 + `migrations.py` 清洗 + UI 列表。
- **默认代理站覆盖全部数据源站点（默认直连站除外），`use_proxy` / `proxy_route_all` 出厂默认开启**（2026-11-29 用户定规，2026-12-01 补例外）：`Config.proxy_sites` 默认名单必须包含全部注册爬虫站点（站点值或域名任一形态，`tests/test_default_proxy_sites.py` 逐站校验 `known_hosts()` 全部命中），新增数据源站点必须同步默认名单，否则该测试先红；`use_proxy` 与 `proxy_route_all` 默认 True，设置页两枚复选框默认勾选，别再以「官网默认直连」为由把站点移出名单。**例外（2026-12-01 用户定规）**：Airav、FC2CMADB、JavDay、JavDB、JavDB_JSON、JavLibrary、LibreDMM、Lulubar、Madouqu、TheJavDB、ThepornDB 这批站改**默认直连**——不进代理名单，改由出厂 `direct_sites` 直连白名单覆盖（白名单优先级高于 `proxy_route_all` 的 `*` 通配，开着「全部走代理」也直连）；JavLibrary 用站点值 `javlibrary` 入白名单，动态镜像经 `_web_dic_domains_by_value` 跟随。新增站若也要默认直连，照此加进 `direct_sites` 默认值而不是加进代理名单。存量配置只在 `proxy_sites` 仍恰好等于旧出厂名单（37 条 / 83 条两代）时由迁移整体升级，`direct_sites` 仍为空（旧出厂默认）时补成新默认，用户改过的一个字不动。
- **站点默认地址一律不带 `www.`，唯一例外 Official·MGStage**（2026-10-24 定规）：`base_url_()` 默认值、AIO `fallback_domain`、`DEFAULT_SITE_URLS` 都不加，自定义网址也不再自动补 www。改默认地址一并核对 `docs/Scraper.md` 两张表。
- **失效域名直接删，不留兜底**（2026-10-24）：删到只剩一个地址的站点（7mmtv / IQQTV / freejavbt）连镜像轮换一起删。
- **AIO 三站固定直连地址，不再解析 tellme.pw**（2026-11-30 用户定规）：avmoo/avsox/avheat 入口一律用内置直连地址（avmoo.shop / avsox.click / avheat.shop，用户自定义网址优先），`fallback_domain` 即唯一来源；刮削、查看JSON、演员取号、站点检测都不得再请求 tellme.pw 导航页——该页 TLS 直连常被断开，重试与 bypass 兜底纯属白耗时间。域名真变了直接改爬虫的 `fallback_domain`。
- **改站点默认地址必须同步查看JSON、浏览器按钮等所有入口，并在迁移表清旧域名残留**（2026-12-04 用户定规）：查看JSON（`json_view.json_view_target`）、「浏览器」按钮（`json_browser_url`）、站点下拉网址列（`init._resolve_site_url`）的地址全部派生自爬虫 `base_url_()`（自定义网址优先），代码里没有第二份硬编码——改 `fallback_domain` 后这些入口代码层自动跟随。但存量配置 `site_configs[*].custom_url` 里指向旧默认域名的残留（旧版保存设置时可能把当时显示的默认地址写进了 custom_url）会以「自定义优先」压住新默认，导致查看JSON、浏览器按钮继续打开失效旧站。所以站点默认地址一变，必须在 `migrations._LEGACY_SITE_DEFAULT_HOSTS` 补「站点值 → 旧域名」一条，迁移自动清空该站指向旧域名的 custom_url 回到新默认（AVSOX 已按此清 avsox.click 残留），并同步 `proxy_sites` 出厂名单（存一代旧名单快照）、`tests/test_site_default_urls.py` 等默认地址断言与 `docs/Scraper.md` 站点表。别只改 `fallback_domain` 就收工。
- **AIO 三站参与演员工具的元数据补齐**（2026-11-29 用户定规）：AVMOO / AVSOX / AVHeat 必须参与「查询演员番号」「检查缺失番号」的发行日 / 时长 / 演员补齐——来源行按详情地址 movieId 直取 `getMovie`（缺 movieId 先 search 精确匹配番号），并作为最终类型分组的跨站候选；`ACTOR_METADATA_EXCLUDED_SITE_VALUES` 只保留 JavLibrary（CF 拦截、镜像全挂），别再让这三站进入排除名单。AIO 列表行自带 `releaseDate` / `length` / `posterLarge|posterSmall`，取号合并时一并写入，四字段齐全的行不再打详情；详情演员名按 `starName_ja → en → cn → tw → starName` 取首个非占位值，别用列表行的点分 `starId` 查演员。
- **补齐元数据只取发行日/时长/演员，禁止顺带探测图片与解析预告片**（2026-11-29 用户严规）：演员工具与跨站补齐一律 `CrawlerInput.metadata_only=True`，各爬虫必须用 `ctx.metadata_only` 短路一切非元数据工作——DMM 网页版跳过 `_sanitize_candidate_images` / `_finalize_result_images` / `_fetch_mono_trailer`，DMM JSON 跳过 GraphQL 简介与预告片（`_fetch_digital_extras` / `_fetch_trailer`），LibreDMM 跳过 AWS `?w=120&h=90` 封面/海报探测，相关「检测链接」「✅GET」「预告片」日志也不得出现。一个小补齐功能的耗时与日志量就是靠这条纪律兜住的，别以「顺手升级封面」为由加回去；新增爬虫也要接这个开关。第二轮已审查全部 70 个站点的爬虫源码：预告片网络请求只存在于 jav321 / freejavbt / mgstage / javdb 四站（已全部改为 `ctx.metadata_only` 时返回空串、整段接口不请求），画廊 JSON 只为 extrafanart 的 onepondo / pacopacomama / tenmusume 与无码官网基类（`sites_official_uncensored/base.py::_crawl_json_site`）已加同样短路；其余站点要么走统一开关的 `upgrade_dmm_cover`，要么只在下载/后处理阶段取图，不留补齐路径。TheJavDB_JSON 的「整批升级 AWS」行来自未重编的旧 exe，元数据模式在该版已由 DmmCrawler.post_process 门控拦截，`tests/crawlers/test_metadata_only_gates.py` 钉死五个回归。第三轮加了全局兜底：`BaseCrawler.run` 注入 ContextVar `metadata_only_scope`（`mdcx/web_async.py`），作用域内 `check_url` 非 `real_url` 调用与 `get_imgsize` 一律静默返回——不替代各爬虫的定点短路，只保证任何漏网/新增路径也不可能探测图片或打印「检测链接」日志；`real_url=True` 是 mywife 导航重定向，必须保持可用。回归 `tests/test_metadata_only_scope.py`（必须放 `tests/` 根目录：`tests/crawlers/conftest.py` 的 autouse fixture 会把 `check_url` 整体换成离线桩，放子目录等于没测）。
- **预告片的探测与下载以「下载预告片」勾选为唯一前提（2026-12-02 用户严规）**：软件设置-下载-下载里没勾「预告片」时，任何情况下都不探测也不下载预告片——DMM 画质探测（`get_dmm_trailer`）、下载前链接有效性检测（`check_url(length=True)`）、m3u8 变体抢救、预告片本体下载全部不发生，一个预告片网络请求都不许发；本地已有预告片只按「保留目标文件」策略留用或清理。**主题视频不再例外**：`backdrops/theme_video.mp4` 只是预告片的本地复制品，未勾「下载预告片」时没有预告片可复制，也不再把预告片当中间源临时下载（勾了「使用预告片作为主题视频」同样不触发预告片下载），只有本地已存在预告片时才复制生成主题视频。回归见 `tests/test_base_web.py::test_trailer_download_skipped_entirely_without_download_option`。
- **日志页始终不自动滚到底**（2026-11-29 用户定规）：打开日志页、日志追加、展开失败列表都不得改变用户当前阅读位置——`_append_log_preserve_scroll` 负责追加时保滚动值与光标，`_on_stacked_page_changed` 只同步外置滚动条范围、不做任何 jump，`show_hide_failed_list(True)` 不得 `setValue(maximum())`，失败列表追加同样走保位置通道。用户要能复制文字、查看历史详情；任何 `moveCursor(End)` / 滚到底的「贴心」行为都不许加回来。
- 「当前网站」下拉网址列显示一律去 www（`init._display_site_url`，只改显示）；新增配置 `last_custom_website`，交互中只置脏标记、`exit_app` 时落盘（别在交互里 `manager.save()`）。
- 带语言段的入口地址不能直接当前缀拼：`base/web.py::site_root()` 先收敛成 `scheme://host`；missav 默认地址为 `https://missav.live/cn`（2026-11-09 用户指定去掉每片轮换的 dm 段，请求时站点 302 到当片 `/dmXX/cn/` canonical；旧 `/dm79/cn` 硬编码已废弃），不带语言段会被 302 到英文页。
- JavDB 两源：javdb（网页/镜像站轮询，与旧 JavDB_API 同实现）/ javdb_app（App API，免 CF 最稳）；thejavdb 与 javdb 无关。App 签名见 `docs/Javdb_App_Signature.md`，排障锚点 = 三主机同时 4xx 或 InvalidSignature；搜索 limit ≤ 50，分页须 `movie_sort_by=release`。
- **TheJavDB_JSON 与 JavDB / JavDB_JSON 完全解耦，TheJavDB_JSON 已退出演员工具**（2026-12-06 用户定规）：TheJavDB_JSON 站点地址 **`https://thejavdb.net/`**（API 走它的免 CF 子域 `api.thejavdb.net`），JavDB / JavDB_JSON 的地址是 **`https://javdb582.com/`**——三站是完全不同的网站、完全不同的刮削器、演员取号也完全不同，**代码不得混在一起、不得相互引用，彼此相互独立、互不影响**。旧演员取号实现「借 JavDB 演员页取番号清单 + 逐番号打 api.thejavdb.net 补详情」已拆除（删除 `fetch_thejavdb_json.py`，registry/common 撤登记）——thejavdb.net 网页全站 SPA+CF 挑战抓不了、免 CF 接口只有单番号详情 `/v1/movies/{番号}`（演员/搜索端点全被 CF 挑战/1020 拦，`/openapi.json`、`/v2/*` 均 404，官方 thejavdb-api 仓库已下架），没有独立取号通道也不许借路；演员工具里它按「清单内无 fetcher」skipped 日志点名。**番号刮削通道不受影响**（`TheJavdbApiCrawler` 走免 CF 单番号详情，本就不引用 JavDB）。守卫 `test_thejavdb_json_fully_decoupled_from_actor_tool`（不在 `_SITE_FETCHERS` / `_SELF_MANAGED_BUDGET_SITES`，再接回直接红）与 `test_json_sites_registered_for_missing_check`（THEJAVDB_JSON 是未注册 JSON 站的唯一例外）。**分页取号站点必须入自管预算清单 `_SELF_MANAGED_BUDGET_SITES`**（每页续 120s 的站点被外层固定 120s `wait_for` 套着等于预算白续），补员同步 `test_all_paged_sites_are_self_managed` 期望清单；**「取号后逐番号补详情」的站点详情阶段也要分批续预算**（每批开头 `_renew_page_budget()`，总时长随番号数伸缩），别再一次性 gather 全部详情请求——会把取号续下的预算耗尽、剩余请求 0.001s 超时集体失败再触发整站重试。
- javdb 图源无水印体系：`tp.spfcas.com` 是 App 专用（单字节 XOR），`c0.jdbstatic.com` 带水印；解密集中在 `base/web.py`。加密流尺寸探测 (0,0) 属预期。
- **ThePornDB 口径（2026-10-30 / 11-09 定规，原三条合并）**：接口基址 `api.theporndb.net`，主域 `/api` 仅在连接层失败或 Cloudflare 挑战页时由 `with_fallback_base()` 兜底一次（真 403 / 404 不重试）。401 = Token 不存在/失效；403 = Token 有效但无该接口权限，绝不能提示「检查网络或代理」，哈希直查 403 退到标题搜索；判定与文案只在 `mdcx/utils/theporndb_token.py`。「站点检测」行打 ALDN-494 的 JSON 详情 `https://api.theporndb.net/jav/568c12b8-756f-4d01-bb6c-cdc9d7382451`，`probe_url` 走 appoint_url 真实刮削并带 Bearer Token，番号/uuid 单一来源 `ThepornDB_JSONCrawler.probe_number` / `probe_uuid`。
- **18+年龄门一律选成人入口**（2026-11-07用户定规，MGStage误报根因）：凡遇「18岁以上/はい（アダルトへ）/すすむ/確認」一律点成人入口，绝不进「いいえ/MGSシアター/未成年/否」分支。实现只在`mdcx/crawlers/base/age_gate.py`（判定`is_age_gate_page`+提取`extract_adult_entry_url`+点选`follow_adult_entry`+五站成人Cookie常量），各站只调模块不得自写一套（MGStage旧私有判定已改为别名，Hbox/DMM/GetchuDL/JavBus的Cookie同源，Getchu主站「すすむ」同口径，JavBus的POST确认+验证码层保留站内实现）。
- **刮削探测必须复用真实抓取路径**（2026-11-07与上条同因）：`_probe_crawler_capability`对带`_fetch_search`的爬虫一律经`asyncio.wait_for(crawler._fetch_search)`探测（含各站年龄门兜底），不得另起raw`client.request`绕过；无`_fetch_search`的最小替身才回退raw路径。仍过不去的年龄确认页（年龄确认页/年龄认证/年龄验证/adcCookie/AgeVerification，含JavBus验证码层）是确定性结论，首轮即定论，不走45s/60s递进。
- **刮削探测全站直达详情页、搜索优先直连为例外**（2026-11-09 用户定规）：所有站点的网络检测探测必须落到详情页真实刮削。默认走 `_generate_search_url` → `_fetch_search` → `_parse_search_page` 番号搜索链路，且搜索必须能解析出详情链才算 OK（否则回退整站 `_run`）；只有搜索落不到详情页的站才允许在 `network_check._build_site_specs` 写死 `probe_url` 直达详情（例外须同步进 `site_fields.DIRECT_PROBE_SITES`，`test_probe_mode_matches_network_check_probe_urls` 钉死两集合相等；刮削字段表“方式”列直连填“直连”、搜索填“搜索”）。当前 22 个直连例外均为用户实测“搜索不可用”、逐站指定详情地址（Hbox 无番号搜索；Jav321 搜索是 POST 表单 URL 表述不了；Madou.club `?s=` LIKE 搜不到 MD332；FC2 无搜索实现；AVEntertainments 搜索页撞 verifybot 墙；AVheat POST JSON + Cookie 预热 + 固定直连地址；R18.dev 网页版无搜索页；TheJavDB 网页版 SPA + CF 无真搜索；JavLibrary 搜索页常年被 CF 墙挡；IQQTV uuid 不透明；7mmtv 含站内 ID 100674；Airav_JSON hid 不透明；AVBase 名寄せ ID 含 maker 前缀；DMM 详情 host 为 video.dmm.co.jp；JavDB /v/5nnDEY 不透明 ID（探针号 DASS-481）；JavDay /videos/ADN384/；Getchu 探针号 AIV-10、详情 /item/1300711/；LibreDMM /movies/IPX-535；Lulubar id 不透明；FreeJavBT /zh/IPX-826；Madouqu /video/mdx0216/；JavFree /452656/abf-398；ThepornDB_JSON（用户 2026-11-09 指定：探测号 ALDN-494 直达 JSON 详情 /jav/568c12b8-…，uuid 不透明无法拼接），不要改回搜索。
- **AVMOO/AVSOX/1Pondo 的连通性与刮削探测同打详情页**（2026-12-01 用户定规）：AVMOO_JSON 打 `https://avmoo.shop/cn/movies/kproord`、AVSOX_JSON 打 `https://avsox.click/cn/movie/kxzyjaw`（注意 AVSOX 是单数 `/movie`）、Official·1Pondo_JSON 打 `https://www.1pondo.tv/movies/050623_001/`——检测地址与「链接地址」列同址，三站都在 `DIRECT_PROBE_SITES` 里（导出表“方式”列显示“直连”）。探测走 `probe_url`（`appoint_url` 分支）：由详情页路由反解 movieId 直取详情，不再走 POST 番号搜索（该口在部分网络下握手即被重置，curl 35）。**别把连通性地址改回 JSON 接口地址**。**但注意：详情页只是「入口」，爬虫实际请求的 URL 是它自己拼的**（1Pondo 爬虫打 JSON 接口、AVMOO/AVSOX 爬虫打 AIO 接口），改地址前必须先确认爬虫拼出来的最终地址。
- **AIO 三站的接口请求不得硬编码直连**（2026-12-01 用户定规）：`crawlers/aio_api.aio_post_json` / `aio_post_json_sync` 的 `use_proxy` 默认 **True**，`_AioApiCrawler._api_search` / `_api_get_movie` 显式传 `use_proxy=True`。`AsyncWebClient.request` 里 `use_proxy` 是硬开关（False 时连按名单判定都跳过，直接 `request_proxy=None`），此前默认 False 让 AVMOO/AVSOX/AVHeat 的接口 POST 永远直连 → `curl: (35) Connection was reset` → 探测报「获取详情失败」、真实刮削也失败。**代理路由一律交给全局 `proxy_sites` / `direct_sites` 判定**（`use_proxy=True` 是「允许走代理」，直连白名单仍优先），别在任何爬虫里写死 `use_proxy=False`（唯一例外是 Missav 的 Recombee，有意为之）。
- **探测爬虫的 base 必须剥掉带斜杠的探测路径**（2026-12-01 用户定规）：探测爬虫的 base = 检测地址去掉 `SPECIAL_CHECK_PATHS` 里那段站点专属路径，用 `network_check._probe_crawler_base(spec)` 统一处理，比对前两边都 `rstrip("/")`。`SPECIAL_CHECK_PATHS` 里既有 `/cn/movies/kproord` 也有 `/movies/050623_001/`、`/item/1300711/` 这类带尾斜杠的路径，而 base 已 `rstrip("/")`，直接 `endswith` 会漏判 → 详情路径留在 base 里 → 爬虫拼出 `/movies/050623_001/dyn/...` 而 404 → 检测页误报「探测番号未收录」。新增探测路径时别手写 `endswith`。
- **网络检测的账号/API 组含 TheMovieDB_JSON**（2026-12-01 用户定规，取代 10-31 的 TMDB API-Key 检测项）：检测项打作品详情页 `https://www.themoviedb.org/movie/1084244-toy-story-5`，连通性检测与刮削探测同址；200 且详情页内嵌 ld+json 作品对象 = 「连接正常，刮削正常」，200 但取不到 = 警告。CF 挑战页先认（挑战常回 200，否则会被误判成「连接正常但没作品数据」）。检测不依赖 TMDB API Key，没填 Key 时仍在结论里提示「演员 TMDB ID 匹配与封面补全不可用」。Key 校验的职责只在演员 TMDB ID 匹配链路（`core/tmdb_actor.py`）。共用逻辑一律放 `mdcx/core/themoviedb.py`（检测项名/详情页地址/请求头/配置取 Key/ld+json 提取），别在别处另写一份。TMDB v3 的 Key 只能走 query 参数，**任何展示/报告里的 `api_key=` 必须脱敏成 `***`**（`_clean_error`、`json_view._mask_api_key` 统一处理），别把 Key 抄进 xlsx、日志或弹窗标题。
- **TheMovieDB_JSON 是网络检测下拉里的独立一项**（2026-12-01 用户定规）：TheMovieDB_JSON 不是刮削站点、没有 `Website` 枚举值，但在检测网络页左侧站点筛选框里按显示名 A-Z 单列一行（UserRole 存 `TheMovieDB_JSON`），行文本为「TheMovieDB_JSON 聚合：电影/电视」（右侧短词由 `init._site_combo_caption` 按 `core.themoviedb.SITE_VALUE` 单独放行给出，别指望类型名单能算出它——TMDB 没有 Website 枚举值），勾它即可定向检测只跑它。工具页「查询演员番号」下拉**不列**它（那里按演员取号）。凡是「按站点归属」过滤检测项的地方（定向检测筛选、检测结果缓存徽标），它一律走检测项名 `TheMovieDB_JSON` 这个键（`network_check.site_check_cache_key`），别再按 `spec.site` 过滤——否则勾了会被跳过、徽标永远空白。
- **TheMovieDB_JSON 的「查看JSON」/「浏览器」按钮**（2026-12-01 用户定规）：它不是 JSON 刮削器，**不进 `Official·JSON` 组**（那组=全部已注册的 `*_JSON` 爬虫，混入非爬虫会破坏组内「不多余项」断言），但行上照样给双按钮：`row_has_json_view` / `row_has_json_button` 对 `TheMovieDB_JSON` 单独放行。取数两段式：配置里有 API 地址+Key 就取 `/3/movie/1084244`（Key 来自软件设置 → 网络 → API Token 的「TMDB API URL」「TMDB API KEY」两项），API 走不通（代理 TLS 中断等）自动退回详情页 ld+json 作品对象并把展示地址改成详情页；没填 Key 则直接取详情页。「浏览器」按钮开作品详情页 `https://www.themoviedb.org/movie/1084244-toy-story-5`。
- **LibreDMM 网页版刮削器已恢复，别再删**（2026-12-01 用户定规）：`mdcx/crawlers/libredmm.py` 恢复注册，注册站点数回到 72。口径与删除前完全一致：网页版 `hidden_in_ui() -> True`，只作 `LibreDMM_JSON` 的兜底（`WEB_TO_JSON_SITE` = LIBREDMM→LIBREDMM_JSON，`JSON_TO_WEB_SITE` 由它派生，别再把 LibreDMM 从反向映射里过滤掉，否则 JSON 版失败时无网页版可退）；`site_prority` 默认仍是 `LibreDMM_JSON`，真实刮削仍以 JSON 通道为主。**连通性检测与刮削探测同打作品详情页 `https://www.libredmm.com/movies/IPX-535`**（`SPECIAL_CHECK_PATHS[LibreDMM] = "/movies/IPX-535"`，`probe_url` 同址），JSON 版仍打原生接口 `/api/v1/movies/SNOS-038`。网络检测页「LibreDMM」行右侧的「保存HTML」+「浏览器」双按钮必须保留且可用，取数地址即上述详情页（`site_fields.number_link` 直拼 `/movies/{番号}`）。

- **LibreDMM 网页版是有码番号组的兜底刮削源**（2026-12-01 用户定规）：`TYPE_DEFAULT_SITES[YOUMA]` 的兜底组里有 `LibreDMM`（排在 `JavLibrary` 与 `Lulubar` 之间），别再把它删掉。改动要三处同源同步：出厂默认 `models.TYPE_DEFAULT_SITES[YOUMA]`、模板 `resources/config/default_config.json` 的 `website_youma` 与 `type_field_configs.youma` 各字段优先级、界面用法说明（`views/MDCx.py` / `MDCx.ui`）。**只改启用名单不够**——运行时按字段取站是 `f_sites = [s for s in type_field_config.site_prority if s in type_site_set]`，该组各字段优先级列表里也必须带上 `LibreDMM`（挨着 `LibreDMM_JSON`）才会真的被请求。存量配置由 `migrations._migrate_libredmm_youma_fallback` 补齐：**只在名单里仍用着 `LibreDMM_JSON` 时才补**（用户把 JSON 版整个删掉=不要这一家，别硬塞回去）。

- **JSON 通道「浏览器」按钮只打开 http:// 或 https:// 地址**（2026-11-13 用户定规）：对 FC2_JSON / AVBase_JSON / 7mmtv_JSON 等站点，浏览器按钮直接打开目标网页/接口地址（`http(s)://...`），不落临时文件；「查看JSON」仍展示合并后的完整字段。实现统一在 `json_view.request_json_browser` 的站点分支里，新增 JSON 站点默认也走临时文件，除非明确加入该分支。分支里的站点名必须写 `Website` 枚举的 **value**（`Hbox_JSON`，不是枚举名 `HBOX_JSON`）：写错大小写不报错，只会静默退回临时文件（2026-11-13 修 Hbox_JSON 时踩到）。分支成员清单在 `json_view._JSON_BROWSER_DIRECT_SITES`（2026-11-13 起 21 站）。**临时文件只留给浏览器打不开原始数据的两类**：ThepornDB_JSON（接口只认 Authorization 头，URL 带 token 一律 401）与 AVMOO/AVSOX/AVHeat_JSON（只收 POST，浏览器只会发 GET）；Missav_JSON 开详情页。**临时文件会被浏览器会话恢复**——下次浏览器启动自动又打开那个 `file:///…/mdcx-xxx-xxxx.json` 标签页，看着像软件无缘无故弹窗，所以新增 JSON 站点一律直开 http(s)，别再落临时文件。

- **JSON 刮削器字段必须与对应网页版对齐**（2026-11-13 用户定规）：JSON 通道的刮削结果与「查看JSON」展示都必须包含网页版刮削器已有或可获取的全部字段；凡网页版能取到、而 JSON 通道未返回的字段，必须修改代码从详情页 DOM 或网页版同款解析逻辑获取并补充到 JSON（FC2 的演员/标签/发行/时长/publisher/extrafanart，7mmtv 的 runtime/release 等），新增 JSON 通道时先对比网页版与 JSON 版字段矩阵，把缺失字段在刮削与查看 JSON 两条链路一并补全，避免“网站 JSON 没返回”就缺字段。浏览器按钮仍只打开 http(s) 地址（见上条）。

### 无码官网爬虫硬约束与约定（2026-11-14 从 Trae project_memory 合并）

- Heyzo 相关爬虫必须使用 **HEYZO-3669** 作为官方站点探测番号，使用 **HEYZO-3980** 作为 Heyzo_JSON 探测番号，对应网页地址分别为 `https://www.heyzo.com/movie/3669` 和 `https://www.heyzo.com/movie/3980`
- Heyzo 爬虫采用 **API 优先、HTML SPA DOM 回退** 的策略获取元数据，优先调用 `https://www.heyzo.com/api/v1/movie/{movie_seq}` 端点获取结构化数据
- Heyzo 时长转换规则：将 HH:MM:SS 格式的时长转换为整数分钟，**秒数 ≥ 30 则进 1 分钟**，最低保底为 1 分钟，优先使用 `download.whole` 数组的 `duration` 字段，`movie_files` 数组的 ISO 格式时长作为回退
- 直接解析 heyzo SPA 页面 DOM 无法获取 runtime 字段，该字段仅在前端播放器渲染后才会显示，无法从页面源码中提取
- 所有 JSON 版刮削器与对应的网页版刮削器必须**完全解耦**：JSON 版不得依赖对应网页版的 DOM 辅助函数，网页版也不得依赖对应 JSON 版的工具函数，所有跨配对依赖的逻辑必须在各自文件内另行实现，保持字段口径完全一致
- **7 对官网网页版 = 界面隐藏的 JSON 兜底（2026-11-14 用户严规，勿再改回可见）**：解耦只管「字段获取互不 import」，不代表网页版可以删。七个网页刮削器（10Musume / 1Pondo / Caribbeancom / HEYZO / MyWife / Pacopacomama / Prestige）一律 `hidden_in_ui() -> True`（5 个无码官网统一写在 `sites_official_uncensored/base.py::_OfficialUncensoredCrawler`，MyWife / Prestige 各自覆写），核心刮削、探测番号、封面/海报/剧照下载能力**全部保留**；配对写进 `AIO_JSON_WEB_FALLBACK`（`AIO_WEB_FALLBACK_SITES` / `AIO_WEB_TO_JSON_SITE` 自动派生）。口径统一为「JSON 优先、网页版仅在失败或字段不全时兜底」：单站路径走 `_call_specific_crawler` 的 `JSON_TO_WEB_SITE` 回退 + `_supplement_missing_fields`（含图片字段）；多站/速度优先路径把名单里残留的网页版归一为 JSON 版，再由 `_with_aio_fallback` / `AIO_JSON_WEB_FALLBACK` 追加网页版到末尾。**导出刮削字段表必须用 `include_hidden=True` 全量列出七行**；网络检测用默认视图 + `AIO_WEB_FALLBACK_SITES` 双重拦截跳过七网页版（JSON 版照常检测）；设置页官网行 `load_config` 把隐藏网页版显示成 JSON 版、`save_config` 与 `site_priority_dialog._open_site_editor` 过滤隐藏网页版；「检查演员缺失番号」`build_sources` 曾给两条路径都追加官网链，**2026-11-17 起撤销（用户定规：清单即边界）**：只有 `actor_type == "官方网站"` 才补五家官网 JSON 版，自动判断与其它指定类型一站不加，免得清单外网站被请求并把 404/403 刷进日志；写缺失表前的元数据补齐同样只打本行来源站详情页，不再按番号跨站猜 LibreDMM。「单文件刮削」靠 `deal_url` + `_prefer_json_site` 升级到 JSON。回归测试见 `tests/test_actor_sources_filter.py`。

### JSON/网页 刮削器配对解耦总原则（2026-11-14 用户严规，适用于全仓所有配对）

每一对 `XXX` 网页刮削器 ↔ `XXX_JSON` 刮削器必须满足：

1. **独立搜索番号**：各自实现自己的搜索逻辑，不走对方的搜索函数或复用对方的搜索入口 URL
2. **独立获取字段**：每个爬虫文件内持有自己完整的解析逻辑——DOM 取值函数、API 端点拼接、时长归一、日期归一、演员名分割、URL 拼接等全部在本文件或通用 base 模块内声明，**绝不** `from .xxx_web import` / `from .xxx_json import` / `from .sites_official_uncensored.base import` 对方通道的取值辅助函数
3. **独立下载图片**：封面 / poster / extrafanart 的 URL 拼接规则在各自文件内独立维护，图片下载走通用 web_sync 即可，但 URL 生成逻辑不复用对方实现
4. **字段口径对齐**：JSON 版刮削结果的 **每个字段** 必须 ≥ 网页版能拿到的字段集合；反之亦然。网页版能从 DOM/API 抠到的字段，JSON 版必须能从自己的数据源（JSON API、DOM、固定规则）独立拿到；JSON 版能拿到的字段（如 HEYZO API 的正片时长），网页版也必须能从自己的数据源独立拿到（SPA DOM 回退）
5. **查看JSON 按钮对齐**：每个 JSON 爬虫的 `build_view_payload` 函数（供「查看JSON」按钮展示）必须复刻爬虫同款取数路径——API 优先就走 API，API + DOM 合并就两个都调，DOM-only 就只走 DOM——展示的字段集合与爬虫刮削结果 **完全一致**，不得只展示 API 原始 JSON 而漏了爬虫额外补充的字段
6. **互不影响**：一方改动（如改某个站点的 DOM 选择器、加新字段、换 API 端点）**绝不**影响另一方的运行结果；修改必须在各自文件内独立落地、分别测试

**已验证彻底解耦的配对（import 零交叉）**：

| 配对 | 状态 |
|------|------|
| Caribbeancom ↔ Caribbeancom_JSON | ✅ 完全解耦，JSON 版自实现全部 DOM movie-spec 取值 |
| HEYZO ↔ HEYZO_JSON | ✅ 完全解耦，JSON 版自实现 API 优先 + SPA DOM 回退 |
| 1Pondo ↔ 1Pondo_JSON | ✅ 完全解耦，JSON 版自实现 gallery 补充 extrafanart |
| Pacopacomama ↔ Pacopacomama_JSON | ✅ 完全解耦 |
| 10Musume ↔ 10Musume_JSON | ✅ 完全解耦 |
| MyWife ↔ MyWife_JSON | ✅ 完全解耦 |
| Prestige ↔ Prestige_JSON | ✅ 完全解耦 |
| TheJavDB ↔ TheJavDB_JSON | ✅ 完全解耦 |
| FC2 ↔ FC2_JSON | ✅ 完全解耦，JSON 版自实现 FC2 API + article widget 合并 |
| LibreDMM ↔ LibreDMM_JSON | ✅ 完全解耦，JSON 版自实现 LibreDMM API + DOM 字段合并 |
| Missav ↔ Missav_JSON | ✅ 完全解耦 |
| JavFree ↔ JavFree_JSON | ✅ 完全解耦 |
| Madouqu ↔ Madouqu_JSON | ✅ 完全解耦 |

**通用工具函数例外**：`iso8601_minutes`（时长归一）、`normalize_release`（日期归一）、`split_names`（演员分割）这类纯工具函数可以跨文件调用——只要调用的是**独立声明在某一方文件顶部、与该方网站无耦合**的函数。例如 `heyzo_json.iso8601_minutes` 是独立的 ISO-8601 → 分钟工具，`caribbeancom_json` 调它不构成配对耦合。

- **演员原名/别名/艺名/曾用名只从 JavDB 取，不准读 `actor_database.xlsx`**（2026-11-20 用户定规）：该库数据可能有错，`core/actor_name_map.py` 及取号链路里所有读它做名字映射的逻辑（含 `resolve_actor_names` 自动扩展、官网 JavDB 自动兜底）已整体删除。任何功能需要这批名字一律走独立模块 `core/actor_original_names.fetch_actor_original_names()`（JavDB_JSON 优先、失败回退网页版 JavDB），未勾选「获取演员名」时各站只用用户手动输入的名字，不自动扩展繁简/日文写法。xlsx 仍用于演员库维护、补全中文名、同步别名等**写入**场景，两者不要混。**勾选「获取演员名」后是「每站对每个名字各跑一遍再归总」，不是「按名字顺序试、命中即停」**（2026-11-22 用户定规）：各 fetcher 天生命中即返回，只抬 `_MIN_NAME_VARIANTS` 上限只解决名字被截断、解决不了只用第一个命中的名字，曾用名下的作品会整批漏掉。落点在唯一的站点执行器 `actor_sources._run_source`（ContextVar `_ALL_NAME_VARIANTS`，由 `collect_numbers(all_name_variants=...)` 设置、`finally` 复位），70 站与以后新增的刮削器自动接入，不要逐个 fetcher 改。三个配套细节：每个名字独享一份 `source.timeout` 预算（某名超时只跳过该名），且每个名字空结果后单独重试一次；JavDB 网页演员页的 `section-meta` 作品数（`325 部影片` / `76 movie(s)` / `76 videos`）只作统计，不能进入别名清单；官网 fetcher 读 `_OFFICIAL_NAMES` 而不是入参，每轮必须收窄成 `(name,)`，否则每轮重搜全部名字。归总走 `_accumulate_hits`，**只按原键累加、不重算键**（理由同「去重复番号」条）。


## Windows 打包与发布

- 只有「字符串动态导入」才必须显式 `--hidden-import`；`tests/test_build_hidden_imports.py` 哨兵锁定全仓动态导入 ⊆ hidden-import，CI 有 PyInstaller 冒烟。
- **一体包硬失败后，所有调用 `scripts/build.py` 的工作流必须先 `fetch_sr_tools`**（`test_sr_bundling.py` 锁顺序）；目录存在但缺 realesrgan / waifu2x 子目录同样硬失败。
- 内置资源运行时查找必须 fail-loud：查找失败给原因码 + 结论日志；释放后校验可执行文件真的落盘；清理旧目录**禁用 `shutil.rmtree(..., ignore_errors=True)`**（改用 `onexc` 收集失败项后抛错并点名）。回归在 `tests/test_super_resolution.py`。
- EXCLUDED_MODULES 中 rich/typer 只供构建/CLI；Windows 上 curl_cffi.libs 需显式 `--add-binary`。
- GitHub Actions 两坑：runner 标签会整体下线（不再用 macOS Intel）；`astral-sh/setup-uv` 无裸主版本浮动标签。
- **Release**：唯一工作流 `build-py315.yml`；推纯数字 tag `2*` 自动发正式版，或 `workflow_dispatch` 手动补发（tag 留空取 `LOCAL_VERSION`）。资产名 `MDCx-<tag>-<平台>-<arch>-<40位sha>.<exe|dmg>`，标题 `MDCx <日期版本号>`；tag 必须纯数字。**只在公开仓库 `z291173301/MDCx` 发 Release，私有仓不建**；同 tag 已有 Release 先 `gh release delete --cleanup-tag` 再重建（PAT 用 `MDCX_SYNC_TOKEN`）。Windows zip 版走 `package-trawl.yml`。
- **Release 正文只能按文件写**（2026-10-27 起用 `gh release create --notes-file`）：不得经 step output 塞进 action 的 `body`（runner 把 `with:` 变成 `INPUT_*`，Linux 单环境变量上限 128 KiB）。
- **docs 同步**：`sync-docs.yml` 在 push main 且 `docs/*.md` 变化时按本次 diff 只复制/删除改动到的文件；手动 dispatch 才全量同步。
- Actions 版本：统一 `actions/cache@v6`（v5 起 node24 runtime），最低 runner ≥ 2.327.1。

## 版本号与配置迁移

- **改代码就把 `consts.py::LOCAL_VERSION` 改成当天 `YYYYMMDD`**（2026-10-23 定规，取代 10-19 旧口径）。多个展示版本号共用同一 `LOCAL_VERSION`、同 tag 先删旧 Release 再重建、`check_version()` 取数字 tag 最大值——这三类疑问一律先问用户，别写进文档/changelog/commit message。要守的是同步点一致（`scripts/bump.py --check` + `test_version_consistency.py` + `test_version_metadata.py`）。
- 提交前把变更写进当天日期段；用 `scripts/bump.py --version`（升展示版本号有坑：`LOCAL_VERSION` 未变会误报，需手改三处）。Windows 跑 `bump.py` 需设 `PYTHONIOENCODING` 并 `stdout.reconfigure`。「已发版」判据 = 数字 tag 已推送。
- **`config_version` 永久固定为 2**（三处一致，`test_config_conversion.py` 钉死）→ **它不能再当迁移判据**：`_migrate_main_mode()` 改用结构性判据 `_SEPARATE_MODE_KEYS`。规律：版本号一旦冻结，一切依赖它的判据都要换成结构性判据。
- 已删除的符号（别照着记忆去找）：`Config.factory_defaults()`、`migrations.backfill_missing_keys()`、`NEW_LIST_ITEMS`、`ConfigManager._needs_upgrade_persist()`、`tests/test_config_auto_upgrade.py`。取「字段声明层默认值」只能遍历 `Config.model_fields`，**绝不能用 `Config().model_dump()`**（`model_post_init` 会覆盖用户自定义的 `type_field_configs`）。
- 撤销范围不明的工作区改动一律 `git revert --no-commit <sha>` 让 Git 算，复现的 diff 必须逐条核对来源。
- **功能开关类配置项不得充当「逃生通道」过滤器**：「当前配置」下拉必须列出目录下每一个 `.json`，不做有效性过滤（`load()` 出错会切到 `_failed.json`，下拉框是唯一切回通道）。
- **配置加载路径上的对象构造必须「无前置条件」**：`Computed()` 在 `ConfigManager.load()` 里同步构造、`manager` 是模块级实例化，任何外部客户端构造失败都会让软件起不来。`LLMClient.__init__` 缺凭据就不构造客户端（`self.client = None` + `close()` 空值保护）。**可选功能（LLM / Emby / 同步）的凭据永远不能是启动前置条件。**
- 用户在安装目录自维护的 `actor.json` / `default.json` / `studios.json` / `theporndb.json` 是不同命名方式的独立配置，不是出厂数据；看到同名 json 先看有没有 `config_version` / `main_mode`。`list_configs()` 无差别列 `.json` / `.ini` 是既有设计。
- 手工改用户真配置按字节级单行替换（无 BOM、纯 CRLF），改完回验：JSON 可解析、行为字段未变、键集合一致、差异行只有目标行、CRLF 计数不变。

## 视频模式与伴生文件

- **视频模式固定「搬视频 + 删伴生文件」**（`Switch.SORT_DEL` / `SORT_MOVE` 已删，老配置由 `_migrate_sort_mode_switches` 清理）：`move_movie` → `organize.delete_companion_files`（按归属索引删）→ 删空目录；索引不可用时回退固定路径清理。软链接/硬链接模式不删。
- 正常 / 分离 / 更新模式的伴生文件搬移走 `deal_old_files(index=...)`（返回三元组 `(ok, pic_catched, single_catched)`，`ok=False` 表示已回滚、本次放弃处理）；后半段字幕/种子/bif/json 复用 `organize_companion_files`，`move_sub` / `move_torrent` / `move_bif` / `move_other_file` 只服务读取模式等残留分支，别再往搬文件分支里加。
- **索引必须在任何文件被搬走之前建好**（`_prepare_organize_index` 覆盖整理/补全/视频/正常/分离/更新）；正常/分离/更新为此多付一次全库扫描，别改成按目录懒建（同目录并发时会误判归属）。
- 系统目录不进索引（`@eaDir` / `#recycle` / `.@__thumb` / `$RECYCLE.BIN` / `Thumbs.db` / `.DS_Store` 等），由 `file_association._is_system_entry` 排除。
- **番号 ↔ 伴生文件关联只在 `core/file_association.py`**，`core/organize.py` 只留「移动计划 + 事务 + 回滚」；改归属规则只改前者。
- **补全模式的「先搬后补」顺序不能反**：先补再搬会把刚写好的 nfo 当旧 nfo 再搬一次。已在成功输出目录内的走 `complete_inplace_locked`。
- 补全模式选项 2026-10-23 已收敛（删两项 + 合并策略 5→3 档，旧配置自动迁移）；**仍保留的已知冲突只有「按更新模式重新整理分类」**（会把文件放到成功输出目录之外）。
- 「重新下载封面图片等文件」不存在「重下不打水印」缺陷：下载函数每写出一张新图都把 `*_marked` 复位为 False；给已存在图预标记 True 只是防二次水印，别加 `READ_DOWNLOAD_AGAIN` 条件。

## 通用纪律

- **启动外部进程的成败判据用「功能端点应不应答」，不用「我启动的 PID 是否还活着」（2026-12-03）**：浏览器这类会**自重启**的进程，PID 换掉是常态——Edge 会 compat layer 自重启（原进程退出、真正那个换了 PID，残留进程启动参数带 `--edge-skip-compat-layer-relaunch`），也会被已有实例的 profile 锁接管而**秒退（实测退出码 21）**。用 `poll() is not None` 判死会把「浏览器好好在跑」误报成「启动失败」；且端口/配置文件要等**真正起来那个进程**写，实测晚约 1 秒，原先 0.3 秒宽限必然踩空。正确口径：自己指定端口 + 探功能端点（如 `http://127.0.0.1:<port>/json/version`），**端点应答 = 活着**；PID 死了只当参考，不当判据。
- **清理外部进程树要按「实际持有者」反查，不能只按自己启动的 PID（2026-12-03）**：自重启后真正的进程是另一个 PID，只杀启动 PID 会把整棵子树（GPU/网络/存储/渲染器/crashpad）全留下，临时目录也因句柄被占而删不掉（本机实测残留 2 组无头 Edge 从 12:38 活到 12:57 + 4 个临时目录）。Windows 下用 `netstat -ano` 按端口反查持有者 PID 再 `taskkill /T /F`；且**「启动 PID 已退出」不等于「不用杀」**——那种情况下恰恰最需要按持有者杀。
- **外部进程的 stderr 不要丢进 DEVNULL（2026-12-03）**：启动失败时 stderr 是唯一线索（端口绑定失败、参数不认、杀软拦截都写在这里）。落盘到临时文件、失败时取尾部拼进报错文案、用完即删；报错同时要带**退出码**，否则用户永远只看到同一句「启动失败」，完全无从定位。
- **性能基准必须预热后再计时，并取多次中位数（2026-12-03）**：单次计时会把 numpy / PIL 等库的首次初始化算进去，得出**方向相反**的结论。本轮实测「串联去重比只 phash 慢 116%」，预热后重测实为「快 37.8%」——差的就是首次 import/初始化。分解测量时同理：仅读字节+SHA1 = 0.1ms，读字节+解码+DCT 冷启动 53.0ms、预热后 15.0ms。
- **替换第三方算法实现时，「数学等价」不等于「输出等价」（2026-12-03）**：凡下游还有**布尔比较**（阈值判断、去重判定、相等判定）的算法，必须按位对齐原实现，不能只验「随机输入下结果接近」。反例：`imagehash.phash` 的 DCT-II 换成基矩阵写法后随机图全对，但纯色等退化输入上因 ~1e-10 浮点残差翻转了「与中位数比较」的布尔结果，哈希从 `8000000000000000` 变成 `d72028d628d6d7d6`——**真实的行为变更**。修法不是「把误差压小」，而是「换同一条浮点运算路径」（本例改走 FFT，与 scipy.fftpack 一致）。验收口径：必须覆盖**退化输入**（纯色、1×1、单行、灰度、RGBA）与真实素材，逐位比对。
- **去重类判定必须以下标为准，不按路径值（2026-12-03）**：调用方可能把同一路径传进来多次（硬链接、重复收集），用 `set(duplicates)` 反推保留项会把保留的那份也误判成重复（`kept` 算成空）。所有判定走下标、记下标、返回列表保持传入顺序。已落地 `utils/exact_dedupe.py` 与 `utils/perceptual_hash.py`，回归见 `tests/test_exact_dedupe.py` / `tests/test_perceptual_hash.py` 里各自的「同一路径重复传入」用例。
- **图片去重分两层、分两个模块（2026-12-03 用户定规）**：精确层 `utils/exact_dedupe.py`（SHA1，字节完全相同才判重，零误判、只读字节流）与感知层 `utils/perceptual_hash.py`（phash 汉明距离 ≤ 阈值，认出同图不同尺寸/质量），**不合并成一个模块**。剧照去重 `core/image.py::prune_duplicate_extrafanart()` 按**先精确后感知两阶段串联**——精确层命中的必然也是感知重复，先剔掉能让感知层少算哈希（实测省 37.8%）。两层都只算「哪些是重复的」、不做删除动作，删不删由调用方决定。
- **感知去重的测试素材不能用随机噪声（2026-12-03）**：随机噪声对 JPEG 压缩极敏感——同图 q95 与 q60 的感知距离可达 4（超出阈值 2），且随 quality 参数波动（q75/q60 为 2、q70/q65/q55 为 4），「同图不同质量必然落在阈值内」不是可靠假设。测试用**有视觉结构的图像**（平滑渐变 + 色块），**阈值断言直接用构造的哈希**，不依赖 JPEG 压缩的偶然距离。
- **读不到 / 解不出的输入一律按「保留」处理，不当重复删**：拿不到指纹不等于重复，误删风险远大于漏删（去重模块里摘要为 None 一律保留，且不参与后续比较）。
- 把常量/枚举值当判据时，改那个值必须连带 grep 所有读它的地方。没有幂等保护的迁移就是定时炸弹。
- 写死数字前 grep 代码核实。高频漂移锚点：默认网站源顺序、代理域名列表、命名变量表、设置 Tab 名、字段优先级数、演员库列、指纹池、主窗口行数。README 爬虫数四处同步，Features.md 标题是独立第五处。
- 长时间任务：后台终端 + checkpoint 断点续传 + 分批落盘 + wrapper 45-50 分钟自重启；进度看落盘文件，不看终端日志（stdout 全缓冲可能 0 字节）。
- 功能移除类需求先调研证据（活跃度、共享依赖、移除成本）；用户转述与代码证据矛盾时以代码为准。
- **软件设置的每个开关都是独立功能模块（2026-12-02 用户定规）**：「设置」界面十三组（刮削目录 / 刮削模式 / 刮削网站 / 下载 / 命名 / 翻译 / 字幕 / 水印 / NFO / 演员 / Cookie / 网络 / 高级）下的每个开关，都必须能在 `mdcx/core/` 里找到对应的**独立功能模块**，供刮削模式或其它功能调用；判定逻辑只允许有一处实现，禁止在 `core/` / `base/` / `controllers/` / `tools/` 各读一次 `manager.config`。统一门面是 `mdcx/core/settings.py`（`from mdcx.core import settings`）。模块要求：① 判定函数尽量纯，需要读配置时用「缺省读 `manager.config`、可显式覆盖」的参数（便于预览未保存的设置效果与写单测）；② 旧入口保留薄封装转调（如 `core/file.py::_match_cd_index`、`core/file.py::_has_leak_suffix_marker`、`controllers/main_window/cookie_checks.py::javbus_cookie_verdict`），既不破坏既有调用点，也不破坏测试替身注入点；③ `core/` 不得反向依赖 `tools/`——需要 tools 的功能在**函数体内延迟导入**（`core/actor/complete.py` 是现成范式，`core` 层保持 Qt-free）；④ 新增 / 改动这些模块必须同步 `docs/Development.md` 3.9 节的模块表与 `tests/core/test_settings_modules.py`（「高级」分组另见 `tests/core/test_advanced_modules.py`，「刮削目录 / 刮削模式 / 刮削网站」三组另见 `tests/core/test_scrape_settings_modules.py`）。
- **归属索引拿不到时，行为必须更保守（2026-12-02）**：归属索引（`core/file_association.py`）的价值全在「只搬/删归属当前番号的文件」这一条；任何时候拿不到索引，行为都必须是**少搬、少删**，不能退回「整目录端走」这种更宽的口径（那会连累同目录里别的番号的剧照）。配套三条硬规矩：① 索引的适用条件判据是「**伴生文件的目标目录是否与源目录相同**」，不是「模式允不允许用索引」——分离模式的元数据永远落在数据目录，与视频目录不同，所以关掉「成功后移动文件」也必须有索引；② 索引建不出来时退**按目录缓存的单目录索引**（口径相同、范围限当前目录），不要退化成「固定路径清理」；③ 视频模式删除伴生文件失败时先继续删后面的，全部遍历完再以管理员权限（`utils/file.py::elevated_delete_file`）重试一次，仍失败的并入失败列表，别让残留悄悄留着而任务却记成成功。
- **七种刮削模式各自独立成模块、彼此零依赖（2026-12-02 用户定规）**：「设置-刮削模式-刮削模式」的七种模式（正常 1 / 分离 2 / 视频 3 / 更新 4 / 读取 5 / 整理 6 / 补全 7）必须各自住在 `mdcx/core/scrape_modes/modes/` 下的独立文件里（`normal` / `separate` / `video` / `update` / `read` / `organize` / `complete`），**模式模块之间不得互相 import**——改一个模式不许牵动另一个。公共底座是 `_base.py`（模式值、运行时模式覆盖、模式中文名），跨模式查询（本次是否走更新模式规则、是否走归属索引事务、扫描要不要摘掉成功输出目录）一律由 `modes/__init__.py` 汇总，模式模块不互相调用。同构接口：`is_active()`（本次运行是不是这个模式）、`is_selected()`（用户选的是不是这个模式，不受运行时覆盖影响）、`rules_active()`（是否走更新模式规则）、`uses_companion_index()`（伴生文件是否走归属索引事务）。三条硬规矩：① `config/extend.py` 的模式判定与 `eff_*` 只能是**薄封装转调**且必须**函数体内延迟导入**（core 层反过来依赖 config 层，模块级 import 会成环）；② 模式模块不得占用被占用的名字——`core/scraper.py` 里 `utils.dataclass.update` 已占 `update`，模式模块只能写 `modes.update`；③ 模式值只在 `config/extend.py` 定义一处，别的文件用 `xxx.MODE` 取，不要另抄一份（`core/scraper.py` 的 `COMPANION_INDEX_MODES` 已改为直接取各模块的 `MODE` / `NAME`）。回归见 `tests/core/test_scrape_mode_modules.py`（含「零 import」的源码级断言）。
- **模式判定从「元组成员」改成「or 链」时必须显式加括号（2026-12-02）**：Python 里 `and` 优先级高于 `or`，把 `模式 in (A, B, C) and 其它条件` 改写成 `A.is_active() or B.is_active() or C.is_active() and 其它条件` 会让语义悄悄变成「A 或 B 或 (C 且 其它条件)」——本次拆分就踩了三个（`core/file.py` 的「不创建文件夹」「保留目标文件」「覆盖目标文件」三处），由 `tests/test_file_move_policy.py` 当场抓出。改写这类条件一律写成 `(A or B or C) and 其它条件`；新增/改写后用 AST 扫一遍「or 链里混 and」与「and 链里混 or」两种形态，别靠肉眼。
- **「刮削目录 / 刮削模式 / 刮削网站」三组模块的坑（2026-12-02）**：① `config/extend.py` 的 `eff_success_file_move` / `eff_failed_file_move` / `eff_success_file_rename` / `eff_del_empty_folder` / `is_update_rules_active` 是低层唯一实现，模块按分组命名转调，**不要在模块里再实现一遍**；② `update_mode` 空串（未设置 / 老配置 / 测试桩）**不能**被当成「只更新C」——`update_rules.update_mode()` 不得用 `or "c"` 兜底，否则读取模式会走错分支；③ `thread_number` 原样返回不夹逼（`0` = 不并发），夹逼会改变「任务数 < 线程数时按任务数跑」的旧行为；④ 分离模式的四组开关（成功后移动 / 失败移动 / 成功后重命名 / 删除空目录）一律「分离模式取右侧、否则取左侧」，且**视频刮削目录侧的删空目录永远走左侧**。
- **共用功能/方法必须单独成文件或函数（2026-10-27 用户定规）**：同一段逻辑出现第二处（或预见会出现）就抽出来，跨模块/体量大时抽独立文件（`core/file_association.py`、`tools/emby_actor_ui_kit.py`、`tools/emby_actor_source_catalog.py` 是现成范式）；旧入口保留薄封装转调，改共用实现前 grep 全部调用点，并留回归测试。
- **xlsx 导出列宽纪律（2026-11-18 用户定规）**：**设定列宽是多少，导出后打开文件看到的就必须是多少**。根因是 openpyxl 写入的 width 是原始字符数，WPS/Excel 显示时扣掉网格内边距，显示值恒小 0.78（2026-10-17 `ET.Application` COM 实测）。规则：写 xlsx 列宽的代码一律写入 `显示设定值 + WPS_COLUMN_WIDTH_OFFSET`（常量在 `tools/emby_actor_export.py`，统一导入复用，禁止手抄 0.78 或裸写设定值）；回归看 `tests/test_missing_audit.py::test_excel_column_widths_written_as_displayed` 与 `tests/test_actor_export.py`。本次落地：`tools/missing.py::_write_missing_excel`（查询演员番号/检查缺失番号共用导出）补补偿，时长/类型列宽 12→6。
- **FC2/个摄番号必须兼容 `FC2-` 与 `FC2-PPV-` 两种写法（2026-11-15 用户定规）**：涉及 FC2/个摄的刮削器，输入侧两种前缀都要识别、输出统一归一为标准短形 `FC2-{digits}`（`utils/shared_fields.py::fc2_digits` 是归一公共件，`javdb_number_key` 把 `FC2PPV` 折叠成 `FC2`）；站侧要求 PPV 形的（javfree 搜索、7mmtv 标题、missav 详情 slug `fc2-ppv-*`）在生成搜索关键词/URL 时自行映射，绝不能因输入写法不同而搜不到。改任何 FC2 判定前闭眼兼容双写，别再写 `update("FC2-", "FC2-PPV ")` 这类会叠成 `FC2-PPV PPV-` 的替换（7mmtv.get_real_url 2026-11-15 修的真 bug）。
- **刮削模式值全表**（2026-10-23 起）：1 正常 / 2 分离 / 3 视频 / 4 更新 / 5 读取 / 6 整理 / 7 补全。改动模式必须同步：`config/extend.py` 常量与 `is_xxx_mode()`、`load_config.py` / `save_config.py` 的 `mode_mapping` 与 radio 映射、`MDCx.ui` 单选项与说明、`core/file.py` 的模式元组、`base/file.py::get_movie_list`、`core/scraper.py` 的续刮排除与扫描排除、`init.py` 提示词、软件内使用说明。

## 日亚 ASIN 数据库

- **日亚图片仅限有码番号/官方网站**（2026-11-20 用户定规）：`web.amazon_images_allowed` 只放行 `FixedScrapingType.YOUMA` / `OFFICIAL`；其它类型（无码/欧美/国产/个摄/动漫/FC2/自动判断未定）不再发起日亚搜索，也不下载或探测 `media-amazon` 图片。自动判断会把无特征前缀番号默认归为有码，须再按马赛克（纯无码/国产/里番动漫/同人书籍）与主字段来源（number/title/originaltitle/thumb/poster）是否属于「其它类型专属站点」（`TYPE_DEFAULT_SITES` 其它组减有码/官网组，跨组共用的 JavDB/DMM 等不拦）复核；流出/破解按有码母带口径保留日亚搜索。设置页说明同源标注「仅有码番号/官方网站生效」。
- 证据强度：tenhow cid 结构化映射 > EAN/JAN 条码 > 标题 NFKC 系列互含 > 图像相似度（`_cover_similarity` 三阈值 0.82 / 0.86 / 0.70，只能兜底）。
- 软校验：条码/EAN 与 ASIN 库命中免验；软匹配走 v2 三步链（cid 旁证 → 标题门 + 真合集词一票否决 → 图像兜底）；演员名兜底是错挂重灾区，全链必走。
- 出厂库合并：同番号覆盖用户库 5 列，用户独有保留，出厂独有追加；出厂库更新须用户明确确认。
- 待修正 sheet 三分类（主表已有同番号→删、番号不同→反查标题裁决、主表未有→标题法/cid 反查）；批量行先按 ASIN 去重。
- 列写入走显式列号映射，不手数 index；入库后 sanity check `r[1]` 是纯 ASIN。
- cid → 番号规则 `^(\d*)([a-z]+)(\d+)([a-z]?)$` → `系列大写-{int:03d}`；离线索引 `resources/userdata/tenhow_asin_cids.json`（36441 条）。
- DMM cid 结构：前缀映射 + 数字双态（5 位补零 digital 与 3 位 mono 同系列可并存）+ 双路径。DMM 图床下架时 CDN 不删对象，占位图 200+ 且 <4KB 已拒收。
- 日亚图 SL1500 物理无条码；老商品标题是半角片假名（NFKC 必做）；日亚 DVD 封与 DMM digital 封版本不同（相似度天花板 ~0.62）；tenhow.net 图床 `images/{ASIN}.jpg` 与日亚 SL1500 同源，免代理直取。
- 工程散点：数据治理前先 `Counter` 关键列识别导入批次残留；openpyxl 迭代中 `delete_rows` 会跳行（读出→去重→清空重写）；javbus 搜索不识别 ASIN；**合并判定禁用 or 链**（短路吞判定值、带副作用的 `pop` 不执行）；外部 API 错误码取响应原文字面值。


## 拆包与稳定性纪律（2026-11-23 审查确立，强制）

> 来源：`actor_sources.py`（4546 行）拆成 `actor_search/` 时，一次审查同时暴露
> 12 类问题（基线 315 个用例红、33 个 mypy 错、53 个 ruff 告警）。以下是**必须遵守的
> 规则，不是复盘叙事**；提交前执行清单见 `docs/Development.md` §「拆分审查纪律检查清单」。
> 当前结构：`common.py` 共享层 ← `fetch_*.py` 每站实现 ← `registry.py` 组合根（静态 70 站）← `actor_sources.py` 兼容门面。

**架构（D1–D5）**

1. **依赖必须单向**：共享层 ← 每站实现 ← 组合根 ← 兼容门面。站点模块禁止 import 门面，包 `__init__.py` 禁止预加载组合根，任何循环依赖一律不允许。
2. **禁止运行时自举**：注册表/符号表必须是静态源码；禁止 `exec`、读临时文件、`git show` / `subprocess` 拼代码、`importlib` 扫目录动态构造 API。曾有一版靠 `git show HEAD:...` + `exec` 拼 70 站表，换机器、清临时目录、提交后即失效，还会执行过期代码。
3. **兼容门面必须与实现层共用同一模块对象**（`sys.modules[__name__] = common`），禁止用 `globals().update()` 造属性副本——副本会让历史 `monkeypatch.setattr(actor_sources, ...)` 静默失效；使用别名时必须在 `TYPE_CHECKING` 中 re-export，保证 mypy 的 `attr-defined` 检查不退化。
4. **运行时注入的符号必须显式登记**：组合根 `_REGISTERED_FETCHERS` 逐项列全，共享层 `TYPE_CHECKING` 静态声明站点互调函数；禁止靠 `globals()` 扫描自动收集。
5. **新增站点必须同步改三处**：实现文件、组合根 import/登记、测试；只加文件不登记一律视为未完成。
6. **站点层代码不得写入公共层**：`common.py` 只放真正公共的基础设施；任何属于单站的 fetcher、`*_page_meta`、站点 DOM/JSON 解析、站点专属 HTTP 头/签名等逻辑必须写在对应的 `fetch_*.py` / `crawlers/*.py` 站点模块里，common 只通过薄壳（shim）委托调用，保持历史 `actor_sources.xxx` / `monkeypatch` 语义不变。新增站点功能先落站点模块，再在 common 留一行委托，禁止把站点实现直接堆进 common。

**代码搬迁（D6–D9）**

6. **搬迁必须做规范化 AST 逐符号等价核验**，差异清单逐条解释；「测试通过」不等于「逻辑没被改坏」。AST unparse 会丢行内注释、改引号风格，关键业务口径注释必须人工回填，产物必须过 `ruff format`。
7. **禁止把函数内局部变量升格为模块属性赋值**：`_as.html = 响应` 会覆盖标准库 `html` 模块（`_strip_title` 的 `html.unescape` 炸），并发取详情页还会串页；所有中间值一律用函数内局部变量。
8. **外部响应先验类型再用**：JSON 的 `data` / `items` / `title` 等逐层 `isinstance`，`int(total_count)` 兜 `TypeError` / `ValueError`；禁止对未知结构直接链式 `.get`。
9. **并发与翻页必须兜底**：`gather` 一律带 `return_exceptions=True` 并逐项过滤，单条失败不得拖垮整批；翻页循环同时受 `_out_of_time()` 与页数上限约束。

**测试与门禁（D10–D12）**

10. **结构哨兵必须可移植且有实质断言**：基于 `__file__` 绝对路径，校验依赖方向、零自举、登记完整性、共享命名空间不被污染；禁止 `dir(mod) >= 1` 之类空断言。monkeypatch 一律打公共入口，不得依赖内部模块路径。
11. **提交前门禁必须全绿**：`scripts/check.py`（ruff format/check、mypy、线程安全）+ 受影响测试集全通过；静态告警、mypy 错误不得留到提交；文档必须与真实架构同步，禁止「每站两个文件、互不影响」这类与分层不符的断言。
12. **回归判定必须对照基线**：Windows 串行全量 pytest 会在约 94% 因 Qt 析构以 127 退出（`tests/conftest.py` 已记录），须改用 `-n 4` xdist 取完整结果；`test_version_check_notify.py` 3 例 worker 崩溃、`test_window_state_matrix.py` 1 例屏幕几何前提属既有环境问题，判为回归前必须隔离复现并与基线对照。
