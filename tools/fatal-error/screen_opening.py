"""How far the case of each Fatal Error PDA reaches over its screen: FE_COVER and FE_ASPECT of part 89 (pda_overlay_0..5.ps).
python -B tools/fatal-error/screen_opening.py <Fatal Error mod folder>
Looked at from straight above, in heights of the screen; below 0 the case begins outside the screen."""
import os, struct, sys
import numpy as np
np.seterr(all='ignore')

FOLDER = 'gamedata/meshes/dynamics/devices/dev_pda'
OURS = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../src/102 FE Pocket PC Screen', FOLDER, 'dev_pda_0_hud.ogf')


def chunks(data):
    at = 0
    while at + 8 <= len(data):
        number, size = struct.unpack_from('<II', data, at)
        yield number & 0x7fffffff, data[at + 8:at + 8 + size]
        at += 8 + size


def read(path):
    """corners of the screen, triangles of the case; x = height of the screen, z = width, y = up"""
    case = []
    with open(path, 'rb') as f:
        meshes = dict(chunks(f.read()))[9]
    for _, mesh in chunks(meshes):
        parts = dict(chunks(mesh))
        texture, shader = parts[2].split(b'\0')[:2]
        count = struct.unpack_from('<I', parts[3], 4)[0]
        size = (len(parts[3]) - 8) // count
        raw = np.frombuffer(parts[3], 'u1', offset=8).reshape(count, size)
        at = 4 if size == 64 else 0         # two bone numbers first
        corners = raw[:, at:at + 12].copy().view('<f4').reshape(-1, 3)
        if b'overlay' in shader:
            screen = corners
        elif b'glass' not in texture:
            case.append(corners[np.frombuffer(parts[4], '<u2', offset=4).reshape(-1, 3)])
    return screen, np.concatenate(case)


def top(tri, x, z):
    a, b, c = (tri[:, i][:, [0, 2]] for i in range(3))
    e, f, r = b - a, c - a, np.array([x, z]) - a
    d = e[:, 0] * f[:, 1] - e[:, 1] * f[:, 0]
    s, t = (r[:, 0] * f[:, 1] - r[:, 1] * f[:, 0]) / d, (e[:, 0] * r[:, 1] - e[:, 1] * r[:, 0]) / d
    m = (s >= 0) & (t >= 0) & (s + t <= 1) & (abs(d) > 1e-14)
    return (tri[m, 0, 1] + s[m] * (tri[m, 1, 1] - tri[m, 0, 1]) + t[m] * (tri[m, 2, 1] - tri[m, 0, 1])).max() if m.any() else -1


def main():
    models = [(n, os.path.join(sys.argv[1], FOLDER, 'dev_pda_%s_hud.ogf' % n)) for n in ('0', '1', '2', '3', 'getac', 'milspec', 'new', 'black')]
    for name, path in models + [('0 of part 102', OURS)]:
        screen, case = read(path)
        lo, hi = screen.min(0), screen.max(0)
        height, mid = hi[0] - lo[0], (lo + hi) / 2
        cover = []
        for place in (lambda o: (hi[0] + o, mid[2]), lambda o: (lo[0] - o, mid[2]), lambda o: (mid[0], hi[2] + o), lambda o: (mid[0], lo[2] - o)):
            out = next(o for o in np.arange(-.006, .008, .00005) if top(case, *place(o)) > hi[1])
            cover.append('%.4f' % (-out / height))
        print('%-14s top, bottom, left, right %s | aspect %.3f | x %.4f to %.4f' % (name, ', '.join(cover), (hi[2] - lo[2]) / height, lo[0], hi[0]))


if __name__ == '__main__':
    main()
