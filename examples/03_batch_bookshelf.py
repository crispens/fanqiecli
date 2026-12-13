#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""批量书单下载脚本：通过 fanqie CLI 顺序导出多本书籍并共享断点续传缓存。

用法：
    # 直接传入多个 book_id
    python3 examples/03_batch_bookshelf.py 7143038691944959011 7081535608648109069 --start 1 --end 20

    # 或从书单文件读取（每行一个 book_id，支持 # 注释）
    python3 examples/03_batch_bookshelf.py --file bookshelf.txt --cache ./fq_cache
"""
from __future__ import annotations

import argparse
import json
import re
import shutil
import subprocess
import sys
from pathlib import Path

_RE_UNSAFE = re.compile(r'[\\/:*?"<>|\r\n\t]+')


def safe_name(name: str, fallback: str) -> str:
    cleaned = _RE_UNSAFE.sub("_", (name or "").strip()).strip(". ")
    return cleaned[:80] if cleaned else fallback


def fetch_title(binary: str, book_id: str) -> str:
    proc = subprocess.run(
        [binary, "info", book_id, "--json"],
        capture_output=True,
        text=True,
        check=False,
    )
    if proc.returncode == 0:
        try:
            data = json.loads(proc.stdout)
            return safe_name(data.get("book_name") or "", book_id)
        except json.JSONDecodeError:
            pass
    return book_id


def load_book_ids(cli_ids: list[str], file_path: str) -> list[str]:
    ids = [bid.strip() for bid in cli_ids if bid.strip()]
    if file_path:
        for line in Path(file_path).read_text(encoding="utf-8").splitlines():
            line = line.split("#", 1)[0].strip()
            if line:
                ids.append(line)
    # 保序去重
    return list(dict.fromkeys(ids))


def main() -> int:
    parser = argparse.ArgumentParser(description="批量书单导出（共享 ./fq_cache 断点续传缓存）")
    parser.add_argument("book_ids", nargs="*", help="待下载的 book_id 列表")
    parser.add_argument("-f", "--file", default="", help="书单文件路径（每行一个 book_id）")
    parser.add_argument("--start", type=int, default=None, help="起始章节（1-based，可选）")
    parser.add_argument("--end", type=int, default=None, help="结束章节（1-based，可选）")
    parser.add_argument("-w", "--workers", type=int, default=24, help="并发线程数（默认 24）")
    parser.add_argument("--cache", default="./fq_cache", help="章节缓存目录（所有书共用）")
    parser.add_argument("-d", "--out-dir", default="./downloads", help="输出目录")
    args = parser.parse_args()

    binary = shutil.which("fanqie")
    if not binary:
        print("未找到 fanqie 命令，请先安装 CLI。", file=sys.stderr)
        return 1

    book_ids = load_book_ids(args.book_ids, args.file)
    if not book_ids:
        parser.error("请至少提供一个 book_id 或通过 --file 指定书单文件。")

    out_dir = Path(args.out_dir)
    out_dir.mkdir(parents=True, exist_ok=True)

    ok_list: list[str] = []
    fail_list: list[str] = []

    for idx, bid in enumerate(book_ids, 1):
        title = fetch_title(binary, bid)
        suffix = f"_{args.start or 1}-{args.end or 'end'}章" if (args.start or args.end) else ""
        out_path = out_dir / f"{title}{suffix}.txt"
        print(f"\n[{idx}/{len(book_ids)}] 正在导出《{title}》({bid}) -> {out_path}")

        cmd = [
            binary,
            "download",
            bid,
            "-w",
            str(args.workers),
            "--cache",
            args.cache,
            "-o",
            str(out_path),
        ]
        if args.start is not None:
            cmd.extend(["--start", str(args.start)])
        if args.end is not None:
            cmd.extend(["--end", str(args.end)])

        res = subprocess.run(cmd, check=False)
        if res.returncode == 0:
            ok_list.append(f"{title} ({bid})")
        else:
            fail_list.append(f"{title} ({bid})")

    print("\n================ 批量导出汇总 ================")
    print(f"成功: {len(ok_list)} 本 | 失败: {len(fail_list)} 本")
    if fail_list:
        print("失败列表（可直接重跑本命令命中缓存续传）:")
        for item in fail_list:
            print(f"  - {item}")
        return 1
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
