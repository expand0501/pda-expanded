"""Right proportions for the screen of Fatal Error's "Pocket PC" (PDA 0).

python -B tools/fatal-error/pocket_pc_screen.py <Fatal Error mod folder>
writes dev_pda_0_hud.ogf into src/102 FE Pocket PC Screen.

Fatal Error's model shows the PDA picture on a screen that is 1.52 wide for a 1.78 picture: everything looks 17% too tall.
Its other PDAs have 1.78. Here the screen and the glass over it get lower, and two plates of the same metal lie on the frame above
and below them, up to the screen as on the h1945. They cover the worn edge of the old opening. The case, the hands and the
animations stay as they are. The model lies on its side: x = height of the screen, z = width."""
import os, struct, sys
import numpy as np

MODEL = 'gamedata/meshes/dynamics/devices/dev_pda/dev_pda_0_hud.ogf'
ASPECT = 16 / 9             # of the whole PDA picture
HOLE_X = (-.0409, .0427)    # the opening in the case, metres
HOLE_Z = (-.0489, .0581)
PLATE_X = (-.0426, .0444)   # outer edge of the plates: inside the flat front of the case, past the chipped edge of the opening
PLATE_TOP = .0194           # .1 mm over the front of the case (.0193)
PLATE_LOW = .0170           # below the screen (.0180)
TUCK = .0004                # how far the plates reach over the case at their ends
METAL = ((1310, 1712, 408), (1675, 1285, 126))    # clean metal in dar_pda_0.dds for the lower and the upper plate: texel column where
                            # the mirrored rest joins (plain there), last column, first row. Rows 219-380 have a Windows logo in the bump map
LOGO = (215, 384)
TEXEL = 6400                # texels per metre of the case


def chunks(data):
    at = 0
    while at + 8 <= len(data):
        number, size = struct.unpack_from('<II', data, at)
        yield number, data[at + 8:at + 8 + size]
        at += 8 + size


def pack(parts):
    return b''.join(struct.pack('<II', n, len(d)) + d for n, d in parts)


def vertices(data):
    form, count = struct.unpack_from('<II', data)
    assert len(data) == 8 + count * 60, 'unexpected vertex format'
    return form, np.frombuffer(data, '<f4', offset=8).reshape(count, 15).copy()      # position, normal, T, B, uv, bone


def screen_scale(v):
    uv, p = v[:, 12:14], v[:, :3]
    m = np.linalg.lstsq(np.c_[uv, np.ones(len(v))], p, rcond=None)[0]
    return np.linalg.norm(m[0]) / np.linalg.norm(m[1]) / ASPECT


def quad(corners, normal, uv):
    p, t = np.array(corners, float), np.array(uv, float) / 2048
    e, d = p[1:3] - p[0], t[1:3] - t[0]
    tangent, binormal = (a / np.linalg.norm(a) for a in np.linalg.solve(d, e))
    v = np.zeros((4, 15), '<f4')
    v[:, :3], v[:, 3:6], v[:, 6:9], v[:, 9:12], v[:, 12:14] = p, normal, tangent, binormal, t
    faces = np.array([[0, 1, 2], [0, 2, 3]])
    if np.dot(np.cross(p[1] - p[0], p[2] - p[0]), normal) < 0:
        faces = faces[:, ::-1]
    return v, faces


def plates(edges):
    out = []
    z0, z1 = HOLE_Z[0] - TUCK, HOLE_Z[1] + TUCK
    for side, (outer, edge, (first, last, row)) in enumerate(zip(PLATE_X, edges, METAL)):
        rows = [row, row + abs(edge - outer) * TEXEL]
        rows.append(rows[1] + (PLATE_TOP - PLATE_LOW) * TEXEL)
        assert rows[2] < LOGO[0] or row > LOGO[1], 'the logo would show'
        # the piece of metal is shorter than the plate: the rest is mirrored, on the other end of each plate
        long = abs(last - first) / TEXEL
        assert z1 - z0 < 2 * long
        join = z0 + long if side else z1 - long
        for z in (z0, z1):
            cols = [first, first + abs(z - join) * TEXEL * (1 if last > first else -1)]
            out.append(quad([(outer, PLATE_TOP, join), (edge, PLATE_TOP, join), (edge, PLATE_TOP, z), (outer, PLATE_TOP, z)], (0, 1, 0),
                            [(cols[0], rows[0]), (cols[0], rows[1]), (cols[1], rows[1]), (cols[1], rows[0])]))
            out.append(quad([(edge, PLATE_TOP, join), (edge, PLATE_LOW, join), (edge, PLATE_LOW, z), (edge, PLATE_TOP, z)], (-1 if side else 1, 0, 0),
                            [(cols[0], rows[1]), (cols[0], rows[2]), (cols[1], rows[2]), (cols[1], rows[1])]))
    return out


def convert(data):
    top = list(chunks(data))
    meshes = [(n, list(chunks(d))) for n, d in chunks(dict(top)[9])]
    texture = lambda parts: dict(parts)[2].split(b'\0')[0].decode()
    # the glass has another cut of its texture, so only the display tells the scale; both get the same one (3.0.3 to 3.3.0
    # scaled the glass by its own texture: a grey box in the middle of the screen)
    display = next(vertices(dict(parts)[3])[1] for _, parts in meshes if 'screendisplay' in texture(parts))
    scale = screen_scale(display)
    middle = (display[:, 0].min() + display[:, 0].max()) / 2
    edges = [middle + (x - middle) * scale for x in (display[:, 0].min(), display[:, 0].max())]
    print('screen %.4f of its height' % scale)
    for number, parts in meshes:
        if 'item_pda2' not in texture(parts):
            continue
        for i, (n, d) in enumerate(parts):
            if n == 3:
                form, v = vertices(d)
                v[:, 0] = middle + (v[:, 0] - middle) * scale
                parts[i] = (n, struct.pack('<II', form, len(v)) + v.tobytes())
        assert dict(parts)[1][0] == 4
    for number, parts in meshes:
        if 'item_pda2' in texture(parts):
            continue
        d = dict(parts)
        form, v = vertices(d[3])
        f = np.frombuffer(d[4], '<u2', offset=4).reshape(-1, 3)
        for nv, nf in plates(edges):
            f = np.vstack([f, nf + len(v)])
            v = np.vstack([v, nv])
        assert len(v) < 65536
        new = {3: struct.pack('<II', form, len(v)) + v.astype('<f4').tobytes(), 4: struct.pack('<I', f.size) + f.astype('<u2').tobytes()}
        parts[:] = [(n, new.get(n, x)) for n, x in parts]
    body = pack([(n, pack(parts)) for n, parts in meshes])
    return pack([(n, body if n == 9 else d) for n, d in top])


if __name__ == '__main__':
    with open(os.path.join(sys.argv[1], MODEL), 'rb') as f:
        result = convert(f.read())
    path = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../../src/102 FE Pocket PC Screen', MODEL)
    path = sys.argv[2] if len(sys.argv) > 2 else path
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.write(result)
    print(os.path.normpath(path), len(result))
