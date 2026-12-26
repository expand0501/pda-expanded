"""Before/after sheets of the full and the half-size maps, at the size the PDA draws them on a 1920x1080 screen. Run with -B from
the mod folder: example_half.py <output folder> (reads the full-size package reports/HD-Map-0.3.1). "zoom" is the zoom of the PDA map (6 = the game's limit, 15 = ours, MCM);
one unit of the global map covers zoom * 1080 / 768 screen pixels. Half size = the file without its largest mip level.
Smaller levels are averaged here, and used from the size r__tf_mipbias -1 (the GAMMA setting) gives."""
import sys
from pathlib import Path
import numpy as np, cv2 as cv
from PIL import Image, ImageDraw, ImageFont
Image.MAX_IMAGE_PIXELS = None
SRC = Path('../../reports/HD-Map-0.3.1/Sharp - Default - Clouds/gamedata/textures')
W, H = 900, 560
# name, file, width of the map in units of the global map, centre of the view, zooms
CASES = (('level', 'map/map_garbage', 319, (.5, .5), (2, 6, 15)), ('global', 'ui/ui_global_map', 1024, (.45, .62), (1, 3, 6)))

def view(a, units, centre, zoom, half):
    h, w = a.shape[:2]
    step = w / (units * zoom * 1080 / 768)    # full-size texels per screen pixel
    n = max(int(np.log2(step) - 1 + .5) if step > 2 else 0, half)
    k = 2 ** n
    x0, y0 = (max(0, int(c * s - v * step / 2) // 16 * 16) for c, s, v in zip(centre, (w, h), (W, H)))
    cut = a[y0:y0 + int(H * step) + 48, x0:x0 + int(W * step) + 48].astype('f')
    cut = cut[:cut.shape[0] // 16 * 16, :cut.shape[1] // 16 * 16]
    for _ in range(n): cut = cv.resize(cut, (cut.shape[1] // 2, cut.shape[0] // 2), interpolation=cv.INTER_AREA)
    x, y = np.meshgrid((np.arange(W) + .5) * step / k - .5, (np.arange(H) + .5) * step / k - .5)
    s = cv.remap(cut, x.astype('f'), y.astype('f'), cv.INTER_LINEAR, borderMode=cv.BORDER_CONSTANT)
    alpha = s[:, :, 3:] / 255
    return np.clip(s[:, :, :3] * alpha + 18 * (1 - alpha) + .5, 0, 255).astype('uint8')

out = Path(sys.argv[1])
font = ImageFont.truetype('arialbd.ttf', 24)
for name, key, units, centre, zooms in CASES:
    a = np.array(Image.open(SRC / (key + '.dds')).convert('RGBA'))
    sheet = Image.fromarray(np.vstack([np.hstack([view(a, units, centre, z, half) for half in (0, 1)]) for z in zooms]))
    d = ImageDraw.Draw(sheet)
    for i, z in enumerate(zooms):
        for j, t in enumerate(('Full', 'Half')):
            d.text((j * W + 10, i * H + 8), '%s size, map zoom %s' % (t, z), font=font, fill='#ffd060', stroke_width=3, stroke_fill='black')
    sheet.save(out / ('maps_%s.png' % name))
