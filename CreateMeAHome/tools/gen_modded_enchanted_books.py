"""Modded enchanted books in the Even Better Enchants style: a plain EBE book tinted to a theme colour
with a small vanilla sprite as the motif (vanilla art only, no third-party mod textures).

Needs Pillow. Usage:
  python gen_modded_enchanted_books.py <EBE zip extracted>/assets/minecraft/optifine/cit/enchanted_book
      <1.20.1 client jar extracted>/assets/minecraft/textures kubejs/assets/cmh/textures/item/enchanted_book
For a new enchantment: add it to BOOKS, run, then add its model in kubejs/assets/cmh/models/item/enchanted_book,
an override in kubejs/assets/minecraft/models/item/enchanted_book.json and its value in
kubejs/startup_scripts/cmh_enchanted_books.js (next n/1000 threshold).
"""
import colorsys, sys
from pathlib import Path
from PIL import Image
ebe, vanilla, out = Path(sys.argv[1]), Path(sys.argv[2]), Path(sys.argv[3])
BASE = sys.argv[4] if len(sys.argv) > 4 else 'protection'
# id -> (motif sprite under textures/, cover hue in degrees)
BOOKS = {
    'minecraft:lunge': ('item/trident', 25),
    'supplementaries:stasis': ('mob_effect/slow_falling', 270),
    'betterarcheology:tunneling': ('item/iron_shovel', 30),
    'things:retribution': ('item/blaze_powder', 355),
    'obscure_api:fast_spin': ('item/nautilus_shell', 200),
    'deeperdarker:catalysis': ('item/bone_meal', 185),
    'betterarcheology:penetrating_strike': ('item/spectral_arrow', 45),
    'create:capacity': ('mob_effect/water_breathing', 30),
    'clutter:greed': ('item/gold_nugget', 50),
    'obscure_api:distance': ('item/ender_eye', 150),
    'betterarcheology:soaring_winds': ('item/elytra', 210),
    'deeperdarker:sculk_smite': ('item/echo_shard', 190),
    'obscure_api:mirror': ('item/amethyst_shard', 285),
    'create:potato_recovery': ('item/potato', 40),
    'clutter:necrosis': ('item/rotten_flesh', 100),
    'farmersdelight:backstabbing': ('item/iron_sword', 0),
}
def tint(im, hue):
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            if not a: continue
            _, s, v = colorsys.rgb_to_hsv(r / 255, g / 255, b / 255)
            if s < 0.15 and v > 0.6: continue  # pages stay paper-white
            r2, g2, b2 = colorsys.hsv_to_rgb(hue / 360, 0.55, min(1, v * 1.15))
            px[x, y] = (round(r2 * 255), round(g2 * 255), round(b2 * 255), a)
    return im
def motif(path, size):
    im = Image.open(path).convert('RGBA')
    im = im.crop(im.getbbox())
    im.thumbnail((size, size), Image.LANCZOS)
    px = im.load()
    for y in range(im.height):
        for x in range(im.width):
            r, g, b, a = px[x, y]
            px[x, y] = (r, g, b, 255 if a > 110 else 0)
    return im
def outline(icon):
    w, h = icon.size
    o = Image.new('RGBA', (w + 2, h + 2), (0, 0, 0, 0)); op = o.load(); ip = icon.load()
    for y in range(h):
        for x in range(w):
            if ip[x, y][3]:
                for dx, dy in ((0, 1), (2, 1), (1, 0), (1, 2)):
                    if not op[x + dx, y + dy][3]: op[x + dx, y + dy] = (24, 20, 28, 255)
    o.alpha_composite(icon, (1, 1))
    return o
for ench, (sprite, hue) in BOOKS.items():
    ns, path = ench.split(':')
    book = tint(Image.open(ebe / f'{BASE}.png').convert('RGBA'), hue)
    icon = outline(motif(vanilla / f'{sprite}.png', 8))
    book.alpha_composite(icon, (16 - icon.width, 0))
    dest = out / (f'{path}.png' if ns == 'minecraft' else f'{ns}/{path}.png')
    dest.parent.mkdir(parents=True, exist_ok=True)
    book.save(dest)
