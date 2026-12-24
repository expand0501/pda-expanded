"""Backgrounds behind the item icon of the "Item received" / "Item lost" notifications, for items without a rendered
picture: a game surface seen from above per item type, with the brush strokes of the quest item pictures, a light spot
in the middle and dark corners. The icon gets a hard black shadow (drawn by the script in game).
python tools/make_news_background.py writes the sheet and its description to part 00 (then run tools/scanlines.py for part 09)
and the comparison picture reports/pda-news-bg/example2.png."""
import os, sys, cv2, numpy as np
from PIL import Image, ImageDraw, ImageFont
HERE = os.path.dirname(os.path.abspath(__file__)); ROOT = HERE + '/../../..'
sys.path.insert(0, HERE); from style import kuwahara, lab
TEX = ROOT + '/external/unpacked/anomaly/textures/'
OUT = ROOT + '/reports/pda-news-bg/'
W, H = 504, 286            # twice the size of an item picture (252x143)
PAD, SHADOW = .1, 4        # free margin around the icon; shadow offset in pixels of a 252x143 picture
SPOT, CORNER = 13, .55     # lightness added in the middle; brightness lost in the corners
# type (names: IDS): texture, part shown (width, 0..1), quarter turn, median lightness, contrast (deviation), colour share
STYLES = {'Weapons': ('wood/wood_plank7', .6, True, 30, 7, .6), 'Medicine': ('tile/tile_white_01', .6, False, 40, 9, .7),
          'Tools, parts': ('mtl/mtl_rusty_0', 1, False, 29, 5, .7), 'Outfits, helmets': ('prop/prop_brezent', .9, False, 29, 4, .9),
          'Everything else': ('grnd/grnd_concrete_01', .8, False, 29, 5, .6)}
IDS = {'Weapons': 'weapon', 'Medicine': 'medicine', 'Tools, parts': 'tool', 'Outfits, helmets': 'outfit', 'Everything else': 'other'}
GD = HERE + '/../src/00 Core/gamedata/'

def background(style):
    name, part, turn, light, contrast, colour = STYLES[style]
    t = np.array(Image.open(TEX + name + '.dds').convert('RGB'))[..., ::-1]
    if turn: t = np.rot90(t).copy()
    w = int(t.shape[1] * part); h = min(int(w * H / W), t.shape[0])
    f = cv2.resize(t[:h, :w], (W, H), interpolation=cv2.INTER_AREA if w > W else cv2.INTER_CUBIC).astype(np.float32)
    a = lab(kuwahara(f, 3)); L = a[..., 0]
    L = np.clip((L - np.median(L)) * contrast / (L.std() + 1e-3), -18, 14) + light
    a[..., 1:] *= colour
    y, x = np.mgrid[-1:1:H * 1j, -1:1:W * 1j]; r = x * x + y * y
    a[..., 0] = (L + SPOT * np.exp(-r / .35)) * (1 - CORNER * np.clip(r / 2, 0, 1))
    return (np.clip(cv2.cvtColor(a.astype(np.float32), cv2.COLOR_LAB2RGB), 0, 1) * 255).round().astype(np.uint8)

def sheet():
    """512x512 sheet, cells of 256x152 with two repeated edge texels, as in the quest item pictures (tools/scanlines.py)."""
    src = open(HERE + '/pack.py', encoding='utf-8').read(); ns = {'np': np}
    exec(src[src.index('def bc1'):src.index('if __name__')], ns)       # the DXT1 encoder of HD PDA Icons
    atlas = np.zeros((512, 512, 3), np.uint8); lines = []
    for i, style in enumerate(STYLES):
        x, y = i % 2 * 256, i // 2 * 152
        p = np.array(Image.fromarray(background(style)).resize((252, 143), Image.LANCZOS))
        atlas[y:y + 152, x:x + 256] = cv2.copyMakeBorder(p, 2, 7, 2, 2, cv2.BORDER_REPLICATE)
        lines.append(f'\t\t<texture id="pdax_news_bg_{IDS[style]}" x="{x + 2}" y="{y + 2}" width="252" height="143" />')
    os.makedirs(GD + 'textures/ui', exist_ok=True); os.makedirs(GD + 'configs/ui/textures_descr', exist_ok=True)
    with open(GD + 'textures/ui/ui_pdax_news_bg.dds', 'wb') as f: f.write(ns['bc1'](atlas))
    with open(GD + 'configs/ui/textures_descr/ui_pdax_news_bg.xml', 'w', newline='\r\n') as f:
        f.write('\n'.join(['<w>', '\t<file name="ui\\ui_pdax_news_bg">'] + lines + ['\t</file>', '</w>', '']))

def example():
    atlas = Image.open(ROOT + '/external/unpacked/textures_ui/textures/ui/ui_icon_equipment.dds')
    # inventory grid x, y, width, height of two items per type, none of them has a rendered picture
    items = {'Weapons': [(25, 0, 5, 2), (37, 78, 2, 1)], 'Medicine': [(8, 65, 1, 1), (5, 66, 1, 1)],
             'Tools, parts': [(2, 30, 2, 2), (6, 19, 1, 1)], 'Outfits, helmets': [(92, 0, 2, 3), (78, 2, 2, 2)],
             'Everything else': [(6, 5, 1, 1), (1, 63, 1, 1)]}
    font = ImageFont.truetype('arial.ttf', 20)
    sheet = Image.new('RGB', (180 + 4 * 262, 40 + 5 * 153), (24, 26, 27)); d = ImageDraw.Draw(sheet)
    for c, t in enumerate(('now', 'new', 'now', 'new')): d.text((180 + c * 262, 8), t, font=font, fill=(230, 230, 230))
    for r, (style, two) in enumerate(items.items()):
        Y = 40 + r * 153; d.text((10, Y + 60), style, font=font, fill=(230, 230, 230))
        new = Image.fromarray(background(style)).resize((252, 143), Image.LANCZOS)
        for i, (gx, gy, gw, gh) in enumerate(two):
            icon = atlas.crop((gx * 50, gy * 50, (gx + gw) * 50, (gy + gh) * 50))
            s = min(252 * (1 - 2 * PAD) / icon.width, 143 * (1 - 2 * PAD) / icon.height)
            icon = icon.resize((round(icon.width * s), round(icon.height * s)), Image.LANCZOS)
            pos = (252 - icon.width) // 2, (143 - icon.height) // 2
            for k, bg in enumerate((Image.new('RGB', (252, 143)), new)):
                p = bg.copy()
                if k: p.paste((0, 0, 0), (pos[0] + SHADOW, pos[1] + SHADOW), icon.getchannel('A'))
                p.paste(icon, pos, icon); sheet.paste(p, (180 + (i * 2 + k) * 262, Y))
    os.makedirs(OUT, exist_ok=True); sheet.save(OUT + 'example2.png')

if __name__ == '__main__': sheet(); example()
