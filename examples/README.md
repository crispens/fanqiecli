# CLI 使用示例

本目录包含面向已安装 `fanqie` 独立二进制的实战脚本与集成代码，全部仅依赖 Shell 或 Python 标准库，无额外第三方依赖。

## 前置准备

先安装 `fanqie` 单文件二进制（详见 [安装说明](../README.md#一键安装-cli)）：

```sh
curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh
fanqie --version
```

## 示例清单

| 文件 | 语言 | 说明 |
|---|---|---|
| [`01_quick_start.sh`](01_quick_start.sh) | Shell | 从搜索、看详情、列目录、试读单章到区间导出 TXT 的完整终端演示 |
| [`02_search_and_download.py`](02_search_and_download.py) | Python | 调用 `fanqie --json` 搜索、按评分筛选书单并导出指定章节区间 |
| [`03_batch_bookshelf.py`](03_batch_bookshelf.py) | Python | 批量书单并发下载器，统一复用 `--cache` 缓存并支持中断续传 |
| [`04_agent_tool_wrapper.py`](04_agent_tool_wrapper.py) | Python | 将 `fanqie` 封装为 OpenAI / Anthropic / 自定义 AI Agent 的 Tool Calling 工具集 |

## 运行示例

```bash
# 1. Shell 快速演示（搜索并下载前 3 章）
bash examples/01_quick_start.sh "十日终焉"

# 2. Python 结构化搜索 + 按评分筛选 + 下载前 5 章
python3 examples/02_search_and_download.py "十日终焉" --min-score 9.0 --end 5

# 3. 批量下载多本书的指定区间
python3 examples/03_batch_bookshelf.py 7143038691944959011 --start 1 --end 10

# 4. 测试 AI Agent Tool Wrapper（模拟模型发起 tool call）
python3 examples/04_agent_tool_wrapper.py --demo "十日终焉"
```
