"""The PDA's battery icon in white: modxml_pdax_header.script gives the outline and the bar their colors.
Same layout as the game's and Fatal Error's picture (outline 242x123 with a nub, bar 112x39 inside its 132x59 piece)."""
import pathlib
from PIL import Image, ImageDraw

OUT = pathlib.Path(__file__).resolve().parents[1] / "src/00 Core/gamedata/textures/ui/ui_pdax_battery.dds"

im = Image.new("RGBA", (256, 256), (255, 255, 255, 0))
d = ImageDraw.Draw(im)
white = (255, 255, 255, 255)
d.rectangle((0, 0, 241, 122), outline=white, width=4)
d.rectangle((242, 27, 255, 95), fill=white)
d.rectangle((10, 133 + 10, 121, 133 + 48), fill=white)
im.save(OUT, pixel_format="DXT5")
