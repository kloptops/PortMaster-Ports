#!/usr/bin/env python3
"""makekorean.py GALMURI_FOLDER OUT: korean.fnt, the two-byte letters of code page 949 for fallout1-ce, from Galmuri's BDF files

Big-endian: "KFNT", number of sizes, number of letters, then the letters' codes in order (2 bytes each).
Each size: height, bytes per letter, then each letter's width (1 byte), then their bitmaps (rows of whole bytes, top first)."""
import struct, sys

def load(path):
    glyphs, lines = {}, iter(open(path, encoding="latin1"))
    for line in lines:
        key, *v = line.split() or [""]
        if key == "ENCODING": code = int(v[0])
        elif key == "DWIDTH": advance = int(v[0])
        elif key == "BBX": w, h, x, y = map(int, v)
        elif key == "BITMAP":
            glyphs[code] = advance, w, h, x, y, [(lambda r: int(r, 16) >> (len(r) * 4 - w))(next(lines).strip()) for _ in range(h)]
    return glyphs

SIZES = [("Galmuri9", 9), ("Galmuri11", 11), ("Galmuri14", 14)]  # the letters' height
fonts = [(load(f"{sys.argv[1]}/{name}.bdf"), height) for name, height in SIZES]
codes = []
for hi in range(0x81, 0xFF):
    for lo in range(0x41, 0xFF):
        try: c = bytes((hi, lo)).decode("cp949")
        except UnicodeDecodeError: continue
        if len(c) == 1 and all(ord(c) in f for f, _ in fonts[:2]) and not "一" <= c <= "鿿": codes.append((hi << 8 | lo, ord(c)))
out = b"KFNT" + struct.pack(">HH", len(SIZES), len(codes)) + b"".join(struct.pack(">H", c) for c, _ in codes)
for font, height in fonts:
    row = (max(font[u][0] for _, u in codes if u in font) + 7) // 8
    widths, bitmaps = bytearray(), bytearray()
    for _, u in codes:
        advance, w, h, x, y, rows = font.get(u) or font[ord("?")]
        widths.append(advance - 1)  # the game adds its own pixel between letters
        cell = [0] * height
        for i, r in enumerate(rows):
            at = height - y - h + i
            if 0 <= at < height: cell[at] = (r << (row * 8 - w)) >> max(x, 0)
        bitmaps += b"".join(v.to_bytes(row, "big") for v in cell)
    out += struct.pack(">HH", height, row * height) + widths + bitmaps
open(sys.argv[2], "wb").write(out); print(len(codes), "letters,", len(out), "bytes")
