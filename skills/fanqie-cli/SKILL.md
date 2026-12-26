---
name: fanqie-cli
description: 使用番茄CLI（fanqie）搜索小说、查看书籍详情、浏览分章目录、读取章节正文以及并发下载整本或指定区间章节。当用户要求搜小说、查某本书的目录/简介、读某章内容、或把小说下载成 TXT 时触发。
---

# 番茄CLI（fanqie）Agent 使用指引

`fanqie` 是一个独立跨平台单文件二进制命令行工具（无需 Python / pip 运行环境），所有接口直接返回明文，支持 JSON 结构化输出和断点续传缓存（默认缓存目录 `./fq_cache`）。

## 前置检查与安装

先确认本机已安装 `fanqie` 可执行文件：

```bash
fanqie --version
```

如未安装，通过跨平台一键脚本安装独立二进制（自动探测系统与 CPU 架构，免依赖）：

- **macOS / Linux**：
  ```sh
  curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh
  ```
- **Windows (PowerShell)**：
  ```powershell
  irm https://api.fanqiecli.com/api/cli/install.ps1 | iex
  ```

## 标准工作流

1. **搜索书籍（优先使用 `--json` 以便精确提取 `book_id`）**
   ```bash
   fanqie search "十日终焉" --pages 1 --json
   fanqie search 7143038691944959011 --json
   ```
   用户给出书籍 ID 或完整书籍详情链接时，直接用它作为搜索参数，按字符串保留 ID。精确匹配最多返回一本书。
   返回数组中的每项包含 `book_id`、`book_name`、`author`、`category`、`score`、`abstract` 等字段。

2. **查看书籍详情**
   ```bash
   fanqie info <book_id> --json
   ```

3. **获取分章目录（提取目标章节的 `item_id`）**
   ```bash
   fanqie chapters <book_id> --limit 30 --json
   # 查看全部章节加 --all
   fanqie chapters <book_id> --all --json
   ```

4. **读取单章正文**
   ```bash
   fanqie chapter <item_id>
   # 仅预览前 500 字
   fanqie chapter <item_id> --limit 500
   ```

5. **下载整本或指定区间章节（TXT）**
   ```bash
   # 下载整本（省略 -o 时自动以书名命名，支持断点续传）
   fanqie download <book_id> -w 24 --cache ./fq_cache

   # 仅下载指定区间（1-based，含起止章）
   fanqie download <book_id> --start 1 --end 50 -o output.txt
   ```

## 使用约定

- 在需要做二次筛选、排序或向用户汇报结构化书单时，始终加 `--json`。
- 下载长篇整本（超过 1000 章）前，先告知用户大致章节数并确认输出路径；试读或局部抓取优先使用 `--start` / `--end`。
- 如本机同时运行了「番茄CLI」Web 站点，两者共用 `./fq_cache` 缓存目录，避免重复抓取同一章节。
