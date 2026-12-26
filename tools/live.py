"""Builds live/gamedata: every part of src/ merged into one folder, for the one MO2 live link "PDA Expanded (Claude live)".
  python tools/live.py            copies what changed in src/ (run after every change in src/)
  python tools/live.py --check    shows the differences, writes nothing
New parts are included by themselves. LEFT_OUT holds the parts Expand's install doesn't have, most of them alternatives of
an included one. A new alternative goes in there too: the script stops when two parts have different versions of a file and
the pair is not in REPLACES.
Files are copied, not linked: Map Zoom rewrites its config in the game's folder, which must not reach src/. For the same
reason a copy is replaced only when its source has changed (live/manifest.json), not when the copy itself differs."""
import hashlib, json, os, re, shutil, subprocess, sys

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..')
SRC, LIVE = os.path.join(ROOT, 'src'), os.path.join(ROOT, 'live')
OUT, MANIFEST = os.path.join(LIVE, 'gamedata'), os.path.join(LIVE, 'manifest.json')

CURSOR = '63 Cursor white_green_32'
LEFT_OUT = ('74 ',                                  # the lighter global map: Expand's install has the HD Map (72)
            '65 ',                                  # Waypoint and Map Pins: an installer option Expand's install doesn't have
            '81 ', '82 ', '84 ', '87 ',             # Fatal Error icons: Expand has 1x1 with tier, HD (83, 86)
            '92 ', '93 ', '94 ', '95 ', '96 ', '97 ')
# (later part, earlier part) that may have another version of the same file; the later one wins
REPLACES = {('09', '00'), ('09', '01'), ('09', '02'), ('71', '70'),
            ('72', '70'), ('72', '71'), ('73', '72')}    # scanlines over the pictures; Redux X Meadow over HD Map; the sharp maps over both


def parts():
    names = [n for n in os.listdir(SRC) if os.path.isdir(os.path.join(SRC, n, 'gamedata'))]
    names = [n for n in names if not n.startswith(LEFT_OUT) and (not n.startswith('63 Cursor') or n == CURSOR)]
    return sorted(names, key=lambda n: (int(re.match(r'\d+', n).group()), n))


def digest(path):
    with open(path, 'rb') as f:
        return hashlib.md5(f.read()).hexdigest()


def merged():
    files, clashes = {}, []
    for part in parts():
        base = os.path.join(SRC, part, 'gamedata')
        for folder, _, names in os.walk(base):
            for name in names:
                if name == '.gitkeep':
                    continue
                path = os.path.join(folder, name)
                rel = os.path.relpath(path, base).replace('\\', '/')
                key, md5 = rel.lower(), digest(path)
                old = files.get(key)
                if old and old['md5'] != md5 and (part.split()[0], old['part'].split()[0]) not in REPLACES:
                    clashes.append('%s: %s / %s' % (rel, old['part'], part))
                files[key] = dict(rel=old['rel'] if old else rel, path=path, md5=md5, part=part)
    return files, clashes


def game_runs():
    tasks = subprocess.run(['tasklist', '/fo', 'csv', '/nh'], capture_output=True, text=True, errors='replace').stdout
    return 'anomalydx' in tasks.lower()


def main():
    check = '--check' in sys.argv
    files, clashes = merged()
    if clashes:
        sys.exit('[live] parts with different versions of a file (add to LEFT_OUT or REPLACES):\n  ' + '\n  '.join(clashes))
    known = {}
    if os.path.exists(MANIFEST):
        with open(MANIFEST, encoding='utf-8') as f:
            known = json.load(f)
    changed = [k for k, f in files.items() if known.get(k) != f['md5'] or not os.path.exists(os.path.join(OUT, f['rel']))]
    gone = [k for k in known if k not in files]
    print('[live] %d parts, %d files: %d to copy, %d to remove' % (len(parts()), len(files), len(changed), len(gone)))
    if check:
        for k in changed + gone:
            print('  ' + k)
        return
    if (changed or gone) and game_runs():
        sys.exit('[live] the game is running: nothing changed, run again when it is closed')
    for k in changed:
        target = os.path.join(OUT, files[k]['rel'])
        os.makedirs(os.path.dirname(target), exist_ok=True)
        shutil.copyfile(files[k]['path'], target)
        known[k] = files[k]['md5']
    for k in gone:
        target = os.path.join(OUT, k)
        if os.path.exists(target):
            os.remove(target)
        del known[k]
    if changed or gone:
        with open(MANIFEST, 'w', encoding='utf-8') as f:
            json.dump(known, f, indent=0, sort_keys=True)
    print('[live] up to date: ' + os.path.normpath(OUT))


main()
