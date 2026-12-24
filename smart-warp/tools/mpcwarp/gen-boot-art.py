"""Generate MPCwarp boot art: logo (transparent, 320x240) and backdrop (opaque, 320x240). Runs in the cross image."""
import math, sys
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]
font = '/work/build/deps/fonts/spacegrotesk/face.ttf'  # Space Grotesk, SIL OFL 1.1
W, H = 320, 240
# Backdrop: plain dark vertical gradient with a faint horizon line and a soft waveform.
bg = Image.new('RGB', (W, H))
px = bg.load()
for y in range(H):
    t = y / (H - 1)
    c = (int(10 + 10 * t), int(12 + 8 * t), int(20 + 16 * t))
    for x in range(W): px[x, y] = c
d = ImageDraw.Draw(bg)
for x in range(W):
    a = 18 * math.sin(x / 320 * 2 * math.pi * 2.0) * math.exp(-((x - 160) / 150) ** 2)
    y = int(178 + a)
    d.point((x, y), fill=(36, 70, 82)); d.point((x, y + 1), fill=(26, 48, 58))
d.line([(0, 200), (W, 200)], fill=(28, 32, 44))
bg.save(f'{out}/backdrop.png', optimize=True)
# Logo: "MPC" white + "warp" teal, centred, on transparency.
lg = Image.new('RGBA', (W, H), (0, 0, 0, 0))
d = ImageDraw.Draw(lg)
f = ImageFont.truetype(font, 52)
try: f.set_variation_by_axes([700])
except Exception: pass
a, b = 'MPC', 'warp'
wa = d.textlength(a, font=f); wb = d.textlength(b, font=f)
x0 = (W - (wa + wb)) / 2
asc, desc = f.getmetrics(); y0 = (H - (asc + desc)) / 2 - 12
d.text((x0, y0), a, font=f, fill=(240, 242, 246, 255))
d.text((x0 + wa, y0), b, font=f, fill=(64, 214, 196, 255))
small = ImageFont.truetype(font, 12)
t = 'based on Melodee'
d.text(((W - d.textlength(t, font=small)) / 2, y0 + asc + desc + 6), t, font=small, fill=(150, 158, 172, 255))
lg.save(f'{out}/logo.png', optimize=True)
print('ok', bg.size, lg.size, lg.mode)
