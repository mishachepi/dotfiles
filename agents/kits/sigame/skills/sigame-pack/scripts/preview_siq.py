"""Preview a .siq pack as one HTML page: every question with its picture, audio, video, answer and comment.

Usage: python3 -I preview_siq.py <pack.siq> <out_dir>
Unpacks media into <out_dir>/ and writes <out_dir>/index.html. Answers are hidden behind a click.
"""
import html
import shutil
import sys
import urllib.parse
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

FOLDER = {"image": "Images", "audio": "Audio", "voice": "Audio", "video": "Video"}
pack, out = Path(sys.argv[1]), Path(sys.argv[2])
if out.exists():
    shutil.rmtree(out)
out.mkdir(parents=True)
z = zipfile.ZipFile(pack)
names = {urllib.parse.unquote(n): n for n in z.namelist()}
root = ET.fromstring(z.read("content.xml"))
N = "{" + root.tag.split("}")[0][1:] + "}"


def media_tag(kind, ref):
    src = f"{FOLDER[kind]}/{ref}"
    (out / FOLDER[kind]).mkdir(exist_ok=True)
    (out / src).write_bytes(z.read(names[src]))
    src = urllib.parse.quote(src)
    if kind == "image":
        return f'<img src="{src}">'
    if kind == "video":
        return f'<video controls preload="none" src="{src}"></video>'
    return f'<audio controls preload="none" src="{src}"></audio>'


def render(param):
    parts = []
    for it in param.iter(N + "item") if param is not None else []:
        kind, value = it.get("type"), (it.text or "").strip()
        parts.append(media_tag(kind, value) if kind in FOLDER else f"<p>{html.escape(value)}</p>")
    return "".join(parts)


body = [f"<h1>{html.escape(root.get('name', ''))}</h1>"]
for rnd in root.iter(N + "round"):
    body.append(f"<h2>{html.escape(rnd.get('name', ''))}</h2>")
    for theme in rnd.iter(N + "theme"):
        body.append(f"<h3>{html.escape(theme.get('name', ''))}</h3>")
        for q in theme.iter(N + "question"):
            params = {p.get("name"): p for p in q.iter(N + "param")}
            comment = q.find(f"{N}info/{N}comments")
            note = f"<p class=c>{html.escape(comment.text or '')}</p>" if comment is not None else ""
            body.append(
                f'<div class=q><b>{q.get("price")}</b>{render(params.get("question"))}'
                f'<details><summary>Ответ</summary>{render(params.get("answer"))}{note}</details></div>'
            )

css = ("body{font-family:-apple-system,sans-serif;max-width:900px;margin:auto;padding:20px;background:#111;color:#eee}"
       "h2{border-bottom:1px solid #555;margin-top:40px}.q{background:#222;padding:12px;margin:10px 0;border-radius:8px}"
       "img,video{max-width:100%;max-height:480px;display:block;margin:6px 0}summary{cursor:pointer;color:#8cf}"
       ".c{color:#aaa;font-style:italic}b{color:#fc6}")
(out / "index.html").write_text(
    f'<!doctype html><meta charset="utf-8"><title>{html.escape(pack.stem)}</title><style>{css}</style>{"".join(body)}',
    encoding="utf-8")
print(out / "index.html")
