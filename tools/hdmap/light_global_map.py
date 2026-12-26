"""Global map of the installer option "Optimized Map": the picture of 70 HD Map as BC1, half its video memory (no alpha).
python -B tools/hdmap/light_global_map.py       run after ground_detail.py; writes src/74 HD Map Optimized"""
import os, tempfile, subprocess
from PIL import Image
from ground_detail import SRC, TEXCONV, write
import numpy as np

REL = 'gamedata/textures/ui/ui_global_map.dds'

if __name__ == '__main__':
    with tempfile.TemporaryDirectory() as tmp:
        # texconv unpacks every mip level, so that none is made twice
        subprocess.run([TEXCONV, '-nologo', '-y', '-f', 'R8G8B8A8_UNORM', '-o', tmp, os.path.join(SRC, '70 HD Map', REL)], check=True, stdout=subprocess.DEVNULL)
        with open(os.path.join(tmp, 'ui_global_map.dds'), 'rb') as f:
            data = f.read()
    h, w, count = (int.from_bytes(data[i:i + 4], 'little') for i in (12, 16, 28))
    sizes = [(max(1, h >> i), max(1, w >> i)) for i in range(count)]
    at, levels = len(data) - sum(a * b * 4 for a, b in sizes), []
    assert at in (128, 148)
    for a, b in sizes:
        levels.append(np.frombuffer(data, 'u1', a * b * 4, at).reshape(a, b, 4)[..., :3])
        at += a * b * 4
    write(levels, 'BC1_UNORM', 8, os.path.join(SRC, '74 HD Map Optimized', REL))
