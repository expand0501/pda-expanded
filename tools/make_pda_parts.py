"""ui_pdax_pda_parts.dds (00 Core): parts of the game's PDA that its own sheet has only with an uneven end.
  python tools/make_pda_parts.py <ui_actor_pda.dds of the game> <ui_actor_pda_0.dds> <_1> <_2 of Fatal Error>
Filter button (e, t; 179x19) with a round right end, the mirrored curve of its left end; scroll arrow down (E, H_T; 17x26)
as a plain box like the arrow up, one row higher so that it ends level with the arrow right; the lower rows stay empty so
that its place in the scroll bar does not change. Map background with a square corner at the lower right. Ends of the tab bar:
each piece is one picture as high as the bar, so its lines can't jump by a pixel. Tab buttons (172x27) with a stronger slant:
drawn at two thirds of their width, the one pixel wide line fell apart into dots. Only the left one: the right one of a button lay
on the left one of the next and doubled it. The last button gets its right slant from the end of the bar (slant, 28x27; brighter, because the
game draws the buttons brighter than the bar)."""
import os, struct, sys
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', '00 Core', 'gamedata', 'textures', 'ui', 'ui_pdax_pda_parts.dds')
W, H, SS = 1024, 256, 16
RX, RY = 7.5, 9.0       # curve of the left end, measured in the sheet


def round_end(sheet, y):
    btn = sheet[y:y + 19, 0:179].astype(float)
    line, inside = btn[0, 90].copy(), btn[9, 90].copy()
    btn[:, 160:] = np.repeat(btn[:, 90:91], 19, axis=1)
    ys, xs = np.mgrid[0:19 * SS, 0:19 * SS]
    dx = np.clip(((xs + .5) / SS + 160 - (178.5 - RX)) / RX, 0, None)
    dy = ((ys + .5) / SS - 9.5) / RY
    r = np.hypot(dx, dy)
    slope = np.hypot(dx / RX, dy / RY) / np.maximum(r, 1e-6)
    away = (r - 1) / np.maximum(slope, 1e-6)            # distance to the curve in pixels
    stroke, fill = np.abs(away) <= .5, away < -.5
    def mean(m): return m.reshape(19, SS, 19, SS).mean((1, 3))[..., None]
    s, f = mean(stroke), mean(fill)
    end = np.zeros((19, 19, 4))
    alpha = s * line[3] + f * inside[3]
    end[..., :3] = (s * line[3] * line[:3] + f * inside[3] * inside[:3]) / np.maximum(alpha, 1e-6)
    end[..., 3:] = alpha
    btn[:, 160:] = end
    return btn


def arrow_down(sheet, x):
    out = np.zeros((26, 17, 4))
    box = sheet[215:233, x:x + 17][::-1]
    out[:9], out[9], out[10:19] = box[:9], box[9], box[9:]
    return out


def map_background(sheet):
    top, back = sheet[153:169, :955], sheet[164:165, :955]
    bottom = np.repeat(back, 16, axis=0)
    bottom[15] = sheet[156, :955]
    return np.concatenate([top, np.repeat(back, 16, axis=0), bottom])


def bar_ends(sheet):
    """left end: border, upper line, filling | right end: border, lower line, filling | lower line | upper line"""
    line, inside = sheet[1, 205], sheet[12, 205]
    left = np.zeros((27, 256, 4))
    left[1:26] = inside
    right = left.copy()
    left[0], left[:26, :2] = line, line
    right[26], right[1:, -2:] = line, line
    low, up = np.zeros((27, 8, 4)), np.zeros((27, 8, 4))
    low[26], up[0] = line, line
    return left, right, low, up


def tab_button(sheet, x, alpha, sides=(27,)):
    btn = sheet[215:242, x:x + 172].astype(float)
    ys, xs = np.mgrid[0:27 * SS, 0:172 * SS] / SS + .5 / SS
    if x != 628:                    # the active button keeps its glowing frame
        rows, cols = np.mgrid[1:26, 0:172]
        btn[1:26][np.abs(rows + cols - 171) < 2] = 0
    slant = sum(np.abs(xs + ys - at) < 1.1 for at in sides) > 0
    new = slant.reshape(27, SS, 172, SS).mean((1, 3)) * alpha
    new[[0, 26]] = 0
    over = new > btn[..., 3]
    btn[over] = np.concatenate([np.full((over.sum(), 3), 255.), new[over][:, None]], axis=1)
    return btn


def main():
    sheets = [np.array(Image.open(p).convert('RGBA')) for p in sys.argv[1:5]]
    sheet = sheets[0]
    img = np.zeros((H, W, 4))
    img[2:21, 2:181] = round_end(sheet, 115)
    img[24:43, 2:181] = round_end(sheet, 134)
    img[2:28, 190:207] = arrow_down(sheet, 244)
    img[2:28, 212:229] = arrow_down(sheet, 208)
    for i, (x, alpha) in enumerate(((282, 109), (455, 109), (628, 140))):
        img[2:29, 240 + i * 176:412 + i * 176] = tab_button(sheet, x, alpha)
    img[2:29, 772:800] = tab_button(sheet, 282, 179, (172,))[:, 144:]
    img[[2, 28], 772:800] = 0
    img[50:98, 2:957] = map_background(sheet)
    for i, s in enumerate(sheets):
        y = 104 + i * 32
        for x, part in zip((2, 262, 522, 534), bar_ends(s)):
            img[y:y + 27, x:x + part.shape[1]] = part
    img = np.clip(img + .5, 0, 255).astype(np.uint8)
    head = struct.pack('<4s7I44x8I5I', b'DDS ', 124, 0x100F, H, W, W * 4, 0, 1, 32, 0x41, 0, 32, 0xFF0000, 0xFF00, 0xFF, 0xFF000000, 0x1000, 0, 0, 0, 0)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'wb') as f:
        f.write(head + img[..., [2, 1, 0, 3]].tobytes())


main()
