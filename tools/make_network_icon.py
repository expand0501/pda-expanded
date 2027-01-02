"""Draws the PDA launcher icon of the Network app (a globe) as a 2x2 atlas: idle, hover, pressed, disabled."""
import pathlib
from PIL import Image, ImageChops, ImageDraw

S, K = 256, 4  # cell size, supersampling
# the greys of Fatal Error's own launcher icons (taskboard_app.dds, settings.dds)
STATES = {"e": (66, 65, 66), "h": (132, 130, 132), "t": (255, 255, 255), "d": (66, 65, 66)}
C, R, W = 128, 100, 13  # centre, radius, line width


def mask():
    size = S * K
    def box(x0, y0, x1, y1):
        return [x0 * K, y0 * K, x1 * K, y1 * K]
    lines = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(lines)
    d.ellipse(box(C - 46, C - R, C + 46, C + R), outline=255, width=W * K)  # meridians
    d.rectangle(box(C - W / 2, C - R, C + W / 2, C + R), fill=255)
    for y in (C - 50, C, C + 50):  # parallels
        d.rectangle(box(C - R, y - W / 2, C + R, y + W / 2), fill=255)
    disc = Image.new("L", (size, size), 0)
    ImageDraw.Draw(disc).ellipse(box(C - R, C - R, C + R, C + R), fill=255)
    lines = ImageChops.multiply(lines, disc)
    ImageDraw.Draw(lines).ellipse(box(C - R, C - R, C + R, C + R), outline=255, width=W * K)
    return lines.resize((S, S), Image.LANCZOS)


def cell(ink):
    im = Image.new("RGBA", (S, S), ink + (0,))
    im.putalpha(mask())
    return im


def main():
    root = pathlib.Path(__file__).resolve().parents[1]
    atlas = Image.new("RGBA", (S * 2, S * 2), (0, 0, 0, 0))
    for i, state in enumerate("ehtd"):
        atlas.paste(cell(STATES[state]), ((i % 2) * S, (i // 2) * S))
    atlas.save(root / "src/80 FE PDA App Access/gamedata/textures/ui/ui_pdax_network_app.dds")


main()
