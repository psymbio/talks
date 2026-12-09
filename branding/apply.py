"""Puts the shared icon and the talk's own name into a built web/ folder.

Run from inside a talk directory, after `flutter create` has made web/ and
before `flutter build web`:

    python3 ../../branding/apply.py

Flutter regenerates web/ with its own logo every time it scaffolds one, so
this runs on every build rather than being committed once.
"""

import json
import pathlib
import re
import shutil
import sys

talk = pathlib.Path.cwd()
brand = pathlib.Path(__file__).resolve().parent
web = talk / 'web'

if not web.is_dir():
    sys.exit(
        f'{talk.name}: no web/ folder yet.\n'
        f'Run this from the repository root to make one for every talk:\n'
        f'    bash branding/brand_all.sh')

# --- the icons ------------------------------------------------------------
(web / 'icons').mkdir(exist_ok=True)
for src, dst in [
    ('favicon.png', 'favicon.png'),
    ('favicon.ico', 'favicon.ico'),
    ('icon-192.png', 'icons/Icon-192.png'),
    ('icon-512.png', 'icons/Icon-512.png'),
    ('icon-maskable-192.png', 'icons/Icon-maskable-192.png'),
    ('icon-maskable-512.png', 'icons/Icon-maskable-512.png'),
]:
    if (brand / src).is_file():
        shutil.copyfile(brand / src, web / dst)

# --- the tab: title, description, and a link to the .ico ------------------
title = talk.name
blurb = ''
title_file = talk / 'TITLE'
if title_file.is_file():
    lines = title_file.read_text().splitlines()
    if lines:
        title = lines[0].strip() or title
    if len(lines) > 1:
        blurb = lines[1].strip()

index = web / 'index.html'
html = index.read_text()

html = re.sub(r'<title>.*?</title>', f'<title>{title}</title>', html, count=1,
              flags=re.S)

if blurb:
    html = re.sub(r'(<meta name="description" content=")[^"]*(")',
                  lambda m: m.group(1) + blurb.replace('"', '&quot;') + m.group(2),
                  html, count=1)

# Browsers prefer an explicit .ico when one is offered; Flutter only links
# the png.
if 'favicon.ico' not in html:
    html = html.replace(
        '<link rel="icon" type="image/png" href="favicon.png"/>',
        '<link rel="icon" type="image/png" href="favicon.png"/>\n'
        '  <link rel="icon" type="image/x-icon" href="favicon.ico"/>',
        1)

index.write_text(html)

# --- the installed-app name ----------------------------------------------
manifest = web / 'manifest.json'
if manifest.is_file():
    data = json.loads(manifest.read_text())
    data['name'] = title
    data['short_name'] = title[:30]
    if blurb:
        data['description'] = blurb
    manifest.write_text(json.dumps(data, indent=4) + '\n')

print(f'{talk.name}: branded as "{title}"')
