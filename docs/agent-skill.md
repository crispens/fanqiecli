# AI Agent 集成指南

番茄CLI（`fanqie`）从设计之初就面向 AI Agent 工具调用做了优化：

- **免环境依赖**：Agent 所在机器只需装好单文件 `fanqie` 二进制，无需配置 Python 依赖树。
- **确定性 `--json` 输出**：所有查询命令原生支持 `--json`，避免 Agent 用正则硬抠终端文本。
- **内嵌 `SKILL.md`**：标准 YAML frontmatter + 结构化工作流说明，一行命令自动安装到主流 Coding Agent 目录。

---

## 方式一：一行命令挂载内置 Skill（推荐）

先安装 `fanqie` 二进制，然后根据你使用的 Agent 执行对应命令：

| Agent | 安装命令 | 安装路径 |
|---|---|---|
| **Antigravity** | `fanqie skill --install antigravity` | `~/.gemini/antigravity/skills/fanqie-cli/SKILL.md` |
| **Claude Code** | `fanqie skill --install claude` | `~/.claude/skills/fanqie-cli/SKILL.md` |
| **Codex CLI** | `fanqie skill --install codex` | `~/.codex/skills/fanqie-cli/SKILL.md` |
| **Cursor** | `fanqie skill --install cursor` | `~/.cursor/skills/fanqie-cli/SKILL.md` |
| **通用项目级 `.agents`** | `fanqie skill --install project` | `./.agents/skills/fanqie-cli/SKILL.md` |

也可以直接将本仓库中的 [`skills/fanqie-cli/SKILL.md`](../skills/fanqie-cli/SKILL.md) 复制到你的 Agent 技能目录。

安装后开启新对话，直接用自然语言提问即可触发，例如：

> - 「帮我搜一下高分悬疑无限流小说，列出前 5 本书名、作者、评分和简介。」
> - 「查一下《十日终焉》的目录总共有多少章，帮我读前两章并总结开篇设定。」
> - 「把书号 7143038691944959011 的第 1 到 30 章下载到 `./reading/` 目录。」

---

## 方式二：在 Web 端一键「导入 Agent」

在 **[fanqiecli.com](https://fanqiecli.com)** 浏览书城、书籍详情或阅读器正文时，点击页面上的 **「导入 Agent」**（阅读器内支持快捷键 `A`），即可一键复制带精确 `book_id` / `item_id` 与推荐 `fanqie` 命令的结构化上下文，直接粘贴进任意对话窗口。

---

## 方式三：System Prompt 注入（适用于不支持 Skill 的客户端）

对于不支持自动发现 `SKILL.md` 的桌面或网页 Agent，可将以下精简规则加入 System Prompt：

```text
你可以调用本机独立可执行命令 `fanqie` 来搜索、查阅和下载番茄小说：
1. 搜索书籍：fanqie search "<关键词、书籍 ID 或书籍详情链接>" --json（提取 book_id、book_name、author、score）
2. 查看详情：fanqie info <book_id> --json
3. 浏览目录：fanqie chapters <book_id> --limit 30 --json（提取 item_id）
4. 阅读正文：fanqie chapter <item_id> --limit 1500
5. 并发下载：fanqie download <book_id> --start <起始章> --end <结束章> -w 24 --cache ./fq_cache
所有接口直接返回明文，结构化解析始终加 --json；下载超 1000 章长篇前先向用户确认章节数与保存路径。
```

---

## 方式四：Function Calling / Tool Use 代码接入

如果你正在用 Python 构建自研 Agent（OpenAI SDK / Anthropic SDK / LangGraph 等），可以直接参考或复用本仓库的 [`examples/04_agent_tool_wrapper.py`](../examples/04_agent_tool_wrapper.py)：

- 已封装 `FanqieCLITools`（纯标准库，自动做字段裁剪与正文长度截断以节省 Token）；
- 附带标准 `OPENAI_TOOLS` JSON Schema 定义；
- 支持命令行 `--demo` 直接联调验证。
