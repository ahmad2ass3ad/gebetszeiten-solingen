#!/usr/bin/env python3
"""Erzeugt das App-Icon (1024x1024 PNG) nur mit der Python-Standardbibliothek.

So kann das Icon im Cloud-Build entstehen, ohne dass eine Binärdatei
im Repository liegen muss. Motiv: goldener Halbmond mit Stern auf
dunkelgrünem Grund, wie in der App.
"""
import math
import struct
import sys
import zlib

SIZE = 1024
BG = (10, 38, 30)
GOLD = (217, 178, 84)


def in_star(x, y, cx, cy, r):
    # Punkt-in-Polygon-Test für einen fünfzackigen Stern.
    points = []
    for i in range(10):
        angle = -math.pi / 2 + i * math.pi / 5
        radius = r if i % 2 == 0 else r * 0.45
        points.append((cx + radius * math.cos(angle), cy + radius * math.sin(angle)))
    inside = False
    j = len(points) - 1
    for i in range(len(points)):
        xi, yi = points[i]
        xj, yj = points[j]
        if (yi > y) != (yj > y) and x < (xj - xi) * (y - yi) / (yj - yi) + xi:
            inside = not inside
        j = i
    return inside


def pixel(x, y):
    # Goldener Ring
    dist_center = math.hypot(x - 512, y - 512)
    if 437 <= dist_center <= 447:
        return GOLD
    # Halbmond: großer Kreis minus versetzter Kreis
    if math.hypot(x - 512, y - 472) <= 260 and math.hypot(x - 632, y - 402) > 240:
        return GOLD
    # Stern
    if in_star(x, y, 690, 300, 62):
        return GOLD
    # Kuppelbogen und Grundlinie
    if y <= 790 and 143 <= math.hypot(x - 512, y - 790) <= 157:
        return GOLD
    if 783 <= y <= 797 and 272 <= x <= 752:
        return GOLD
    return BG


def write_png(path):
    raw = bytearray()
    for y in range(SIZE):
        raw.append(0)  # Filtertyp 0 pro Zeile
        for x in range(SIZE):
            raw.extend(pixel(x, y))

    def chunk(tag, data):
        return (struct.pack(">I", len(data)) + tag + data
                + struct.pack(">I", zlib.crc32(tag + data) & 0xFFFFFFFF))

    png = (b"\x89PNG\r\n\x1a\n"
           + chunk(b"IHDR", struct.pack(">IIBBBBB", SIZE, SIZE, 8, 2, 0, 0, 0))
           + chunk(b"IDAT", zlib.compress(bytes(raw), 9))
           + chunk(b"IEND", b""))
    with open(path, "wb") as f:
        f.write(png)


if __name__ == "__main__":
    write_png(sys.argv[1] if len(sys.argv) > 1 else "AppIcon1024.png")
    print("Icon geschrieben")
