#!/usr/bin/env python3
"""Godot web export'unu GamePix paketine cevirir: GamePix SDK'sini index.html'e ekler ve zip'ler.
Kullanim: python3 tools/make_gamepix.py build/web build/gamepix-escape-from-the-chef.zip"""
import sys, zipfile, pathlib, re
src = pathlib.Path(sys.argv[1]); out = pathlib.Path(sys.argv[2])
html = (src / "index.html").read_text(encoding="utf8")
sdk = '<script>window.__GPX=1;window.GamePixConfig={lifecycle:"manual"};</script>\n<script src="https://integration.gamepix.com/sdk/v3/gamepix.sdk.js"></script>\n'
if "gamepix.sdk.js" not in html:
    html = html.replace("<head>", "<head>\n" + sdk, 1)
html = re.sub(r'<html[^>]*lang="[^"]*"', '<html lang="en"', html, 1) if 'lang="' in html else html.replace("<html", '<html lang="en"', 1)
(src / "index.html").write_text(html, encoding="utf8")
with zipfile.ZipFile(out, "w", zipfile.ZIP_DEFLATED, compresslevel=9) as z:
    for f in sorted(src.iterdir()):
        if f.suffix in (".html", ".js", ".wasm", ".pck", ".png"):
            z.write(f, f.name)
print("OK", out, round(out.stat().st_size / 1e6, 1), "MB")
