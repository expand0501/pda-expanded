# Builds the white symbol atlas (cross, minus, plus, solid fill) and the diagonal of a faction with itself; the script tints them in game.
import os
from PIL import Image, ImageDraw

S, CELL = 8, 32
im = Image.new("RGBA", (CELL * 4 * S, CELL * S), (255, 255, 255, 0))
d = ImageDraw.Draw(im)
W = (255, 255, 255, 255)

def line(cell, a, b):
    d.line([((cell * CELL + a[0]) * S, a[1] * S), ((cell * CELL + b[0]) * S, b[1] * S)], fill=W, width=4 * S)

line(0, (8, 8), (24, 24))
line(0, (8, 24), (24, 8))
line(1, (7, 16), (25, 16))
line(2, (7, 16), (25, 16))
line(2, (16, 7), (16, 25))
d.rectangle([3 * CELL * S, 0, 4 * CELL * S - 1, CELL * S - 1], fill=W)

out = os.path.join(os.path.dirname(__file__), "..", "src", "35 PDA Relations Redesign", "gamedata", "textures", "ui", "xpr_relations")
os.makedirs(out, exist_ok=True)
im.resize((CELL * 4, CELL), Image.LANCZOS).save(os.path.join(out, "marks.dds"), pixel_format="DXT5")

# one cell of the table (74x33 units), so a texture of its own
im = Image.new("RGBA", (256 * 4, 128 * 4), (255, 255, 255, 0))
ImageDraw.Draw(im).line([(0, 0), (256 * 4, 128 * 4)], fill=W, width=3 * 4)
im.resize((256, 128), Image.LANCZOS).save(os.path.join(out, "same.dds"), pixel_format="DXT5")
