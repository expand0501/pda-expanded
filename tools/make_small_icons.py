"""Half size copies of the HD picture sheets for places where a picture is drawn small (the active task above the map).
The sheets have one mip level (docs/notes.md), so the engine drops three of four pixels there and the picture looks torn.

python -B tools/make_small_icons.py    after every change of a sheet or its description (parts 01 and 02)

Every wide picture <id> gets <id>_pdax_small; ui_pda_map_tasks.script knows our pictures by their size, 252x143."""
import ast, os, re
import numpy as np
from PIL import Image

HERE = os.path.dirname(os.path.abspath(__file__))
SRC = os.path.join(HERE, '..', 'src')
SHEETS = (('01 HD pictures', 'zzzz_hdpni_icons.xml', 'ui_hdpni_icons'), ('02 Quest item pictures', 'zzzz_qip_icons.xml', 'ui_qip_icons'))


def encoder():
    """bc1() of pack.py, without the work folder that pack.py needs"""
    with open(os.path.join(HERE, 'pack.py'), encoding='utf-8') as f:
        tree = ast.parse(f.read())
    tree.body = [n for n in tree.body if isinstance(n, ast.FunctionDef) and n.name == 'bc1']
    space = {'np': np}
    exec(compile(tree, 'pack.py', 'exec'), space)
    return space['bc1']


def main():
    bc1 = encoder()
    for part, xml, sheet in SHEETS:
        base = os.path.join(SRC, part, 'gamedata')
        descr = os.path.join(base, 'configs/ui/textures_descr')
        with open(os.path.join(descr, xml), encoding='utf-8') as f:
            rects = re.findall(r'<texture id="([^"]+)" x="(\d+)" y="(\d+)" width="252" height="143"', f.read())
        assert rects and all(int(x) % 2 == int(y) % 2 == 0 for _, x, y in rects)
        textures = os.path.join(base, 'textures/ui')
        small = Image.open(os.path.join(textures, sheet + '.dds')).convert('RGB').reduce(2)
        path = os.path.join(textures, sheet + '_small.dds')
        with open(path, 'wb') as f:
            f.write(bc1(np.array(small)))
        lines = ['<w>', '\t<!-- Made by tools/make_small_icons.py -->', '\t<file name="ui\\%s_small">' % sheet]
        lines += ['\t\t<texture id="%s_pdax_small" x="%d" y="%d" width="126" height="71" />' % (i, int(x) // 2, int(y) // 2) for i, x, y in rects]
        with open(os.path.join(descr, xml.replace('.xml', '_small.xml')), 'w', newline='\r\n') as f:
            f.write('\n'.join(lines + ['\t</file>', '</w>', '']))
        error = np.array(small).astype(float) - np.array(Image.open(path).convert('RGB'))
        print(sheet, small.size, len(rects), 'pictures, PSNR %.1f' % (10 * np.log10(255 ** 2 / (error ** 2).mean())))


if __name__ == '__main__':
    main()
