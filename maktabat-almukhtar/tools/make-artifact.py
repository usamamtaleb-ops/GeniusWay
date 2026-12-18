"""ينشئ نسخة Claude (artifact) من web/index.html: يحذف ملفات الويب الخاصة ويعيد خطوط Google.
الاستعمال: python3 tools/make-artifact.py > /path/to/artifact/index.html"""
import re, sys, pathlib
s = pathlib.Path(__file__).resolve().parent.parent.joinpath('web', 'index.html').read_text()
s = re.sub(r'<!--web-only-->.*?<!--/web-only-->\n', '', s, flags=re.S)
s = s.replace('<link rel="stylesheet" href="fonts.css">',
 '<link rel="preconnect" href="https://fonts.googleapis.com">\n<link href="https://fonts.googleapis.com/css2?family=Aref+Ruqaa:wght@400;700&family=Reem+Kufi:wght@500;700&family=IBM+Plex+Sans+Arabic:wght@400;500;700&display=swap" rel="stylesheet">')
s = re.sub(r'<meta name="theme-color"[^>]*>\n<link rel="manifest"[^>]*>\n<link rel="icon"[^>]*>\n<link rel="apple-touch-icon"[^>]*>\n', '', s)
sys.stdout.write(s)
