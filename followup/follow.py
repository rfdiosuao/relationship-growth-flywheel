"""Local Moect follow-up queue. Only 'send' can invoke the WeChat adapter."""
import argparse
from collections import Counter
from datetime import datetime, timedelta, timezone
import hashlib
import json
import os
from pathlib import Path
import re
import sqlite3
import subprocess
import sys

HERE = Path(__file__).resolve().parent
sys.path.insert(0, str(HERE.parent / 'wechat-growth-flywheel-tutorial' / 'scripts'))
import moect_sync as moect

TZ = timezone(timedelta(hours=8))
STOP = re.compile('别再|不要再|不用联系|不要联系|别联系|不需要|不考虑|没兴趣|别发|不感兴趣|暂时不用|不打扰了|退订')
DONE = re.compile('已解决|已成交|已付款|已付了|已经付|不用了|已经搞定|已收到货')
BUSINESS = re.compile('独立站|建站|做网站|报价|价格|多少钱|怎么收费|课程|培训|采购|货源|运费|样品|下单|合同|定金|交付|合作方案|试用')
ASK = re.compile('怎么|啥时候|什么时候|什么意思|能否|可以吗|如何|多少钱|想了解|想看|发我|给我|有没有|吗[啊呀呢。！ ]*$|[？?]')


def digest(obj):
    return hashlib.sha256(json.dumps(obj, ensure_ascii=False, sort_keys=True).encode()).hexdigest()


def decide(messages, name, own, now, note=''):
    messages = sorted(messages, key=lambda m: (datetime.fromisoformat(m['time']), str(m['message_id'])))
    real = sorted((m for m in messages if m['kind'] != 'system'), key=lambda m: datetime.fromisoformat(m['time']))
    if not real or messages[-1]['kind']=='system' or not name or name == own:
        return None
    last = real[-1]
    if last['sender'] not in (name, own) or last['kind'] != 'text' or last.get('text_truncated'):
        return None
    incoming = [m for m in real if m['sender'] == name and m['kind'] == 'text' and not m.get('text_truncated')]
    if not incoming or any(STOP.search(m['text'] or '') for m in incoming):
        return None
    recent = incoming[-10:]
    text = incoming[-1]['text'] or ''
    if any(re.search('找工作|我的简历|开发经验|技术栈|承接外包|质量保证|我可以来做你的|距离您上次咨询', m['text'] or '') for m in recent):
        return None
    if DONE.search(text) or not (note or any(BUSINESS.search(m['text'] or '') for m in recent)):
        return None
    when = datetime.fromisoformat(last['time']).astimezone(TZ)
    if now - when > timedelta(days=30):
        return None
    if last['sender'] == own:
        if len(real) < 2 or real[-2]['sender'] != name:
            return None
        hours, reason = 72, '我方回复后等待三天，先检查是否还有未决事项'
    elif ASK.search(text):
        hours, reason = 0, '对方提出问题，优先答复'
    elif re.fullmatch(r'好[的哒]?|谢谢|收到|嗯嗯?|OK|行|明白了', text.strip(' 。！!~'), re.I):
        return None
    else:
        hours, reason = 24, '对方补充业务信息，隔天核对下一步'
    due = when + timedelta(hours=hours)
    if re.search('过几天|考虑一下|想一想|考虑考虑', text):
        due = max(due, datetime.fromisoformat(incoming[-1]['time']) + timedelta(days=4))
    if re.search(r'下周|下星期|明天|后天|下个月|改天|再联系|\d+[号日点]|[周星][一二三四五六日天]', text):
        reason = '有约定时间线索，先核对日期，未到约定时间不要催'
    return due, reason


def connect(path):
    db = sqlite3.connect(path)
    db.row_factory = sqlite3.Row
    db.executescript("""
    CREATE TABLE IF NOT EXISTS people(id TEXT PRIMARY KEY, note TEXT DEFAULT '',
        until_date TEXT DEFAULT '', paused INTEGER DEFAULT 0);
    CREATE TABLE IF NOT EXISTS drafts(code TEXT PRIMARY KEY, person TEXT, rev TEXT,
        name TEXT, body TEXT, status TEXT, created TEXT, approved TEXT);
    """)
    return db


def scan(db, records, own, now):
    rows = list(records)
    counts = Counter(r['name'] for r, _ in rows)
    result = {}
    for r, msgs in rows:
        name = r['name']
        if counts[name] != 1 or r['category'] != 'friend':
            continue
        key = hashlib.sha256(r['session_id'].encode()).hexdigest()[:20]
        pref = db.execute('SELECT * FROM people WHERE id=?', (key,)).fetchone()
        note = pref['note'] if pref else ''
        if pref and (pref['paused'] or pref['until_date'] > now.date().isoformat()):
            continue
        choice = decide(msgs, name, own, now, note)
        if not choice:
            continue
        due, why = choice
        ordered = sorted(msgs, key=lambda m: (datetime.fromisoformat(m['time']), str(m['message_id'])))
        rev = digest([key, own, name, note, ordered])
        prev = db.execute("SELECT * FROM drafts WHERE person=? ORDER BY rowid DESC LIMIT 1", (key,)).fetchone()
        if prev and prev['status'] in ('attempted','invoked'):
            if not any(m['sender'] == name and m['kind'] == 'text' and
                       datetime.fromisoformat(m['time']) > datetime.fromisoformat(prev['approved']) for m in ordered):
                continue
        profile = moect.summarize(r, msgs, {own})[-1]
        context = [dict(side='本人' if m['sender'] == own else '好友' if m['sender'] == name else '未知',
                        time=m['time'], text=(m['text'] or '')[:320] if m['kind']=='text' else '['+m['kind']+']')
                   for m in ordered[-12:]]
        result[key] = dict(id=key, name=name, revision=rev, due=due.isoformat(), reason=why,
                           ready=due <= now, topics=profile, note=note, context=context,
                           pending=prev['code'] if prev and prev['rev']==rev and prev['status']=='pending' and now-datetime.fromisoformat(prev['created'])<=timedelta(hours=24) else None)
    return result


def draft(db, row, body, now):
    body = body.strip()
    if not row['ready'] or not body or len(body)>500 or '\x00' in body:
        raise ValueError('尚未到期或正文不合适')
    with db:
        db.execute("UPDATE drafts SET status='superseded' WHERE person=? AND status='pending'", (row['id'],))
        code = os.urandom(8).hex()
        db.execute('INSERT INTO drafts VALUES(?,?,?,?,?,?,?,NULL)',
                   (code,row['id'],row['revision'],row['name'],body,'pending',now.isoformat()))
    return dict(code=code, name=row['name'], body=body)


def deliver(db, rows, code, name, body, now, adapter):
    db.execute('BEGIN IMMEDIATE')
    try:
        d = db.execute("SELECT * FROM drafts WHERE code=? AND status='pending'", (code,)).fetchone()
        if not d or d['name'] != name or d['body'] != body:
            raise ValueError('没有匹配的待确认版本')
        row = rows.get(d['person'])
        if not row or not row['ready'] or row['revision'] != d['rev'] or now-datetime.fromisoformat(d['created']) > timedelta(hours=24):
            raise ValueError('版本已失效，请重新核对会话')
        last = row['context'][-1]['text']
        if not last or len(last)>=320:
            raise ValueError('末条消息无法核对')
        db.execute("UPDATE drafts SET status='attempted',approved=? WHERE code=?", (now.isoformat(),code))
        db.commit()
    except Exception:
        db.rollback()
        raise
    adapter(dict(name=name, body=body, last=last))
    with db:
        db.execute("UPDATE drafts SET status='invoked' WHERE code=?", (code,))
    return '已调用微信发送按钮，请在微信核实送达。不会自动重试。'


def windows_send(data):
    subprocess.run(['powershell.exe','-NoProfile','-NonInteractive','-File',str(HERE/'send.ps1')],
                   input=json.dumps(data).encode(), check=True, timeout=25)


def main():
    sys.stdout.reconfigure(encoding='utf8')
    p=argparse.ArgumentParser()
    p.add_argument('action',choices=['check','batch','context','draft','send','profile','pause','resume','defer','pending'])
    p.add_argument('key',nargs='?')
    p.add_argument('--own',default=os.environ.get('MOECT_SELF'))
    p.add_argument('--mcp',type=Path,default=os.environ.get('MOECT_EXE'))
    p.add_argument('--revision')
    p.add_argument('--text')
    p.add_argument('--confirm-name')
    p.add_argument('--context',action='store_true')
    p.add_argument('--limit',type=int,default=10)
    a=p.parse_args()
    if not a.own or not a.mcp:
        p.error('设置 MOECT_SELF 和 MOECT_EXE 或传 --own 和 --mcp')
    folder=Path.home()/'.relationship-followup'/digest(a.own)[:16]
    folder.mkdir(parents=True,exist_ok=True)
    db=connect(folder/'follow.sqlite')
    now=datetime.now(TZ)
    if a.action in ('profile','pause','resume','defer'):
        if not re.fullmatch('[0-9a-f]{20}',a.key or ''):
            p.error('需要联系人编号')
        with db:
            db.execute('INSERT OR IGNORE INTO people(id) VALUES(?)',(a.key,))
            if a.action=='profile':
                db.execute('UPDATE people SET note=? WHERE id=?',(a.text or '',a.key))
            elif a.action=='defer':
                until=datetime.strptime(a.text,'%Y-%m-%d').date().isoformat()
                db.execute('UPDATE people SET until_date=? WHERE id=?',(until,a.key))
            else:
                db.execute("UPDATE people SET paused=?,until_date='' WHERE id=?",(int(a.action=='pause'),a.key))
            db.execute("UPDATE drafts SET status='superseded' WHERE person=? AND status='pending'",(a.key,))
        return '已更新'
    rows=scan(db,moect.live(a.mcp),a.own,now)
    now=datetime.now(TZ)
    if a.action=='check':
        due=sorted((r for r in rows.values() if r['ready'] and not r['pending']),key=lambda r:(r['reason'].startswith('对方提出问题'),r['due']), reverse=True)
        return dict(due=len(due),scheduled=sum(not r['ready'] for r in rows.values()),
                    candidates=[{k:v for k,v in r.items() if a.context or k!='context'} for r in due[:a.limit]])
    if a.action=='batch':
        items=json.load(sys.stdin.buffer)
        if len({i['id'] for i in items}) != len(items):
            p.error('重复联系人')
        return [draft(db, rows[i['id']], i['text'], now) for i in items
                if i['id'] in rows and rows[i['id']]['revision']==i['revision'] and not rows[i['id']]['pending']]
    if a.action=='pending':
        return [dict(d) for d in db.execute("SELECT * FROM drafts WHERE status='pending'")
                if rows.get(d['person'],{}).get('pending')==d['code'] and now-datetime.fromisoformat(d['created'])<=timedelta(hours=24)]
    if a.action=='send':
        return deliver(db,rows,a.key,a.confirm_name,a.text,now,windows_send)
    row=rows.get(a.key)
    if not row:
        p.error('当前不可跟进')
    if a.action=='context':
        return row
    if row['revision']!=a.revision:
        p.error('会话已变化')
    return draft(db,row,a.text or '',now)


if __name__=='__main__':
    print(json.dumps(main(),ensure_ascii=False,indent=2))
