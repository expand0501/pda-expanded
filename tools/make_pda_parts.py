"""ui_pdax_pda_parts.dds (00 Core): two parts of the game's PDA that its own sheet has only with an uneven end.
  python tools/make_pda_parts.py <ui_actor_pda.dds of the game>
Filter button (e, t; 179x19) with a round right end, the mirrored curve of its left end; scroll arrow down (E, H_T; 17x26)
as a plain box like the arrow up, the lower 8 rows stay empty so that its place in the scroll bar does not change."""
import os, struct, sys
import numpy as np
from PIL import Image

OUT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', 'src', '00 Core', 'gamedata', 'textures', 'ui', 'ui_pdax_pda_parts.dds')
W, H, SS = 256, 64, 16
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
    out[:18] = sheet[215:233, x:x + 17][::-1]
    return out


def main():
    sheet = np.array(Image.open(sys.argv[1]).convert('RGBA'))
    img = np.zeros((H, W, 4))
    img[2:21, 2:181] = round_end(sheet, 115)
    img[24:43, 2:181] = round_end(sheet, 134)
    img[2:28, 190:207] = arrow_down(sheet, 244)
    img[2:28, 212:229] = arrow_down(sheet, 208)
    img = np.clip(img + .5, 0, 255).astype(np.uint8)
    head = struct.pack('<4s7I44x8I5I', b'DDS ', 124, 0x100F, H, W, W * 4, 0, 1, 32, 0x41, 0, 32, 0xFF0000, 0xFF00, 0xFF, 0xFF000000, 0x1000, 0, 0, 0, 0)
    os.makedirs(os.path.dirname(OUT), exist_ok=True)
    with open(OUT, 'wb') as f:
        f.write(head + img[..., [2, 1, 0, 3]].tobytes())


main()
