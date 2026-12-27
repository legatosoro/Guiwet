import io
import struct
from pathlib import Path
from PIL import Image

src = Path(r"D:\OneDrive\Desktop\GuiWet\logo GUIWET.png")
dst = src.with_suffix(".ico")

sizes = [16, 24, 32, 48, 64, 256]

with Image.open(src) as img:
    rgba = img.convert("RGBA")
    side = max(rgba.size)
    square = Image.new("RGBA", (side, side), (0, 0, 0, 0))
    offset = ((side - rgba.width) // 2, (side - rgba.height) // 2)
    square.paste(rgba, offset, rgba)

    entries = []
    for s in sizes:
        resized = square.resize((s, s), Image.Resampling.LANCZOS)
        buf = io.BytesIO()
        resized.save(buf, format="PNG")
        entries.append((s, buf.getvalue()))

# Cabecera ICONDIR (6 bytes) + entradas (16 bytes c/u)
header = struct.pack("<HHH", 0, 1, len(entries))
offset_bytes = 6 + 16 * len(entries)
dir_entries = bytearray()
blobs = bytearray()

for s, png_bytes in entries:
    w = 0 if s == 256 else s
    h = 0 if s == 256 else s
    dir_entries += struct.pack("<BBBBHHII", w, h, 0, 0, 1, 32, len(png_bytes), offset_bytes)
    blobs += png_bytes
    offset_bytes += len(png_bytes)

dst.write_bytes(header + dir_entries + blobs)
print(f"Generado: {dst} ({dst.stat().st_size} bytes)")
