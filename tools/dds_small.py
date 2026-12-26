"""Smaller DDS textures without recompression: the largest mip levels are dropped, the rest stays byte for byte.

python -B tools/dds_small.py <Living Devices mod folder>
writes the dimmed glow textures of Living Devices at 1024 px (4096 there) into src/100 FE Living Devices Patch.
tools/hdmap/import_maps.py uses smaller() for the maps."""
import os, struct, sys

BLOCK = {b'DXT1': 8, b'DXT5': 16, 98: 16, 99: 16}    # 98, 99 = BC7

def smaller(data, limit):
    """data without the mip levels above limit pixels on the longer side"""
    assert data[:4] == b'DDS ', 'not a DDS file'
    height, width = struct.unpack_from('<II', data, 12)
    mips, = struct.unpack_from('<I', data, 28)
    dx10 = data[84:88] == b'DX10'
    block = BLOCK[struct.unpack_from('<I', data, 128)[0] if dx10 else data[84:88]]
    start = head = 148 if dx10 else 128
    size = lambda: max(1, (width + 3) // 4) * max(1, (height + 3) // 4) * block
    while max(width, height) > limit:
        assert mips > 1, 'no smaller level in the file'
        start += size()
        width, height, mips = width // 2, height // 2, mips - 1
    out = bytearray(data[:head])
    struct.pack_into('<III', out, 12, height, width, size())
    struct.pack_into('<I', out, 28, mips)
    rest = 0
    for _ in range(mips):
        rest += size()
        width, height = max(1, width // 2), max(1, height // 2)
    assert len(data) - start == rest, 'file length does not fit its header'
    return bytes(out) + data[start:]

if __name__ == '__main__':
    folder = 'gamedata/textures/item/detector_glow'
    src = os.path.join(sys.argv[1], folder)
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), '../src/100 FE Living Devices Patch', folder)
    os.makedirs(out, exist_ok=True)
    for step in (85, 70, 55, 40):
        name = 'item_emissions_b%d.dds' % step
        with open(os.path.join(src, name), 'rb') as f: data = smaller(f.read(), 1024)
        with open(os.path.join(out, name), 'wb') as f: f.write(data)
        print(name, len(data))
