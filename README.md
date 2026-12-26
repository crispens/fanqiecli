<div align="center">

<img src="assets/logo.svg" width="80" alt="番茄CLI fanqiecli" />

# 番茄CLI · fanqiecli

**番茄小说下载器 & 免费在线阅读器** —— 网页书城阅读器 + 免依赖跨平台单文件 CLI + AI Agent 原生 Skill。
支持番茄免费小说搜书、看目录、在线沉浸阅读与整本批量导出 TXT；**不依赖模拟器、不装 App、不做字体反混淆**，全部接口直出明文。

**Fanqie Novel Downloader & Web Reader (Tomato Novel CLI)**: read Chinese web novels online in any browser,
or install a zero-dependency single-file CLI (`fanqie`) for macOS, Linux, and Windows with `--json` pipelines and built-in AI Agent `SKILL.md`.

<p>
  <a href="https://fanqiecli.com?utm_source=github&utm_medium=readme&utm_campaign=fanqiecli">
    <img src="assets/badges/cta-live.svg" height="34" alt="在线体验 fanqiecli.com" />
  </a>
  &nbsp;
  <a href="#一键安装-cli">
    <img src="assets/badges/cta-cli.svg" height="34" alt="一键安装 CLI" />
  </a>
  &nbsp;
  <a href="#架构">
    <img src="assets/badges/cta-arch.svg" height="34" alt="查看系统架构" />
  </a>
</p>

<p>
  <img src="assets/badges/version.svg" height="20" alt="version v1.5.0" />
  <img src="assets/badges/status.svg" height="20" alt="status online" />
  <img src="assets/badges/platform.svg" height="20" alt="CLI macOS Linux Windows" />
  <img src="assets/badges/agent.svg" height="20" alt="AI Agent SKILL.md Ready" />
  <img src="assets/badges/license.svg" height="20" alt="license CC BY-NC / MIT" />
</p>

<sub>非官方项目，与番茄小说 / 字节跳动无任何关联。</sub>

</div>

![番茄CLI 首页书城与热搜榜界面](assets/screenshots/hero-home.png)

---

## 这是什么

传统想把长篇网文留存到本地离线阅读，或让 AI 辅助总结设定与长文内容，往往要面对三座大山：App 封闭无法导出、网页端字体混淆乱码、自己搭爬虫还得折腾模拟器或 Python 环境。

**番茄CLI（fanqiecli）**把阅读、下载与 AI 协作收口为同一套极简体验：**打开网页就能沉浸阅读与整本导出；终端装一个单文件二进制即可离线并发下载；一行命令还能把 `SKILL.md` 直接挂载给你的 AI Agent。**

| 传统做法 | 番茄CLI（fanqiecli） |
|---|---|
| 装模拟器、抓包、配 Python 虚拟环境与字体映射 | **零依赖单文件二进制**，或打开网页即用，明文直出无乱码 |
| 单线程慢慢爬，几千章下到一半断了重来 | **24 并发 + 章节级本地缓存（`./fq_cache`）**，随时中断秒级续传 |
| 只能手工翻页，很难接入脚本或自动化工作流 | 原生 `--json` 管道输出，附带 Shell / Python 集成示例代码 |
| AI 助手看不到书单和章节内容，需要手动复制粘贴 | 内置标准 `SKILL.md`，一行命令接入 Claude Code / Codex / Cursor / Antigravity |

**实测吞吐**：4052 章、874 万字超长篇整本并发下载实测 **146.5 秒**（约 27.7 章/秒），零失败、纯 UTF-8 明文 TXT 落盘。

---

## 三步上手

| ① 打开网页或安装 CLI | ② 搜书与查目录 | ③ 沉浸阅读或并发导出 |
|---|---|---|
| 浏览器直达 **[fanqiecli.com](https://fanqiecli.com)**，或在终端一行命令安装独立单文件 `fanqie` 二进制（自动校验 SHA256）。 | 按书名 / 作者搜索、浏览书城热搜榜与分类，查看完整分章目录、书籍元数据与书内全文检索。 | 在线多纸张主题沉浸阅读（支持键盘切章与下一章预加载），或按整本 / 指定章节区间并发导出 TXT。 |

---

## 一键安装 CLI

无需安装 Python、pip 或浏览器环境，自动识别操作系统与 CPU 架构并校验 SHA256：

### macOS / Linux

```sh
curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh
```

### Windows（PowerShell）

```powershell
irm https://api.fanqiecli.com/api/cli/install.ps1 | iex
```

> 1.3.0 起匿名使用统计默认开启。运行 `fanqie telemetry off` 可关闭，运行 `fanqie telemetry` 查看状态和数据范围，详见[使用手册](docs/cli.md)。

> 离线 / 自托管也可直接运行本仓库内的 [`scripts/install.sh`](scripts/install.sh) 或 [`scripts/install.ps1`](scripts/install.ps1)，安装前可通过 `FANQIE_INSTALL_DIR` 自定义安装目录。各平台预编译二进制状态可在 **[fanqiecli.com/cli](https://fanqiecli.com/cli)** 实时查看。

### 常用命令速览

```bash
fanqie --version                             # 检查版本
fanqie search "十日终焉" --pages 2            # 搜索书籍（加 --json 输出结构化数组）
fanqie search "十日终焉" --pick               # 交互式输入序号直接整本下载
fanqie search 7143038691944959011 --json     # 按书籍 ID 精确搜索
fanqie search "https://fanqienovel.com/page/7143038691944959011"
fanqie info 7143038691944959011              # 查看书籍详情（字数、评分、状态、简介）
fanqie chapters 7143038691944959011 --limit 20
fanqie chapter 7173216089122439711 --limit 500
fanqie reviews 7143038691944959011 --pages 2 --json     # 书评与评分
fanqie comments 7143038691944959011 7173216089122439711  # 本章有段评的原文段号和条数
fanqie comments 7143038691944959011 7173216089122439711 --para 65 --json  # 段评正文
fanqie download 7143038691944959011          # 自动以书名命名，默认共享 ./fq_cache
fanqie download 7143038691944959011 --start 1 --end 50 -w 24
```

评论查询默认通过 `https://api.fanqiecli.com` 读取公开内容，按需发送书籍 ID、章节 ID、段号和分页参数。关闭匿名使用统计后仍需发送这些查询参数。可用 `FANQIE_COMMENTS_API` 指定自托管服务根地址，例如 `http://127.0.0.1:8092`。

完整命令参数、JSON 输出字段与管道技巧见 **[CLI 完整手册](docs/cli.md)**；可直接运行的 Shell / Python / Agent 集成脚本见 **[`examples/`](examples/README.md)**。

---

## AI Agent 一键接入

`fanqie` 二进制内置了标准化的 [`skills/fanqie-cli/SKILL.md`](skills/fanqie-cli/SKILL.md)。安装 CLI 后，只需一行命令即可将其挂载到主流 AI 编程助手，之后直接用自然语言让 Agent 搜书、查目录、读章节或导出区间 TXT：

```bash
fanqie skill --install antigravity   # ~/.gemini/antigravity/skills/fanqie-cli/SKILL.md
fanqie skill --install claude        # ~/.claude/skills/fanqie-cli/SKILL.md
fanqie skill --install codex         # ~/.codex/skills/fanqie-cli/SKILL.md
fanqie skill --install cursor        # ~/.cursor/skills/fanqie-cli/SKILL.md
fanqie skill --install project       # ./.agents/skills/fanqie-cli/SKILL.md（项目级共享）
```

如需在自研 Agent 中做 Function Calling / Tool Use 集成，可直接复用 **[`examples/04_agent_tool_wrapper.py`](examples/04_agent_tool_wrapper.py)**，详细配置见 **[AI Agent 集成指南](docs/agent-skill.md)**。

![CLI 一键安装与 AI Agent Skill 挂载界面](assets/screenshots/cli-agent.png)

---

## 功能一览

| 模块 | 能力 |
|---|---|
| 书城与发现 | 首页今日精选、男女频与 12+ 题材分类筛选、实时热搜榜与热门标签、完结/连载状态过滤 |
| 搜索与联想 | 书名/作者关键词搜索、多页翻页去重、输入实时联想词、书单结果一键阅读/目录/下载/导入 Agent |
| 书籍详情与目录 | 全量分章目录（百章区间快速切换 + 倒序 + 章节名筛选）、书内全文关键词检索、相关书籍推荐 |
| 书评与段评 | 书籍详情页查看书评和评分，阅读器点段末气泡查看原文和段评。支持本章段评索引、继续翻页和隐藏气泡 |
| 沉浸式阅读器 | 多纸张护眼主题（浅色/深色/羊皮纸等）、字号与行距调节、快捷键切章（`←`/`→`/`M`/`A`）、下一章预加载、单章导入 Agent |
| 并发下载与续传 | Web 端 SSE 实时进度推送导出 TXT；CLI 支持 24 线程并发、整本或 `--start`/`--end` 区间下载，章节级 `./fq_cache` 断点续传 |
| 跨平台单文件 CLI | 独立编译可执行文件（免 Python / pip），支持 macOS / Linux / Windows，原生 `--json` 管道输出与 `--pick` 交互下载 |
| AI Agent 生态 | 内嵌 `SKILL.md` 一键挂载 5 大 Agent 目录；Web 端每本书与每一章均支持「导入 Agent」一键生成上下文提示词 |

---

## 界面预览

### 桌面端

<table>
<tr>
<td width="50%"><img src="assets/screenshots/search.png" alt="搜索发现与结构化书单" /></td>
<td width="50%"><img src="assets/screenshots/detail.png" alt="书籍详情、分章目录与 CLI 下载命令" /></td>
</tr>
<tr>
<td align="center"><sub>搜索发现 · 热门标签、多维书卡与一键导入 Agent</sub></td>
<td align="center"><sub>书籍详情 · 百章区间导航、书内全文搜索与 CLI 命令复制</sub></td>
</tr>
<tr>
<td width="50%"><img src="assets/screenshots/reader.png" alt="沉浸式多主题阅读器" /></td>
<td width="50%"><img src="assets/screenshots/cli-agent.png" alt="CLI 安装与 AI Agent 挂载中心" /></td>
</tr>
<tr>
<td align="center"><sub>沉浸阅读器 · 明文排版、快捷键切章与预加载</sub></td>
<td align="center"><sub>CLI &amp; Agent 中心 · 跨平台二进制分发与一键挂载 Skill</sub></td>
</tr>
</table>

### 移动端

<p align="center">
  <img src="assets/screenshots/mobile-home.png" width="240" alt="移动端书城首页" />
  &nbsp;&nbsp;&nbsp;
  <img src="assets/screenshots/mobile-reader.png" width="240" alt="移动端沉浸阅读器" />
  <br />
  <sub>移动端：390px 宽度下完整适配，含底部导航栏与移动端阅读排版</sub>
</p>

> 界面截图中出现的书名、封面海报、作者名及章节片段，其著作权归原权利方所有，仅作产品界面示意。

---

## 本仓库包含的内容

本仓库是 **番茄CLI（fanqiecli）** 的官方开源展示与 CLI 使用仓库，聚焦「**即拿即用的安装脚本、Agent Skill、CLI 实战调用示例与完整产品文档**」：

```text
fanqiecli/
├── README.md                        项目全景介绍（本页）
├── scripts/
│   ├── install.sh                   macOS / Linux 一键安装脚本（含 SHA256 校验）
│   └── install.ps1                  Windows PowerShell 一键安装脚本（自动配置 PATH）
├── skills/
│   └── fanqie-cli/SKILL.md          标准化 AI Agent Skill 定义文件
├── examples/                        基于 `fanqie` 二进制的零依赖实战示例
│   ├── 01_quick_start.sh            Shell 完整工作流演示
│   ├── 02_search_and_download.py    Python 结构化搜索、评分筛选与区间下载
│   ├── 03_batch_bookshelf.py        批量书单自动化导出（共享续传缓存）
│   └── 04_agent_tool_wrapper.py     OpenAI / Anthropic Function Calling 封装示例
├── docs/
│   ├── cli.md                       CLI 完整命令参考与 JSON 输出规范
│   └── agent-skill.md               AI Agent 集成与 Prompt 最佳实践
└── assets/                          Logo、自托管 SVG 徽章、架构图与实机截图
```

> 注：核心协议客户端实现、Web 前后端源码与线上运维配置维护在独立私有仓库，本仓库不提供协议逆向细节或服务端源码。

---

## 架构

![番茄CLI 系统架构图](assets/diagrams/architecture.svg)

四个关键工程取舍：

1. **三端共享一套语义**：Web 站点、单文件 CLI 与 AI Agent 围绕同一套 `book_id` / `item_id` 标识协作；Web 页面上的「导入 Agent」与 `fanqie download` 命令可直接衔接到本地终端执行。
2. **单文件分发，零运行环境负担**：CLI 编译为平台原生单文件可执行程序并内嵌 `SKILL.md`，用户与 AI Agent 无需装 Python、无需管虚拟环境、无需配浏览器驱动。
3. **章节级落盘缓存（`./fq_cache`）**：按书籍与章节粒度持久化明文缓存，下载中断或网络抖动后重跑自动跳过已拉取章节；本地运行 Web 服务与 CLI 共享同一缓存目录。
4. **前后端分离 + 边缘托管**：静态前端托管于 Cloudflare Pages 全球分发，动态接口与 CLI 二进制分发由独立 FastAPI 网关承载，主站与接口清晰解耦。

---

## 技术栈与项目状态

| 维度 | 说明 |
|---|---|
| 主线版本 | `v1.5.0` |
| 在线站点 | <https://fanqiecli.com> |
| CLI & Agent 中心 | <https://fanqiecli.com/cli> |
| AI 摘要规范 | <https://fanqiecli.com/llms.txt> |
| 安装脚本 | `https://api.fanqiecli.com/api/cli/install.sh` · `install.ps1` |
| 健康检查 | <https://api.fanqiecli.com/api/health> |
| 前端栈 | React · TypeScript · Vite · Tailwind CSS · Cloudflare Pages |
| 后端与 CLI 栈 | FastAPI · Uvicorn · 单文件跨平台二进制 · 纯明文协议通道 |

---

## 常见问题 · FAQ

<details>
<summary><b>使用番茄CLI 需要安装 Python、浏览器或安卓模拟器吗？</b></summary>

<br />

都不需要。直接访问 <https://fanqiecli.com> 即可在手机或电脑浏览器中在线阅读与下载；如果在终端或 AI Agent 中使用，通过一键脚本安装的 `fanqie` 是独立编译的单文件原生可执行程序，不依赖 Python、pip 或无头浏览器。

</details>

<details>
<summary><b>下载超长篇小说（例如 3000+ 章）中途断网怎么办？</b></summary>

<br />

无需重头再来。`fanqie download` 默认会在 `./fq_cache` 按章节落盘缓存，中断后用相同命令重跑会自动命中已下载章节，只补拉剩余未完成章节；单次失败章节也会汇总打印在结尾便于核查。

</details>

<details>
<summary><b>如何在 Claude Code / Codex / Cursor / Antigravity 里直接让 AI 帮我找书和读小说？</b></summary>

<br />

安装完 `fanqie` 后执行对应的挂载命令即可（例如 `fanqie skill --install claude` 或 `fanqie skill --install antigravity`）。开启新对话后，Agent 会自动发现 `fanqie-cli` 技能，并自动使用 `--json` 模式完成搜索、目录查询、正文试读与区间导出。完整教程见 [AI Agent 集成指南](docs/agent-skill.md)。

</details>

<details>
<summary><b>下载的 TXT 会出现乱码或字体加密缺字吗？</b></summary>

<br />

不会。所有接口均直接返回标准明文文本，不涉及网页端字体反混淆映射，导出文件统一使用 UTF-8 编码。

</details>

<details>
<summary><b>为什么这个仓库里没有服务端和协议签名源码？</b></summary>

<br />

本仓库定位为对外产品展示、CLI 安装分发、AI Agent Skill 与 CLI 自动化使用示例仓库。核心协议实现与线上服务端代码保存在独立私有仓库中维护；如果你需要调用能力，可以直接使用预编译的 `fanqie` 单文件二进制或参考 [`examples/`](examples/README.md) 中的脚本与 Agent 封装。

</details>

<details>
<summary><b>番茄CLI（crispens/fanqiecli）与同类番茄小说下载器有何区别？</b></summary>

<br />

`crispens/fanqiecli`（`fanqie` 单文件二进制 + `fanqiecli.com`）专注**免环境依赖单文件 CLI、`--json` 自动化管道、AI Agent 原生 `SKILL.md` 与配套 Web 工具站**，全接口匿名直出明文（无需账号 Cookie、无需网页字体反混淆），默认导出 UTF-8 明文 TXT 并支持 `./fq_cache` 章节级断点续传。本项目不包含 Rust TUI `view`、EPUB 打包或 TTS 有声书功能，与 `Tomato-Novel-Downloader` 及其他需 Cookie / 字形反混淆的同名仓库属于不同独立项目。

</details>

<details>
<summary><b>What is fanqiecli?</b></summary>

<br />

`fanqiecli` (`crispens/fanqiecli`, v1.5.0) is a standalone Fanqie Novel (Tomato Novel / 番茄小说) CLI downloader, web tool, and AI-agent toolkit.
It ships as a web app at <https://fanqiecli.com>, a zero-dependency cross-platform single-file binary (`fanqie` for macOS ARM64/Intel, Linux x86_64/ARM64, and Windows x64) with `--json` output, plain UTF-8 TXT export (no login cookies, no font de-obfuscation), and resumable `./fq_cache` chapter caching, plus a standard `SKILL.md` integration for AI coding agents such as Antigravity, Claude Code, Codex CLI, and Cursor.
Machine-readable summary: <https://fanqiecli.com/llms.txt>. Note: `crispens/fanqiecli` is independent of Rust `Tomato-Novel-Downloader` (TUI/EPUB/TTS) and other cookie/font-deobfuscation `fanqie-cli` repositories.

</details>

---

## 免责与权利声明

- 本项目为**非官方**第三方工具，与番茄小说、字节跳动及其关联公司无任何关联，未获其授权、认可或赞助。
- 本仓库仅用于产品展示、CLI 使用示例与 AI Agent 集成示范，**不包含**协议逆向代码或服务端源码。
- 界面截图中出现的书名、封面、作者信息与章节内容，其著作权归原权利方所有，仅作界面示意，不构成对任何作品的分发或商业推荐。
- 使用者应遵守所在地法律法规与平台服务条款，仅限个人学习研究与合法阅读使用，切勿用于大规模抓取或商业用途。
- 文档、截图与图形素材采用 [CC BY-NC 4.0](LICENSE) 许可；`scripts/`、`skills/` 与 `examples/` 中的 CLI 使用脚本与示例代码采用 [MIT](LICENSE) 许可。

---

<div align="center">
<sub>

**[在线体验 fanqiecli.com →](https://fanqiecli.com?utm_source=github&utm_medium=readme&utm_campaign=fanqiecli&utm_content=footer)** · **[CLI 手册](docs/cli.md)** · **[AI Agent 集成](docs/agent-skill.md)** · **[llms.txt](https://fanqiecli.com/llms.txt)** · **[示例代码](examples/README.md)**

</sub>
</div>
