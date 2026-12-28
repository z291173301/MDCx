# 用户指令记忆

只记「以后每次都该怎么做」的规则。技术原理与架构见 `docs/Development.md`，版本变更见 `docs/Changelog.md`。

> **阅读口径**：本文件只留长期规则；一次性事实写 `docs/Changelog.md`，原理与排查过程写 `docs/Development.md`。
> 同一主题只保留一条口径，旧定规被取代时并入新条目、不另起一条。

**主题索引**：协作与质量 · 检查与提交纪律 · pre-push 钩子 · 本机环境 · 议题/GitHub · 排查与本地验证 ·
Qt 生命周期 · 崩溃与内存 · UI 排错 · 并发与网络库 · 站点与网络 · Windows 打包发布 ·
版本号与配置迁移 · 视频模式与伴生文件 · 通用纪律 · 日亚 ASIN 数据库 · 拆包与稳定性纪律。

---

## 协作与质量

- 一律用简体中文回复；面向小白的说明按「现象和影响 → 原因 → 可执行步骤」三段写；日期时间用北京时间（UTC+8）并显式注明。
- **界面没有要求的不要自作主张修改**（2026-11-13 严规）：只改需求明确点名的界面部位，没点名的一律不动（下拉框/弹窗宽度与选项文案尤其不许擅自变动）；认为确有必要改的，先说明理由征得同意。
- **提示词/日志/界面文案一律不用括号与分号**（2026-11-22 定规）：`（）`、`()`、`；`、`;` 都不写，停顿用冒号、顿号或句号。
- **日志与界面文字空格规则**（2026-10-28 定规，11-12 修订）：连续空格/Tab/全角空格算一段——**两侧都是半角可见字符时留一个空格**（英文单词间、单词与数字间、英文标点后）；**有一侧是中文、全角标点或图标就删掉**。保留空格的例外：行首图标后一个空格、`MDCx YYYYMMDD`、`GET http(s)://`、`CF Bypass`、`HTTP 403`、`403 body=`、URL 与「失败」之间、双引号内原文。检测网络页的检测报告是等宽表格，保留原样不清洗（`add_html_plain_text(keep_spaces=True)`）。出口统一经 `utils.strip_log_spaces()`；新文案不要主动加多余空格。**刮削到的字段值按站点实际值走，不单独删空格**（2026-11-12）。
- **NFO 写入值保持站点刮削到的原值，不做修改不做替换**（2026-11-12 定规）：只做 XML 编码必需两步（`escape_xml_text()` + `build_cdata()`）；上游替换表只去美观类，保留 HTML 实体解码、`&`→`＆` 等防 Emby 误判、反和谐还原、简体用字归一。细则见 `docs/Development.md` §3.8。
- **测试总量长期控制在 5000 例以下**（2026-11-27 定规）：优先合并为表驱动测试、删除重复和失效用例；不得用 skip/xfail/删断言凑数（`tests/conftest.py` 强制）。**测试文件命名禁止带日期后缀**（2026-11-18）；已有覆盖的内容优先改原用例、合并同义用例（2026-11-24）。
- **同一行为的断言只写在「它的专属归属地」一份**（2026-12-02）：断言跟着被测行为走，一个行为只有一个归属测试文件；改行为时同步改那份文件，不在新文件另开一份。
- **工作日志与记忆只落两处**（2026-10-23/11-16）：当天做了什么写 `docs/Changelog.md` 的日期段，可复用规则写本文件；不建旁路或按日期的记忆文件。
- **`docs/Changelog.md` 一律「新增：/修复：/优化：」前缀单行直陈**（2026-12-27 用户定规，取代同日早前的「### 新增/### 修复 两段」写法）：日期段 `## YYYY-MM-DD`（新→旧）内每条一行、行首固定前缀，按「新增 → 修复 → 优化」顺序成块排列、同类相邻，某类无内容则省略；无 `###` 子标题、无 `-` 列表符号、无加粗前缀；条目一行简述用户可感知的变化，参考 Hazard804/mdcx releases 条目风格；同一主题多批次合并成一条，依赖版本对齐与纯测试/门禁类改动不逐条记录，界面纯样式不写。历史日期段已按此格式归一重写，此后新条目直接续写。细则见 `docs/Development.md` §10.7。
- **上游移植先审计后动手**（2026-12-27 定规）：从 Hazard804/mdcx（本地镜像 `D:\@Data\MDCx_old`）移植 release 内容前逐项对照 release notes 与提交清单，判定「已移植 / 等价覆盖 / 缺口」三种状态，缺口落地并把结论记入 changelog；**日志分级与筛选功能、日志页与网络检测页的日志展示/打印类改动一律不移植**（用户定规）；功能语义按本仓架构等价实现不照抄，上游测试按本仓规范适配。细则见 `docs/Development.md` §10.50。
- **已推送的内容一律新开 commit，不要 `--amend`**（2026-11-16）。
- **推 GitHub 一律优先走系统代理**（2026-12-17 定规）：`git push/pull` 直接用全局配置的 `http.proxy=127.0.0.1:7897`，不要先试直连；代理也不通再排查代理软件。
- **多异常捕获一律带括号 `except (A, B):`**（2026-12-21 定规，**推翻 2026-11-18 的 PEP 758 裸写法口径**）：裸写法在 3.14+ 合法但任何 <3.14 解释器/IDE 都报语法错。ruff.toml `target-version` 钉死 py313（手动裸跑 format/IDE format-on-save 安全，括号不被剥）；lint 显式 `--target-version py315`（check.py/pre-commit/CI 三处同口径）；`scripts/check_except_parens.py` 门禁兜底，手动漏带目标的 format 会在推送前拦下（2026-12-21 事故两轮教训）。核对解释版本一律用 `.venv`（3.15）。
- **大模型输出只给改动片段**（2026-10-27）：默认只返回修改后的片段并注明路径定位；新建文件或明确要求全文时才输出全文。
- 改动前先说明「改什么、为什么」；遇到值得记的内容主动记入；直接在当前分支操作，不擅自建分支。
- **授权体系口径**：文案只有三个落点（`premium_gate.premium_message()` / `premium_quota_message()` / `guard.describe()`）；授权弹窗只走 `premium_gate.premium_warning()`（额度用完走 `premium_quota_warning()`）。**读取/整理模式任何情况下不弹授权窗**；其它模式当天 10 次免费额度用完才弹（额度按成功刮削次数计，存独立库 `userdata/license_quota.db`，改系统时间/回拨不清零、跨天发额度前联网校时）。**未授权 ≠ 关掉入口**（窗口能开能读，只拦联网/写回/写文件的动作点）；被拦时只弹窗不写状态栏/日志；**受保护功能要拦在功能层**（handler 开头再问一次授权，同一后端的所有入口一起拦，被拦时任务不提交、配置自动保存不触发）。
- **账单导入与授权弹窗分文件**：账单导入只在 `bill_import_ui.py`；未绑定机器的点击由 `MachineBoundClickGuard` 在按钮层拦。

## 检查与提交纪律

- **没写明就不提交**（2026-10-23）：需求里没有「提交/推送/commit/push」字样时只改工作区；授权只对当次有效。
- **界面改动默认不写 `docs/Changelog.md`**（2026-10-23）：只有用户可观察的行为变了才写。判定表见 `docs/Development.md` §10.7。
- 门禁：改代码后跑快速门禁（format + check + mypy），提交前加跑全量 `pytest -m "not network"`；只改 `docs/*.md` 时只需 `git diff --check`。全绿判定 = 退出码 0 且 mypy 无 error 输出。
- **`uv.lock` 是 ruff 版本唯一来源**；`scripts/check.py` ALWAYS 段 = ruff format --check(py313) → ruff check(py315) → mypy → check_thread_safety → check_except_parens（不含 pytest，要全量加 `--with-tests`）。`check_ui_layout` 已移出门禁只作手工诊断。
- **测试进程全局状态谁装谁收**（2026-12-21 多轮沉淀）：app 级样式（QSS/调色板/字体）fixture 进出存/还原——主窗口 `set_style()` 的应用级滚动条 QSS 与调色板曾把 test_emby_library_dialog_size 的 618x412 精确回归推成 621x414（事故两轮）。隔离夹具已就位：conftest::_restore_dummy_config_after_module（假 config 字段模块级快照还原，17 文件 100+ 处裸赋值 `manager.config.X` 的跨模块泄漏清零）、test_emby_library_dialog_size::_isolate_app_qss、test_site_popup_width_resync::_restore_app_qss_after_module、4 文件的 `_clipboard_sentinel`（offscreen 剪贴板是进程内存实现）。模块级常量/类属性补丁一律 monkeypatch 或 orig/restore 成对；查共享状态泄漏用「tokenize 摘注释正则 + py3.13 feature_version ast 全仓解析」双保险（裸 except 扫描已入 check.py 门禁）。
- `CI Pipeline.yaml` 只监听 pull_request（main）——**直推 main 不触发 CI**；门禁靠「PR + 本地自检」两道。
- Linux 构建依赖统一走 `.github/actions/install-linux-deps`（不装系统 Qt6/FFmpeg 开发库，必须 `--no-install-recommends`）。
- `git add -- <具体文件>`，绝不用 `git add -A`；提交前看 `git status` 未跟踪文件。**不改不是自己改的文件**（并行会话），暂存区有别人的改动用 `git commit -- <自己的文件>`。
- 提交信息不要手写 `Co-authored-by`（钩子会追加）。

## pre-push 钩子

- `hooksPath` 是本地 git config，环境重置后静默失效：先 `git config core.hooksPath` 验证，为空则 `git config core.hooksPath .githooks`。
- 钩子生效时流程 = quick-check → commit → push，别手动多跑；钩子失效期间推送前手动全量 check 兜底。
- PATH 里的 `python3` 若是托管版 3.13 会因 PEP 758 语法拦下推送 → 造 `python3` 垫片指向 Python315 前置到 PATH，**别用 `--no-verify`**。（该问题随 2026-12-21 全仓 except 括号化消失——括号写法任何解释器都合法；垫片可留作保险。）
- `.pre-commit-config.yaml` 是历史遗留，不依赖。

## 本机环境

- **操作浏览器一律默认用 Microsoft Edge**（2026-11-16 定规）：`C:\Program Files (x86)\Microsoft\Edge\Application\msedge.exe`（非标准路径设 `MDCX_EDGE_PATH`）；自动化统一走 **Edge + CDP**（`html_view.py::_EdgeCdp`）；**不引入第三方浏览器驱动 SDK**（Playwright 已移除）。`--headless --dump-dom` 输出恒为空，抓 DOM 走 CDP；需浏览器验证的结论以 Edge 打开为准。本机联网固定走 `http://127.0.0.1:7897`。
- Windows；Python 3.15（`requires-python >=3.15`，版本声明五处同步）；仓库标准是 uv。一律用 `python main.py`、`python -m pytest`、`python scripts/quick_check.py`、`python scripts/check.py --skip-hook-install`（脚本自带 `resolve_tool()` 兜底）。
- GitHub 推送走 Clash 7897（见「协作与质量」）。
- **全量 pytest 用 4 并发**（2026-11-21）：`python -m pytest tests/ --tb=short -m "not network and not integration" -n 4 --dist loadscope`；`-n auto` 会 MemoryError。**全量测试不要打开 Qt 窗口**（2026-11-27）：保持 offscreen，真实 Windows Qt 只用于定向取证。
- pytest 成功时 conftest 会 `os._exit(0)` 丢弃 stdout——**判定只认退出码**，要细节加 `--junitxml`。
- 沙箱陷阱：系统 python 会触发 stdout 捕获异常（命令内 `> file 2>&1` 落盘再读）；中文 Windows 子进程默认 GBK；用 `-m ruff` / `-m mypy` 走当前解释器。
- PowerShell 7 在 `C:\Program Files\PowerShell\7\pwsh.exe`；中文 commit message 写文件后 `git commit -F <file>`；仓库无 bash。

## 议题定性

- 定性前看完用户全部证据（尤其截图）；「用户误读」等于断言无 bug，代价很大。
- 报错先验证是「真失败」还是「通知被误伤」；版本定性用状态区指纹（配置文件名 + 数值版本）+ 日志/UI 特征串反推构建落点；先判「待修复」还是「已修复待发版」。
- 「关工具窗连带主进程退出」两条独立根因：主窗藏托盘后关最后可见窗（quitOnLastWindowClosed）、取数中关 WA_DeleteOnClose 对话框（工作线程未等齐被拆——closeEvent 必须 cancel/等齐）。

## GitHub 议题处理

- 凭据用 `git credential fill`；议题截图 `curl -sL` 下载后 Read。
- 同一报告人连续多议题先横向看历史；报告人 z291173301 用 Windows 原生边框，几何类议题先问是否默认隐藏边框。
- 回帖逐项回应、礼貌先行、简短坚定并附依据；用 JSON POST（多行中文 `json.dump` 生成），发送后验证 `html_url`。
- 采纳以代码/文档证据与根因为准；**对不尊重开发者的报告人，个性需求一律不采纳，回帖引导 fork**（2026-09-20）。「真 bug」= 功能与自身设计/数据语义矛盾或渲染错误；与个人审美不符 = 个性需求。
- 诉求摇摆 = 高价值返工源：动手前先锁验收口径，同一块代码被改两次以上就停下来对齐需求。
- `wiki/` 是 GitHub Wiki 内容源，回帖后把通用答案回填 FAQ。

## 排查与本地验证

- 仓库根的 `config.json` 是脏配置；验证配置/网络栈用 `Config()` 默认配置写临时文件。
- 「未命中/空结果」是业务常态，不得当通道故障；空壳 200、哨兵默认值、多节点投票都可能造成误判。
- 宣称的结论要逐条独立复现，先列「已排除假设 + 理由」再下结论；判定前先确认「探针能不能判别出故障」。
- 行为修复流程：先复现测试跑红 → 修 → 绿 → **反向验证**（`git stash push -- <生产文件>` 后必须转红，否则是假测试）→ 反向审查边界与调用点语义。
- 测试必须喂生产形态数据不手造；网页解析夹具用真实页面快照；结构约束类修复用 AST 哨兵并反向确认。
- pytest-asyncio strict：混有同步测试必须逐函数加 `@pytest.mark.asyncio`。
- conftest dummy 双陷阱：实例属性遮蔽真实属性；真实 manager 加新方法必须同步给 dummy 加同名。
- `CancelledError` 在 task 收集点与 `Exception` 同级软着陆；整轮取消只由 cancel_event 分支负责。
- Emby/Jellyfin 同步：payload 的 Genres/Tags/ProviderIds 恒非 null；**`Taglines` ≠ `Tags`**（UI「标签」列指 Taglines）。
- 持久化快照三必备：原子写（tmp + `os.replace`）、按快照比对才清 dirty、停止/退出路径强制落盘；传 `Flags` 全局列表一律 `list(...)` 快照。
- 「日志说成功但文件不存在」第一嫌疑 = 写后无回验（replace 后 exists 校验，不过退直写，仍不落则抛错）。
- **起外部浏览器进程按进程树收尾**：Windows `taskkill /PID <pid> /T /F`，POSIX `start_new_session=True` + 杀进程组；删临时目录带重试。
- **连 127.0.0.1 的请求也要显式绕代理**（`urllib.request` 默认读 `http_proxy`）；CDP 本地端口不从系统代理环境推导配置。
- **多进程协议「在途计数」按 id 去重不做加减**（重定向/缓存会重复发事件）；导航期执行上下文销毁是竞态不是失败。
- WinError 123 先实测真实失败串（常因云盘文件名超长）；番号识别第一锚点是日志 `[number]` 行。
- 「开关组合不生效」先画清每个开关的写入端与读取端。
- **pytest 临时目录别落在仓库里**（2026-12-03）：conftest 在 `pytest_configure` 把相对 basetemp 重定向到系统临时目录；改法选在 configure 而不是收尾删目录（收尾删会撞 xdist worker 的 tmp_path）。
- 大范围撤回用 `git revert --no-commit <多提交>` 合并成单撤销提交。
- `edit` 工具会静默忽略缩进差异，改完立刻 read 复核。

## Qt 生命周期

- `MyMAinWindow.closeEvent` 由 `WindowOpsMixin` 提供且末尾恒 `a0.ignore()`：要加清理绝不能新写同名方法（会遮蔽 mixin），应加在 mixin 内部。

## UI 开发与排错

- 改 UI 先改 `.ui`（唯一权威源）→ pyuic → `scripts/fix_qt_enums.py` → `ruff format` → `tests/test_ui_structure.py`；禁止手工改生成文件。
- **`.json` 文件绝不显式传给 `ruff format`**（2026-12-22 定规）：ruff 0.17 会按自己的 JSON 风格重排（缩进翻倍 + 补尾逗号），尾逗号让严格 `json.loads`（manifest.json 的构建脚本与测试）直接抛 `Illegal trailing comma`；`uv run check` 的 `ruff format --check` 默认不扫 .json，仓库里 manifest.json 的 2 空格严格 JSON 风格是权威格式，改 manifest 只做文本级两行插入，误传一次就全文件被重排。
- **生成物必须写 LF 行尾**（2026-12-22 定规）：脚本生成的文本产物一律显式 `newline="\n"`，**不得用 `Path.write_text()` 默认换行**（Windows 上默认写 CRLF，与仓库 `.gitattributes` 的 `*.py text eol=lf` 相悖）。症状：`git status` 报脏而 `git diff` 为空（内容哈希与索引相同、仅索引 stat 尺寸与磁盘对不上，差值=文件行数），`test_ui_structure.py` 的 generated-source-sync 守卫在 Windows 上恒红，**与是否提交无关**。排查与修法详见 `docs/Development.md` §10.47。
- 布局问题先写最小复现脚本验证 Qt 原生行为；常见根因是缺末尾 Expanding 间隔（sizeHint 写 0x0）。
- 富余高度被吃掉两种：灌给唯一控件（补垂直 Expanding + 钉容器高）、顶/行间/底均分（折进 contentsMargins）。
- **凡「通用宽幅同步 + 页面定制对齐」叠加的滚动区，定制对齐必须挂 `_post_wide_sync_hook`**（2026-11-21）：滚动区自身 resize/show 会单独跑通用拉伸，只写在 `_sync_page_layouts` 里的对齐会被覆盖。详见 §10.20。
- **绝对定位控件改宽前先算 `_classify_inner` 阈值**（2026-11-21）：跨过内半宽/0.9 组宽阈值会被通用同步拉宽；对齐差值随 extra 变，运行时 `mapTo` 实测不写死。详见 §10.21。
- 重影/重叠先问「渲染层还是定义层」；实机截图是最终判据。
- 行首「空 QLabel 做缩进」是对齐的隐形敌人：要左对齐直接从 .ui 删那枚 item。
- 把末位项右移到锚点：前插 Fixed QSpacerItem（宽度 = 锚点 x − 前导右缘 − spacing，夹到 [0, slack]）；别用 `_pin_row_lead_width`。
- **跨宽度状态的对齐垫块禁止增量修正，必须按设计几何直接反解**（2026-12-22）：从宽态缩回窄态的瞬间旧垫块宽会让行溢出，Qt 对行内定宽项**压缩排布**，当前位置带压缩失真——「目标x − 当前x」增量修正每轮只收敛一部分，钩子每次 resize 只跑一轮就停在漂移位（实测最大化→还原漂到最右侧）。直接公式「目标x −（行x + 前导宽 + spacing×段数 + 内容区偏移）」与当前压缩态无关，一轮到位；同页若挂 `SE_CheckBoxContents` 这类内容区实测，注意 compression 只挤文字区不挤 indicator 偏移。
- 位置类判据只用锚点 `sizeHint()`，不加「不裁字」下限（80% 缩放下会右出 20px）。
- 「文字右缘」≠ widget 右缘：QCheckBox 用 `subElementRect(SE_CheckBoxContents)` + `horizontalAdvance`。
- QBoxLayout 的 spacing 不在 spacer 相邻侧生效（N 枚复选框 = N−1 段）。
- 删 `.ui` 控件 = 删代码里的 `ui.<name>`（先 grep 控制器/快照/最小宽算式，删完重跑 pyuic 与结构测试）。
- 主窗最小尺寸是动态的：矮窗几何测试先 `setMinimumSize(0, 0)`，断言用 `win.height()`。
- 要真机字体度量别用 offscreen（字体库为空），按 `test_window_state_matrix.py` 的 win fixture 思路。
- PyQt6 测试纪律：PyQt6 导入前自持 offscreen；fixture 构造后立即停全部 QTimer；qFatal abort 查 QTimer 槽与 dummy 桩缺方法。
- 极窄窗宽对齐判据写「不劣于关掉本功能的基线」，不写绝对 width >= sizeHint。
- **程序回填输入框的内容不许写进配置，也不许回流成查询输入**（2026-11-20）：用 `textEdited`（`setText()` 不触发）记用户手动输入；跨线程回填走 Qt 信号到主线程。

## 并发与网络库

- curl_cffi 0.16 流式关闭 = `quit_now.set()` + `await aclose()`。
- 「Task was destroyed」第一怀疑 = cancel 没人消费或内部任务没人等（shield 后必须 gather）。
- 内网/自建服务（Emby/Jellyfin）不复用爬虫重型指纹栈（只对 127.0.0.1 免检）；控制面 API 用轻量 httpx，返回 `(data, error)`。
- 「取消打断收尾」租约泄漏防护三件套：释放路径 shield / try-finally 恒释放 / 逐实例 suppress。
- 后台线程跑异步一律走全局 `AsyncBackgroundExecutor`，禁 QThread 内自建一次性 loop（AST 哨兵锁 `new_event_loop` / `run_until_complete`）。
- 并发范式：文件间 `asyncio.wait(FIRST_COMPLETED)` 滑动窗口，文件内多站点 `gather`；后台协程走 `utils/qt_thread.py::run_in_background`；新增后跑 `scripts/check_thread_safety.py`。

## 站点与网络

- **HTTP 限速档（唯一口径，2026-11-18 定规，2026-12-28 更新）**：JavDB 网页版（javdb585.com）与 JSON 三域名（apidd.czssdgz.com / apidd.spthgb.com / jdforrepam.com）各自独立走 `JavDBRateLimiter`：0.5 req/s + 30 req/min 双桶 + 串行化 + 相邻请求随机间隔 0.5–1.0 秒；登录/验证码/设备登记/Token 自检走控制面独立桶不与刮削排队。**单批预算 4 与滚动小时帽 40 及其整套闸门已永久删除（2026-12-28 定规，`docs/Development.md` §10.52：已支持六账号轮换分散请求，硬编码额度无意义且无可调设置项）**，配置键与预算类/扣减逻辑不得回流，老配置残留键迁移时清除。排队三键 `request_interval=1.0` / `download_interval=0.1` / `request_concurrency=24` 及 `core/network_settings/queues.py` 分开排队已永久删除（2026-12-28 定规，`docs/Development.md` §10.51），不得再加回，老配置残留键迁移时清除；页面请求与图片下载不再各设独立间隔。wiki 5/180、通用 10/600 双桶、jubei.jp 0.35 秒最小间隔（≈2.86 req/s，由 `AsyncWebLimiters` 域名桶负责，jubei 模块只留 300 秒失败冷却）、r18 0.5 req/s、DMM 3 req/s、ThePornDB 1.5 req/s（DMM/TPDB 另挂主机并发闸门，429 全局冷却）、本机 300 req/s；图片 CDN 不纳入。限速常量在 `javdb_rate_limit.py` 与 `web_async.py`；限速器挂 `AsyncWebClient` 单例按 host 共享；「javdb延时(秒)」只存不参与限速。
- **JavDB 时长补齐只认 App 通道且必须带登录 token**（2026-11-18）：按演员名翻 App 搜索页建时长索引批量预填 + 剩余行走 v4 详情 → v2 搜索 → 网页详情兜底；**`clean_duration` 不设上界**（只排除 0/负数），别再加 `MAX_DURATION_MINUTES`。
- **JavDB App API 用 JD2 (X-JD v2) 设备签名，登录强制图形验证码**（2026-12-17 定规）：签名在 `crawlers/javdb_app.py` 的 `jd2_request_headers`/`jd2_sign`（HMAC-SHA256），旧 `jdsignature` 已废；设备凭据存配置三账号槽共用；签名按 URL 逐请求生成不能复用；`POST /api/v1/sessions` 必须带图形验证码（自动重登无法完成，只有「检查登录」经弹窗输码可登）。
- **JavDB 专属 UA 指纹池与多 Cookie 轮换**（2026-11-18）：见 `docs/Development.md` §5.1。
- **查缺站点入口按实测表改，不凭猜**（2026-11-16）：9 站入口与厂牌官网入口表见 `docs/Development.md` 第 18 章；URL 变更要用 Edge 实际打开验证。
- **查缺主流程三条硬口径**（2026-11-16）：① 本地对比只用本次扫描的 `local_movies` 快照；② `number_list.json` 只在扫描循环结束后写一次；③ 番号前缀只削开头数字（保留分集后缀与 FC2-PPV- 多连字符）。站点级异常必须写日志。
- **演员原名/别名只从 JavDB 取，不准读 `actor_database.xlsx`**（2026-11-20 定规）：一律走 `core/actor_original_names.fetch_actor_original_names()`（JavDB_JSON 优先、网页兜底）；xlsx 只用于演员库写入场景。**勾选「获取演员名」后是「每站对每个名字各跑一遍再归总」，不是「命中即停」**（2026-11-22）：落点在 `_run_source`（ContextVar `_ALL_NAME_VARIANTS`），每个名字独享超时预算、空结果重试一次；官网 fetcher 每轮收窄成 `(name,)`；归总只按原键累加不重算键。
- **工具页「格式化番号名」独立模块 + 唯一漏斗 + 站点出口兜底**（2026-11-18）：实现只在 `utils/number_format.py::format_number`；`_merge` 是唯一漏斗（ContextVar `_FORMAT_NUMBERS`），`_run_source` 出口 `_format_site_hits` 再兜一次（70 站自动接入）；不要改成返回后统一格式化；`format_number` 必须幂等。
- **工具页「去重复番号」独立模块 + 合并键与展示形态解耦**（2026-11-21 定规，11-24 终版）：实现只在 `utils/number_dedupe.py`（`dedupe_key` / `spelling_key` / `number_key(raw, dedupe=)` / `dedupe_numbers`）；**格式化与去重是两件独立的事**；合并键从入参原文算不能从展示形态反推；三层开关分开——`_FORMAT_NUMBERS` 只改展示、`_SITE_INTERNAL_DEDUPE` 只管站内、`_DEDUPE_NUMBERS` 只管跨站合并。「检查缺失番号」始终按 `dedupe_key` 收敛站内，跨站合并只看「去重复番号」；「查询演员番号」未勾时按 `spelling_key + 详情 URL` 保留每条。站点入口只准交原样番号（DMM cid、AVEntertainments DL 前缀不许预剥）；行级回填按行号不按番号建索引；本地番号按原值精确比对。
- **取号结果的键只有一处最终口径**（2026-11-24）：`collect_numbers` 与自动类型探测都按跨站开关返回键，调用方不得再次拼接；独占身份按 `dedupe_key` 判断；Airav 不提供时长（三条路径都不得写入别站时长）；所有站点单次请求受 `_DEADLINE` 剩余预算约束。
- **工具页两组复选框文案**（2026-11-18/21）：「获取单演员」「读本地番号」「格式化番号」「去重复番号」「获取演员名」一律 5 字、宽 100、x=158/263/368/473/578；`label_41`「刮削排除目录：」宽必须 ≥94。像素预算细则见 §10.16。
- **DMM cid → 番号剥壳规则**（2026-11-18）：先结构化 fullmatch 认核心再剥标记（租赁/促销/赠品/分卷标记），促销前缀切分前剥、`4k` 切分后剥；唯一例外 KIRI。改这条正则拿 `dmm_cid_routes.json` 白名单全量回放确认 0 回退。
- **DMM 演员目录翻页以 `result.total_count` 收手**（2026-11-18）：固定 offset 护栏会静默截断大目录；DMM_JSON 超时单独 300s；护栏是「单演员 × 单产品线」口径。
- 站点收录边界与类型默认名单排序：AVEntertainments 只无码组；Getchu 前六组不收；Official·有码只在有码组、无码五站只在无码组；各组全部 JSON 站 A-Z、其余站 A-Z（实现只在 `models.TYPE_DEFAULT_SITES` 一处）。
- **官网路由无条件优先 + 类型名单剔除官网组 + 级联兜底**（2026-11-12，11-26 收窄）：仅「自动判断」时番号前缀命中路由表先刮官网（含 JSON 版），官网无结果/字段不全由对应有码/无码启用网站补齐；都无数据依次国产传媒→国产短剧→个摄→欧美级联兜底。七类类型名单与「编辑网站」不再含 Official 聚合与官网单站；官网单站只在「官方网站」源窗口编辑。
- **视频自动路由只在自动判断启用 + 独立模块**（2026-11-26）：规则集中在 `core/auto_route.py`；手动选类型直接用该类型网站组。规则顺序与级联见 `docs/Development.md` §10.26。
- **指定网站模式沿用锁定的刮削类型**（2026-12-18 定规）：指定网站分支分类必须仍走 `classify_scrape_task` 锁定类型档（`use_fixed_type` 默认 True），`res.scraping_type` 落锁定值，与 FileInfo 层归一口径一致；剧集输出、分集图、区间命名、同名图片等短剧链路都以 `scraping_type == DUANJU` 为前提（`test_specified_site_keeps_fixed_scraping_type`）。
- **字段优先模式类型首选站点**（2026-12-03）：勾选「优先从首选站点刮削」（默认勾选）时每字段先从 `models.TYPE_FIELD_FIRST_SITES` 取，取到即停；未勾选保持原行为；三枚开关各自拆独立模块（`core/scrape_sites/field_priority/`）；自动判断同样套用。细则见 §10.36。
- **图片来源优先级 = Amazon > DMM > 官方网站 > 其他**（2026-11-20 定规）：档位表与下载顺序见 `docs/Development.md`「有码番号图片下载架构」；**不再预先过滤 group 5**（保留队尾候选，优先档全失败才降级）。
- **缩略图 / 海报 / 剧照下载按档位分段、命中即停**（2026-12-22 定规）：字段优先模式下分三档——**首选图源档**（Amazon / DMM / 官方网站；Amazon 与 DMM 只在有码/官方网站/动漫里番且勾选「优先从Amazon、DMM、官方网站下载图片」时才有，官方网站一档恒定保留）、**优先刮削组**、**兜底刮削组**；某一档拿到图就不再尝试下一档，兜底组只在前面档位全失败后才按需补刮。**只在字段优先模式生效**，速度优先 / 指定网站模式保持原有的一次性顺序下载。档内仍按尺寸比对优选（缩略图/剧照同源多张候选取大的；海报自动选优沿用原启用口径——仅未勾选来源档开关时启用——并收窄到同档内做直下/搜索图与 thumb 右裁剪的面积比较）。四条顺序（字段刮削 / 缩略图 / 海报 / 剧照）拆成四个**彼此零 import、互不影响**的模块：`core/scrape_sites/field_priority/field_order.py` / `thumb_order.py` / `poster_order.py` / `fanart_order.py`，来源分档底座在同目录 `image_source.py`（只做分类，不含顺序逻辑）。
- **官网类型海报放行直下**（2026-12-22）：`POSTER_DIRECT_DOWNLOAD_TYPES` 补入 `OFFICIAL`——官方网站类型原先只走 thumb 右裁剪，海报无法享受「优先从Amazon、DMM、官方网站下载」档位；放行后官网档优先直下站点/Amazon/DMM 竖版海报，直下全部失败仍走既有 MGStage 兜底 → thumb 裁剪链，行为只增不减。
- **动漫里番没有官方网站**（2026-12-22 定规）：动漫里番不请求官网组站点（连刮削数据都不请求）、不从官网下载缩略图 / 海报 / 剧照；官网组的 MGStage 官方直构同样不适用（`mgstage_images_allowed()` 对 DONGMAN 返回 False）。
- **DMM / DMM CDN 图片仅限有码/动漫里番/官方网站**（2026-11-21）：`dmm_images_allowed()` 门禁覆盖全部下载入口；自动判断误归有码按 `_result_looks_like_other_type()` 复核。
- **日亚图片仅限有码番号/官方网站**（2026-11-20）：`amazon_images_allowed()` 只放行 YOUMA/OFFICIAL；其余类型不发起日亚搜索不下载 media-amazon 图。其余日亚 ASIN 口径见「日亚 ASIN 数据库」。
- **默认代理站覆盖全部数据源站点（默认直连站除外）**（2026-11-29，12-01 补例外，12-21 修订）：`proxy_sites` 默认名单必须包含全部注册站点（`test_default_proxy_sites.py` 逐站校验）；例外直连站（FC2CMADB、JavDay、JavDB、JavDB_JSON、JavLibrary、LibreDMM、Lulubar、Madouqu、TheJavDB、ThepornDB）由出厂 `direct_sites` 白名单覆盖（优先级高于 `*` 通配）。**Airav 已于 2026-12-21 移出直连白名单收回代理名单**——airav.io 直连不可达（TCP挂死），留在白名单会让「全部流量走代理」也恒直连恒超时。爬虫里不得写死 `use_proxy=False`（唯一例外 Missav Recombee）。
- **站点默认地址一律不带 `www.`**（唯一例外 Official·MGStage）；**失效域名直接删不留兜底**；**AIO 三站固定直连地址不解析 tellme.pw**（2026-11-30）。改默认地址的完整清单见 `docs/Development.md` 第 18 章「站点默认地址变更同步清单」（含 `_LEGACY_SITE_DEFAULT_HOSTS` 清残留）。
- **AIO 三站参与演员工具元数据补齐**（2026-11-29）：排除名单只保留 JavLibrary；详情演员名按 `starName_ja → en → cn → tw → starName` 取首个非占位。
- **补齐元数据只取发行日/时长/演员，禁止顺带探测图片与解析预告片**（2026-11-29 严规）：`CrawlerInput.metadata_only=True`，各爬虫 `ctx.metadata_only` 定点短路 + `BaseCrawler.run` 的 `metadata_only_scope` 全局兜底；新增爬虫必须接这个开关。
- **预告片探测与下载以「下载预告片」勾选为唯一前提**（2026-12-02 严规）：没勾时任何情况下不发预告片网络请求；主题视频不再例外（未勾时只有本地已存在预告片才复制生成）。
- **日志页始终不自动滚到底**（2026-11-29）：追加/展开失败列表都不得改变阅读位置；任何滚到底行为不许加回。
- **TheJavDB_JSON 与 JavDB 完全解耦且已退出演员工具**（2026-12-06）：三站代码不得混在一起、不得相互引用；分页取号站点必须入 `_SELF_MANAGED_BUDGET_SITES`；详情补充分批续预算。
- **TheJavDB 取数接口已迁同源，Cookie 检测与爬虫同源**（2026-12-22 实测定规）：网页版 SPA 实际调 `https://thejavdb.net/api/v1/movies/{番号}`（200 + 真实 JSON），旧域 `api.thejavdb.net` 已整体下线（任意路径恒 404）——`crawlers/thejavdb.py::API_BASE` 是取数地址唯一来源（`build_api_url()`），Cookie 检测探测地址取自同一函数（core/cookie_check/thejavdb.py），两处永远同源。**载荷字段形状随接口一起变了**：厂牌/发行商/系列由字符串变 `{public_id,name}` 对象、演员/导演/类型由字符串变对象列表——模型 `TheJavdbMovie` 的 before 校验器统一摊成名字字符串（`_name_of()`），旧形状仍吃得下；下游取值函数只认字符串，别再让 `{public_id,name}` 漏到字段里。过墙 host 键 = `thejavdb.net`（cf_clearance 按 `.thejavdb.net` 通配域签发，`api` 子域由子域规则自动覆盖）；**直连白名单里的取数域同步换成 `thejavdb.net`**（白名单优先级高于「全部流量走代理」的*通配，漏换会让 cf_clearance 因出口 IP 不一致而失效）。
- **Cookie 检测判定：HTTP 4xx/5xx ≠ 连接失败**（2026-12-22 定规）：换 Cookie 救不回 404/5xx，只有真传输层失败（连接被拒/超时/DNS）才提示「❌ 连接失败！请检查网络或代理设置！」并触发自动取新 Cookie；HTTP 状态错误单列「⚠️ 接口返回 HTTP {code}（与Cookie无关）」。非 200 响应在共享通道里记成传输层错误串（`... 失败: HTTP {code}`），判定侧须从错误串解析状态码再分流。
- **过墙浏览器同 profile 只能开一个实例**（2026-12-22 定规）：Chromium 把二次 Popen 移交给既有实例后秒退，调试端口起不来——过墙会话按端口登记文件 `userdata/cf_gate_session.json` 跨重启找回（端口仍应答即复用），进程秒退时报「已有过墙浏览器窗口在运行，请先关闭它再重试」，不许报「未就绪」天书。
- 探测与检测：18+ 年龄门一律选成人入口（`crawlers/base/age_gate.py`）；**刮削探测必须复用真实抓取路径**（经 `crawler._fetch_search`，不 raw request）；**探测全站直达详情页、搜索优先直连为例外**（22 个例外在 `DIRECT_PROBE_SITES`，两集合相等由测试钉死）；**AIO 三站探测同打详情页**（AVMOO_JSON/AVSOX_JSON/1Pondo_JSON 地址见 §10.31）；**探测爬虫 base 剥探测路径统一走 `_probe_crawler_base(spec)`**（两边 rstrip("/")）。
- **TheMovieDB_JSON**：网络检测下拉独立一项（「聚合：电影/电视」），不依赖 API Key，检测/缓存徽标走检测项名键；`api_key=` 展示一律脱敏；共用逻辑在 `core/themoviedb.py`。见 §10.32。
- **LibreDMM 网页版刮削器已注册，勿删**（2026-12-01）：`hidden_in_ui()` 只作 JSON 兜底；检测探测同打 `/movies/IPX-535`；**且是有码番号组的兜底刮削源**（启用名单与该组各字段优先级 `type_field_config.site_prority` 两处都要有——运行时按字段取站是 `f_sites = [s for s in type_field_config.site_prority if s in type_site_set]`，只进启用名单永远不会被请求；存量由迁移 `_migrate_libredmm_youma_fallback` 补齐，用户删掉 JSON 版视为不要这一家、不硬塞回）。
- **JSON 通道「浏览器」按钮只打开 http(s) 地址**（2026-11-13）：新增 JSON 站默认直开 http(s) 不落临时文件（临时文件会被浏览器会话恢复成「无缘无故弹窗」）；分支站点名必须写 `Website` 枚举 value（大小写写错静默退回临时文件）。
- **JSON 刮削器字段必须与对应网页版对齐**（2026-11-13）：JSON 版结果与查看 JSON 展示都必须包含网页版能取到的全部字段，缺的从详情页 DOM 补。
- **JSON/网页刮削器配对解耦总原则**（2026-11-14 严规，适用全仓所有配对）：独立搜索番号、独立获取字段、独立下载图片（DOM/API/URL 拼接全在本文件内实现，绝不 import 对方通道的取值辅助函数）；**字段口径双向对齐**；查看 JSON 按钮复刻爬虫同款取数路径；一方改动绝不影响另一方。纯工具函数（`iso8601_minutes` 等）可跨文件调用。已验证配对清单见原文档（Caribbeancom/HEYZO/1Pondo/Pacopacomama/10Musume/MyWife/Prestige/TheJavDB/FC2/LibreDMM/Missav/JavFree/Madouqu）。
- **7 对官网网页版 = 界面隐藏的 JSON 兜底，勿改回可见**（2026-11-14 严规）：一律 `hidden_in_ui() -> True`，核心刮削能力全部保留；配对写进 `AIO_JSON_WEB_FALLBACK`；「检查演员缺失番号」只有 `actor_type == "官方网站"` 才补官网 JSON 版（清单即边界）。
- Heyzo：探测番号网页 HEYZO-3669 / JSON HEYZO-3980；API 优先 + SPA DOM 回退；时长秒数 ≥30 进 1 分钟、最低 1 分钟（DOM 取不到 runtime，仅播放器渲染后才显示）。
- **「素人番号」已改名「国产短剧」**（2026-12-17，`SUREN`→`DUANJU` 迁移自动升级）；默认名单 Huangguoai + JavDay + Lulubar；素人番号（SIRO-/300MIUM- 等数字前缀形）已并入有码组。
- **短剧书名号剧名提取与同名本地图片**（2026-12-17/18）：`series_name_from_file` 剥行首标签→区间标记→书名号剧名（集数取区间起点）；集数标记可紧贴汉字剧名；同名 jpg 直接作封面（竖图 poster/横图 thumb）；目录级二选一（按剧分组判定）；多集合并 `S01E01-E06`；剧级三张图网络优先 + 横图优先；黄果每集详情页刮削（串行锁防 429）；Same Number 共享对短剧停用。细则见 §10.38。
- **短剧输出结构口径（2026-12-17/18，emby/jellyfin 识别关键）**：识别四件套缺一不可——剧目录平铺（每集不建子目录）+ tvshow.nfo（`<tvshow>` 根不写 season/episode 占位）+ SxxEyy 文件名 + 每集 episodedetails（真实数字 + showtitle）；同名图片移动语义且仅国产短剧 + 正常/分离/更新模式消费；「生成剧集缩略图，本地缩略图优先」开关只对分集生效。详见 §10.40。
- **优先/兜底分组口径**（2026-12-17）：国产短剧 Huangguoai 优先组、JavDay/Lulubar 兜底组；「优先组拿到即不打兜底」七类共用（兜底组不进预取、字段拿到即 break、图片仅在优先组全失败时按需补）。见 §10.37。
- 下拉能力文案短词与候选区悬停全称解耦；官网能力文案「官网：有码/无码」不带 Official· 前缀；「Official·」前缀只在三个站点下拉保留。
- 「锁定类型」真相表 `models.SCRAPING_TYPE_SITE_FIELDS`；回退类型名单必须用有序 `get_type_sites()`（Website 枚举 hash 每进程随机化）。
- **ThePornDB 口径**：基址 `api.theporndb.net`，主域兜底仅在连接层失败/CF 挑战时一次；401 = Token 失效、403 = Token 有效无权限（哈希直查 403 退标题搜索）；判定与文案只在 `utils/theporndb_token.py`。
- 站点 API 坑：missav_api 的 Recombee 仅 POST；DMM Affiliate v3 必需 site/service/floor；madouqu 域名动态维护 24h 缓存；parsel `Selector.get()` 纯 JSON 返回 dict。
- 带语言段的入口地址先收敛成 `scheme://host` 再拼（missav 默认 `https://missav.live/cn`）。
- javdb 图源无水印：`tp.spfcas.com` 是 App 专用（单字节 XOR），`c0.jdbstatic.com` 带水印；解密集中在 `base/web.py`。
- 被墙站测试 `-m scripts.dev_proxy`（日本 IP 站 `--port 7891 --regions jp`）；连通性验证必须 curl_cffi impersonate。
- HTTP 4xx/5xx 错误串必须携带截断响应体（保留 `HTTP {status}` 前缀）。
- 番号归一化：前导单数字双重语义（studio 名单数字保留 vs DMM 预约版 9 前缀剥掉），改正则前 grep 全部分支。

## Windows 打包与发布

- 只有「字符串动态导入」才必须显式 `--hidden-import`（`test_build_hidden_imports.py` 哨兵锁定 ⊆ 关系）。
- 一体包硬失败后所有调用 `scripts/build.py` 的工作流必须先 `fetch_sr_tools`；内置资源查找 fail-loud；清理旧目录禁用 `rmtree(ignore_errors=True)`。
- EXCLUDED_MODULES 中 rich/typer 只供构建/CLI；Windows 上 curl_cffi.libs 需显式 `--add-binary`。
- **Release**：唯一工作流 `build-py315.yml`；推纯数字 tag 自动发版；只在公开仓库发 Release；重名先删后建；Windows zip 走 `package-trawl.yml`。发布目标/中转/护栏细则见 `docs/Development.md` §14。
- **Release 正文只能按文件写**（`--notes-file`；step output 有 128KiB 上限）。
- docs 同步 `sync-docs.yml` 按 diff 只同步改动文件。
- Actions 版本统一 `actions/cache@v6`。
- **workflow 的 pwsh 步骤末尾显式 `exit 0`（2026-12-21 定规）**：pwsh 脚本不写 `exit` 时，进程退出码沿用最后一条原生命令的 `$LASTEXITCODE`，后续 cmdlet（Test-Path/Write-Host 等）不会重置它——robocopy 的 1 是「复制成功」、`git diff` 的 1 等都会泄漏成「步骤失败」（CI 实测：打印「烘焙完成」后以退出码 1 结束）。凡步骤含原生命令：捕获其退出码自行判定后立即 `$LASTEXITCODE = 0`，步骤末尾 `exit 0`。
- **TRAWL 便携包解压即用铁律（2026-12-21 定规，强制）**：Trawl-Portable 压缩包解压后必须完全傻瓜式——双击 `trawl-start.bat` 直接用 camoufox 过 CF 墙，双击 `trawl-close.bat` 一键关闭全部 camoufox 进程/Redis/bun 等关联程序（close.bat 五步兜底+按需提权已具备，无需改动）；不允许任何下载、安装、手动复制步骤。实现口径：浏览器本体打包在包根 `camoufox\` 目录（禁用旧 `.cache\camoufox` 路径），启动脚本把 `%LOCALAPPDATA%\camoufox\camoufox\Cache` junction 到包内目录；运行期禁止任何播种/复制（seed 变量显式清空、workflow 打桩 pool.ts prepareBundledCache 为空实现且禁止恢复）；禁止设 `CAMOUFOX_INSTALL_DIR`/`CAMOUFOX_EXECUTABLE_PATH` 指向包内（fingerprint.ts 按 fonts\windows 子目录判断，平铺布局会让指纹池退化成只剩 Linux）；GeoIP/fpgen/自带插件（addons/UBO）随构建进包并有自检；bat 必须带 junction 逻辑与自愈（删除/悬空自动重建、同版本真目录替换清理、异版本用户自装保留），禁止回退「缺构建即报错」老设计。机制细则见 `docs/Development.md` §14。
- **TRAWL 每次打包取最新版（2026-12-21 定规）**：不用 actions/cache 缓存烘焙产物，每次从零烘焙；`camoufox sync` → `set official/prerelease` → `fetch` 取频道 latest（发布全在 prerelease 频道，一次装齐浏览器+GeoIP+fpgen）；与 trawl 锁定的 camoufox npm 包 interface 不兼容时自动回退 pinned（`set --release`+`fetch`）并告警；自检必须验证 launchOptions 解析的 exe 属于 active_version 指向的构建目录（防静默回退）。
- **TRAWL bat 编码与引导块纪律（2026-12-21 定规）**：仓库模板 UTF-8+chcp 65001，打包时 workflow 统一转 GBK+chcp 936；**bat 必须 CRLF 行尾**——cmd.exe 解析 LF-only 的批处理会错乱（rem 注释被当命令执行、后续行被拦腰截断），仓库 .bat 的 blob 就是 LF，故 workflow 写包时强制归一为 CRLF、`.gitattributes` 另钉 `*.bat text eol=crlf`，不依赖 runner 的 autocrlf；两个 bat 顶部必须带**纯 ASCII** 引导块（记录原代码页→chcp→`cmd /d /c "%~f0" gbk %*` 重启自身）——引导块里出现任何中文字节就等于让宿主用错误代码页解码引导块本身，恰好破坏它要保证的那件事（故引导块内只许 ASCII 注释）；bat 按 cmd 进程**启动时**的代码页解码、运行中 chcp 对已启动进程不生效，CI/非中文系统下不 respawn 的 GBK 正文会漂移；**`--check-cache` 自检门禁必须放在文件首个中文字节之前且该区段纯 ASCII**，门禁才与宿主代码页无关；workflow 的 chcp 替换须用正则 `chcp \d+ >nul` 覆盖模板全部 chcp 行（别只匹配 65001）；**workflow 写包后必须校验包内 bat 与包布局一致**（须声明 `CAMOUFOX_CACHE_ROOT=%~dp0camoufox` 且无裸 LF），否则中止并提示先同步 scripts/windows——本仓 scripts/windows 与公开仓断链时（公开仓仍探 `.cache\camoufox`），自检会去不存在的目录找文件并误报「缺 fpgen\values.dat」。禁止把 GBK 版回传仓库。

## 版本号与配置迁移

- **改代码就把 `consts.py::LOCAL_VERSION` 改成当天 `YYYYMMDD`**（2026-10-23）。同步点与流程见 `docs/Development.md` §13。
- **`config_version` 永久固定为 2**，不能再当迁移判据（结构性判据 `_SEPARATE_MODE_KEYS`）。
- 已删除的符号别照记忆去找（`Config.factory_defaults()` 等）；取「字段声明层默认值」只能遍历 `Config.model_fields`，**绝不能用 `Config().model_dump()`**。
- 撤销范围不明的工作区改动一律 `git revert --no-commit <sha>`。
- **功能开关类配置项不得充当「逃生通道」过滤器**：「当前配置」下拉必须列出目录下每一个 `.json`。
- **配置加载路径上的对象构造必须「无前置条件」**：可选功能（LLM/Emby/同步）的凭据永远不能是启动前置条件（缺凭据就不构造客户端）。
- 用户在安装目录自维护的 `actor.json`/`default.json` 等是独立配置，不是出厂数据。
- 手工改用户真配置按字节级单行替换（无 BOM、纯 CRLF），改完回验。

## 视频模式与伴生文件

- **视频模式固定「搬视频 + 删伴生文件」**：`move_movie` → `organize.delete_companion_files`（按归属索引删）→ 删空目录；索引不可用时回退固定路径清理；软/硬链接模式不删。
- 正常/分离/更新的伴生搬移走 `deal_old_files(index=...)`（返回三元组，`ok=False` 表示已回滚）；`move_sub`/`move_torrent`/`move_bif` 只服务读取模式残留分支。
- **索引必须在任何文件被搬走之前建好**（`_prepare_organize_index`）；别改成按目录懒建（同目录并发会误判归属）。系统目录不进索引。
- **番号 ↔ 伴生文件关联只在 `core/file_association.py`**；`core/organize.py` 只留移动计划+事务+回滚。
- **补全模式「先搬后补」顺序不能反**；已在成功输出目录内的走 `complete_inplace_locked`。
- 补全模式选项 2026-10-23 已收敛；仍保留的已知冲突只有「按更新模式重新整理分类」。
- 「重新下载封面图片等文件」不存在「重下不打水印」缺陷（新图写出即复位 `*_marked`），别加 `READ_DOWNLOAD_AGAIN` 条件。

## 通用纪律

- **启动外部进程的成败判据用「功能端点应不应答」，不用「我启动的 PID 是否还活着」**（2026-12-03）：Edge 会自重启/profile 锁接管秒退（退出码 21），`poll()` 判死会误报；自己指定端口 + 探功能端点，端点应答 = 活着。
- **清理外部进程树按「实际持有者」反查**（`netstat -ano` 找端口持有者 PID 再 `taskkill /T /F`）；「启动 PID 已退出」不等于「不用杀」。
- **外部进程 stderr 不要丢进 DEVNULL**（落盘 + 失败时取尾部拼报错 + 带退出码）。
- **性能基准必须预热后再计时并取多次中位数**（单次计时会得出方向相反的结论）。
- **替换第三方算法实现时「数学等价」不等于「输出等价」**（2026-12-03）：凡下游有布尔比较的算法必须按位对齐原实现（换同一条浮点运算路径），验收覆盖退化输入（纯色/1×1/灰度/RGBA）。
- **去重类判定必须以下标为准，不按路径值**（同一路径可能传入多次）；读不到/解不出的输入一律按「保留」处理不当重复删。
- **图片去重分两层两个模块**（2026-12-03 定规）：`utils/exact_dedupe.py`（SHA1 精确层）+ `utils/perceptual_hash.py`（phash 感知层），剧照去重按「先精确后感知」两阶段串联；两层只算重复不做删除。测试素材不能用随机噪声（对 JPEG 压缩极敏感），阈值断言直接用构造的哈希。
- 把常量/枚举值当判据时，改那个值必须连带 grep 所有读它的地方；没有幂等保护的迁移就是定时炸弹。
- 写死数字前 grep 代码核实（高频漂移锚点：默认网站源顺序、代理域名列表、命名变量表、设置 Tab 名、字段优先级数、演员库列、指纹池、主窗口行数）。
- 长时间任务：后台终端 + checkpoint 断点续传 + 分批落盘；进度看落盘文件不看终端日志。
- 功能移除类需求先调研证据；用户转述与代码证据矛盾时以代码为准。
- **软件设置的每个开关都是独立功能模块**（2026-12-02 定规，2026-12-19 扩为完整口径）：十三组设置的判定逻辑只允许一处实现，统一门面 `core/settings.py`；判定函数尽量纯（缺省读 `manager.config` 可显式覆盖）；旧入口薄封装转调；`core/` 不反向依赖 `tools/`（延迟导入）。模块表见 `docs/Development.md` §3.9。
- **功能模块拆分完整口径：一个功能模块 = 一个独立模块或文件，大模块内的小模块也是独立模块或文件，大模块与小模块之间相互独立、互不影响、互不引用、互不统属**（2026-12-19 用户定规）：适用十二处——刮削模式七模式、网站偏好三档（`preference/{field,speed,single}.py`）、类型刮削网站八档+锁定类型（`type_sites/{official,youma,wuma,fc2,oumei,guochan,duanju,dongman,lock}.py`）、下载三组十九枚开关（`download/switches/`）、命名视频/短剧两组七子项（目录名/文件名/标题名/排序标题/防屏蔽字符/未知演员/模板预览）、翻译引擎六种（`engines/{google,bing,baidu,deepl,deeplx,llm}.py`）、设置十三大分组、软件工具页九项（`core/tool_page/`）、演员管理各功能（`core/actor/`）、信息管理三项（`core/nfo_library/{batch,save,crop}.py`）。同层模块彼此零 import（源码级断言），共用小件只放 `_base.py` 底座，跨模块查询由包 `__init__.py` 汇总。见 `docs/Development.md` §10.46。
- **打日志一律走统一门面 `mdcx/logger.py`**（2026-12-24 定规）：所有模块（含以后新加的功能）写 `from mdcx.logger import log_text, add_detail_log, log_traceback` 打日志，按语义可选分级函数 `log_info/log_success/log_warning/log_error/log_debug`；**不再直接导入 `log_console` 与 `signals` 的日志方法**（`with_site_prefix`/`strip_leading_indent` 工具与 `stop` 标志仍走原模块）。标准 logging 的 WARNING+ 经 main.py 启动时 `install_logging_bridge()` 自动进 UI 日志页，无需逐文件改写。测试捕获日志 patch `mdcx.log_console.log_console` 单例方法；初始化链上的极底层模块顶层导入 logger 会成环，只能函数体内延迟导入。API 表与坑位见 `docs/Development.md` §10.49。
- **Development.md 章节编号纪律：没有编号的章节必须加上编号，以后每次修改产生新章节都自动加上编号**（2026-12-19 用户定规）：所有 `##`/`###`/`####` 章节都要有编号；新增章节在当前最大编号后顺延，不插入既有编号之间、不复用旧编号；编号漂移（重复/跳跃/缺失）出现时当场修复，并同步文首「章节索引」与全仓代码/测试注释里的引用（当前引用点：`tools/actor_search/common.py` §10.22、`scripts/parse_dump.py` §10.42）；删空后留下的编号空洞保留不重排。见 `docs/Development.md` §10.45。
- **七种刮削模式各自独立成模块、彼此零依赖**（2026-12-02 定规）：`core/scrape_modes/modes/` 七个文件只依赖 `_base.py` 底座，跨模式查询由 `modes/__init__.py` 汇总；同构接口 `is_active()`/`is_selected()`/`rules_active()`/`uses_companion_index()`；`config/extend.py` 模式判定只能是薄封装转调且函数体内延迟导入；模式值只在 `config/extend.py` 定义一处。回归 `tests/core/test_scrape_mode_modules.py`。
- **模式判定从「元组成员」改成「or 链」时必须显式加括号**（`and` 优先级高于 `or`）；改写后用 AST 扫一遍「or 链混 and」。
- **「刮削目录/刮削模式/刮削网站」三组模块的坑**（2026-12-02）：`eff_*` 是低层唯一实现不要重复实现；`update_mode` 空串不能兜底成 "c"；`thread_number` 原样返回不夹逼；分离模式四组开关「分离取右侧、否则取左侧」，视频目录侧删空目录永远走左侧。
- **归属索引拿不到时行为必须更保守（少搬少删）**（2026-12-02）：适用条件判据是「伴生文件目标目录是否与源目录相同」；建不出来退按目录缓存的单目录索引；视频模式删除失败管理员权限重试一次后并入失败列表。见 §10.36。
- **共用功能/方法必须单独成文件或函数**（2026-10-27）：出现第二处就抽出来；旧入口薄封装转调；改共用实现前 grep 全部调用点。
- **xlsx 导出列宽纪律**（2026-11-18）：写入值 = 显示设定值 + `WPS_COLUMN_WIDTH_OFFSET`（0.78），统一导入常量禁止手抄。见 §10.13。
- **FC2/个摄番号必须兼容 `FC2-` 与 `FC2-PPV-` 两种写法**（2026-11-15）：输入双写都识别、输出统一 `FC2-{digits}`。见 §3。
- **刮削模式值全表**：1 正常 / 2 分离 / 3 视频 / 4 更新 / 5 读取 / 6 整理 / 7 补全。改动模式必须同步的清单见原文（config/extend、load/save_config 映射、.ui 单选项、core/file.py 模式元组、scraper 排除、init 提示词、使用说明）。

## 日亚 ASIN 数据库

- **日亚图片仅限有码番号/官方网站**（2026-11-20）：门禁与复核口径见 §3.5 与「站点与网络」。
- 证据强度：tenhow cid 结构化映射 > EAN/JAN 条码 > 标题 NFKC 系列互含 > 图像相似度（三阈值只能兜底）。
- 软校验：条码/EAN 与 ASIN 库命中免验；软匹配走三步链（cid 旁证 → 标题门 + 真合集词一票否决 → 图像兜底）；演员名兜底是错挂重灾区。
- 出厂库合并：同番号覆盖用户库 5 列、用户独有保留、出厂独有追加；出厂库更新须用户明确确认。
- cid → 番号规则 `^(\d*)([a-z]+)(\d+)([a-z]?)$` → `系列大写-{int:03d}`；离线索引 `resources/userdata/tenhow_asin_cids.json`。
- 工程散点：数据治理前先 Counter 关键列识别导入批次残留；openpyxl 迭代中 `delete_rows` 会跳行（读出→去重→清空重写）；**合并判定禁用 or 链**（短路吞判定值）；外部 API 错误码取响应原文字面值。

## 拆包与稳定性纪律（2026-11-23 确立，强制）

> 来源：`actor_sources.py` 拆包审查暴露的 12 类问题。提交前执行清单见 `docs/Development.md`「拆分审查纪律检查清单」。

**架构（D1–D5）**
1. **依赖必须单向**：共享层 ← 每站实现 ← 组合根 ← 兼容门面；站点模块禁止 import 门面；循环依赖一律不允许。
2. **禁止运行时自举**：注册表/符号表必须是静态源码；禁止 `exec`、读临时文件、`git show`/`subprocess` 拼代码、importlib 扫目录。
3. **兼容门面必须与实现层共用同一模块对象**（`sys.modules[__name__] = impl`），禁止 `globals().update()` 造副本；别名在 `TYPE_CHECKING` 中 re-export。
4. **运行时注入的符号必须显式登记**（`_REGISTERED_FETCHERS` 逐项列全），禁止 `globals()` 扫描自动收集。
5. **新增站点必须同步三处**：实现文件、组合根登记、测试。

**代码搬迁（D6–D9）**
6. **搬迁必须做规范化 AST 逐符号等价核验**，差异清单逐条解释；关键业务口径注释人工回填。
7. **禁止把函数内局部变量升格为模块属性赋值**（会覆盖标准库模块、并发串页）。
8. **外部响应先验类型再用**（逐层 isinstance，int() 兜 TypeError/ValueError）。
9. **并发与翻页必须兜底**（gather 带 `return_exceptions=True` 逐项过滤；翻页受 `_out_of_time()` 与页数上限约束）。

**测试与门禁（D10–D12）**
10. **结构哨兵必须可移植且有实质断言**（基于 `__file__`；禁止空断言）；monkeypatch 一律打公共入口。
11. **提交前门禁必须全绿**（check.py + 受影响测试集）；文档与真实架构同步。
12. **回归判定必须对照基线**：Windows 串行全量 pytest 约 94% 因 Qt 析构 127 退出，用 `-n 4` xdist；既有环境失败隔离复现后判定，不得误判为回归。
