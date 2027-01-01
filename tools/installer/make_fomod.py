"""Writes src/fomod/ModuleConfig.xml and info.xml from the table below: python tools/installer/make_fomod.py
Every page exists twice (English, Russian) and is shown for the language picked on the first page. Options only set a
flag; the folders are installed by conditions that also check the language, so a hidden page never installs anything."""
import json, os
from xml.sax.saxutils import escape, quoteattr

ROOT = os.path.join(os.path.dirname(os.path.abspath(__file__)), '..', '..')
VERSION = json.load(open(os.path.join(ROOT, 'mod.json'), encoding='utf-8'))['version']
NAME = 'PDA Expanded'

ANY, ONE, MAX1, ALL = 'SelectAny', 'SelectExactlyOne', 'SelectAtMostOne', 'SelectAll'
REC, OPT, REQ = 'Recommended', 'Optional', 'Required'

# option: key, default, picture, (en name, ru name), (en text, ru text), [(folder or .dds file, priority)]
def o(key, default, picture, name, text, *folders):
    return dict(key=key, default=default, picture=picture, name=name, text=text,
                folders=[f if isinstance(f, tuple) else (f, 0) for f in folders])

# Texts: mods to disable come first, on lines of their own; authors stand in the group name (credits), see the Credits page.
def off(*mods):
    return ('Disable: %s.\n\n' % '; '.join(mods), 'Отключите: %s.\n\n' % '; '.join(mods))
def t(mods, en, ru):
    a, b = off(*mods) if mods else ('', '')
    return (a + en, b + ru)
def credits(en, ru, who):
    return ('%s - credits: %s' % (en, who), '%s - авторы: %s' % (ru, who))
LATER = (' Can be switched off later in MCM.', ' Позже можно выключить в MCM.')

# A FOMOD plugin has one picture only (MO2 shows no more), so each option has exactly one.

# Mouse cursor (part 63, folders and previews from tools/cursor/build_cursor.py): one folder per look and size.
LOOK_METALS = (('white', 'White arrow', 'Белая стрелка'), ('bronze', 'Bronze arrow', 'Бронзовая стрелка'))
LOOK_COLORS = (('green', 'green sign', 'зелёный знак'), ('gold', 'gold sign', 'золотой знак'), ('red', 'red sign', 'красный знак'),
               ('pink', 'pink sign', 'розовый знак'), ('blue', 'blue sign', 'синий знак'), ('white', 'white sign', 'белый знак'))
CURSOR_SIZES = ((26, OPT, 'Small', 'Маленький'), (32, REC, 'Medium', 'Средний'), (40, OPT, 'Large', 'Большой'))
def on_screen(n):
    return tuple(round(n * h / 768) for h in (1080, 1440, 2160))
CURSOR_TEXT = ('The animated radiation cursor, redrawn with clean edges. It is the mouse cursor of the whole game: menus, inventory and PDA. In MO2 keep PDA Expanded below other cursor mods.',
               'Анимированный курсор с радиационным знаком, перерисованный с чёткими краями. Это курсор всей игры: меню, инвентарь и КПК. В MO2 ставьте PDA Expanded ниже других модов на курсор.')
# Two pages, so that neither needs a scroll bar in MO2 (about 10 rows, a group name counts as one and a half): arrow and size, then
# the sign, once per arrow because the pictures differ. "Do not change" skips the second page.
CURSOR_PAGES = [(('Mouse cursor', 'Курсор мыши'), {}, [
    credits('Cursor', 'Курсор', 'Kanon Team, Lord-Infernis, Mad55') + (ONE, [
        o('cursor_keep', REC, None, ('Do not change the cursor', 'Не менять курсор'), (
            'You keep the cursor you have now. The size below does not matter.', 'Остаётся ваш нынешний курсор. Размер ниже не важен.'))] + [
        o('arrow_' + m, OPT, 'cursor_%s_green.png' % m, (men, mru), (CURSOR_TEXT[0] + ' You choose the colour of the sign on the next page.',
                                                                    CURSOR_TEXT[1] + ' Цвет знака выбирается на следующей странице.'))
        for m, men, mru in LOOK_METALS]),
    ('Size', 'Размер', ONE, [o('cursorsize_%d' % n, default, 'cursorsize_%d_{l}.png' % n, (en, ru), (
                                 'True size in the picture. On the screen: %d px at 1080p, %d px at 1440p, %d px at 4K.' % on_screen(n),
                                 'На картинке настоящий размер. На экране: %d px при 1080p, %d px при 1440p, %d px при 4K.' % on_screen(n)))
                             for n, default, en, ru in CURSOR_SIZES])])] + [
    (('Mouse cursor: sign', 'Курсор мыши: знак'), {'arrow_' + m: 1}, [
        (men, mru, ONE, [o('cursor_%s_%s' % (m, c), REC if c == 'green' else OPT, 'cursor_%s_%s.png' % (m, c), (cen, cru), CURSOR_TEXT)
                         for c, cen, cru in LOOK_COLORS])])
    for m, men, mru in LOOK_METALS]
CURSORS = {('arrow_' + m, 'cursor_%s_%s' % (m, c), 'cursorsize_%d' % n): '63 Cursor %s_%s_%d' % (m, c, n)
           for m, _, _ in LOOK_METALS for c, _, _ in LOOK_COLORS for n, _, _, _ in CURSOR_SIZES}

# Credits page: one greyed out line per part (the same names as in the group names above)
THANKS = [(('Better Tasklist',) * 2, 'ONLYTILT', ('PDA My Tasks2 by ONLYTILT.', 'PDA My Tasks2 от ONLYTILT.')),
          (('Active Task Info',) * 2, 'simonwdev', ('Active Task UI Enhancements by simonwdev.', 'Active Task UI Enhancements от simonwdev.')),
          (('Better Taskboard',) * 2, '1xaxa, iTheon, lizzardman', ('PDA Taskboard Redesign by 1xaxa, PDA Taskboard by iTheon and lizzardman.',
                                                                   'PDA Taskboard Redesign от 1xaxa, PDA Taskboard от iTheon и lizzardman.')),
          (('Expanded PDA Statistic',) * 2, 'qqq', ('Co-author: qqq.', 'Соавтор: qqq.')),
          (('Waypoints', 'Путевые точки'), 'Catspaw', ('Personal Adjustable Waypoint by Catspaw.', 'Personal Adjustable Waypoint от Catspaw.')),
          (('HD Map',) * 2, 'Invertlook, DeadEnvoy', ('HD Map and IL BetterMaps Grey by Invertlook, Global Map Rework by DeadEnvoy.',
                                                     'HD Map и IL BetterMaps Grey от Invertlook, Global Map Rework от DeadEnvoy.')),
          (('PDA Screen Shader',) * 2, 'pedrowav, Ascii1457', ('PDA Screen Shader by pedrowav, Screen Space Shaders by Ascii1457.',
                                                              'PDA Screen Shader от pedrowav, Screen Space Shaders от Ascii1457.')),
          (('Cursor', 'Курсор'), 'Kanon Team, Lord-Infernis, Mad55', ('The animated cursor by Kanon Team, Lord-Infernis and Mad55.',
                                                                    'Анимированный курсор от Kanon Team, Lord-Infernis и Mad55.')),
          (('Fatal Error patches', 'Патчи Fatal Error'), 'Ncenka, Kos', ('Fatal Error by Ncenka, GRIP tier badges by Kos.', 'Fatal Error от Ncenka, значки уровней GRIP от Kos.')),
          (('Living Devices patch', 'Патч Living Devices'), 'Erandis', ('Living Devices by Erandis.', 'Living Devices от Erandis.'))]
CREDITS_PAGE = (('Credits', 'Авторы'), {}, [('Thank you to the authors!', 'Спасибо авторам!', ALL, [
    o('credits_%d' % i, REQ, 'credits_{l}.jpg', tuple('%s: %s' % (n, who) for n in names),
      (text[0] + '\n\nThere is nothing to choose here: press Install.', text[1] + '\n\nЗдесь ничего не нужно выбирать: нажмите «Install».'))
    for i, (names, who, text) in enumerate(THANKS)])])

# HD Map: 70 has every map in half size; the levels where that is less than GAMMA's own map come in full size with Enhanced
MAP_NEW = ('Redrawn maps of all levels and the whole Zone, with new colours and clouds. ', 'Перерисованные карты всех локаций и всей Зоны, с новыми цветами и облаками. ')
MAP_DX = (' Needs DirectX 10/11.', ' Нужен DirectX 10/11.')
FULL_SIZE = [('72 HD Map Sharp Levels/gamedata/textures/map/map_%s.dds' % level, 1)
             for level in ('escape', 'jupiter', 'k02_trucks_cemetery', 'marsh', 'pripyat', 'zaton')]
MAP_ONLY = (' Fits only the default G.A.M.M.A. map (the Redux × Meadow map has its own option): other levels or maps added to your modpack are not supported.',
            ' Подходит только к стандартной карте G.A.M.M.A. (для карты Поляны из Redux × Meadow есть отдельный вариант): другие локации и карты, добавленные в сборку, не поддерживаются.')
def map_text(en, ru):
    return t(None, MAP_NEW[0] + en + MAP_DX[0] + MAP_ONLY[0], MAP_NEW[1] + ru + MAP_DX[1] + MAP_ONLY[1])

# page: (en, ru), condition flags, [(group en, group ru, type, [options])]
PAGES = [
    (('Better Tasklist', 'Better Tasklist: список заданий'), {}, [credits('Better Tasklist', 'Better Tasklist', 'ONLYTILT') + (ANY, [
        o('tasklist', REC, 'shot_tasklist_a.jpg', ('Better Tasklist', 'Better Tasklist (список заданий)'), t(('PDA My Tasks2',),
            'Adds a list of your tasks to the PDA map tab, with filters. You can make a task active, show it on the map, turn it in or abandon it. With Better Contacts the Turn in and Cancel buttons open the conversation with the giver there; without it they act at once. A task turned in from the PDA pays money in place of reward items: the whole reward comes in one message, rounded up to 50. All patches are included.',
            'Добавляет на вкладку карты КПК список ваших заданий с фильтрами. Задание можно сделать активным, показать на карте, сдать или отменить. С Better Contacts кнопки «Сдать» и «Отменить» открывают там разговор с заказчиком, без него срабатывают сразу. При сдаче из КПК вместо предметов выплачиваются деньги: вся награда приходит одним сообщением и округляется вверх до 50. Все патчи уже включены.'),
          '10 Better Tasklist', '12 Task Rules')])]),
    (('Better Contacts', 'Better Contacts: контакты'), {}, [('Better Contacts', 'Better Contacts', ANY, [
        o('contacts', REC, 'shot_contacts_list.jpg', ('Better Contacts', 'Better Contacts (контакты)'), (
            'A new Contacts tab: the people who gave you tasks, people you talked to and people nearby, with role, place, reputation and restock time, "Show on map" and pins. Tasks are turned in and cancelled there in a conversation with the NPC, with the lines of the talk in person; storyline tasks ask you to come in person. A task turned in from the PDA pays money in place of reward items, as in Better Tasklist. Works with or without Better Tasklist.',
            'Новая вкладка «Контакты»: те, кто дал вам задания, с кем вы говорили и кто рядом, с ролью, местом, репутацией и временем обновления товара, кнопкой «Показать на карте» и закреплением. Задания сдаются и отменяются там в разговоре с персонажем, его словами, как при личной встрече; по сюжетным заданиям вас просят прийти лично. При сдаче из КПК вместо предметов выплачиваются деньги, как в Better Tasklist. Работает с Better Tasklist и без него.'),
          '11 Better Contacts', '12 Task Rules')])]),
    (('Active Task UI Enhancements', 'Active Task UI Enhancements: состояние заданий'), {}, [credits('Active Task UI Enhancements', 'Active Task UI Enhancements', 'simonwdev') + (ANY, [
        o('taskinfo', REC, 'shot_taskinfo.jpg', ('Active Task UI Enhancements', 'Active Task UI Enhancements (состояние заданий)'), t(('Active Task UI Enhancements, the separate mod',),
            'Shows what each of your tasks needs next: finished tasks are marked and stand first, with the name and place of the person to return to, and their map marker turns green. The task list also shows the target, how many of the wanted items you carry and the expected reward. A message tells you when a task is finished, and a counter shows active and finished tasks. Works with Better Tasklist and Better Contacts and without them.' + LATER[0],
            'Показывает, что осталось сделать по каждому заданию: выполненные помечены и стоят первыми, с именем и местом того, к кому вернуться, а их метка на карте становится зелёной. В списке заданий видны также цель, сколько нужных предметов у вас с собой и ожидаемая награда. О выполнении задания приходит сообщение, а счётчик показывает активные и готовые задания. Работает с Better Tasklist и Better Contacts и без них.' + LATER[1]),
          '13 Active Task Info')])]),
    (('Better Taskboard', 'Better Taskboard: доска заданий'), {}, [
        credits('Better Taskboard', 'Better Taskboard', '1xaxa, iTheon, lizzardman') + (ANY, [
            o('taskboard', REC, 'shot_taskboard.jpg', ('Better Taskboard', 'Better Taskboard (доска заданий)'), t(('PDA Taskboard Redesign', 'Taskboard Redesign Fixes'),
                'A redesigned PDA taskboard: task cards with portraits, pictures and reward estimates, and a choice of bounty targets and stashes. Without Better Tasklist the board also has a "Cancel task" section. Fixes are included: long text stays inside its box, fetch tasks name the right item. Pictures of kill targets are black and white.',
                'Переделанная доска заданий КПК: карточки с портретами, картинками и примерной наградой, выбор цели охоты и тайника. Без Better Tasklist на доске есть также раздел «Отменить задание». Исправления включены: длинный текст не вылезает за рамку, в заданиях «принеси предмет» указан верный предмет. Картинки целей в заказах на убийство чёрно-белые.'),
              '20 Better Taskboard', '12 Task Rules', '05 Black and white targets')])]),
    (('Expanded PDA Statistic', 'Expanded PDA Statistic: статистика'), {}, [credits('Expanded PDA Statistic', 'Expanded PDA Statistic', 'qqq') + (ANY, [
        o('statistic', REC, 'shot_stat_main.jpg', ('Expanded PDA Statistic', 'Expanded PDA Statistic (статистика)'), t(('SoC style PDA statistic window',),
            'A new Statistics tab like in Shadow of Chernobyl: kills by mutant, faction and rank, deaths, money and more. The Encyclopedia marks articles you have read. The data saved by SoC style PDA statistic window is kept.' + LATER[0],
            'Новая вкладка статистики, как в «Тени Чернобыля»: убийства по видам мутантов, группировкам и рангам, смерти, деньги и другое. В справочнике отмечаются прочитанные статьи. Данные, накопленные в SoC style PDA statistic window, сохраняются.' + LATER[1]),
          '30 Expanded PDA Statistic')])]),
    (('PDA Relations Redesign', 'PDA Relations Redesign: отношения'), {}, [('PDA Relations Redesign', 'PDA Relations Redesign', ANY, [
        o('relations', REC, 'shot_relations_a.jpg', ('PDA Relations Redesign', 'PDA Relations Redesign (отношения)'), t(('PDA Relations Redesign, the separate mod',),
            'A clearer Relations tab: your row with the attitude of the factions to you, faction patches, symbols or numbers, details on hover and your companions.' + LATER[0],
            'Понятная вкладка отношений: ваша строка с отношением группировок к вам, нашивки, значки или числа, подробности при наведении и спутники.' + LATER[1]),
          '35 PDA Relations Redesign')])]),
    (('PDA Notes', 'PDA Notes: заметки'), {}, [('PDA Notes', 'PDA Notes', ANY, [
        o('notes', REC, 'shot_notes_window.jpg', ('PDA Notes', 'PDA Notes (заметки)'), t(('PDA Notes, the separate mod',),
            'Write your own notes in sections. The window opens with the Home key (change it in MCM); the notes can also be read in the PDA Encyclopedia. Notes are stored in the save game.' + LATER[0],
            'Пишите свои заметки и раскладывайте их по разделам. Окно открывается клавишей Home (меняется в MCM), прочитать заметки можно и в справочнике КПК. Заметки хранятся в сохранении.' + LATER[1]),
          '40 PDA Notes')])]),
    (('Expanded Notification Sounds', 'Expanded Notification Sounds'), {}, [('Expanded Notification Sounds', 'Expanded Notification Sounds', ANY, [
        o('sounds', REC, 'shot_sounds.jpg', ('Expanded Notification Sounds', 'Expanded Notification Sounds (звуки)'), t(('PDA Notification Sounds',),
            'Choose the sound and volume of every type of PDA notification in MCM, or mute it. 11 new sounds and 15 slots for your own. Nothing changes until you pick a sound.' + LATER[0],
            'В MCM можно выбрать звук и громкость для каждого типа уведомлений КПК или выключить его. 11 новых звуков и 15 мест для своих. Пока вы ничего не выбрали, звуки остаются прежними.' + LATER[1]),
          '50 Expanded Notification Sounds')])]),
    (('Simplified Personal Adjustable Waypoints', 'Simplified Personal Adjustable Waypoints: метки на карте'), {}, [credits('Waypoints', 'Метки на карте', 'Catspaw') + (ANY, [
        o('pins', REC, 'shot_waypoints.jpg', ('Simplified Personal Adjustable Waypoints', 'Simplified Personal Adjustable Waypoints (метки)'), t(('330- Personal Adjustable Waypoint - Catspaw', 'Waypoint and Map Pins'),
            'A lighter version of the mod "Personal Adjustable Waypoint". I kept only the waypoint and the pins on the map and left out the features of the original that I find excessive, to my own taste: HUD markers, hotkeys, cartography mode, map ping, the autotag reticle, pin colours, locks and the big icon sets. Right-click the PDA map to set, move or cancel a waypoint, or to add a pin with an optional name (shown above it), an optional description (shown when the mouse is over it) and one of ten icons; edit or remove pins the same way. Fair Fast Travel cannot travel to new pins. Works with Interaction Dot Marks; only its faction badges on bodies (an option, off by default) have no pictures without 330.',
            'Облегчённая версия мода «Personal Adjustable Waypoint». Я оставил только путевую точку и метки на карте, а всё, что в оригинале на мой вкус лишнее, убрал: метки на экране, горячие клавиши, режим картографии, «пинг» карты, прицел автометок, цвета меток, замки и большие наборы значков. Правой кнопкой по карте КПК ставится, переносится и отменяется путевая точка, а также добавляется метка с необязательным названием (над меткой), необязательным описанием (при наведении мыши) и одним из десяти значков; метки меняются и удаляются так же. Fair Fast Travel не может перемещаться к новым меткам. Работает вместе с Interaction Dot Marks; только его нашивки группировок на телах (опция, по умолчанию выключена) без 330 остаются без картинок.'),
          '65 Waypoint and Map Pins')])]),
    (('HD Map', 'HD Map: карта высокого качества'), {}, [
        credits('HD Map', 'HD Map', 'Invertlook, DeadEnvoy') + (ONE, [
            o('map_light', OPT, 'map_optimized_{l}.jpg', ('Optimized Map (135 MB VRAM)', 'Optimized Map (135 МБ видеопамяти)'), map_text(
                "Less video memory than GAMMA's maps (181 MB). Softer than GAMMA's on six big levels when you zoom in: Cordon, Jupiter, Truck Cemetery, Great Swamps, Pripyat Outskirts, Zaton.",
                'Меньше видеопамяти, чем у карт GAMMA (181 МБ). На шести больших локациях при приближении мягче, чем у GAMMA: Кордон, Окрестности «Юпитера», Кладбище техники, Болота, Окраины Припяти, Затон.'),
              '70 HD Map', ('74 HD Map Optimized', 1)),
            o('map', REC, 'map_enhanced_{l}.jpg', ('Enhanced Map (245 MB VRAM)', 'Enhanced Map (245 МБ видеопамяти)'), map_text(
                "Every level is at least as detailed as in GAMMA's maps, which use 181 MB.",
                'Каждая локация не менее детальная, чем на картах GAMMA, которые занимают 181 МБ.'),
              '70 HD Map', *FULL_SIZE),
            o('map_sharp', OPT, 'map_hd_{l}.jpg', ('HD Map (510 MB VRAM)', 'HD Map (510 МБ видеопамяти)'), map_text(
                "Twice the resolution of GAMMA's maps on most levels and on the map of the Zone. It is upscaled: sharper when you zoom in a lot (about 8 and more), but with no new objects. For graphics cards with more than 8 GB.",
                'Вдвое большее разрешение, чем у карт GAMMA, на большинстве локаций и на карте Зоны. Карты увеличены программой: при сильном приближении (примерно от 8) они чётче, но новых объектов на них нет. Для видеокарт с памятью больше 8 ГБ.'),
              '70 HD Map', ('72 HD Map Sharp Levels', 1)),
            o('keepmap', OPT, None, ('Keep my current maps', 'Оставить мои карты'), (
                "PDA Expanded does not touch the maps at all. GAMMA's own maps use 181 MB of video memory.",
                'PDA Expanded совсем не трогает карты. Собственные карты GAMMA занимают 181 МБ видеопамяти.'))])]),
    (('HD PDA pictures', 'HD картинки КПК'), {}, [
        ('HD PDA pictures', 'HD картинки КПК', ANY, [
            o('hd', REC, 'hd.jpg', ('HD icons and task pictures', 'HD иконки и картинки заданий'), t(('HD PDA Icons Overhaul',),
                "Sharper versions of the game's pictures: notifications, achievements, money, items and tasks.",
                'Чёткие версии картинок игры: уведомления, достижения, деньги, предметы и задания.'), '01 HD pictures'),
            o('scanlines', REC, 'scanlines.jpg', ('Scanlines and softer colours', 'Полосы развёртки и мягкие цвета'), (
                'HD icons, task and quest item pictures get faint scanlines and softer colours, like KVMA Portraits Overhaul. Left: without, right: with it.',
                'HD иконки, картинки заданий и предметов получают лёгкие полосы развёртки и мягкие цвета, как в KVMA Portraits Overhaul. Слева без эффекта, справа с ним.'), ('09 Scanline style', 1))])]),
    (('PDA Screen Shader', 'PDA Screen Shader: экран КПК'), {}, [credits('PDA Screen Shader', 'PDA Screen Shader', 'pedrowav, Ascii1457') + (ANY, [
        o('screen', REC, None, ('PDA Screen Shader', 'PDA Screen Shader (экран КПК)'), t(('PDA Screen Shader, the separate mod',),
            'The screen of the 3D PDA looks like a real one: visible pixels, color fringing towards the corners, a light flicker, glow, vignette and glass that reflects the sun and the sky. Every effect has its own setting in MCM. Works on the Fatal Error PDAs too, with their own glitches (say Yes on the Fatal Error page). Needs DirectX 10/11 and Screen Space Shaders 23 or newer (GAMMA has it): without them the game may not start. The 2D PDA does not change.',
            'Экран 3D КПК выглядит как настоящий: видимые пиксели, цветная кайма к углам, лёгкое мерцание, свечение, виньетка и стекло, в котором отражаются солнце и небо. Каждый эффект настраивается в MCM. Работает и на КПК из Fatal Error, с их собственными помехами (выберите «Да» на странице Fatal Error). Нужны DirectX 10/11 и Screen Space Shaders 23 или новее (в GAMMA они есть): без них игра может не запуститься. 2D КПК не меняется.'),
          '61 PDA Screen Shader')])]),
    *CURSOR_PAGES,
    (('Patches for other mods', 'Патчи для других модов'), {}, [
        ('Tick only what you have installed', 'Отметьте только то, что у вас установлено', ANY, [
            o('map_redux', OPT, 'meadow_{l}.jpg', ('Redux × Meadow HD Map', 'Redux × Meadow HD Map'), (
                'Needs one of the new maps (Optimized, Enhanced or HD). The HD map of the Meadow (Pole) level for the mod "S.T.A.L.K.E.R. Anomaly Redux X Meadow", in place of the HD map of the Meadow in GAMMA. Choose it only if you use that mod; it is not part of base GAMMA, and this is not the stock GAMMA Meadow map.',
                'Нужна одна из новых карт (Optimized, Enhanced или HD). HD карта локации «Поляна» для мода «S.T.A.L.K.E.R. Anomaly Redux X Meadow» вместо HD карты Поляны из GAMMA. Выбирайте её, только если используете этот мод; он не входит в базовую GAMMA, и это не стандартная карта Поляны из GAMMA.')),
            o('living', OPT, 'shot_living_after.jpg', ('Living Devices patch', 'Патч для Living Devices'), (
            'Requires the mod Living Devices v1.6 or v1.7 by Erandis, with either choice of its installer. The patch only corrects the glow of that mod: the PDA screen no longer lights what is behind it, and broken or switched-off devices do not glow. Without Living Devices it does nothing useful. Keep PDA Expanded below Living Devices in MO2.',
            'Нужен мод Living Devices v1.6 или v1.7 от Erandis, с любым вариантом его установщика. Патч лишь исправляет свечение из этого мода: экран КПК не освещает то, что за ним, а сломанные и выключенные приборы не светятся. Без Living Devices он ничего полезного не делает. В MO2 поставьте PDA Expanded ниже Living Devices.'), '100 FE Living Devices Patch')]),
        ('Fatal Error 1.7.9.6 or 1.8 by Ncenka', 'Fatal Error 1.7.9.6 или 1.8 от Ncenka', ONE, [
        o('nofe', REC, 'skip_{l}.jpg', ('No', 'Нет'), (
            'No Fatal Error patches.', 'Без патчей для Fatal Error.')),
        o('fe', OPT, 'tiers_limit_{l}.jpg', ('Yes, install the patches', 'Да, установить патчи'), t(('Fatal Error Patches and Improvements',),
            'Only with Fatal Error 1.7.9.6 or 1.8: without it the game will not work. Adds PDA limits (tasks can be turned in from every PDA except the HP iPAQ h1930; the RF receiver app and Artefact Almanac need an HP iPAQ h1945 or a higher tier) and a "Back to Launcher" button in the RF receiver app, gives the launcher icons one style, and corrects the screen of the "Pocket PC" PDA, where everything looked too tall. The patches connect Fatal Error with Better Tasklist (PDA My Tasks2), Artefact Almanac, 413 Milspec PDA and HD Inventory Icons Framework; none of them is required.',
            'Только вместе с Fatal Error 1.7.9.6 или 1.8: без него игра не заработает. Добавляет ограничения для КПК (сдавать задания можно с любого КПК, кроме HP iPAQ h1930; для радиоприёмника и Artefact Almanac нужен HP iPAQ h1945 или КПК более высокого тира) и кнопку «Назад в меню» в радиоприёмнике, приводит иконки меню приложений к одному виду и исправляет экран КПК «Pocket PC», на котором всё выглядело вытянутым по высоте. Патчи связывают Fatal Error с Better Tasklist (PDA My Tasks2), Artefact Almanac, 413 Milspec PDA и HD Inventory Icons Framework; ни один из них не обязателен.'),
          '80 FE PDA App Access', '102 FE Pocket PC Screen', '90 FE Grey Almanac Icon', '98 FE No BIOS Frame')])]),
    (('Fatal Error: PDA icons', 'Fatal Error: иконки КПК'), {'fe': 1}, [
        ('PDA item icons', 'Иконки КПК', ONE, [
            o('tier', REC, 'tiers-on.png', ('New icons with tier badges', 'Новые иконки со значками тира'), (
                'Rendered icons for every Fatal Error PDA. Every PDA shows its tier.', 'Иконки-рендеры для всех КПК из Fatal Error. На каждом КПК виден его тир.')),
            o('notier', OPT, 'tiers-off.png', ('New icons without tier badges', 'Новые иконки без значков тира'), (
                'Rendered icons for every Fatal Error PDA. Only the PDA itself.', 'Иконки-рендеры для всех КПК из Fatal Error. Только сам КПК.')),
            o('keepicons', OPT, 'keep_{l}.jpg', ('Keep my current icons', 'Оставить мои иконки'), (
                'PDA icons stay as Fatal Error or your icon mod sets them. The size and resolution below then do not matter.',
                'Иконки КПК остаются такими, как их задаёт Fatal Error или ваш мод на иконки. Размер и разрешение ниже тогда не важны.'))]),
        ('Icon size', 'Размер иконок', ONE, [
            o('s1', REC, 'size-1x1.png', ('1x1', '1x1'), ('Must match "FE - PDA Icons" in the Fatal Error installer: 1x1.', 'Должен совпадать с пунктом «FE - PDA Icons» в установщике Fatal Error: 1x1.')),
            o('s2', OPT, 'size-2x1.png', ('2x1', '2x1'), ('Must match "FE - PDA Icons" in the Fatal Error installer: 2x1.', 'Должен совпадать с пунктом «FE - PDA Icons» в установщике Fatal Error: 2x1.'))]),
        ('Icon resolution', 'Разрешение иконок', ONE, [
            o('r100', REC, 'icons_hd_{l}.jpg', ('HD Icons Framework (100 px)', 'HD Icons Framework (100 px)'), ('For builds with HD Inventory Icons Framework, GAMMA included.', 'Для сборок с HD Inventory Icons Framework, в том числе GAMMA.')),
            o('r50', OPT, 'icons_nonhd_{l}.jpg', ('Standard (50 px)', 'Обычное (50 px)'), ('For builds without HD Inventory Icons Framework.', 'Для сборок без HD Inventory Icons Framework.'))])]),
    (('Fatal Error: other options', 'Fatal Error: другие настройки'), {'fe': 1}, [
        ('Other options', 'Другие настройки', ANY, [
            o('names', REC, 'model-names.png', ('Model names', 'Названия моделей'), (
                'Version 0.1, v2.0 and v3.1 become HP iPAQ h1930, Dell Axim X51v and Juniper Archer Field PC.',
                'Версии 0.1, 2.0 и 3.1 получают названия HP iPAQ h1930, Dell Axim X51v и Juniper Archer Field PC.'), '85 FE PDA Model Names'),
            o('milspec', REC, 'milspec_{l}.jpg', ('Milspec PDA names in MCM', 'Названия в MCM Milspec PDA'), (
                'The Milspec PDA page in MCM uses the same model names.',
                'На странице Milspec PDA в MCM используются те же названия моделей.'), '91 FE Milspec PDA Model Names'),
            o('feboard', REC, 'shot_taskboard.jpg', ('Task board on GETAC, Advantech and Kulon', 'Доска заданий на GETAC, Advantech и «Кулоне»'), (
                'Fatal Error blocks the task board on the GETAC PS535E, Advantech P37B and MT-55 Kulon. With this option it works on them too. The HP iPAQ h1930 stays without it.',
                'Fatal Error отключает доску заданий на GETAC PS535E, Advantech P37B и МТ-55 «Кулон». С этой опцией она работает и на них. На HP iPAQ h1930 доски по-прежнему нет.'), '101 FE Taskboard Access'),
            o('feengine', REC, None, ('Fatal Error 1.8 for older Modded Exes and Quark 1.5.5', 'Fatal Error 1.8 для старых Modded Exes и Quark 1.5.5'), t((),
                'Fatal Error 1.8 uses three new engine functions for the PDA (two for the screen brightness, one for the tab bar). Engines without them, such as Quark 1.5.5, crash as soon as a PDA loads. This fix adds harmless stand-ins for the missing ones, so the game runs. The only limit: on such an engine the brightness slider in the PDA BIOS changes battery use, not the picture. If your engine has the functions, or you use Fatal Error 1.7.9.6, it does nothing. It does not replace the engine version Fatal Error asks for: a build of December 2026 or later.',
                'Fatal Error 1.8 использует три новые функции движка для КПК (две для яркости экрана, одну для панели вкладок). Движки без них, например Quark 1.5.5, вылетают, как только загружается КПК. Исправление добавляет безопасные замены недостающих функций, и игра работает. Единственное ограничение: на таком движке ползунок яркости в BIOS КПК меняет расход батареи, но не картинку. Если в вашем движке эти функции есть или у вас Fatal Error 1.7.9.6, исправление ничего не делает. Требование Fatal Error к версии движка остаётся: сборка от декабря 2026 года или новее.'),
              '103 FE 1.8 Engine Fix'),
            o('advantech', OPT, 'advantech-zoom-before.jpg', ('Fix Advantech zoom (only if you have zoom bug)', 'Приближение Advantech (только если есть баг)'), (
                'Only for Fatal Error\'s "New PDA 3D Models" in GAMMA. The Advantech P37B screen is no longer cut off when zoomed in. The picture shows it before the fix.',
                'Только для варианта «New PDA 3D Models» в Fatal Error с GAMMA. Экран Advantech P37B больше не обрезается при приближении. На картинке вид до исправления.'), '88 FE Advantech Zoom Fix')])]),
    CREDITS_PAGE,
]

# icon folders depend on three choices: (badges, size, resolution) -> picture folder, config folder
ICONS = {('notier', 's1', 'r100'): ('81 FE 1x1 No Tier', '86 FE 1x1 Config'), ('notier', 's2', 'r100'): ('82 FE 2x1 No Tier', '87 FE 2x1 Config'),
         ('tier', 's1', 'r100'): ('83 FE 1x1 With Tier', '86 FE 1x1 Config'), ('tier', 's2', 'r100'): ('84 FE 2x1 With Tier', '87 FE 2x1 Config'),
         ('notier', 's1', 'r50'): ('92 FE 1x1 No Tier Non-HD', '96 FE 1x1 Config Non-HD'), ('notier', 's2', 'r50'): ('93 FE 2x1 No Tier Non-HD', '97 FE 2x1 Config Non-HD'),
         ('tier', 's1', 'r50'): ('94 FE 1x1 With Tier Non-HD', '96 FE 1x1 Config Non-HD'), ('tier', 's2', 'r50'): ('95 FE 2x1 With Tier Non-HD', '97 FE 2x1 Config Non-HD')}

out = []
def w(depth, text): out.append('  ' * depth + text)

def flags(depth, lang, keys):
    w(depth, '<flagDependency flag="lang" value="%s" />' % lang)
    for k in keys:
        w(depth, '<flagDependency flag="%s_%s" value="on" />' % (lang, k))

def option(lang, opt, flag):
    i = 0 if lang == 'en' else 1
    picture = opt['picture'] and opt['picture'].replace('{l}', lang)    # None: the option has no picture
    assert picture is None or os.path.exists(os.path.join(ROOT, 'src', 'fomod', 'images', picture)), picture
    w(5, '<plugin name=%s>' % quoteattr(opt['name'][i]))
    w(6, '<description>%s</description>' % escape(opt['text'][i]))
    if picture:
        w(6, '<image path="fomod\\images\\%s" />' % picture)
    w(6, '<conditionFlags><flag name="%s">%s</flag></conditionFlags>' % flag)
    w(6, '<typeDescriptor><type name="%s" /></typeDescriptor>' % opt['default'])
    w(5, '</plugin>')

def step(name, conditions, groups):
    w(2, '<installStep name=%s>' % quoteattr(name))
    if conditions:
        w(3, '<visible>')
        w(4, '<dependencies operator="And">')
        flags(5, *conditions)
        w(4, '</dependencies>')
        w(3, '</visible>')
    w(3, '<optionalFileGroups order="Explicit">')
    for group_name, kind, options in groups:
        w(4, '<group name=%s type="%s"><plugins order="Explicit">' % (quoteattr(group_name), kind))
        for args in options:
            option(*args)
        w(4, '</plugins></group>')
    w(3, '</optionalFileGroups>')
    w(2, '</installStep>')

def pattern(lang, keys, folders):
    for f, _ in folders:
        assert os.path.exists(os.path.join(ROOT, 'src', f) if f.endswith('.dds') else os.path.join(ROOT, 'src', f, 'gamedata')), f
        used.add(f.split('/')[0])
    w(3, '<pattern>')
    w(4, '<dependencies operator="And">')
    flags(5, lang, keys)
    w(4, '</dependencies>')
    w(4, '<files>')
    for f, priority in folders:
        if f.endswith('.dds'):
            f = f.replace('/', '\\')
            w(5, '<file source="%s" destination="%s" priority="%d" />' % (f, f.split('\\', 1)[1], priority))
        else:
            w(5, '<folder source="%s\\gamedata" destination="gamedata" priority="%d" />' % (f, priority))
    w(4, '</files>')
    w(3, '</pattern>')

# no option for these: MCM switches them on and off. 99: only a launcher (Fatal Error, MAC) shows this icon
ALWAYS = ['00 Core', '02 Quest item pictures', '03 Offline portraits fix', '04 Icon frames', '06 Kill target crosshair', '07 Larger message portraits',
          '08 NPC portraits fix', '60 Map Zoom', '62 Map Labels', '64 Map Icons', '99 FE Transparent Task Board Icon']
used = set(ALWAYS)
REPLACED = ('Advanced map scale in the PDA', 'PDA Map Location Labels and Faction Icons')    # mods replaced by parts in ALWAYS, named on the first page
w(0, '<?xml version="1.0" encoding="UTF-8"?>')
w(0, '<!-- Written by tools/installer/make_fomod.py: change the table there -->')
w(0, '<config xmlns:xsi="http://www.w3.org/2001/XMLSchema-instance" xsi:noNamespaceSchemaLocation="http://qconsulting.ca/fo3/ModConfig5.0.xsd">')
w(1, '<moduleName>%s %s by Expand</moduleName>' % (NAME, VERSION))
w(1, '<moduleImage path="fomod\\images\\lang_en.jpg" />')
w(1, '<requiredInstallFiles>')
for f in ALWAYS:
    w(2, '<folder source="%s\\gamedata" destination="gamedata" priority="0" />' % f)
for f in ('README_EN.txt', 'README_RU.txt'):
    w(2, '<file source="%s" destination="%s" priority="0" />' % (f, f))
w(1, '</requiredInstallFiles>')
w(1, '<installSteps order="Explicit">')
step('Language / Язык', None, [('Language / Язык', ONE, [
    ('en', o('', REC, 'lang_en.jpg', ('English',) * 2, (off(*REPLACED)[0] + 'The installer pages are in English. The mod itself follows the language of the game.',) * 2), ('lang', 'en')),
    ('ru', o('', OPT, 'lang_ru.jpg', ('Русский',) * 2, (off(*REPLACED)[1] + 'Страницы установщика будут на русском. Язык самого мода зависит от языка игры.',) * 2), ('lang', 'ru'))])])
for lang in ('en', 'ru'):
    i = 0 if lang == 'en' else 1
    for names, needs, groups in PAGES:
        step(names[i], (lang, needs), [(g[i], g[2], [(lang, opt, ('%s_%s' % (lang, opt['key']), 'on')) for opt in g[3]]) for g in groups])
w(1, '</installSteps>')
w(1, '<conditionalFileInstalls><patterns>')
for lang in ('en', 'ru'):
    for names, needs, groups in PAGES:
        for g in groups:
            for opt in g[3]:
                if opt['folders']:
                    pattern(lang, list(needs) + [opt['key']], opt['folders'])
    for keys, folders in ICONS.items():
        pattern(lang, ['fe'] + list(keys), [(f, 0) for f in folders])
    for keys, folder in CURSORS.items():
        pattern(lang, list(keys), [(folder, 0)])
    for key in ('map_light', 'map'):
        pattern(lang, [key, 'map_redux'], [('71 HD Map Redux X Meadow', 2)])
    pattern(lang, ['map_sharp', 'map_redux'], [('73 HD Map Sharp Redux X Meadow', 2)])
    pattern(lang, ['fe', 'screen'], [('89 FE PDA Screen Shader', 0)])    # Fatal Error's PDAs have their own screen shaders
w(1, '</patterns></conditionalFileInstalls>')
w(0, '</config>')

def write(name, text):
    with open(os.path.join(ROOT, 'src', 'fomod', name), 'w', encoding='utf-8', newline='\r\n') as f:
        f.write(text + '\n')

write('ModuleConfig.xml', '\n'.join(out))
write('info.xml', '''<?xml version="1.0" encoding="UTF-8"?>
<fomod>
  <Name>%s</Name>
  <Author>Expand, with work by ONLYTILT, simonwdev, 1xaxa, qqq, Catspaw, Invertlook, pedrowav and others</Author>
  <Version>%s</Version>
</fomod>''' % (NAME, VERSION))
left = {d for d in os.listdir(os.path.join(ROOT, 'src')) if os.path.isdir(os.path.join(ROOT, 'src', d, 'gamedata'))} - used
assert not left, 'folders no option installs: %s' % left
pictures = {p for p in os.listdir(os.path.join(ROOT, 'src', 'fomod', 'images')) if p not in '\n'.join(out)}
print('pages:', len(PAGES) + 1, 'unused pictures:', pictures or 'none')
