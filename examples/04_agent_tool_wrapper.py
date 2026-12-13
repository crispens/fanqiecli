#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""AI Agent Tool Calling 封装示例：将 `fanqie` CLI 暴露为标准函数工具集。

可直接接入 OpenAI Function Calling / Anthropic Tool Use / LangChain / 自研 Agent 框架。
运行演示：
    python3 examples/04_agent_tool_wrapper.py --demo "十日终焉"
"""
from __future__ import annotations

import argparse
import json
import shutil
import subprocess
from typing import Any


class FanqieCLITools:
    """通过子进程调用本机 `fanqie` 二进制的无依赖工具封装。"""

    def __init__(self, binary: str | None = None, cache_dir: str = "./fq_cache") -> None:
        self.binary = binary or shutil.which("fanqie")
        if not self.binary:
            raise RuntimeError(
                "本机未安装 fanqie CLI，请先运行：\n"
                "  curl -fsSL https://api.fanqiecli.com/api/cli/install.sh | sh"
            )
        self.cache_dir = cache_dir

    def _run_json(self, args: list[str], timeout: int = 60) -> Any:
        proc = subprocess.run(
            [self.binary, *args, "--json"],
            capture_output=True,
            text=True,
            timeout=timeout,
            check=False,
        )
        if proc.returncode != 0:
            raise RuntimeError(proc.stderr.strip() or f"fanqie exited with {proc.returncode}")
        return json.loads(proc.stdout)

    def search_books(self, keyword: str, pages: int = 1, limit: int = 8) -> list[dict[str, Any]]:
        """按书名或作者搜索，返回精简结构化书卡（节省上下文 Token）。"""
        rows = self._run_json(["search", keyword, "--pages", str(pages)])
        return [
            {
                "book_id": str(b.get("book_id", "")),
                "book_name": b.get("book_name") or b.get("title") or "",
                "author": b.get("author") or "",
                "category": b.get("category") or "",
                "score": b.get("score") or "",
                "abstract": (b.get("abstract") or "")[:160],
            }
            for b in rows[:limit]
        ]

    def get_book_info(self, book_id: str) -> dict[str, Any]:
        """获取书籍详情元数据。"""
        d = self._run_json(["info", str(book_id)])
        keys = (
            "book_id",
            "book_name",
            "author",
            "score",
            "category",
            "serial_count",
            "word_number",
            "creation_status",
            "last_chapter_title",
            "abstract",
        )
        return {k: d.get(k) for k in keys if d.get(k) not in (None, "")}

    def list_chapters(self, book_id: str, limit: int = 30) -> list[dict[str, Any]]:
        """获取目录前 N 章（包含 item_id 与章节标题）。"""
        chs = self._run_json(["chapters", str(book_id), "--limit", str(limit)])
        return chs[:limit]

    def read_chapter(self, item_id: str, max_chars: int = 4000) -> dict[str, Any]:
        """读取单章明文正文（默认截断以适配 LLM 上下文窗口）。"""
        data = self._run_json(["chapter", str(item_id)])
        text = data.get("text") or ""
        return {
            "item_id": str(item_id),
            "title": data.get("title") or "",
            "total_chars": len(text),
            "truncated": len(text) > max_chars,
            "text": text[:max_chars],
        }

    def download_chapters(
        self,
        book_id: str,
        output_path: str,
        start: int | None = None,
        end: int | None = None,
        workers: int = 16,
    ) -> dict[str, Any]:
        """并发导出整本或指定区间章节到 TXT。"""
        cmd = [
            self.binary,
            "download",
            str(book_id),
            "-o",
            output_path,
            "-w",
            str(workers),
            "--cache",
            self.cache_dir,
        ]
        if start is not None:
            cmd.extend(["--start", str(start)])
        if end is not None:
            cmd.extend(["--end", str(end)])
        proc = subprocess.run(cmd, capture_output=True, text=True, check=False)
        return {
            "ok": proc.returncode == 0,
            "output_path": output_path,
            "stdout": proc.stdout.strip(),
            "stderr": proc.stderr.strip(),
        }


# OpenAI / 兼容协议标准 Tools Schema，可直接传入 client.chat.completions.create(tools=OPENAI_TOOLS)
OPENAI_TOOLS = [
    {
        "type": "function",
        "function": {
            "name": "search_books",
            "description": "使用番茄CLI搜索小说，返回 book_id、书名、作者、评分与简介。",
            "parameters": {
                "type": "object",
                "properties": {
                    "keyword": {"type": "string", "description": "书名、作者或题材关键词"},
                    "pages": {"type": "integer", "default": 1, "description": "搜索页数"},
                    "limit": {"type": "integer", "default": 8, "description": "最多返回条数"},
                },
                "required": ["keyword"],
            },
        },
    },
    {
        "type": "function",
        "function": {
            "name": "list_chapters",
            "description": "获取指定书籍的分章目录（含 item_id 与章节名）。",
            "parameters": {
                "type": "object",
                "properties": {
                    "book_id": {"type": "string", "description": "书籍 ID"},
                    "limit": {"type": "integer", "default": 30, "description": "返回章节数"},
                },
                "required": ["book_id"],
            },
        },
    },
    {
        "type": "function",
        "function": {
            "name": "read_chapter",
            "description": "按章节 item_id 读取单章明文正文。",
            "parameters": {
                "type": "object",
                "properties": {
                    "item_id": {"type": "string", "description": "章节 item_id"},
                    "max_chars": {"type": "integer", "default": 4000, "description": "最大返回字符数"},
                },
                "required": ["item_id"],
            },
        },
    },
]


def main() -> int:
    parser = argparse.ArgumentParser(description="测试 FanqieCLITools（AI Agent Tool Wrapper）")
    parser.add_argument("--demo", default="十日终焉", help="演示搜索关键词")
    args = parser.parse_args()

    tools = FanqieCLITools()
    books = tools.search_books(args.demo, limit=3)
    print("==> tool: search_books")
    print(json.dumps(books, ensure_ascii=False, indent=2))

    if books:
        bid = books[0]["book_id"]
        chapters = tools.list_chapters(bid, limit=3)
        print("\n==> tool: list_chapters")
        print(json.dumps(chapters, ensure_ascii=False, indent=2))
        if chapters:
            ch = tools.read_chapter(chapters[0]["item_id"], max_chars=200)
            print("\n==> tool: read_chapter")
            print(json.dumps(ch, ensure_ascii=False, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
