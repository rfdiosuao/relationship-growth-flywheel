"""Read Moect friend conversations into a local Obsidian review queue."""
import argparse
import hashlib
import json
import os
import re
import subprocess
import tempfile
import threading
from collections import Counter
from datetime import datetime
from pathlib import Path

RULES = {
    "独立站": "独立站|建站",
    "AI工具": r"(?<![a-z])(?:ai|codex|chatgpt)(?![a-z])|大模型",
    "课程": "培训|实战课|课程|学费",
    "价格": "多少钱|报价|价格|怎么收费",
    "物流": "货运|物流|运费",
    "货源": "货源|选品|拿货|采购",
}
MARK = "<!-- moect-sync:v1 -->"


def rpc(proc, method, params, number):
    request = dict(jsonrpc="2.0", method=method, params=params)
    if number:
        request["id"] = number
    proc.stdin.write(json.dumps(request).encode() + b"\n")
    proc.stdin.flush()
    if not number:
        return
    timer = threading.Timer(60, proc.kill)
    timer.start()
    try:
        for line in proc.stdout:
            response = json.loads(line)
            if response.get("id") == number:
                if "error" in response:
                    raise RuntimeError("MCP 请求失败：" + method)
                return response["result"]
        raise RuntimeError("Moect MCP 已退出或超时，请检查连接")
    finally:
        timer.cancel()


def live(exe):
    with subprocess.Popen([str(exe.resolve(strict=True))], stdin=subprocess.PIPE,
                          stdout=subprocess.PIPE, stderr=subprocess.DEVNULL) as proc:
        try:
            rpc(proc, "initialize", dict(protocolVersion="2025-03-26", capabilities={},
                clientInfo=dict(name="flywheel", version="1")), 1)
            rpc(proc, "notifications/initialized", {}, None)
            number = 1

            def fetch(name, **args):
                nonlocal number
                number += 1
                result = rpc(proc, "tools/call", dict(name=name, arguments=args), number)
                if result.get("isError"):
                    raise RuntimeError("Moect 读取失败：" + name)
                return json.loads(result["content"][0]["text"])

            yield from pages(fetch)
        finally:
            if proc.poll() is None:
                proc.kill()


def pages(fetch):
    offset = 0
    seen = set()
    while offset is not None:
        listing = fetch("list_conversations", offset=offset, limit=50)
        for row in listing["conversations"]:
            if row["category"] != "friend":
                continue
            sid = row["session_id"]
            if sid in seen:
                raise ValueError("会话分页重复，请重试")
            seen.add(sid)
            messages, cursors, args = [], set(), {}
            while True:
                page = fetch("read_messages", session_id=sid, limit=50, **args)
                if page["session_id"] != sid:
                    raise ValueError("会话不匹配")
                messages.extend(page["messages"])
                cursor = page["next_cursor"]
                if not cursor:
                    break
                if cursor in cursors:
                    raise ValueError("消息分页重复")
                cursors.add(cursor)
                args["cursor"] = cursor
            yield row, messages
        nxt = listing["next_offset"]
        if nxt is not None and nxt <= offset:
            raise ValueError("会话分页异常")
        offset = nxt


def offline(folder):
    folder = folder.resolve(strict=True)
    for row in json.loads((folder / "index.json").read_text("utf-8-sig")):
        if row["category"] != "friend":
            continue
        path = (folder / row["file"]).resolve(strict=True)
        if path.parent != folder or path.suffix != ".json":
            raise ValueError("档案路径无效")
        record = json.loads(path.read_text("utf-8-sig"))
        if record["profile"] != row or len(record["messages"]) != row["count"]:
            raise ValueError("档案与索引不符，请等待导出完成")
        yield row, record["messages"]


def summarize(row, messages, own):
    key = hashlib.sha256(row["session_id"].encode()).hexdigest()[:20]
    dates, hits = [], {}
    for msg in messages:
        date = datetime.fromisoformat(msg["time"]).date().isoformat()
        dates.append(date)
        if (msg["kind"] != "text" or not row["name"] or msg["sender"] != row["name"]
                or msg["sender"] in own or msg.get("text_truncated")):
            continue
        text = re.sub(r"https?://\S+", "", msg["text"] or "")
        for label, pattern in RULES.items():
            if re.search(pattern, text, re.I):
                hits[label] = max(date, hits.get(label, ""))
    return key, row["name"], max(dates, default="—"), len(messages), hits


def render(records, own):
    rows = [summarize(r, msgs, own) for r, msgs in records]
    if not rows or len({r[0] for r in rows}) != len(rows):
        raise ValueError("好友列表为空或重复，保留上次结果")
    names = Counter(r[1] for r in rows)
    total = sum(r[3] for r in rows)
    matched = sum(bool(r[4]) for r in rows)
    lines = [MARK, "# Moect 好友信号", "",
             f"{len(rows)} 个好友会话 · {total} 条记录 · {matched} 个会话有话题线索", "",
             "来源为 Moect 本地私聊。日期为各话题最后出现日，置信度低。只按发送人显示名匹配，需核对原意和身份。",
             "本页由同步覆盖。核实后再记入 [[候选池]] 或 [[待确认需求]]，不要在这里写备注。", ""]
    for active, title in [(True, "待复核"), (False, "暂无话题证据")]:
        lines += ["## " + title, "", "| 本地编号 | 显示名 | 最近会话 | 条数 | 话题与日期 |",
                  "| --- | --- | --- | ---: | --- |"]
        for key, name, date, count, hits in sorted(rows, key=lambda r: (r[2], r[0]), reverse=True):
            if bool(hits) != active:
                continue
            safe = re.sub(r"(?i)https?://\S+|wxid_\S+|(?:\d[\s-]*){7,}", "…", name)
            safe = re.sub(r"[^\w .\-\u4e00-\u9fff]", " ", safe).strip()[:32] or "待确认"
            if names[name] > 1:
                safe += "（同名待核）"
            labels = "、".join(f"{k} {hits[k]}" for k in sorted(hits)) or "—"
            lines.append(f"| M-{key} | {safe} | {date} | {count} | {labels} |")
        lines.append("")
    return "\n".join(lines)


def write(vault, content):
    vault = vault.resolve(strict=True)
    folder = (vault / "01_人物库").resolve(strict=True)
    if folder.parent != vault or not (folder / "候选池.md").is_file():
        raise ValueError("请选择含 01_人物库/候选池.md 的工作库")
    path = folder / "Moect好友信号.md"
    if path.exists() and not path.read_text("utf8").startswith(MARK):
        raise ValueError("已有同名手写笔记，未覆盖")
    with tempfile.NamedTemporaryFile(dir=folder, delete=False, mode="w", encoding="utf8") as f:
        f.write(content)
    try:
        os.replace(f.name, path)
    finally:
        Path(f.name).unlink(missing_ok=True)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--mcp", type=Path)
    source.add_argument("--json-dir", type=Path)
    parser.add_argument("--self-name", action="append", required=True)
    parser.add_argument("--vault", type=Path, help="省略时仅预览统计")
    args = parser.parse_args()
    records = live(args.mcp) if args.mcp else offline(args.json_dir)
    result = render(records, set(args.self_name))
    if args.vault:
        write(args.vault, result)
    print(result.splitlines()[3])
