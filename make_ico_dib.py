import struct
from pathlib import Path
from PIL import Image

src = Path(r"D:\OneDrive\Desktop\GuiWet\logo GUIWET.png")
dst = Path(r"D:\OneDrive\Desktop\GuiWet\logo GUIWET_dib.ico")

sizes = [256, 64, 48, 32, 16]

with Image.open(src) as img:
    rgba = img.convert("RGBA")
    side = max(rgba.size)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    offset = ((side - rgba.width) // 2, (side - rgba.height) // 2)
    square.paste(rgba, offset, rgba)

    entries = []
    for s in sizes:
        resized = square.resize((s, s), Image.Resampling.LANCZOS)
        r, g, b, a = resized.split()
        bgra = Image.merge("RGBA", (b, g, r, a)).tobytes()

        # En ICO DIB, el XOR bitmap va de abajo hacia arriba (BGRA)
        rows = [bgra[i * s * 4:(i + 1) * s * 4] for i in range(s - 1, -1, -1)]
        xor_data = b"".join(rows)

        # AND mask de 1 bit por píxel (filas alineadas a 32 bits)
        row_bytes = ((s + 31) // 32) * 4
        and_data = b"\x00" * (row_bytes * s)

        # BITMAPINFOHEADER (40 bytes), biHeight = s * 2 (XOR + AND)
        bih = struct.pack(
            "<IIIHHIIIIII",
            40, s, s * 2, 1, 32, 0,
            len(xor_data) + len(and_data),
            0, 0, 0, 0
        )
        dib = bih + xor_data + and_data
        entries.append((s, dib))

header = struct.pack("<HHH", 0, 1, len(entries))
offset_bytes = 6 + 16 * len(entries)
dir_entries = bytearray()
blobs = bytearray()

for s, dib in entries:
    w = 0 if s == 256 else s
    h = 0 if s == 256 else s
    dir_entries += struct.pack("<BBBBHHII", w, h, 0, 0, 1, 32, len(dib), offset_bytes)
    blobs += dib
    offset_bytes += len(dib)

dst.write_bytes(header + dir_entries + blobs)
print(f"Generado DIB ICO: {dst} ({dst.stat().st_size} bytes)")
