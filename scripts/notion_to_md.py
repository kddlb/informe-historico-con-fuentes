#!/usr/bin/env python3
"""Convert a notion-fetch result (or its page content) to plain Markdown.

Usage: python3 notion_to_md.py <fetched-file> [<output.md>]

The input can be the raw JSON the fetch tool returned, the "text" field of it,
or just the content between <content> and </content>. Output goes to stdout
when no output path is given. Links, pipe tables and fenced code blocks
(including the Mermaid timeline) pass through unchanged.
"""
import json
import re
import sys


def load(path):
    raw = open(path, encoding="utf-8").read()
    try:
        data = json.loads(raw)
        raw = data.get("text", raw) if isinstance(data, dict) else raw
    except (json.JSONDecodeError, ValueError):
        pass
    m = re.search(r"<content>\n?(.*?)\n?</content>", raw, re.S)
    title = None
    t = re.search(r'"title"\s*:\s*"((?:[^"\\]|\\.)*)"', raw)
    if t:
        title = json.loads('"' + t.group(1) + '"').replace("\\[", "[").replace("\\]", "]")
    return (m.group(1) if m else raw), title


def convert_inline(line):
    line = re.sub(r"<b>(.*?)</b>", r"**\1**", line)
    line = re.sub(r"<i>(.*?)</i>", r"*\1*", line)
    line = re.sub(r"<s>(.*?)</s>", r"~~\1~~", line)
    line = re.sub(r"<u>(.*?)</u>", r"\1", line)
    line = re.sub(r'<span[^>]*>(.*?)</span>', r"\1", line)

    def date(m):
        attrs = dict(re.findall(r'([\w-]+)="([^"]*)"', m.group(0)))
        s = attrs.get("start", "")
        if attrs.get("end"):
            s += " – " + attrs["end"]
        return s

    line = re.sub(r"<date [^>]*/>", date, line)
    line = re.sub(r'<mention url="[^"]*">(.*?)</mention>', r"\1", line)
    line = re.sub(r'<mention url="([^"]*)"\s*/>', r"\1", line)
    line = re.sub(r"<br\s*/>", "  \n", line)
    line = re.sub(r"\\<", "<", line)
    return line


def convert(content):
    out, in_fence, fence = [], False, ""
    for line in content.split("\n"):
        stripped = line.strip()
        fm = re.match(r"^(`{3,}|~{3,})", stripped)
        if fm:
            if not in_fence:
                in_fence, fence = True, fm.group(1)
            elif stripped.startswith(fence) and stripped.strip("`~") == "":
                in_fence = False
            out.append(line)
            continue
        if in_fence:
            out.append(line)
            continue
        if re.match(r"^</?(callout|quote|toggle|columns?|tabs?)\b[^>]*>$", stripped):
            # Wrapper tags: drop them, keep what's inside.
            continue
        if stripped == "<p />":
            out.append("")
            continue
        out.append(convert_inline(line))
    text = "\n".join(out)
    return re.sub(r"\n{3,}", "\n\n", text).strip() + "\n"


def main():
    if len(sys.argv) < 2:
        sys.exit(__doc__)
    content, title = load(sys.argv[1])
    md = convert(content)
    if title and not md.lstrip().startswith("# "):
        md = f"# {title}\n\n{md}"
    if len(sys.argv) > 2:
        open(sys.argv[2], "w", encoding="utf-8").write(md)
    else:
        sys.stdout.write(md)


if __name__ == "__main__":
    main()
