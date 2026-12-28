"""Map markers of the filter "Important objects" (64 Map Icons): one texture and its description, drawn from coordinates.
  python tools/map-icons/make_map_icons.py
Every icon has a sprite for the PDA map and one for the minimap, at 2x the 19 and 14 units of the spots. One mip level:
with mips a low texture quality would shift the rects. Also writes the installer picture. Look chosen by Expand
(2026-12-25): dark square, frame and symbol in one muted colour per role. Since 3.1.0 also symbols without a
square (2026-12-26): pale, white and (3.1.1) "_plain" in the colours of the framed icons; with a soft shadow for the map,
"_compass" with a slight one, because the compass draws its own, very thin one. Since 3.5.2 "_round" (default): the framed
icons in a circle, so that the ring of a waypoint fits around them."""
import math, os
import numpy as np
from PIL import Image, ImageDraw, ImageFilter

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), '..', '..'))
DATA = os.path.join(ROOT, 'src', '64 Map Icons', 'gamedata')
SS = 8                                  # supersampling: the 100x100 field is 800 px
SPRITES = (('', 38, 6.5, 1), ('_small', 28, 7.5, 1.08))     # id suffix, texels, frame width, symbol scale
SYMBOLS = (('', 38, True), ('_small', 28, True), ('_compass', 28, False))   # of the styles without a square: id suffix, texels, shadow of the map
GAP = 2                                 # texels repeated around a sprite, so that filtering never reaches its neighbour
SIZE = (512, 512)
ROLE = dict(trader=(255, 200, 60), barman=(255, 140, 50), mechanic=(190, 205, 215), medic=(255, 62, 62),
            guide=(110, 235, 90), person=(84, 255, 226), special=(200, 125, 255), bed=(75, 150, 255), box=(222, 178, 130))


class Pen:
    """Draws a mask in units of a 100x100 field."""
    def __init__(self):
        self.img = Image.new('L', (100 * SS, 100 * SS), 0)
        self.d = ImageDraw.Draw(self.img)

    def _s(self, pts):
        return [(x * SS, y * SS) for x, y in pts]

    def poly(self, pts, on=255):
        self.d.polygon(self._s(pts), fill=on)

    def rect(self, x0, y0, x1, y1, r=0, on=255):
        self.d.rounded_rectangle([x0 * SS, y0 * SS, x1 * SS - 1, y1 * SS - 1], r * SS, fill=on)

    def disc(self, x, y, r, on=255):
        self.d.ellipse([(x - r) * SS, (y - r) * SS, (x + r) * SS, (y + r) * SS], fill=on)

    def line(self, x0, y0, x1, y1, w, on=255):
        n = math.hypot(x1 - x0, y1 - y0)
        dx, dy = (y0 - y1) / n * w / 2, (x1 - x0) / n * w / 2
        self.poly([(x0 + dx, y0 + dy), (x1 + dx, y1 + dy), (x1 - dx, y1 - dy), (x0 - dx, y0 - dy)], on)


def glyph(name):
    p = Pen()
    if name == 'trader':                                    # briefcase
        p.rect(34, 12, 66, 40, 7); p.rect(43, 21, 57, 40, 2, 0)
        p.rect(8, 30, 92, 86, 8)
        p.rect(8, 54, 92, 61, 0, 0); p.rect(41, 48, 59, 68, 3)
    elif name == 'barman':                                  # mug
        p.rect(60, 34, 92, 76, 12); p.rect(66, 45, 80, 65, 5, 0)
        p.rect(14, 26, 70, 92, 6)
        for x, r in ((22, 13), (42, 16), (62, 13)):
            p.disc(x, 23, r)
        p.rect(29, 48, 37, 80, 3, 0); p.rect(47, 48, 55, 80, 3, 0)
    elif name == 'mechanic':                                # wrench
        p.line(30, 70, 66, 34, 21); p.disc(28, 72, 21); p.disc(69, 31, 26)
        p.line(70, 30, 100, 0, 21, 0); p.disc(70, 30, 10.5, 0); p.disc(27, 73, 8.5, 0)
    elif name == 'medic':
        p.rect(35, 8, 65, 92, 3); p.rect(8, 35, 92, 65, 3)
    elif name == 'guide':                                   # signpost
        p.rect(44, 4, 57, 96, 3)
        p.poly([(18, 14), (76, 14), (94, 28), (76, 42), (18, 42)])
        p.poly([(82, 50), (24, 50), (6, 64), (24, 78), (82, 78)])
    elif name == 'person':                                  # head and shoulders
        p.disc(50, 29, 22)
        p.disc(50, 94, 40); p.rect(0, 92, 100, 100, 0, 0)
    elif name == 'special':                                 # exclamation point (Expand); a star is the squad leader's marker on this map
        p.poly([(36, 4), (64, 4), (58, 64), (42, 64)]); p.disc(50, 83, 12)
    elif name == 'bed':
        p.rect(4, 20, 16, 86, 3); p.rect(4, 58, 96, 73, 3); p.rect(84, 46, 96, 86, 3)
        p.rect(42, 34, 96, 60, 8); p.disc(29, 44, 11)
    elif name == 'box':                                     # crate with a lid
        p.rect(6, 16, 94, 38, 4); p.rect(12, 44, 88, 88, 4); p.rect(36, 53, 64, 63, 4, 0)
    return p.img


def muted(colour):
    grey = sum(colour) / 3
    return tuple(.82 * (grey + (c - grey) * .68) for c in colour)


def square(r):
    p = Pen()
    p.rect(50 - r, 50 - r, 50 + r, 50 + r, 3)
    return p.img


def disc(r):
    p = Pen()
    p.disc(50, 50, r)
    return p.img


def icon(name, frame, scale, shape=square, part=64):
    """Premultiplied RGBA of the whole field."""
    n = round(part * scale * SS)
    symbol = Image.new('L', (100 * SS,) * 2, 0)
    symbol.paste(glyph(name).resize((n, n), Image.LANCZOS), ((100 * SS - n) // 2,) * 2)
    colour = muted(ROLE[name])
    rgb, a = np.zeros((100 * SS, 100 * SS, 3)), np.zeros((100 * SS, 100 * SS, 1))
    for mask, c, opacity in ((shape(50), (0, 0, 0), .85), (shape(47), colour, 1), (shape(47 - frame), (6, 8, 12), 1),
                             (symbol, colour, 1)):
        m = np.array(mask, float)[..., None] / 255 * opacity
        rgb, a = np.array(c) * m + rgb * (1 - m), m + a * (1 - m)
    return np.dstack([rgb, a * 255])


def pale(colour):
    grey = sum(colour) / 3
    return tuple(.45 * (grey + (c - grey) * .70) + .55 * 215 for c in colour)


STYLES = (('_plain', lambda name: muted(ROLE[name])), ('_pale', lambda name: pale(ROLE[name])), ('_white', lambda name: (238,) * 3))


def symbol(name, colour, shadow):
    """Premultiplied RGBA of the whole field: the symbol with a thin dark edge. shadow: the map's, below and to the
    right, with a smaller symbol to make room; otherwise the slight one of the compass, all around."""
    side, small = 100 * SS, (200, 200)
    n = round((75 if shadow else 84) * SS)
    mask = Image.new('L', (side, side), 0)
    mask.paste(glyph(name).resize((n, n), Image.LANCZOS), ((side - n) // 2,) * 2)
    edge = mask.resize(small).filter(ImageFilter.MaxFilter(9)).resize((side, side), Image.BICUBIC)
    m, a = (np.array(im, float)[..., None] / 255 for im in (mask, edge))
    a = m + a * .55 * (1 - m)
    if shadow:
        moved = Image.new('L', (side, side), 0)
        moved.paste(mask, (5 * SS, 5 * SS))
        moved = moved.resize(small).filter(ImageFilter.MaxFilter(17)).filter(ImageFilter.GaussianBlur(6)).resize((side, side), Image.BICUBIC)
        strength = 1
    else:
        moved = Image.fromarray((a[..., 0] * 255).astype('uint8')).resize(small).filter(ImageFilter.MaxFilter(9)).filter(ImageFilter.GaussianBlur(6)).resize((side, side), Image.BICUBIC)
        strength = .45
    a = a + np.array(moved, float)[..., None] / 255 * strength * (1 - a)
    return np.dstack([np.array(colour) * m, a * 255])


def sprite(big, cell):
    """Straight-alpha RGBA, `cell` texels wide; averaged premultiplied, so that no edge gets a wrong colour."""
    small = np.dstack([np.array(Image.fromarray(big[..., i].astype('float32')).resize((cell, cell), Image.BOX)) for i in range(4)])
    a = np.maximum(small[..., 3:], 1e-6) / 255
    return np.clip(np.rint(np.dstack([small[..., :3] / a, small[..., 3:]])), 0, 255).astype('uint8')


def main():
    sheet = np.zeros((SIZE[1], SIZE[0], 4), 'uint8')
    lines, y = [], GAP
    rows = [(suffix, cell, lambda name, f=frame, s=scale: icon(name, f, s)) for suffix, cell, frame, scale in SPRITES]
    rows += [(style + suffix, cell, lambda name, c=colour, s=shadow: symbol(name, c(name), s))
             for style, colour in STYLES for suffix, cell, shadow in SYMBOLS]
    rows += [('_round' + suffix, cell, lambda name, f=frame, s=scale: icon(name, f, s, disc, 54)) for suffix, cell, frame, scale in SPRITES]
    for suffix, cell, draw in rows:
        for i, name in enumerate(ROLE):
            x = GAP + i * (cell + 2 * GAP)
            sheet[y - GAP:y + cell + GAP, x - GAP:x + cell + GAP] = np.pad(
                sprite(draw(name), cell), ((GAP, GAP), (GAP, GAP), (0, 0)), 'edge')
            lines.append('\t\t<texture id="ui_pdax_map_%s%s" x="%d" y="%d" width="%d" height="%d" />' % (name, suffix, x, y, cell, cell))
        y += cell + 2 * GAP
    Image.fromarray(sheet).save(os.path.join(DATA, 'textures', 'ui', 'ui_pdax_map_icons.dds'))       # uncompressed, no mips
    with open(os.path.join(DATA, 'configs', 'ui', 'textures_descr', 'ui_pdax_map_icons.xml'), 'w', newline='\r\n') as f:
        f.write('<w>\n\t<file name="ui\\ui_pdax_map_icons">\n%s\n\t</file>\n</w>\n' % '\n'.join(lines))
    picture = Image.new('RGB', (3 * 200 + 40, 3 * 200 + 40), (38, 40, 36))
    for i, name in enumerate(ROLE):
        a = icon(name, *SPRITES[0][2:], disc, 54)
        im = Image.fromarray(np.dstack([a[..., :3], np.full(a.shape[:2], 255)]).clip(0, 255).astype('uint8')).convert('RGB')
        picture.paste(im.resize((150, 150), Image.LANCZOS), (45 + i % 3 * 200, 45 + i // 3 * 200))
    picture.save(os.path.join(ROOT, 'docs', 'images', 'map_icons.jpg'), quality=92)


if __name__ == '__main__':
    main()
