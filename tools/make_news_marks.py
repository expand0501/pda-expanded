"""Marks on item notifications: green "+" (received) and red "-" (lost), drawn from coordinates (style B; Expand, 2026-12-23), and the
soft oval shadow under an item icon.
python tools/make_news_marks.py writes the textures and their descriptions to part 00."""
import os
from PIL import Image, ImageDraw, ImageFilter
GD = os.path.dirname(os.path.abspath(__file__)) + '/../src/00 Core/gamedata/'
SS = 8                     # supersampling
SIZE = 40                  # mark in pixels of a 252x143 picture; pdax_news_items.script places it
GREEN, RED, OUTLINE = (92, 168, 74, 255), (196, 62, 50, 255), (12, 13, 14, 255)

def mark(plus):
    n = SIZE * SS; im = Image.new('RGBA', (n, n)); d = ImageDraw.Draw(im); c = n / 2
    for grow, colour in ((n * .06, OUTLINE), (0, GREEN if plus else RED)):
        r, t = n * .32 + grow, n * .1 + grow
        d.rectangle([c - r, c - t, c + r, c + t], fill=colour)
        if plus: d.rectangle([c - t, c - r, c + t, c + r], fill=colour)
    return im.resize((SIZE, SIZE), Image.LANCZOS)

def shadow():
    """Black oval, radius 40 of 128, blurred: the rest of the square is room for the blur."""
    a = Image.new('L', (128 * SS, 128 * SS)); ImageDraw.Draw(a).ellipse([24 * SS, 24 * SS, 104 * SS, 104 * SS], fill=175)
    im = Image.new('RGBA', (128, 128), (0, 0, 0, 255))
    im.putalpha(a.resize((128, 128), Image.LANCZOS).filter(ImageFilter.GaussianBlur(8)))
    return im

def describe(file, lines):
    with open(GD + f'configs/ui/textures_descr/{file}.xml', 'w', newline='\r\n') as f:
        f.write('\n'.join(['<w>', f'\t<file name="ui\\{file}">'] + lines + ['\t</file>', '</w>', '']))

if __name__ == '__main__':
    shadow().save(GD + 'textures/ui/ui_pdax_news_shadow.dds')
    describe('ui_pdax_news_shadow', ['\t\t<texture id="pdax_news_shadow" x="0" y="0" width="128" height="128" />'])
    sheet = Image.new('RGBA', (128, 64)); lines = []
    for x, name in ((12, 'in'), (76, 'out')):
        sheet.paste(mark(name == 'in'), (x, 12))
        lines.append(f'\t\t<texture id="pdax_news_mark_{name}" x="{x}" y="12" width="{SIZE}" height="{SIZE}" />')
    sheet.save(GD + 'textures/ui/ui_pdax_news_marks.dds')              # uncompressed, with transparency
    describe('ui_pdax_news_marks', lines)
