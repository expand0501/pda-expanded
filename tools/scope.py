# Draws the scope shown over a kill target's face: python tools/scope.py [out.png]
# Expand, 2026-12-25: the view through a scope: tube ring with a metal edge, soft shadow inside the glass, almost black
# outside; the reticle of HD PDA Notification Icons' sniper picture (its tools/compose.py) scaled to fit, with a black outline.
# The aim point (tip of the top chevron) is the middle of the picture. The script sets the opacity (MCM, default 90 %).
# Units: picture height = 376, 0,0 = middle. ASPECT: a taskboard card on a 16:9 screen, so the ring is round there; notifications
# (1.76) show it 5 % narrower. Texture: 4x the task icon (83 x 60 units).
import os, sys
import numpy as np
from PIL import Image, ImageDraw

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', '06 Kill target crosshair', 'gamedata', 'textures', 'ui', 'qip_scope.dds')
SIZE, SS, HEIGHT, ASPECT = (332, 240), 4, 376, 1.85
R, RING = 166, 14                # glass radius, width of the tube
OUTSIDE, SHADE = .97, .75        # darkness outside the tube, at the edge of the glass
K = .8                           # scale of the reticle
OUTLINE = 2.6                    # black outline of the reticle

W, H = SIZE[0] * SS, SIZE[1] * SS

def reticle(x, y, dist, grow=0):
    """Coverage 0-1 of the reticle's lines, each side wider by grow"""
    m = Image.new('L', (W, H), 0)
    d = ImageDraw.Draw(m)
    def line(w, *p):
        d.line([((px / (ASPECT * HEIGHT) + .5) * W, (py / HEIGHT + .5) * H) for px, py in p], fill=255,
               width=round((w + 2 * grow) * H / HEIGHT), joint='curve')
    g = grow                     # the outline also goes around the ends of the lines
    for s in (-1, 1):
        line(5, (s * (146 * K - g), 0), (s * (R + 2), 0))
        for n in range(7):
            px = s * (38 + n * 16) * K
            line(4.6, (px, -g), (px, (30 if n % 2 == 0 else 18) * K + g))
    for py, a, h, w in ((0, 24, 24, 5.7), (48, 17, 16, 4.4), (90, 17, 16, 4.4), (132, 17, 16, 4.4)):
        e = g * .7
        line(w, (-a * K - e, (py + h) * K + e), (0, py * K), (a * K + e, (py + h) * K + e))
    line(5, (0, 136 * K), (0, R + 2))
    line(3, *[(((1 - t) ** 2 * 92 + 2 * t * (1 - t) * 232 + t * t * 308 - 332) * K,
               ((1 - t) ** 2 * 298 + 2 * t * (1 - t) * 262 + t * t * 150 - 86) * K) for t in (i / 59 for i in range(60))])
    return np.asarray(m) / 255. * (dist < R)

def scope():
    y, x = np.mgrid[0:H, 0:W]
    x, y = ((x + .5) / W - .5) * ASPECT * HEIGHT, ((y + .5) / H - .5) * HEIGHT
    dist = np.hypot(x, y)
    tube = (dist >= R) & (dist <= R + RING)
    t = np.clip((dist - R * .7) / (R * .3), 0, 1)
    alpha = np.where(dist < R, SHADE * (t * t * (3 - 2 * t)) ** 1.5, OUTSIDE)
    alpha = np.where(tube, 1, alpha)
    lit = np.clip((-x - 1.4 * y) / (dist * 1.72 + 1e-6), 0, 1)      # light from the upper left on both edges of the tube
    edge = np.exp(-((dist - (R + RING - 2.2)) / 1.5) ** 2) * (.35 + .65 * lit) + np.exp(-((dist - (R + 1.6)) / 1.2) ** 2) * .45 * (1 - lit)
    grey = np.where(tube, 14 + 105 * edge, 0)
    alpha = 1 - (1 - alpha) * (1 - reticle(x, y, dist, OUTLINE))
    top = reticle(x, y, dist)
    a = top + alpha * (1 - top)
    premul = 226 * top + grey * alpha * (1 - top)
    small = lambda v: np.asarray(Image.fromarray(v.astype('float32')).resize(SIZE, Image.BOX))
    a, premul = np.clip(small(a), 0, 1), small(premul)
    c = np.clip(premul / np.maximum(a, 1e-6), 0, 255)
    return Image.fromarray(np.dstack([c, c, c, a * 255]).round().astype('uint8'), 'RGBA')

# PDA notifications fade their children by replacing the texture alpha (engine, CUIColorAnimConrollerContainer), so the
# script can't set the opacity there: copies with the opacity baked in, qip_scope_<percent>.dds, 20 to 90 in steps of 10
# (100 is qip_scope.dds). zzz_quest_item_pictures_scope.script picks the nearest one.
STEPS = range(20, 100, 10)

if __name__ == '__main__':
    im = scope()
    if len(sys.argv) > 1:
        im.save(sys.argv[1])
    else:
        im.save(OUT)
        for pct in STEPS:
            v = im.copy()
            v.putalpha(im.getchannel('A').point(lambda a: round(a * pct / 100)))
            v.save(OUT.replace('.dds', '_%d.dds' % pct))
