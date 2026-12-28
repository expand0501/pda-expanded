"""Pictures drawn from coordinates for 3.6.0:
  python tools/make_task_button.py
ui_pdax_task_button.dds (10 Better Tasklist): the button that switches between map and task list, a light solid button with an icon, so that
it does not look like the filter switches beside it. Twice its size on a 1080p screen (276x36 for 147x19 PDA units).
ui_pdax_case_frame.dds (00 Core): black frame inside the case of Fatal Error's PDA picture 1 (Dell Axim), laid over the uneven one by
modxml_pdax_header.script. Rect in PDA units: x 10..809, y 33..743 of the background (819x768); outside the opening it is empty."""
import os, struct
import numpy as np
from PIL import Image, ImageDraw

SRC = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src')
SS = 8
STATES = {'e': (178, 183, 192), 'h': (208, 213, 221), 't': (146, 151, 160)}
DARK = (24, 26, 30)


def save(img, part, name):
    a = np.array(img)
    h, w = a.shape[:2]
    head = struct.pack('<4s7I44x8I5I', b'DDS ', 124, 0x100F, h, w, w * 4, 0, 1, 32, 0x41, 0, 32, 0xFF0000, 0xFF00, 0xFF, 0xFF000000, 0x1000, 0, 0, 0, 0)
    with open(os.path.join(SRC, part, 'gamedata/textures/ui', name + '.dds'), 'wb') as f:
        f.write(head + a[..., [2, 1, 0, 3]].tobytes())


def smooth(draw_shapes, w, h, under):
    """shapes at SS times the size; under = colour behind the empty part, so that edges do not get dark"""
    big = Image.new('RGBA', (w * SS, h * SS), under + (0,))
    draw_shapes(ImageDraw.Draw(big))
    return big.resize((w, h), Image.BOX)


def button(colour, icon):
    w, h, k = 552, 54, 2 * SS                   # k: one pixel of a 1080p screen
    def shapes(d):
        d.rounded_rectangle((1 * k, .5 * k, 270 * k, 26.5 * k), 4 * k, fill=colour + (255,))
        x, cy, c = 12, 13.5, DARK + (255,)
        if icon == 'list':
            for i in (-1, 0, 1):
                y = cy + i * 5
                d.rectangle((x * k, (y - 1) * k, (x + 2) * k - 1, (y + 1) * k - 1), fill=c)
                d.rectangle(((x + 5) * k, (y - 1) * k, (x + 17) * k - 1, (y + 1) * k - 1), fill=c)
        else:
            p = [(0, -6), (5.5, -8), (11, -6), (16.5, -8), (16.5, 6), (11, 8), (5.5, 6), (0, 8)]
            d.line([((x + a) * k, (cy + b) * k) for a, b in p + p[:2]], fill=c, width=round(1.4 * k), joint='curve')
            for a, b0, b1 in ((5.5, -8, 6), (11, -6, 8)):
                d.line(((x + a) * k, (cy + b0) * k, (x + a) * k, (cy + b1) * k), fill=c, width=round(1.2 * k))
    return smooth(shapes, w, h, colour)


def case_frame():
    w, h, sx, sy = 1498, 998, 1.875, 1.40625
    box = [(10.08 - 10) * sx, (33.6 - 33) * sy, (808.76 - 10) * sx, (742 - 33) * sy]
    def shapes(d):
        for inset, c in ((0, (70, 74, 78)), (.8, (196, 200, 202)), (2.8, (60, 62, 64)), (3.8, (0, 0, 0)), (17, (104, 112, 110)), (18.2, (24, 24, 24))):
            r = max(16.5 - inset, 3.5)
            d.rounded_rectangle([round(v * SS) for v in (box[0] + inset, box[1] + inset, box[2] - inset, box[3] - inset)], r * SS, fill=c + (255,))
    return smooth(shapes, w, h, (70, 74, 78))


def main():
    sheet = Image.new('RGBA', (1120, 180), (0, 0, 0, 0))
    lines = ['<w>', '\t<!-- Picture and generator: tools/make_task_button.py -->', '\t<file name="ui\\ui_pdax_task_button">']
    for i, icon in enumerate(('list', 'map')):
        for j, (state, colour) in enumerate(STATES.items()):
            x, y = 2 + i * 558, 2 + j * 60
            sheet.paste(button(colour, icon), (x, y))
            for s in state + ('d' if state == 'e' else ''):
                lines.append('\t\t<texture id="ui_pdax_task_button_%s_%s" x="%d" y="%d" width="552" height="54" />' % (icon, s, x, y))
    save(sheet, '10 Better Tasklist', 'ui_pdax_task_button')
    descr = os.path.join(SRC, '10 Better Tasklist/gamedata/configs/ui/textures_descr/ui_pdax_task_button.xml')
    with open(descr, 'w', newline='\r\n') as f:
        f.write('\n'.join(lines + ['\t</file>', '</w>', '']))
    save(case_frame(), '00 Core', 'ui_pdax_case_frame')


main()
