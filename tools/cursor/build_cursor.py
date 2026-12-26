"""Builds the mouse cursor variants (part 63): python -I tools/cursor/build_cursor.py
Writes src/63 Cursor <arrow>_<sign>_<size> and the installer previews src/fomod/images/cursor_<arrow>_<sign>.png; the
installer page is in tools/installer/make_fomod.py. The engine shows only the top-left 40x40 texels of the cursor texture
(UICursor.cpp, InitInternal), so the textures stay 64x64 and the art fills a square of the chosen size.
Kanon Team radiation cursor redrawn; credits: Kanon Team, Lord-Infernis, Mad55.
"""
import os
from PIL import Image, ImageDraw

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..', 'src')
K = 40          # supersampled pixels per unit of the 26-unit design grid
FRAMES = 36
FPS = 19        # as in the original .seq
START, STEP = -30, 10   # sign angle in frame 1 and turn per frame, degrees clockwise (measured on the original)

# metal: (highlight, face, shade, cavity); color of the sign: RGB; size: side of the art in texels
METALS = {'white': ((232, 231, 235), (190, 188, 192), (178, 176, 180), (42, 30, 28)),
          'bronze': ((240, 218, 190), (188, 148, 112), (130, 88, 58), (62, 28, 10))}
COLORS = {'green': (128, 196, 70), 'gold': (232, 178, 64), 'red': (226, 66, 62), 'pink': (226, 100, 214),
          'blue': (70, 170, 240), 'white': (225, 232, 238)}
SIZES = (26, 32, 40)


def draw(angle, metal, color):
    hi, mid, lo, dark = [c + (255,) for c in metal]
    col = color + (255,)
    deep = tuple(v // 2 for v in color) + (255,)
    im = Image.new('RGBA', (26 * K, 26 * K), (0, 0, 0, 0))
    d = ImageDraw.Draw(im)
    P = lambda pts: [(x * K, y * K) for x, y in pts]
    poly = lambda pts, c: d.polygon(P(pts), fill=c)
    C = (18.8, 18.8)
    box = lambda r: P([(C[0] - r, C[1] - r), (C[0] + r, C[1] + r)])
    disc = lambda r, c: d.ellipse(box(r), fill=c)
    # body: outline, then metal faces
    poly([(0.2, 0.2), (22.6, 11.0), C, (11.6, 23.4)], (30, 22, 20, 255))
    disc(7.1, (30, 22, 20, 255))
    poly([(1.0, 1.0), (21.6, 11.2), (19.6, 13.0), (6.2, 5.4)], mid)   # top face
    poly([(1.0, 1.0), (10.4, 5.6), (5.4, 5.2)], hi)
    poly([(1.0, 1.0), (5.6, 5.0), (13.2, 21.8), (11.6, 22.0)], hi)    # left face
    poly([(5.2, 9.0), (6.0, 7.0), (13.2, 21.8), (11.6, 22.0)], lo)
    poly([(5.8, 5.6), (19.0, 12.8), (13.6, 20.6)], dark)              # cavity
    poly([(7.6, 7.8), (9.0, 8.4), (14.4, 17.4), (13.0, 17.6)], hi)    # inner strut
    # radiation sign
    disc(6.5, (104, 98, 88, 255))
    disc(5.7, (12, 10, 14, 255))
    for blade in (0, 120, 240):
        a = angle + blade
        d.pieslice(box(5.3), a - 32, a + 32, fill=col)
    disc(1.9, deep)
    disc(0.8, col)
    return im


def texture(art, size):
    tex = Image.new('RGBA', (64, 64), (0, 0, 0, 0))
    tex.paste(art.resize((size, size), Image.LANCZOS), (0, 0))
    return tex


def write_set(folder, frames, size):
    out = os.path.join(folder, 'gamedata', 'textures', 'ui')
    os.makedirs(out, exist_ok=True)
    for n, art in enumerate(frames):
        texture(art, size).save(os.path.join(out, 'ui_ani_cursor_%02d.dds' % (n + 1)))   # uncompressed 32-bit
    with open(os.path.join(out, 'ui_ani_cursor.seq'), 'w', newline='\r\n') as f:
        f.write('%d\n' % FPS)
        f.writelines('ui\\ui_ani_cursor_%02d\n' % (n + 1) for n in range(FRAMES))

    # read by pdax_tooltips (00): how far below the tip a tooltip has to stand
    conf = os.path.join(folder, 'gamedata', 'configs', 'plugins')
    os.makedirs(conf, exist_ok=True)
    with open(os.path.join(conf, 'pdax_cursor.ltx'), 'w', newline='\r\n') as f:
        f.write('[cursor]\nsize = %d\n' % size)


for mid, metal in METALS.items():
    for cid, color in COLORS.items():
        frames = [draw(START + STEP * n, metal, color) for n in range(FRAMES)]
        for size in SIZES:
            write_set(os.path.join(SRC, '63 Cursor %s_%s_%d' % (mid, cid, size)), frames, size)
        preview = Image.new('RGBA', (320, 320), (70, 75, 70, 255))
        preview.alpha_composite(frames[0].resize((288, 288), Image.LANCZOS), (16, 16))
        preview.save(os.path.join(SRC, 'fomod', 'images', 'cursor_%s_%s.png' % (mid, cid)))
