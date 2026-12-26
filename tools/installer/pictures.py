"""Draws the installer's demonstration pictures into src/fomod/images: python tools/installer/pictures.py
Layouts are redrawn from the mod's own XML and textures; stat_shot.png and ../taskboard_shot.png are game screenshots.
Pictures with words are made once per installer language (_en / _ru)."""
import os, sys
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter

Image.MAX_IMAGE_PIXELS = None

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.join(HERE, '..', '..')
SRC = os.path.join(ROOT, 'src')
OUT = os.path.join(SRC, 'fomod', 'images')
GAMMA = 'F:/GAMMA/mods'
BG, PANEL, LINE = (24, 27, 28), (34, 38, 40), (84, 92, 94)
TEXT, DIM, GREEN, AMBER, RED = (222, 226, 224), (150, 158, 158), (120, 200, 110), (226, 178, 70), (214, 84, 72)
W, H = 1000, 600


def font(size, bold=False):
    return ImageFont.truetype('C:/Windows/Fonts/' + ('segoeuib.ttf' if bold else 'segoeui.ttf'), size)


def canvas(title=None, h=H):
    im = Image.new('RGB', (W, h), BG)
    d = ImageDraw.Draw(im)
    if title:
        d.text((30, 18), title, TEXT, font(32, True))
    return im, d


def panel(d, box, fill=PANEL, line=LINE):
    d.rounded_rectangle(box, 6, fill, line, 2)


def fit(img, w, h):
    s = max(w / img.width, h / img.height)
    img = img.resize((round(img.width * s), round(img.height * s)), Image.LANCZOS)
    x, y = (img.width - w) // 2, (img.height - h) // 2
    return img.crop((x, y, x + w, y + h))


# drawn for parts that are no installer option any more
DOCS = ('npc_portraits_', 'portraits_')


def save(im, name):
    folder = os.path.join(ROOT, 'docs', 'images') if name.startswith(DOCS) else OUT
    im.convert('RGB').save(os.path.join(folder, name + '.jpg'), quality=91)


def dds(path):
    return Image.open(path).convert('RGBA')


def button(d, box, text, on=False, size=19):
    panel(d, box, (58, 74, 66) if on else (44, 49, 51))
    d.text(((box[0] + box[2]) / 2, (box[1] + box[3]) / 2), text, TEXT, font(size), anchor='mm')


def pair(title, left, right, a, b, name, h=H):
    """two pictures side by side with captions"""
    im, d = canvas(title, h)
    for i, (pic, cap) in enumerate(((left, a), (right, b))):
        x = 30 + i * 480
        d.text((x, 76), cap, DIM if i == 0 else GREEN, font(24, True))
        im.paste(fit(pic.convert('RGB'), 460, h - 150), (x, 116))
    save(im, name)


shot = Image.open(os.path.join(HERE, '..', 'taskboard_shot.png')).convert('RGB')
ROWS = [27, 288, 549, 811]
stat = Image.open(os.path.join(HERE, 'stat_shot.png')).convert('RGB')
emblem = stat.crop((628, 390, 728, 466))


def face(i):
    return shot.crop((126, ROWS[i] + 5, 310, ROWS[i] + 136))


def language():
    for code, word, sub in (('en', 'English', 'The installer continues in English'),
                            ('ru', 'Русский', 'Дальше установщик будет на русском')):
        im, d = canvas()
        d.text((W / 2, 170), 'PDA EXPANDED', AMBER, font(54, True), anchor='mm')
        panel(d, (250, 260, 750, 400))
        d.text((W / 2, 330), word, TEXT, font(64, True), anchor='mm')
        d.text((W / 2, 450), sub, DIM, font(26), anchor='mm')
        save(im, 'lang_' + code)


def ground(m, x=.34, y=.48, s=.14):
    return m.crop((int(m.width * x), int(m.height * y), int(m.width * (x + s)), int(m.height * (y + s)))).convert('RGB')


def map_crop(path, x, y, s, w, h):
    """part of a map (parts of its width and height), enlarged as the game does it, over the dark ground of the map window"""
    m = Image.open(path)
    cw = m.width * s
    b = m.convert('RGBA').crop((int(m.width * x), int(m.height * y), int(m.width * x + cw), int(m.height * y + cw * h / w)))
    base = Image.new('RGBA', b.size, (20, 20, 20, 255))
    base.alpha_composite(b)
    return base.convert('RGB').resize((w, h), Image.BILINEAR)


def maps(l, r):
    """each choice of HD Map below GAMMA's map: Cordon and Garbage at the same place, zoomed in"""
    gamma = GAMMA + '/358- Global Map Rework - DeadEnvoy/gamedata/textures/map/'
    half, full = (SRC + '/' + f + '/gamedata/textures/map/' for f in ('70 HD Map', '72 HD Map Sharp Levels'))
    for key, name, cordon, garbage in (('optimized', 'Optimized Map', half, half), ('enhanced', 'Enhanced Map', full, half), ('hd', 'HD Map', full, full)):
        im = Image.new('RGB', (1000, 615), BG)
        d = ImageDraw.Draw(im)
        for row, (label, folders, colour) in enumerate(((r("GAMMA's map", 'Карта GAMMA'), (gamma, gamma), (190, 196, 196)), (name, (cordon, garbage), GREEN))):
            d.text((6, row * 308 + 1), label, colour, font(34, True))
            for c, (level, title, x, y, s) in enumerate((('map_escape', r('Cordon', 'Кордон'), .135, .655, .15), ('map_garbage', r('Garbage', 'Свалка'), .45, .42, .11))):
                d.text((c * 505 + 489, row * 308 + 38), title, (190, 196, 196), font(34), anchor='rs')
                im.paste(map_crop(folders[c] + level + '.dds', x, y, s, 495, 262), (c * 505, row * 308 + 45))
        save(im, 'map_%s_%s' % (key, l))


def cursor_sizes(l, r):
    """The three sizes as big as on the screen: the picture is as wide as MO2 shows it (325x200), so it is not scaled. The game
    draws the 40x40 corner of the texture 40 units high on a screen of 768 units."""
    sizes = ((26, r('Small', 'Маленький')), (32, r('Medium', 'Средний')), (40, r('Large', 'Большой')))
    for chosen, _ in sizes:
        im = Image.new('RGB', (325, 200), (70, 75, 70))
        d = ImageDraw.Draw(im)
        for c, (n, label) in enumerate(sizes):
            x = 62 + c * 88
            if n == chosen:
                d.rounded_rectangle((x - 6, 2, x + 80, 197), 5, (92, 100, 92), GREEN, 2)
            d.text((x + 37, 13), label, (255, 255, 255) if n == chosen else (190, 196, 190), font(13, n == chosen), anchor='mm')
            art = dds(SRC + '/63 Cursor bronze_green_%d/gamedata/textures/ui/ui_ani_cursor_01.dds' % n).crop((0, 0, 40, 40))
            for y, height in ((32, 1080), (112, 1440)):
                side = round(40 * height / 768)
                a = art.resize((side, side), Image.BILINEAR)
                im.paste(a, (x + 1, y), a)
        for y, label in ((56, '1080p'), (146, '1440p')):
            d.text((6, y), label, (225, 228, 225), font(14, True), anchor='lm')
        im.save(os.path.join(OUT, 'cursorsize_%d_%s.png' % (chosen, l)))


def meadow(l, r):
    def mid(folder):
        m = dds(SRC + '/' + folder + '/gamedata/textures/map/map_y04_pole.dds')
        base = Image.new('RGBA', m.size, (20, 20, 20, 255))
        base.alpha_composite(m)
        return ground(base, .48, .2, .24)
    pair(r('Meadow (Pole) level', 'Локация «Поляна»'), mid('70 HD Map'), mid('71 HD Map Redux X Meadow'),
         r('Default GAMMA', 'Обычная GAMMA'), 'Redux X Meadow', 'meadow_' + l)


def npcfix(l, r):
    pair(r('NPC portraits fix', 'Исправление портретов NPC'), emblem, face(3), r('Before: faction emblem', 'Было: эмблема группировки'),
         r('After: a face', 'Стало: лицо'), 'npc_portraits_' + l)


def portraits(l, r):
    im, d = canvas(r('Larger portraits in PDA messages', 'Крупные портреты в сообщениях КПК'))
    caps = ((r('Before', 'Было'), 125, 71), (r('After (size is set in MCM)', 'Стало (размер настраивается в MCM)'), 250, 142))
    for i, (cap, w, h) in enumerate(caps):
        y = 80 + i * 250
        d.text((30, y), cap, GREEN if i else DIM, font(22, True))
        panel(d, (30, y + 36, 970, y + 202))
        im.paste(fit(face(0), w, h), (44, y + 48))
        d.text((60 + w, y + 46), r('Fanat', 'Фанат'), AMBER, font(22, True))
        d.text((60 + w, y + 80), r('Mutants came out of the Meadow again.\nBe careful there, stalker.',
                                   'С Поляны опять лезут мутанты.\nОсторожнее там, сталкер.'), TEXT, font(21))
    save(im, 'portraits_' + l)


def choice(l, r):
    cards = (('skip', r('No Fatal Error', 'Без Fatal Error'), r('The Fatal Error pages are skipped', 'Страницы Fatal Error пропускаются')),
             ('keep', r('Keep my current icons', 'Оставить мои иконки'), r('PDA item icons are not changed', 'Иконки КПК не меняются')))
    for key, title, sub in cards:
        im, d = canvas()
        d.ellipse((430, 130, 570, 270), outline=DIM, width=10)
        d.line((452, 248, 548, 152), DIM, 10)
        d.text((W / 2, 340), title, TEXT, font(46, True), anchor='mm')
        d.text((W / 2, 410), sub, DIM, font(26), anchor='mm')
        save(im, key + '_' + l)


def milspec(l, r):
    models = ['HP iPAQ h1930', 'HP iPAQ h1945 Pocket PC', 'Dell Axim X51v', 'Juniper Archer Field PC', 'MilDEF DB6M',
              'Advantech P37B', 'GETAC PS535E', r('MT-55 Kulon', 'МТ-55 Кулон')]
    im, d = canvas(r('Names in Milspec PDA settings (MCM)', 'Названия в настройках Milspec PDA (MCM)'))
    for i, m in enumerate(models):
        x, y = 30 + i % 2 * 480, 100 + i // 2 * 115
        panel(d, (x, y, x + 460, y + 95))
        d.text((x + 22, y + 47), m, TEXT, font(28, True), anchor='lm')
    save(im, 'milspec_' + l)


def tiers(l, r):
    im, d = canvas(r('What a PDA can do', 'Что умеет КПК'))
    columns = ((490, 'h1930'), (670, 'GETAC'), (860, r('h1945 and higher', 'h1945 и выше')))
    for x, name in columns:
        d.text((x, 100), name, TEXT, font(24, True), anchor='mm')
    rows = ((r('Turn in tasks from the PDA', 'Сдача заданий из КПК'), (0, 1, 1)), (r('RF receiver app', 'Радиоприёмник'), (0, 0, 1)),
            ('Artefact Almanac', (0, 0, 1)))
    for i, (name, allowed) in enumerate(rows):
        y = 140 + i * 130
        panel(d, (30, y, 970, y + 110))
        d.text((50, y + 55), name, TEXT, font(26), anchor='lm')
        for (x, _), yes in zip(columns, allowed):
            if yes:
                d.line((x - 22, y + 56, x - 6, y + 74, x + 26, y + 36), GREEN, 9, joint='curve')
            else:
                d.line((x - 20, y + 35, x + 20, y + 75), RED, 9)
                d.line((x + 20, y + 35, x - 20, y + 75), RED, 9)
    save(im, 'tiers_limit_' + l)


def resolution(l, r):
    for key, folder, px in (('hd', '81 FE 1x1 No Tier', 100), ('nonhd', '92 FE 1x1 No Tier Non-HD', 50)):
        sheet = dds(SRC + '/' + folder + '/gamedata/textures/ui/actor_items/expand_fe_pda_hd.dds')
        im, d = canvas(r('%d px icons', 'Иконки %d px') % px)
        for i in range(8):
            c = sheet.crop((i * px, 0, i * px + px, px)).resize((220, 220), Image.NEAREST)
            x, y = 30 + i % 4 * 240, 90 + i // 4 * 245
            panel(d, (x, y, x + 220, y + 220))
            im.paste(c, (x, y), c)
        save(im, 'icons_%s_%s' % (key, l))


def credits(l, r):
    """Last page: who made the mods the parts are based on (the same people as MCM's Credits page)."""
    rows = [('Better Tasklist', 'ONLYTILT', 'PDA My Tasks2'),
            ('Active Task Info', 'simonwdev', 'Active Task UI Enhancements'), ('Better Taskboard', '1xaxa', 'PDA Taskboard Redesign'),
            ('', 'iTheon, lizzardman', 'PDA Taskboard'), ('Expanded PDA Statistic', 'qqq', r('co-author', 'соавтор')),
            (r('Waypoints and pins', 'Метки на карте'), 'Catspaw', 'Personal Adjustable Waypoint'),
            ('HD Map', 'Invertlook', 'HD Map, IL BetterMaps Grey'), ('', 'DeadEnvoy', 'Global Map Rework'),
            ('PDA Screen Shader', 'pedrowav', 'PDA Screen Shader'), ('', 'Ascii1457', 'Screen Space Shaders'),
            (r('Mouse cursor', 'Курсор мыши'), 'Kanon Team, Lord-Infernis, Mad55', r('animated cursor', 'анимированный курсор')),
            (r('Fatal Error patches', 'Патчи Fatal Error'), 'Ncenka', 'Fatal Error'), ('', 'Kos', r('GRIP tier badges', 'значки тира из GRIP')),
            (r('Living Devices patch', 'Патч Living Devices'), 'Erandis', 'Living Devices')]
    im, d = canvas(r('Thank you to the authors', 'Спасибо авторам'), 680)
    y = 84
    for part, who, mod in rows:
        if part:
            d.line((30, y - 3, W - 30, y - 3), LINE)
        assert d.textlength(who, font(23, True)) < 400 and d.textlength(mod, font(19)) < 275 and d.textlength(part, font(21)) < 250, (part, who, mod)
        d.text((30, y + 5), part, DIM, font(21))
        d.text((285, y + 3), who, GREEN, font(23, True))
        d.text((700, y + 7), mod, TEXT, font(19))
        y += 41
    save(im, 'credits_' + l)


if __name__ == '__main__':
    if len(sys.argv) < 2:
        language()
    for lang in ('en', 'ru'):
        tr = (lambda en, ru: ru) if lang == 'ru' else (lambda en, ru: en)
        for draw in (maps, cursor_sizes, meadow, npcfix, portraits, choice, milspec, tiers, resolution, credits):
            if len(sys.argv) < 2 or draw.__name__ in sys.argv[1:]:   # names of pictures to draw, all by default
                draw(lang, tr)
