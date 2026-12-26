"""Copies a built HD map package into src/70 and src/71: python tools/hdmap/import_maps.py <package>

<package> holds "Sharp - <Default|Redux> - Clouds/gamedata/textures" (HD-Map 0.2.4 and later). Only the
upscaled ("Sharp") maps with clouds ship: "Sharp - Default - Clouds" goes whole into 70 HD Map (Meadow of GAMMA included);
the files of "Sharp - Redux - Clouds" that differ from it (the Meadow of Redux X Meadow) go into 71 HD Map Redux X Meadow,
which the installer lays over 70.
Since 3.0.2 these ship at half size (video memory): the copies lose their largest mip level. 72 HD Map Sharp Levels and
73 (the Meadow of Redux X Meadow) hold the full-size level maps, an option since 3.0.3.
Run ground_detail.py afterwards: it makes the global map of 70 and 72."""
import filecmp, os, shutil, sys
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)) + '/..')
from dds_small import smaller

SRC = os.path.abspath(os.path.dirname(os.path.abspath(__file__)) + '/../../src')
package = sys.argv[1]
def top(meadow):
    return os.path.join(package, 'Sharp - %s - Clouds' % meadow, 'gamedata', 'textures')

def names(root):
    return sorted(os.path.relpath(os.path.join(d, f), root) for d, _, files in os.walk(root) for f in files)

default, redux = top('Default'), top('Redux')
files = names(default)
assert files and names(redux) == files, 'the variants hold different files'
HALF = {'70 HD Map': default, '71 HD Map Redux X Meadow': redux}
FULL = {'70 HD Map': '72 HD Map Sharp Levels', '71 HD Map Redux X Meadow': '73 HD Map Sharp Redux X Meadow'}
def write(folder, name, data):
    out = os.path.join(SRC, folder, 'gamedata', 'textures', name)
    os.makedirs(os.path.dirname(out), exist_ok=True)
    with open(out, 'wb') as f: f.write(data)

for folder in [*HALF, *FULL.values()]:
    shutil.rmtree(os.path.join(SRC, folder), ignore_errors=True)
for name in files:
    changed = not filecmp.cmp(os.path.join(default, name), os.path.join(redux, name), shallow=False)
    for folder, root in HALF.items():
        if folder.startswith('70') or changed:
            with open(os.path.join(root, name), 'rb') as f: data = f.read()
            # levels 2048 px, the global map 4096x8192; maps that are smaller already stay as they are
            is_global = 'ui_global_map' in name
            small = smaller(data, 8192 if is_global else 2048)
            write(folder, name, small)
            if small != data and not is_global:
                write(FULL[folder], name, data)
for folder in [*HALF, *FULL.values()]:
    found = [os.path.join(d, f) for d, _, fs in os.walk(os.path.join(SRC, folder)) for f in fs]
    print(folder, len(found), 'files', sum(map(os.path.getsize, found)) >> 20, 'MB')
