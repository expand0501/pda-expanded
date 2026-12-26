"""Finer ground on the map of the whole Zone (Expand, 2026-12-26). The original picture is 4096x8192, so its full size holds no
more detail. This adds texture of our own level maps: for every small piece the level piece whose coarse shape fits
best gives its fine grain (brightness only). Roads, fields and colours stay. Not on water, clouds and little on concrete.

python -B tools/hdmap/ground_detail.py <HD map package> <Global Map Rework mod folder> [preview folder]
Run after import_maps.py. Writes ui_global_map.dds: 4096x8192 BC7 into 70 HD Map, 8192x16384 BC1 (no alpha, half the memory
of BC7) into 72 HD Map Sharp Levels. With a preview folder: only writes the picture there (mask.png, full.png)."""
import os, re, subprocess, sys, tempfile
import cv2 as cv, numpy as np
from PIL import Image
Image.MAX_IMAGE_PIXELS = None

ROOT = os.path.abspath(os.path.join(os.path.dirname(os.path.abspath(__file__)), '../..'))
SRC = os.path.join(ROOT, 'src')
TEXCONV = os.path.join(ROOT, '../../tools/texmerge/third_party/atak/bin/texconv.exe')
LEVELS = os.path.join(ROOT, '../../reference/anomaly-1.5.3/configs/game_maps_single.ltx')
PATCH, STEP = 24, 12            # texels of the full size
COARSE = 2.6                    # blur between coarse shape and grain
STRENGTH = .8
SOURCES = {'map_escape': 'l01_escape', 'map_red_forest': 'l10_red_forest', 'map_garbage': 'l02_garbage', 'map_k01_darkscape': 'k01_darkscape'}
TEXELS = 8, 6.22                # of the full-size global map per unit of global_rect, x and y
rng = np.random.default_rng(1)
cv.setRNGSeed(1)


def tone(a):
    return a.astype('f') @ np.float32([.299, .587, .114])


def coarse(a, sigma=COARSE):
    return cv.GaussianBlur(a, (0, 0), sigma)


def features(pieces):
    """6x6 means of the coarse shape without its brightness, plus half the brightness"""
    n, c = len(pieces), PATCH // 6
    f = pieces.reshape(n, 6, c, 6, c).mean((2, 4)).reshape(n, 36)
    mean = f.mean(1, keepdims=True)
    return np.hstack([f - mean, .5 * mean]).astype('f'), mean[:, 0]


def dictionary():
    shapes, grains = [], []
    ltx = open(LEVELS, encoding='cp1251').read()
    for name, level in SOURCES.items():
        x0, y0, x1, y1 = (float(v) for v in re.search(r'\[%s\][^\[]*?global_rect\s*=\s*([\d., ]+)' % level, ltx)[1].split(','))
        a = np.asarray(Image.open(os.path.join(SRC, '72 HD Map Sharp Levels/gamedata/textures/map', name + '.dds')).convert('RGBA'))
        a = cv.resize(a, (round((x1 - x0) * TEXELS[0]), round((y1 - y0) * TEXELS[1])), interpolation=cv.INTER_AREA)
        y = tone(a[..., :3])
        low = coarse(y)
        fine = y - low
        solid = cv.erode((a[..., 3] > 250).astype('u1'), np.ones((PATCH, PATCH)))
        half = PATCH // 2
        ys, xs = np.nonzero(solid[half:-half, half:-half])
        for i in rng.choice(len(ys), min(40000, len(ys)), False):
            at = slice(ys[i], ys[i] + PATCH), slice(xs[i], xs[i] + PATCH)
            shapes.append(low[at].copy()); grains.append(fine[at].copy())
    shapes, grains = np.array(shapes), np.array(grains)
    power, contrast = grains.std((1, 2)), np.ptp(shapes.reshape(len(shapes), -1), 1)
    # neither blurred places nor buildings
    keep = (power > np.percentile(power, 15)) & (power < np.percentile(power, 80)) & (contrast < np.percentile(contrast, 85))
    return shapes[keep], grains[keep]


def where(zone, clear):
    """how much grain each texel gets, 0..1; clear = the map without clouds, half size"""
    h, w = zone.shape[:2]
    size = w // 8, h // 8
    now, before = (coarse(cv.resize(tone(a), size, interpolation=cv.INTER_AREA), 1.5) for a in (zone, clear))
    flat = np.column_stack([before.ravel(), np.ones(before.size)])
    ok = np.ones(len(flat), bool)
    for limit in (30, 18, 12):
        fit = np.linalg.lstsq(flat[ok], now.ravel()[ok], rcond=None)[0]
        ok = np.abs(flat @ fit - now.ravel()) < limit
    cloud = np.clip((coarse(now - (flat @ fit).reshape(now.shape), 3) - 8) / 14, 0, 1)
    y = cv.resize(tone(zone), size, interpolation=cv.INTER_AREA)
    rough = np.sqrt(np.maximum(coarse(y * y, 3) - coarse(y, 3) ** 2, 0))
    water = np.clip((3.2 - rough) / 1.6, 0, 1) * np.clip((48 - now) / 12, 0, 1)
    concrete = .6 * np.clip((now - 125) / 50, 0, 1)
    m = (1 - cloud) * (1 - water) * (1 - concrete)
    return np.clip(cv.resize(coarse(m.astype('f'), 1.5), (w, h), interpolation=cv.INTER_LINEAR), 0, 1)


def grain(y):
    shapes, grains = dictionary()
    index = cv.flann_Index(features(shapes)[0], dict(algorithm=1, trees=4, random_seed=1))
    brightness = np.maximum(shapes.mean((1, 2)), 1)
    h, w = y.shape
    # four layers of pieces side by side, moved by half a piece, each faded towards its border
    H, W = (n + 2 * PATCH - n % PATCH for n in (h, w))
    low = cv.copyMakeBorder(coarse(y), 0, H - h, 0, W - w, cv.BORDER_REFLECT)
    win = np.sqrt(np.outer(*[np.hanning(PATCH + 2)[1:-1]] * 2)).astype('f')
    total, weight = np.zeros((H, W), 'f'), np.full((H, W), 1e-6, 'f')
    for top in (0, STEP):
        for left in (0, STEP):
            m = (W - left) // PATCH
            cols = slice(left, left + m * PATCH)
            for at in range(top, H - PATCH + 1, PATCH * 16):
                n = min(16, (H - at) // PATCH)
                rows = slice(at, at + n * PATCH)
                f, mean = features(low[rows, cols].reshape(n, PATCH, m, PATCH).swapaxes(1, 2).reshape(-1, PATCH, PATCH))
                found = index.knnSearch(f, 6, params=dict(checks=48))[0]
                found = found[np.arange(len(found)), rng.integers(0, 6, len(found))]
                gain = np.clip(mean / brightness[found], .5, 1.3)[:, None, None]
                total[rows, cols] += (grains[found] * win * gain).reshape(n, m, PATCH, PATCH).swapaxes(1, 2).reshape(n * PATCH, -1)
                weight[rows, cols] += np.tile(win * win, (n, m))
    return (total / np.sqrt(weight))[:h, :w]


def write(levels, form, block, path):
    """one DDS from ready mip levels; texconv only compresses"""
    data = []
    with tempfile.TemporaryDirectory() as tmp:
        for i, level in enumerate(levels):
            png = os.path.join(tmp, 'level.png')
            Image.fromarray(level).save(png, compress_level=0)
            subprocess.run([TEXCONV, '-nologo', '-y', '-f', form, '-m', '1', '-o', tmp, png], check=True, stdout=subprocess.DEVNULL)
            with open(os.path.join(tmp, 'level.dds'), 'rb') as f:
                one = f.read()
            size = max(1, (level.shape[0] + 3) // 4) * max(1, (level.shape[1] + 3) // 4) * block
            if not i:
                head = bytearray(one[:len(one) - size])
                assert len(head) in (128, 148)
            data.append(one[len(one) - size:])
    for at, bits in ((8, 0x20000), (108, 0x400008)):
        head[at:at + 4] = (int.from_bytes(head[at:at + 4], 'little') | bits).to_bytes(4, 'little')
    head[28:32] = len(levels).to_bytes(4, 'little')
    os.makedirs(os.path.dirname(path), exist_ok=True)
    with open(path, 'wb') as f:
        f.writelines([bytes(head), *data])
    print(path, os.path.getsize(path) >> 20, 'MB')


def main():
    rel = 'gamedata/textures/ui/ui_global_map.dds'
    zone = np.asarray(Image.open(os.path.join(sys.argv[1], 'Sharp - Default - Clouds', rel)).convert('RGB'))
    clear = np.asarray(Image.open(os.path.join(sys.argv[2], rel)).convert('RGB'))
    assert zone.shape == (16384, 8192, 3) and clear.shape == (8192, 4096, 3)
    mask = where(zone, clear)
    if len(sys.argv) > 3:
        Image.fromarray((mask[::8, ::8] * 255).astype('u1')).save(os.path.join(sys.argv[3], 'mask.png'))
    add = STRENGTH * mask * grain(tone(zone))
    full = np.empty_like(zone)
    for at in range(0, len(zone), 1024):
        full[at:at + 1024] = np.clip(zone[at:at + 1024] + add[at:at + 1024, :, None] + .5, 0, 255)
    if len(sys.argv) > 3:
        Image.fromarray(full).save(os.path.join(sys.argv[3], 'full.png'), compress_level=1)
        return
    levels = [full]
    while min(levels[-1].shape[:2]) > 4:
        h, w = levels[-1].shape[:2]
        levels.append(cv.resize(levels[-1], (w // 2, h // 2), interpolation=cv.INTER_AREA))
    write(levels[1:], 'BC7_UNORM', 16, os.path.join(SRC, '70 HD Map', rel))
    write(levels, 'BC1_UNORM', 8, os.path.join(SRC, '72 HD Map Sharp Levels', rel))


if __name__ == '__main__':
    main()
