# PDA Expanded

All my PDA mods in one, for S.T.A.L.K.E.R. Anomaly **G.A.M.M.A.** Pick the parts you want in the MO2 installer (English or Russian).

**[Download (Releases)](../../releases)** · [English instructions](src/README_EN.txt) · [Russian instructions](src/README_RU.txt) (Windows-1251)

## Features

- **Better Tasklist**: your tasks on the map tab with filters, *Show on map*, *Turn in* and *Abandon*. Turning in from the PDA pays money instead of reward items (percentage MCM configurable).
- **Active Task Info**: finished tasks are marked and stand first, with the person to return to, the target, collected items and the expected reward; green map marker, message and counter (every piece MCM configurable).
- **Better Contacts**: task givers, people you talked to and people nearby (radius MCM configurable). Tasks are turned in or cancelled in a conversation; storyline tasks are still turned in in person.
- **Better Taskboard**: task cards with portraits and frames.
- **Expanded PDA Statistic**: Shadow of Chernobyl style statistics, death counter, read marks in the Encyclopedia.
- **PDA Relations Redesign**: a clearer Relations tab with faction patches, symbols or numbers.
- **PDA Notes**: your own notes on the Home key; opacity MCM configurable.
- **Expanded Notification Sounds**: sound and volume of every PDA notification, MCM configurable.
- **Waypoint and Map Pins**: set them by right-clicking the PDA map (a cut-down Personal Adjustable Waypoint).
- **Map**: closer zoom (limit MCM configurable) and HD maps of all levels and the whole Zone (upscaled, with clouds; optional extra map for Redux × Meadow, choose it only with that mod) (DirectX 10/11; three qualities with about 135, 245 or 510 MB of video memory). The HD maps have mip levels: the game option `texture_lod` of 2 or more loads them at half size or less. **The HD maps fit only the default GAMMA map and the new Meadow map of Redux X Meadow; other levels or maps added to your modpack are not supported.**
- **Map Icons**: clearer markers for traders, technicians, medics and other important places, in several styles, separately for the map and the compass (MCM configurable).
- **Messages on the HUD**: name, faction, patch and location of the sender, also for most mods that send only a name.
- **HD pictures**: icons, task and quest item pictures, portraits, frames; *Item received / lost* notifications show the item's icon.
- A key lowers the raised 3D PDA so you can walk (R by default, MCM configurable).
- No disassembly messages: hides the result messages of taking items apart (MCM, on by default).
- PDA Screen Shader: visible pixels, color fringing, light flicker, glow, vignette and reflecting glass on the screen of the 3D PDA, Fatal Error PDAs included (DirectX 10/11).
- Mouse cursor (optional): the Kanon Team radiation cursor redrawn, white or bronze arrow, six sign colors, three sizes. It changes the cursor in the whole game.
- Patches for Fatal Error 1.7.9.6 and 1.8 (with an optional engine fix for 1.8) and Living Devices v1.6.

All settings are in MCM under one entry, **PDA Expanded**, with pages by topic: General, Map, Waypoints, Messages, Pictures and one for every other installed part.

## Screenshots

| Better Tasklist | Better Contacts | Better Taskboard |
|---|---|---|
| ![Better Tasklist](src/fomod/images/shot_tasklist_a.jpg) | ![Better Contacts](src/fomod/images/shot_contacts_list.jpg) | ![Better Taskboard](src/fomod/images/shot_taskboard.jpg) |

| Expanded PDA Statistic | PDA Relations Redesign | PDA Notes |
|---|---|---|
| ![Statistic](src/fomod/images/shot_stat_main.jpg) | ![Relations](src/fomod/images/shot_relations_a.jpg) | ![Notes](src/fomod/images/shot_notes_window.jpg) |

| Map Zoom | HD Map | Exact quest item pictures |
|---|---|---|
| ![Map Zoom](docs/images/shot_map_zoom.jpg) | ![HD Map](src/fomod/images/map_enhanced_en.jpg) | ![Quest items](docs/images/quest_items.jpg) |

## Install / remove

1. Install the zip with MO2 and place it **below** the taskboard mods, Fatal Error, Living Devices and Redux X Meadow.
2. **Disable the mods it replaces**, including `330- Personal Adjustable Waypoint` if you pick the waypoint part. The full list is in the [instructions](src/README_EN.txt).
3. On the Fatal Error page answer **Yes only if you use Fatal Error**, or the game will not work.

To change the parts, install the mod again.

> [!NOTE]
> Safe to **add mid-playthrough**. Removing it loses your notes, statistics and contacts; removing it with a picture quest active has not been tested.

## Bug reports

Open an [issue](../../issues) and attach:

- the `xray_*.log` from `Anomaly\appdata\logs` (and the crash dump if there is one);
- mod version, GAMMA version and engine build;
- the installed parts;
- what happened vs. what you expected, and steps to reproduce;
- a screenshot or short video if the problem is visual.

## Credits

By Expand, built on the work of:

| Part | Authors |
|---|---|
| Better Tasklist | **ONLYTILT** (PDA My Tasks2) |
| Active Task Info | **simonwdev** (Active Task UI Enhancements) |
| Better Taskboard | **1xaxa** (PDA Taskboard Redesign), **iTheon** and **lizzardman** (PDA Taskboard) |
| Expanded PDA Statistic | **qqq** (co-author) |
| Waypoint and pins | **Catspaw** (Personal Adjustable Waypoint) |
| HD Map | **Invertlook** (HD Map, IL BetterMaps Grey), **DeadEnvoy** (Global Map Rework) |
| PDA Screen Shader | **pedrowav** (PDA Screen Shader), **Ascii1457** (Screen Space Shaders) |
| Mouse cursor | **Kanon Team**, **Lord-Infernis**, **Mad55** |
| Patches | **Ncenka** (Fatal Error), **Kos** (GRIP tier badges), **Erandis** (Living Devices) |

---

<details>
<summary><b>По-русски</b></summary>

## PDA Expanded

Все мои моды на КПК в одном, для S.T.A.L.K.E.R. Anomaly **G.A.M.M.A.** Нужные части выбираются в установщике MO2 (на русском или английском).

**[Скачать (Releases)](../../releases)** · [Инструкция на русском](src/README_RU.txt) (Windows-1251)

### Возможности

- **Better Tasklist**: задания на вкладке карты с фильтрами: *Показать на карте*, *Сдать*, *Отменить*. При сдаче из КПК вместо предметов платят деньги (процент настраивается в MCM).
- **Active Task Info**: выполненные задания помечены и стоят первыми; видно, к кому вернуться, цель, собранные предметы и ожидаемую награду; зелёная метка на карте, сообщение и счётчик (всё настраивается в MCM).
- **Better Contacts**: заказчики, собеседники и люди рядом (радиус настраивается в MCM). Задания сдаются и отменяются в разговоре; сюжетные по-прежнему сдаются лично.
- **Better Taskboard**: карточки заданий с портретами и рамками.
- **Expanded PDA Statistic**: статистика, как в ТЧ, счётчик смертей, отметки прочитанного в справочнике.
- **PDA Relations Redesign**: понятная вкладка отношений с нашивками группировок, значками или числами.
- **PDA Notes**: свои заметки на клавише Home; прозрачность настраивается в MCM.
- **Expanded Notification Sounds**: звук и громкость каждого уведомления КПК, настраивается в MCM.
- **Путевая точка и метки**: ставятся правым кликом по карте (из Personal Adjustable Waypoint).
- **Карта**: более сильное приближение (предел настраивается в MCM) и HD карты всех уровней и всей Зоны (увеличенное разрешение, с облаками; дополнительная карта для Redux × Meadow, выбирайте её только с этим модом) (DirectX 10/11; три варианта качества: около 135, 245 или 510 МБ видеопамяти).
- **Map Icons**: понятные значки торговцев, техников, медиков и других важных мест, в нескольких стилях, отдельно для карты и компаса (настраивается в MCM).
- **Сообщения на экране**: имя, группировка, нашивка и место отправителя, в том числе для большинства модов, которые передают только имя.
- **HD картинки**: иконки, картинки заданий и предметов, портреты, рамки; уведомления «Получен / потерян предмет» показывают иконку предмета.
- Клавиша опускает поднятый 3D КПК, чтобы можно было идти (по умолчанию R, настраивается в MCM).
- Патчи для Fatal Error 1.7.9.6 и 1.8 (для 1.8 есть опция с исправлением для движка) и Living Devices v1.6.

Все настройки в MCM, в одном разделе **PDA Expanded**, со страницами по темам: Общие, Карта, Метки, Сообщения, Картинки и по одной для каждой другой установленной части.

### Скриншоты

См. таблицу скриншотов выше; в установщике они показываются у каждой части (на русском: `map_res_ru.jpg` и другие `*_ru.jpg` в `src/fomod/images`).

### Установка / удаление

1. Установите архив через MO2 и поставьте **ниже** модов на доску заданий, Fatal Error, Living Devices и Redux X Meadow.
2. **Отключите моды, которые он заменяет**, включая `330- Personal Adjustable Waypoint`, если выбрали путевую точку. Полный список в [инструкции](src/README_RU.txt).
3. На странице Fatal Error отвечайте **«Да», только если он у вас стоит**, иначе игра не заработает.

Чтобы поменять части, установите мод заново.

> [!NOTE]
> Можно **добавить посреди прохождения**. При удалении теряются заметки, статистика и контакты; удаление с активным заданием с картинкой не проверялось.

### Сообщения об ошибках

Создайте [issue](../../issues) и приложите:

- `xray_*.log` из `Anomaly\appdata\logs` (и дамп вылета, если есть);
- версию мода, версию GAMMA и сборку движка;
- установленные части;
- что произошло и что ожидалось, как повторить;
- скриншот или короткое видео, если проблема видна.

</details>
