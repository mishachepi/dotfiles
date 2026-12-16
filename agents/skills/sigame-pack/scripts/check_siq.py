"""Verify a built .siq pack before the game.

Usage: python3 -I check_siq.py <pack.siq>
Checks: XSD schema, every referenced media is in the zip, SHA-256 hashes match,
content types cover all extensions, every media file decodes (ffprobe),
no unused files, and long audio clips (>30 s) as warnings.
Exit code 1 on any error.
"""
import hashlib
import json
import re
import subprocess
import sys
import tempfile
import urllib.parse
import urllib.request
import xml.etree.ElementTree as ET
import zipfile
from pathlib import Path

XSD = Path("/tmp/quiz/ref/siq_5.xsd")
XSD_URL = "https://raw.githubusercontent.com/VladimirKhil/SI/master/assets/siq_5.xsd"
FOLDER = {"image": "Images", "audio": "Audio", "voice": "Audio", "video": "Video"}

pack = Path(sys.argv[1]).resolve()
z = zipfile.ZipFile(pack)
names = {urllib.parse.unquote(n): n for n in z.namelist()}
errors, warnings = [], []
raw = z.read("content.xml")

if not XSD.exists():
    XSD.parent.mkdir(parents=True, exist_ok=True)
    XSD.write_bytes(urllib.request.urlopen(XSD_URL, timeout=30).read())
with tempfile.NamedTemporaryFile(suffix=".xml") as tmp:
    tmp.write(raw)
    tmp.flush()
    r = subprocess.run(["xmllint", "--noout", "--schema", str(XSD), tmp.name], capture_output=True, text=True)
    if r.returncode:
        errors.append("schema: " + r.stderr.strip()[-500:])

root = ET.fromstring(raw)
N = "{" + root.tag.split("}")[0][1:] + "}"
declared = {f.get("name"): f.get("hash") for f in root.iter(N + "file")}
refs = set()
for it in root.iter(N + "item"):
    kind = it.get("type")
    if kind in FOLDER and it.get("isRef") == "True":
        refs.add(f"{FOLDER[kind]}/{(it.text or '').strip()}")

for ref in sorted(refs):
    if ref not in names:
        errors.append(f"missing in zip: {ref}")
for name, h in declared.items():
    if name in names and h and hashlib.sha256(z.read(names[name])).hexdigest().upper() != h.upper():
        errors.append(f"hash mismatch: {name}")
media = {n for n in names if "/" in n and not n.startswith("[")}
for n in sorted(media - refs):
    warnings.append(f"unused file: {n}")

types = z.read("[Content_Types].xml").decode()
for ext in {Path(n).suffix.lower().lstrip(".") for n in media}:
    if f'Extension="{ext}"' not in types:
        errors.append(f"content type missing for .{ext}")

with tempfile.TemporaryDirectory() as d:
    for n in sorted(media & refs):
        p = Path(d) / Path(n).name
        p.write_bytes(z.read(names[n]))
        r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "json", str(p)],
                           capture_output=True, text=True)
        if r.returncode:
            errors.append(f"does not decode: {n}")
            continue
        dur = float(json.loads(r.stdout).get("format", {}).get("duration", 0) or 0)
        if n.startswith("Audio/") and dur > 30:
            warnings.append(f"long clip {dur:.0f}s: {n}")

rounds = root.findall(f".//{N}round")
qs = sum(len(r.findall(f".//{N}question")) for r in rounds)
print(f"{pack.name}: {len(rounds)} rounds, {qs} questions, {len(media)} media, {pack.stat().st_size / 1e6:.1f} MB")
for w in warnings:
    print("WARN ", w)
for e in errors:
    print("ERROR", e)
print("OK" if not errors else f"{len(errors)} error(s)")
sys.exit(1 if errors else 0)
