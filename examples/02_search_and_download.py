#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""使用 Python 标准库调用 fanqie CLI：搜索、按评分筛选并下载指定章节区间。

用法：
    python3 examples/02_search_and_download.py "十日终焉" --min-score 9.0 --start 1 --end 5
"""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
import sys
from pathlib import Path
from typing import Any


def run_fanqie_json(args: list[str]) -> Any:
    """执行 `fanqie ... --json` 并解析 JSON 输出。"""
    binary = shutil.which("fanqie")
    if not binary:
        raise RuntimeError(
            "未找到 fanqie 可执行文件，请先安装：\n"
            "  curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh"
        )
    cmd = [binary, *args, "--json"]
    proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
    if proc.returncode != 0:
        raise RuntimeError(f"命令执行失败 ({' '.join(cmd)}): {proc.stderr.strip()}")
    return json.loads(proc.stdout)


def parse_score(raw: Any) -> float:
    try:
        return float(raw)
    except (TypeError, ValueError):
        return 0.0


def main() -> int:
    parser = argparse.ArgumentParser(description="调用 fanqie CLI 搜索、筛选并下载章节")
    parser.add_argument("keyword", help="搜索关键词（书名或作者）")
    parser.add_argument("--pages", type=int, default=1, help="搜索翻页数（默认 1）")
    parser.add_argument("--min-score", type=float, default=0.0, help="最低评分过滤（默认 0.0）")
    parser.add_argument("--start", type=int, default=1, help="下载起始章节（1-based，默认 1）")
    parser.add_argument("--end", type=int, default=5, help="下载结束章节（含，默认 5）")
    parser.add_argument("--workers", type=int, default=16, help="并发线程数（默认 16）")
    parser.add_argument("--cache", default="./fq_cache", help="断点续传缓存目录")
    parser.add_argument("--output-dir", default="./downloads", help="TXT 导出目录")
    parser.add_argument("--dry-run", action="store_true", help="仅列出筛选结果，不执行下载")
    args = parser.parse_args()

    books = run_fanqie_json(["search", args.keyword, "--pages", str(args.pages)])
    filtered = [b for b in books if parse_score(b.get("score")) >= args.min_score]
    filtered.sort(key=lambda b: parse_score(b.get("score")), reverse=True)

    if not filtered:
        print(f"未找到满足评分 >= {args.min_score} 的书籍。")
        return 1

    print(f"共命中 {len(filtered)} 本（按评分降序）：")
    for idx, b in enumerate(filtered[:10], 1):
        print(
            f"  {idx:>2}. {b.get('book_name')}  [{b.get('book_id')}]  "
            f"作者: {b.get('author') or '-'}  评分: {b.get('score') or '-'}"
        )

    if args.dry_run:
        return 0

    target = filtered[0]
    book_id = str(target["book_id"])
    book_name = (target.get("book_name") or book_id).replace("/", "_")
    out_dir = Path(args.output_dir)
    out_dir.mkdir(parents=True, exist_ok=True)
    out_file = out_dir / f"{book_name}_{args.start}-{args.end}章.txt"

    print(f"\n开始导出《{book_name}》第 {args.start}~{args.end} 章 -> {out_file}")
    cmd = [
        "fanqie",
        "download",
        book_id,
        "--start",
        str(args.start),
        "--end",
        str(args.end),
        "-w",
        str(args.workers),
        "--cache",
        args.cache,
        "-o",
        str(out_file),
    ]
    res = subprocess.run(cmd, check=False)
    return res.returncode


if __name__ == "__main__":
    raise SystemExit(main())
