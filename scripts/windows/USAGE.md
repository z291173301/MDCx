# TRAWL Windows 便携版使用指南

## 快速开始

### 1. 下载

从 [Releases](https://github.com/z291173301/MDCx/releases) 下载最新版本的 `trawl-portable-*-windows.zip`

### 2. 解压

```powershell
# 建议解压到 Program Files 或用户目录
Expand-Archive -Path "trawl-portable-1.4.0-windows.zip" -DestinationPath "C:\Tools\"
cd C:\Tools\trawl-portable-1.4.0-windows
```

### 3. 启动

双击 `start-trawl.bat`

**首次启动**会：
- 检查 Bun 运行时（如有需要运行 `download-bun.bat`）
- 校验依赖完整性（优先使用包内自带源码，完全离线）
- 检查 Camoufox 浏览器（从包根 `camoufox` 目录加载，启动时以目录联接直接使用包内本体，不复制不下载）
- 启动服务，监听 `http://localhost:8191`

**预期输出**：
```
[api] TRAWL starting on :8191  (pool: 1 browsers)
[api] session cache connected  (Tier 2 fast-path enabled)
```

## 配置 MDCx

1. 打开 MDCx → 设置 → 网络
2. 在 "外部CF服务" 输入框中填写 TRAWL 服务地址：`http://localhost:8191`
3. 右侧后端类型保持默认 `trawl`（走 TRAWL 原生 `/scrape` 接口）
4. 保存设置

> **注意**：请填写 TRAWL 的**根地址**（如 `http://localhost:8191`），**不要**填写 `/v1` 路径。
> MDCx 会在本地自动拉起协议适配层，把内部请求翻译成 TRAWL 的 `/scrape` 接口，
> 填 `/v1` 反而会导致健康检查失败（MDCx 检测的是 `/cookies`/`/html`/`/mirror` 端点）。

> 若你用的是原生 **FlareSolverr**，在后端类型下拉框选择 `flaresolverr`，
> 适配层会改走 FlareSolverr 的 `POST /v1` 兼容接口。

## 稳定性优化

### 内置 Redis（自动生效）

便携包已内置 Redis，`start-trawl.bat` 启动时自动拉起（端口 6380），为 TRAWL 启用
**Tier 2 会话缓存**：同一域名第二次起的请求复用已解出的 cf_clearance cookie，不再重复
解挑战，显著提升速度与稳定性。启动日志出现
`session cache connected (Tier 2 fast-path enabled)` 即生效。

### 内置补丁（自动生效）

便携包源码打包时已应用 `goto-timeout.patch`，把 TRAWL Tier3/4 的页面加载
超时上限从 30s 提升到 90s，改善 JS 渲染站点（如 lulubar 搜索页）的挑战通过率。
`start-trawl.bat` 启动时还会调用 `goto-apply-patch.ps1`，对未应用补丁的源码
（如用户单独 clone 的源码）兜底应用；已应用或无法应用时自动跳过。

补丁由 `goto-apply-patch.ps1` 统一处理，它是尽力而为的，不会因补丁失败而中断启动：

1. 先用 `git apply` 精确应用 `goto-timeout.patch`。
2. 上游一旦重构 tier 代码导致补丁不适用（v1.8.0 已把 goto 逻辑从 `3.ts`/`4.ts`
   挪进 `tiers/browser.ts`，旧补丁会失效），就自动改为按规则改写 tier 源码中所有
   `Math.min(..., 30_000)` 形式的页面导航超时上限。
3. 两种方式都失败时按原版运行，仅打印 `[WARN]`，TRAWL 仍可正常工作。

### 浏览器池

默认 `BROWSER_POOL_SIZE=2`（稳定性/内存折中）。内存充裕可编辑 `.env` 提高（如 3），
内存紧张可降到 1。

> 若内置 Redis 启动失败（端口被占用等），TRAWL 会以无缓存模式运行，功能不受影响，
> 只是每个域名首次请求较慢。

## API 端点

| 地址 | 说明 |
|------|------|
| `http://localhost:8191/` | 首页 |
| `http://localhost:8191/health` | 健康检查 |
| `http://localhost:8191/v1` | FlareSolverr 兼容 API |
| `http://localhost:8191/scrape` | 原生 API |

### 测试示例

```bash
# 健康检查
curl http://localhost:8191/health

# 测试 Cloudflare 绕过
curl -X POST http://localhost:8191/v1 `
  -H 'Content-Type: application/json' `
  -d '{"cmd":"request.get","url":"https://lulubar.co","maxTimeout":60000}'
```

## 常见问题

### Q: 启动失败，提示 "Bun not found"？
A: 运行 `download-bun.bat` 下载 Bun 运行时

### Q: 启动失败，提示 "Camoufox not found"？
A: 
1. 检查包根 `camoufox` 目录是否存在
2. 如不存在或缺少 `browsers\<repo>\<version>\camoufox.exe`，说明解压不完整，请重新完整解压便携包
3. 手动补救：删除 `%LOCALAPPDATA%\camoufox` 后重启，启动脚本会重新建立目录联接指向包内 `camoufox`

### Q: 启动失败，提示 "browser launch exceeded 90000ms"？
A: 旧版包在启动窗口内联网下载浏览器导致超时。新版包已把浏览器构建
（`browsers/<repo>/<version>/`）、GeoIP 数据库（`geoip/mmdb/`）、指纹模型（`fpgen/`）与自带插件随包烘焙，
启动脚本把 `%LOCALAPPDATA%\camoufox\camoufox\Cache` 以目录联接直接指向包根 `camoufox` 目录：
启动的就是包内本体，不复制、不联网下载、全程离线。
若仍遇到：确认包根 `camoufox/browsers/<repo>/<version>/camoufox.exe` 存在；
或删除 `%LOCALAPPDATA%\camoufox` 后重启（启动脚本会自动重建联接）。

### Q: 启动脚本怎么自检内置缓存？
A: `trawl-start.bat --check-cache` 只校验包根 `camoufox` 里能否解析出浏览器构建、
GeoIP 数据库与指纹模型，不启动任何服务，退出码 0 表示通过。打包流程用它对成品包
做端到端门禁，避免"构建期通过、运行期失败"。失败时会逐项列出缺什么，
并打印它实际探测的目录（`[CHECK] PROBED ROOT`）。

### Q: 不用了，怎么彻底删除整个目录？文件删光了但目录删不掉？
A: 双击 `trawl-uninstall.bat`（一键停服并删除整个目录：先停 API/Camoufox/Redis，
再清只读属性，用 robocopy 镜像对付 node_modules 超长路径；仍被占用时注册重启删除）。
手动删注意两点：先跑 `trawl-close.bat` 停掉隐藏的 Redis/API 进程，并关闭指向该目录的
资源管理器窗口和终端（它们占着目录句柄，空目录也删不掉）。

### Q: 端口 8191 被占用？
A: 编辑 `.env` 文件，修改：
```
PORT=8192
```
然后更新 MDCx 配置为 `http://localhost:8192/v1`

### Q: 启动慢（>2分钟）？
A: 正常。首次启动需：
- 加载 Camoufox 浏览器 (~30s)
- 预热浏览器池 (~30s)
- 建立 Redis 连接 (~5s)

### Q: 内存占用高？
A: 编辑 `.env`，减少浏览器池：
```
BROWSER_POOL_SIZE=1
```

## 目录结构

```
trawl-portable-1.5.0-windows/
├── start-trawl.bat          # 启动脚本
├── download-bun.bat         # Bun 下载脚本
├── goto-timeout.patch # 稳定性补丁（Tier3/4 超时 30s→90s）
├── goto-apply-patch.ps1    # 补丁应用脚本（git apply + 规则兜底，尽力而为）
├── README.md                # 本说明
├── .env                     # 配置文件
├── .env.example             # 配置示例
├── bun/                     # Bun 运行时 (~50MB)
│   └── bun.exe
├── redis/                   # 内置 Redis（会话缓存，自动启动）
│   └── redis-server.exe
├── camoufox/                  # Camoufox 浏览器（~700MB：browsers\ 浏览器构建 + geoip\ + fpgen\ + addons\ 自带插件）
│   └── browsers/            # 启动时以目录联接直接使用本体，不复制不联网
├── apps/                    # TRAWL 源码（api 应用）
├── packages/                # TRAWL 源码（共享包）
└── node_modules/            # 依赖（各应用局部依赖在 apps/api/node_modules）
```

## 系统要求

- **OS**: Windows 10/11 (x64 或 ARM64)
- **RAM**: 2GB 可用内存
- **Disk**: 1GB 空间
- **Network**: 稳定连接（浏览器随包附带，启动全程离线）

## 更新版本

1. 下载新版本 zip
2. 备份 `.env` 配置
3. 解压覆盖原目录
4. 恢复 `.env` 配置

## 许可

- TRAWL: AGPL-3.0
- Bun: MIT
- Camoufox: MIT

---

原版项目: https://github.com/germondai/trawl
打包维护: https://github.com/z291173301/MDCx
