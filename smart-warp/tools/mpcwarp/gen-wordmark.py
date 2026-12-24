"""MPCwarp wordmark for the web page header: 298x68 RGBA (shown at 149x34 CSS px), transparent background."""
import sys
from PIL import Image, ImageDraw, ImageFont
out = sys.argv[1]
font = '/work/build/deps/fonts/spacegrotesk/face.ttf'
W, H = 298, 68
img = Image.new('RGBA', (W, H), (0, 0, 0, 0)); d = ImageDraw.Draw(img)
size = 60
while True:
    f = ImageFont.truetype(font, size)
    try: f.set_variation_by_axes([700])
    except Exception: pass
    wa, wb = d.textlength('MPC', font=f), d.textlength('warp', font=f)
    l, t, r, b = d.textbbox((0, 0), 'MPCwarp', font=f)
    if wa + wb <= W - 4 and (b - t) <= H - 4: break
    size -= 1
x0 = (W - (wa + wb)) / 2; y0 = (H - (b - t)) / 2 - t
d.text((x0, y0), 'MPC', font=f, fill=(240, 242, 246, 255))
d.text((x0 + wa, y0), 'warp', font=f, fill=(64, 214, 196, 255))
img.save(f'{out}/mpcwarp-wordmark.png', optimize=True); print('ok', size, img.size)
