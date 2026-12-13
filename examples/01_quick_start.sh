#!/usr/bin/env bash
# 番茄CLI 终端快速体验脚本：搜索 -> 详情 -> 目录 -> 试读单章 -> 区间下载 TXT
#
# 用法：
#   bash examples/01_quick_start.sh "十日终焉"
set -euo pipefail

KEYWORD="${1:-十日终焉}"
CACHE_DIR="${FANQIE_CACHE_DIR:-./fq_cache}"

if ! command -v fanqie >/dev/null 2>&1; then
  echo "未检测到 fanqie 命令，请先执行一键安装：" >&2
  echo "  curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh" >&2
  exit 1
fi

echo "==> 1. 当前 CLI 版本"
fanqie --version

echo ""
echo "==> 2. 搜索关键词: ${KEYWORD}"
fanqie search "${KEYWORD}" --pages 1

# 使用 --json 提取第一条结果的 book_id（纯 python3 解析，无需 jq）
BOOK_ID="$(fanqie search "${KEYWORD}" --pages 1 --json | python3 -c '
import json, sys
items = json.load(sys.stdin)
print(items[0]["book_id"] if items else "")
')"

if [ -z "${BOOK_ID}" ]; then
  echo "未找到相关书籍。" >&2
  exit 1
fi

echo ""
echo "==> 3. 查看书籍详情 (book_id=${BOOK_ID})"
fanqie info "${BOOK_ID}"

echo ""
echo "==> 4. 查看前 10 章目录"
fanqie chapters "${BOOK_ID}" --limit 10

FIRST_ITEM_ID="$(fanqie chapters "${BOOK_ID}" --limit 1 --json | python3 -c '
import json, sys
chs = json.load(sys.stdin)
print(chs[0]["item_id"] if chs else "")
')"

if [ -n "${FIRST_ITEM_ID}" ]; then
  echo ""
  echo "==> 5. 试读首章前 300 字 (item_id=${FIRST_ITEM_ID})"
  fanqie chapter "${FIRST_ITEM_ID}" --limit 300
fi

echo ""
echo "==> 6. 下载第 1~3 章到当前目录（共享缓存: ${CACHE_DIR}）"
fanqie download "${BOOK_ID}" --start 1 --end 3 -w 8 --cache "${CACHE_DIR}"
