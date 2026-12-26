# CLI 完整使用手册

`fanqie` 是一个跨平台单文件命令行工具，适合个人终端快捷阅读、自动化批量导出以及作为上游工具接入 Shell / Python / AI Agent 管道。

---

## 安装与更新

### 一键安装

- **macOS / Linux**：
  ```sh
  curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh
  ```
- **Windows（PowerShell）**：
  ```powershell
  irm https://api.fanqiecli.com/api/cli/install.ps1 | iex
  ```

### CLI 使用统计（1.3.0 起默认开启）

统计在后台发送，无需交互确认。日常命令不显示统计提示。执行下列命令可查看状态、关闭或重新开启。关闭会删除本地随机标识，再次开启会生成新标识。切换选项和查看帮助均不会发送事件。

```bash
fanqie telemetry status
fanqie telemetry off
fanqie telemetry on
```

- 用户配置在 `~/.fanqiecli/`。环境变量 `FANQIE_TELEMETRY=1` 仅对当前环境启用，`FANQIE_TELEMETRY=0` 强制关闭。环境变量优先于本地配置，`DO_NOT_TRACK=1` 始终优先关闭。
- 开启后，命令结束时向 `https://api.fanqiecli.com/api/cli/usage` 发送一次统计。字段仅含随机客户端及事件标识、CLI 版本、系统、架构、命令名、调用方式、结果、下载是否完成、成功写出章节数和缓存命中数。由短时后台进程发送，命令不等待网络响应。从 1.3.2 起，临时网络故障、限流等情况最多重试两次，沿用相同事件标识去重，不改变命令输出和退出码。脚本验证上报未送达时会保留待发事件标识，同版本后续调用可在 30 秒后再次尝试。关闭统计会清除待发记录。
- 不上传关键词、书名、书籍或章节 ID、正文、原始参数、文件路径、错误内容或硬件标识。统计库只保存随机客户端标识的摘要，不存 IP。网络服务在连接时仍会接触来源 IP。事件按北京时间接收日统计，保留最近 90 天。关闭后不再主动上报，此前已接收的记录按期清理。
- 安装脚本执行版本验证时，若统计开启则记录一次安装验证。如需从安装开始禁用统计，请先设置环境变量 `DO_NOT_TRACK=1`，关闭期间的事件不会补报。从 1.3.2 起，手动执行 `--version` 或 `-V` 也会上报版本检查，用于统计首次成功运行。它和脚本验证都不计入命令活跃。Python 库调用和网页操作不触发 CLI 统计。

### 自定义安装参数

| 环境变量 | 说明 | 默认值 |
|---|---|---|
| `FANQIE_INSTALL_DIR` | 二进制安装目录 | macOS/Linux: `~/.local/bin`；Windows: `%LOCALAPPDATA%\fanqie\bin` |
| `FANQIE_BASE_URL` | 自定义二进制分发源 URL | `https://api.fanqiecli.com/api/cli/releases` |

安装完成后验证：

```bash
fanqie --version
fanqie --help
```

---

## 命令参考

### 1. 搜索书籍：`fanqie search`

```bash
fanqie search <keyword> [选项]
```

网页搜索框和 CLI 均接受书名、作者、18–20 位书籍 ID，以及番茄小说或本站的书籍详情链接。ID 和链接只匹配一本书，`--pages` 不会重复查询，`--json` 仍返回数组。短数字书名（如 `1984`）按关键词搜索。章节链接和需要跳转的短链接无法直接定位书籍，请复制书籍详情页的地址。

| 参数 | 默认值 | 说明 |
|---|---|---|
| `--pages N` | `1` | 翻页数量（自动跨页去重） |
| `--json` | `false` | 输出原始 JSON 数组，便于脚本和 Agent 解析 |
| `--pick` | `false` | 交互模式：展示列表后输入序号立即下载整本 |
| `-w, --workers N` | `24` | 配合 `--pick` 时的下载并发数 |
| `--cache DIR` | `./fq_cache` | 配合 `--pick` 时的章节缓存目录 |

示例：

```bash
# 普通终端阅读
fanqie search "十日终焉" --pages 2

# 按书籍 ID 或书籍详情链接精确查找
fanqie search 7143038691944959011 --json
fanqie search "https://fanqienovel.com/page/7143038691944959011" --pick

# 交互选书直接下载
fanqie search "十日终焉" --pick

# 配合 jq 提取前 5 本书的 ID、书名与评分
fanqie search "悬疑" --json | jq -r '.[:5][] | "\(.book_id)\t\(.score)\t\(.book_name)"'
```

### 2. 书籍详情：`fanqie info`

```bash
fanqie info <book_id> [--json]
```

输出书名、作者、评分、分类、章节数、字数、完结状态、最新章节标题与简介。

### 3. 分章目录：`fanqie chapters`

```bash
fanqie chapters <book_id> [--limit 30] [--all] [--json]
```

| 参数 | 默认值 | 说明 |
|---|---|---|
| `--limit N` | `30` | 默认仅展示前 N 章 |
| `--all` | `false` | 展示全量章节 |
| `--json` | `false` | 输出 JSON 数组，每项含 `item_id` 与 `title` |

### 4. 单章正文：`fanqie chapter`

```bash
fanqie chapter <item_id> [--limit 0] [--json]
```

| 参数 | 默认值 | 说明 |
|---|---|---|
| `--limit N` | `0` | 仅打印正文前 N 个字符（`0` 表示输出全文） |
| `--json` | `false` | 输出包含 `title` 与 `text` 的 JSON 对象 |

### 5. 并发下载导出：`fanqie download`

```bash
fanqie download <book_id> [选项]
```

| 参数 | 默认值 | 说明 |
|---|---|---|
| `-o, --output PATH` | 自动按书名命名 | 输出 TXT 路径；省略时自动命名为 `<书名>.txt` 或 `<书名>_1-50章.txt` |
| `-w, --workers N` | `24` | 并发线程数（推荐 8–24） |
| `--cache DIR` | `./fq_cache` | 章节级断点续传缓存目录 |
| `--start N` | 首章 | 起始章节号（1-based，含） |
| `--end N` | 末章 | 结束章节号（1-based，含） |

示例：

```bash
# 下载整本（自动命名，可随时 Ctrl+C 中断并重跑续传）
fanqie download 7143038691944959011

# 只下载第 1~50 章并指定保存路径
fanqie download 7143038691944959011 --start 1 --end 50 -w 16 -o 十日终焉_试读.txt
```

### 6. 书评和段评

```bash
fanqie reviews 7143038691944959011 --pages 2 --json     # 书评与评分
fanqie comments 7143038691944959011 7173216089122439711  # 本章有段评的原文段号和条数
fanqie comments 7143038691944959011 7173216089122439711 --para 65 --json  # 段评正文
```

先用 `fanqie chapters <book_id> --json` 获取章节 ID。省略 `--para` 时会列出有段评的原文段号和条数。原文段号可以为 0，插图、换行和扉页会影响行号，请按查询到的段号读取正文。

书评和指定段评每页默认请求 10 条，可用 `--limit 1` 到 `--limit 30` 调整。用 `--pages 2` 连读两页，或把上次的下一页游标完整传给 `--cursor`。列表会按评论 ID 去重，返回数可能少于请求数。评论仅供阅读，不支持发表和点赞，下载 TXT 不包含评论。

`--json` 下，段评统计返回 `[{para_index, count}]`。书评和指定段评返回 `items`、`total`、`source`、`has_more` 和 `cursor`。每条评论包含字符串 ID、作者、正文、评分、点赞数和秒级发布时间。段评的 `source` 是原段文字，书评评分为 10 分制。查询失败时命令以非零状态退出。

评论查询默认通过 `https://api.fanqiecli.com` 读取公开内容，按需发送书籍 ID、章节 ID、段号和分页参数。关闭匿名使用统计后仍需发送这些查询参数。可用 `FANQIE_COMMENTS_API` 指定自托管服务根地址，例如 `http://127.0.0.1:8092`。

### 7. Agent Skill 管理：`fanqie skill`

```bash
fanqie skill                              # 打印内置 SKILL.md 原文
fanqie skill --install <agent>            # 一键安装到指定 Agent（claude/codex/antigravity/cursor/project）
fanqie skill --path /custom/SKILL.md      # 导出到自定义路径
```

---

## 断点续传缓存机制

- 下载时，每个已成功拉取的章节都会按 `book_id` / `item_id` 持久化写入 `--cache` 目录（默认 `./fq_cache`）。
- 中断后重跑同一下载命令，已落盘的章节会直接从本地读取（控制台实时显示 `缓存命中` 计数），仅请求未完成章节。
- 如果本机同时使用 Web 端本地服务，两者可指向同一个 `./fq_cache` 目录实现缓存复用。

---

## 更多示例

查看 [`examples/`](../examples/README.md) 获取完整的 Shell 工作流脚本、Python 评分筛选导出脚本、批量书单工具与 AI Agent Tool Wrapper。
