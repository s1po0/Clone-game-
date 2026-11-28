#!/usr/bin/env python3
"""
translate_to_kurdish.py
ترجمەی دەقی فایلەکانی یاری بۆ کوردیی سۆرانی — **بێ هیچ API keyـێك**.

بەکارهێنانی خزمەتگوزاری ئازادی Google Translate (client=gtx):
    https://translate.googleapis.com/translate_a/single?client=gtx&...
تەنیا پێویستی بە ئینتەرنێت هەیە — نەک کلیلێک، نەک تۆمارکردن.

پێویستییەکان: هیچ (تەنیا پایتۆنی 3). هیچ pip installـێك پێویست نییە.

بەکارهێنان:
    python tools/translate_to_kurdish.py examples/sample_game.json output_ckb.json
    python tools/translate_to_kurdish.py game.po game_ckb.po --glossary tools/glossary_ckb.json
    python tools/translate_to_kurdish.py game.json out.json --source en --delay 0.3
"""

import argparse
import json
import re
import sys
import time
import urllib.parse
import urllib.request

# زمانی مەبەست: 'ku' (کوردی). بۆ سۆرانی هەمانە (دوای تر دەستکاریکاری بکە).
TARGET_LANG = "ku"
ENDPOINT = "https://translate.googleapis.com/translate_a/single"
# چاوەڕوانی نێوان داواکارییەکان (چرکە) — بۆ ڕێگرتن لە سنووری ڕێژەی Google.
DEFAULT_DELAY = 0.5


def translate_text(text, glossary, delay, source):
    if not text or not text.strip():
        return text
    lowered = text.strip().lower()
    # گلۆساری: وشەی تایبەتی یاری پێشتر جێگرەوەی بنووسە
    if lowered in glossary:
        return glossary[lowered]
    q = urllib.parse.quote(text, safe="")
    url = f"{ENDPOINT}?client=gtx&sl={source}&tl={TARGET_LANG}&dt=t&q={q}"
    try:
        req = urllib.request.Request(url, headers={"User-Agent": "Mozilla/5.0"})
        with urllib.request.urlopen(req, timeout=15) as r:
            data = json.load(r)
        # دۆخی وەڵام: [['بەشی_ترجمە', 'بەشی_سەرچاوە', ...], ...]
        parts = []
        for sentence in data[0]:
            if sentence and sentence[0]:
                parts.append(sentence[0])
        return "".join(parts)
    except Exception as e:
        print(f"[هەڵە] نەتوانرا ترجمە بکرێت: {text!r} -> {e}", file=sys.stderr)
        return text
    finally:
        if delay > 0:
            time.sleep(delay)


def translate_json(obj, glossary, delay, source):
    if isinstance(obj, dict):
        return {k: translate_json(v, glossary, delay, source) for k, v in obj.items()}
    if isinstance(obj, list):
        return [translate_json(v, glossary, delay, source) for v in obj]
    if isinstance(obj, str):
        return translate_text(obj, glossary, delay, source)
    return obj


PO_BLOCK_RE = re.compile(r'msgid "(.*)"\nmsgstr ""', re.DOTALL)


def translate_po(content, glossary, delay, source):
    """PO سادە: تەنیا بلۆکی msgid/msgstr یەکبەدەوام دەگۆڕێت."""

    def repl(m):
        src = m.group(1)
        if not src:
            return m.group(0)
        return f'msgid "{src}"\nmsgstr "{translate_text(src, glossary, delay, source)}"'

    return PO_BLOCK_RE.sub(repl, content)


def load_glossary(path):
    if not path:
        return {}
    try:
        with open(path, "r", encoding="utf-8") as f:
            return json.load(f)
    except FileNotFoundError:
        print(f"[تێبینی] گلۆسار نەدۆزرایەوە: {path}", file=sys.stderr)
        return {}


def main():
    ap = argparse.ArgumentParser(description="ترجمەی فایلەکانی یاری بۆ کوردیی سۆرانی (بێ API)")
    ap.add_argument("input", help="ناوی فایلی چەشنی ڕەسەن")
    ap.add_argument("output", help="ناوی فایلی دەرچوو")
    ap.add_argument("--glossary", default="tools/glossary_ckb.json", help="ڕێڕەوی گلۆسار")
    ap.add_argument("--source", default="auto", help="زمانی سەرچاوە (پێشوەر: auto)")
    ap.add_argument("--delay", type=float, default=DEFAULT_DELAY,
                    help="چاوەڕوانی نێوان داواکارییەکان (چرکە)")
    args = ap.parse_args()

    glossary = load_glossary(args.glossary)

    with open(args.input, "r", encoding="utf-8") as f:
        raw = f.read()

    if args.input.endswith(".json"):
        data = json.loads(raw)
        out = translate_json(data, glossary, args.delay, args.source)
        with open(args.output, "w", encoding="utf-8") as f:
            json.dump(out, f, ensure_ascii=False, indent=2)
    else:
        # .po / .txt / گشتی
        out = translate_po(raw, glossary, args.delay, args.source)
        with open(args.output, "w", encoding="utf-8") as f:
            f.write(out)

    print(f"تەواو بوو: {args.output}")


if __name__ == "__main__":
    main()
