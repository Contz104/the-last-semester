"""
Phase 16 — Original Pixel Art Asset Generator for The Last Semester (Starless Studio).
Generates genuine crisp pixel-art logos, Windows ICO, Android launcher icons,
and complete 9-slice pixel-art UI component library using the official Phase 16 palette.
All textures are authored natively on low-resolution pixel grids and integer-scaled with NEAREST.
"""

import os
from PIL import Image, ImageDraw

ROOT = r"d:\projectVN\project-vn"
UI_DIR = os.path.join(ROOT, "assets", "ui")
DIRS = {
    "logos": os.path.join(UI_DIR, "logos"),
    "android": os.path.join(UI_DIR, "logos", "android"),
    "panels": os.path.join(UI_DIR, "panels"),
    "buttons": os.path.join(UI_DIR, "buttons"),
    "pixel": os.path.join(UI_DIR, "pixel"),
    "icons": os.path.join(UI_DIR, "icons"),
}
for d in DIRS.values():
    os.makedirs(d, exist_ok=True)

# Official Phase 16 Colour Palette
C_TRANS      = (0, 0, 0, 0)
C_OUTLINE    = (9, 14, 24, 255)        # Crisp darkest pixel outline
C_DEEP_NAVY  = (16, 24, 39, 255)       # #101827
C_DARK_NAVY  = (23, 34, 56, 255)       # #172238
C_NAVY_MID   = (32, 47, 76, 255)       # Slightly warm lifted navy for buttons
C_NAVY_HOVER = (42, 62, 98, 255)       # Hover state navy
C_NAVY_DIS   = (19, 26, 42, 255)       # Disabled fill
C_SOFT_BLUE  = (130, 156, 184, 255)    # #829CB8
C_BLUE_DARK  = (72, 93, 124, 255)      # Shaded soft blue
C_GOLD       = (214, 182, 109, 255)    # #D6B66D
C_GOLD_LIGHT = (242, 220, 158, 255)    # Bright gold pixel highlight
C_GOLD_DARK  = (146, 114, 58, 255)     # Shaded gold
C_CREAM      = (243, 233, 210, 255)    # #F3E9D2
C_CREAM_SHAD = (205, 190, 162, 255)    # Shaded warm cream
C_ROSE       = (200, 143, 152, 255)    # #C88F98
C_ROSE_LIGHT = (232, 182, 189, 255)    # Rose highlight
C_ROSE_DARK  = (142, 88, 99, 255)      # Rose shadow
C_GREY       = (181, 181, 181, 255)    # #B5B5B5
C_SUNSET_1   = (58, 56, 94, 255)       # Dusk indigo
C_SUNSET_2   = (124, 84, 114, 255)     # Sunset plum
C_SUNSET_3   = (196, 126, 120, 255)    # Warm sunset coral-rose
C_SUNSET_4   = (228, 176, 116, 255)    # Horizon gold
C_LEATHER    = (126, 76, 52, 255)      # Journal leather cover
C_LEATHER_DK = (82, 46, 30, 255)       # Journal shadow


def scale_nearest(img: Image.Image, factor: int) -> Image.Image:
    return img.resize((img.width * factor, img.height * factor), Image.Resampling.NEAREST)


def px(img: Image.Image, x: int, y: int, color):
    if 0 <= x < img.width and 0 <= y < img.height:
        img.putpixel((x, y), color)


def rect(img: Image.Image, x0: int, y0: int, x1: int, y1: int, color):
    for y in range(y0, y1 + 1):
        for x in range(x0, x1 + 1):
            px(img, x, y, color)


def hline(img: Image.Image, x0: int, x1: int, y: int, color):
    for x in range(x0, x1 + 1):
        px(img, x, y, color)


def vline(img: Image.Image, x: int, y0: int, y1: int, color):
    for y in range(y0, y1 + 1):
        px(img, x, y, color)


def draw_star(img: Image.Image, cx: int, cy: int, color=C_GOLD_LIGHT, arm=2):
    px(img, cx, cy, C_CREAM)
    for d in range(1, arm + 1):
        c = color if d == 1 else C_GOLD
        px(img, cx - d, cy, c)
        px(img, cx + d, cy, c)
        px(img, cx, cy - d, c)
        px(img, cx, cy + d, c)


def draw_petal(img: Image.Image, x: int, y: int):
    # Tiny crisp 4x3 drifting pixel petal
    px(img, x + 1, y, C_ROSE_LIGHT)
    px(img, x + 2, y, C_ROSE)
    px(img, x, y + 1, C_ROSE)
    px(img, x + 1, y + 1, C_ROSE_LIGHT)
    px(img, x + 2, y + 1, C_ROSE_DARK)
    px(img, x + 1, y + 2, C_ROSE_DARK)


# ==========================================================
# 1. CUSTOM HAND-DESIGNED 7x9 PIXEL FONT FOR ORIGINAL LOGO
# ==========================================================
# Clean, elegant pixel serif uppercase font designed exclusively for THE LAST SEMESTER
FONT_7x9 = {
    "T": [
        "1111111",
        "1001001",
        "0001000",
        "0001000",
        "0001000",
        "0001000",
        "0001000",
        "0001000",
        "0011100",
    ],
    "H": [
        "1100011",
        "0100010",
        "0100010",
        "0100010",
        "0111110",
        "0100010",
        "0100010",
        "0100010",
        "1100011",
    ],
    "E": [
        "1111111",
        "0100001",
        "0100000",
        "0100100",
        "0111100",
        "0100100",
        "0100000",
        "0100001",
        "1111111",
    ],
    "L": [
        "1110000",
        "0100000",
        "0100000",
        "0100000",
        "0100000",
        "0100000",
        "0100000",
        "0100001",
        "1111111",
    ],
    "A": [
        "0001000",
        "0011100",
        "0110110",
        "0100010",
        "0100010",
        "0111110",
        "0100010",
        "0100010",
        "1110111",
    ],
    "S": [
        "0111110",
        "1100011",
        "1100000",
        "0111000",
        "0011110",
        "0000011",
        "0000011",
        "1100011",
        "0111110",
    ],
    "M": [
        "1100011",
        "1110111",
        "0111110",
        "0101010",
        "0101010",
        "0100010",
        "0100010",
        "0100010",
        "1100011",
    ],
    "R": [
        "1111100",
        "0100011",
        "0100010",
        "0100011",
        "0111100",
        "0101000",
        "0100100",
        "0100010",
        "1100011",
    ],
    " ": [
        "0000",
        "0000",
        "0000",
        "0000",
        "0000",
        "0000",
        "0000",
        "0000",
        "0000",
    ],
}

# Larger crisp 2x-thick custom glyph drawer with pixel bevel + drop shadow
def draw_pixel_word(img: Image.Image, text: str, x: int, y: int, scale: int = 2,
                    top_col=C_CREAM, mid_col=C_CREAM, bot_col=C_GOLD,
                    outline_col=C_OUTLINE, shadow_col=C_DEEP_NAVY):
    # Pre-build mask on native grid
    glyphs = [FONT_7x9[ch] for ch in text]
    spacing = 2
    total_w = sum(len(g[0]) * scale for g in glyphs) + spacing * scale * (len(glyphs) - 1)
    h_px = 9 * scale

    # Collect lit pixels
    lit = set()
    cx = x
    for g in glyphs:
        gw = len(g[0])
        for row_i, row in enumerate(g):
            for col_i, bit in enumerate(row):
                if bit == "1":
                    for sy in range(scale):
                        for sx in range(scale):
                            lit.add((cx + col_i * scale + sx, y + row_i * scale + sy))
        cx += (gw + spacing) * scale

    # Drop shadow (+2, +2)
    for (lx, ly) in lit:
        px(img, lx + 2, ly + 2, shadow_col)
        px(img, lx + 1, ly + 2, shadow_col)

    # 1px crisp dark outline
    for (lx, ly) in lit:
        for oy in (-1, 0, 1):
            for ox in (-1, 0, 1):
                if (lx + ox, ly + oy) not in lit:
                    px(img, lx + ox, ly + oy, outline_col)

    # Shaded fill with top highlight & warm gold bottom gradient
    for (lx, ly) in lit:
        rel_y = (ly - y) / max(1, h_px - 1)
        if rel_y < 0.28:
            col = top_col
        elif rel_y < 0.68:
            col = mid_col
        else:
            col = bot_col
        px(img, lx, ly, col)

    return total_w


# ==========================================================
# 2. PIXEL CLOCK + OPEN JOURNAL EMBLEM (Used in Logos & Icons)
# ==========================================================
def draw_emblem(img: Image.Image, ox: int, oy: int, size: int = 44):
    """Draws an iconic university sunset clock & open leather journal emblem."""
    cx = ox + size // 2
    cy = oy + int(size * 0.44)
    r = int(size * 0.36)

    # Subtle sunset glow halo behind clock
    for yy in range(oy, oy + size):
        for xx in range(ox, ox + size):
            dx = xx - cx
            dy = yy - cy
            d2 = dx * dx + dy * dy
            if d2 <= (r + 3) ** 2 and d2 > r * r:
                if (xx + yy) % 2 == 0:
                    px(img, xx, yy, C_GOLD_DARK)

    # Outer dark outline + gold bezel ring
    for yy in range(cy - r - 2, cy + r + 3):
        for xx in range(cx - r - 2, cx + r + 3):
            d2 = (xx - cx) ** 2 + (yy - cy) ** 2
            if d2 <= (r + 2) ** 2:
                if d2 >= (r + 1) ** 2:
                    px(img, xx, yy, C_OUTLINE)
                elif d2 >= (r - 1) ** 2:
                    col = C_GOLD_LIGHT if (yy < cy and xx < cx) else (C_GOLD if yy < cy + 4 else C_GOLD_DARK)
                    px(img, xx, yy, col)
                else:
                    # Sunset gradient inside clock face
                    t = (yy - (cy - r)) / max(1, 2 * r)
                    if t < 0.28:
                        c = C_DEEP_NAVY
                    elif t < 0.50:
                        c = C_SUNSET_1
                    elif t < 0.68:
                        c = C_SUNSET_2
                    elif t < 0.84:
                        c = C_SUNSET_3
                    else:
                        c = C_SUNSET_4
                    px(img, xx, yy, c)

    # Clock tick marks (12, 3, 6, 9)
    for (tx, ty) in [(cx, cy - r + 3), (cx + r - 3, cy), (cx, cy + r - 3), (cx - r + 3, cy)]:
        px(img, tx, ty, C_CREAM)
        px(img, tx, ty + 1, C_GOLD_LIGHT)

    # Clock hands set to ~5:55 (sunset / last hour of the semester)
    # Minute hand up-left toward 11
    for i in range(1, r - 4):
        px(img, cx - int(i * 0.45), cy - i, C_CREAM)
    # Hour hand down-right toward 5
    for i in range(1, int(r * 0.6)):
        px(img, cx + int(i * 0.65), cy + i, C_GOLD_LIGHT)
    rect(img, cx - 1, cy - 1, cx + 1, cy + 1, C_GOLD_LIGHT)
    px(img, cx, cy, C_OUTLINE)

    # Open brown leather journal anchored cleanly across bottom of clock
    jy = cy + r - 5
    jw = int(size * 0.42)
    # Leather back cover
    rect(img, cx - jw - 1, jy + 1, cx + jw + 1, jy + 9, C_OUTLINE)
    rect(img, cx - jw, jy + 2, cx + jw, jy + 8, C_LEATHER)
    hline(img, cx - jw, cx + jw, jy + 8, C_LEATHER_DK)
    # Left & right open cream pages (slightly angled up toward spine)
    rect(img, cx - jw + 2, jy, cx - 2, jy + 6, C_CREAM)
    rect(img, cx + 2, jy, cx + jw - 2, jy + 6, C_CREAM)
    hline(img, cx - jw + 2, cx - 2, jy + 6, C_CREAM_SHAD)
    hline(img, cx + 2, cx + jw - 2, jy + 6, C_CREAM_SHAD)
    # Subtle lines on left page, empty right page (nod to The Empty Page)
    hline(img, cx - jw + 4, cx - 4, jy + 2, C_SOFT_BLUE)
    hline(img, cx - jw + 4, cx - 5, jy + 4, C_SOFT_BLUE)
    # Spine shadow + gold ribbon bookmark hanging down
    vline(img, cx - 1, jy + 1, jy + 7, C_LEATHER_DK)
    vline(img, cx, jy + 1, jy + 7, C_OUTLINE)
    vline(img, cx + 1, jy + 1, jy + 7, C_LEATHER_DK)
    vline(img, cx, jy + 7, jy + 12, C_ROSE)
    px(img, cx + 1, jy + 11, C_ROSE_DARK)

    # Tiny stars & drifting rose petal
    draw_star(img, ox + 5, oy + 6, C_GOLD_LIGHT, arm=2)
    draw_star(img, ox + size - 6, oy + 9, C_GOLD, arm=1)
    draw_petal(img, ox + size - 10, oy + size - 14)


# ==========================================================
# 3. GENERATE ORIGINAL LOGOS & PLATFORM ICONS
# ==========================================================
def generate_logos_and_icons():
    # A. MAIN TITLE LOGO (226x76 native -> 904x304 crisp 4x NEAREST, tightly balanced)
    main = Image.new("RGBA", (226, 76), C_TRANS)
    draw_emblem(main, 6, 12, size=50)

    # Measure exact word widths so "THE LAST" centers gracefully over "SEMESTER"
    tx = 64
    sem_w = draw_pixel_word(main, "SEMESTER", tx, 27, scale=2,
                            top_col=C_CREAM, mid_col=C_CREAM, bot_col=C_GOLD)
    right_edge = tx + sem_w - 2

    # Top "THE LAST" centered between flanking gold rules
    tl_w = 69  # 7 chars * 7 + 1 space * 4 + 7*2 spacing = 67..69
    tl_x = tx + (sem_w - tl_w) // 2
    hline(main, tx + 2, tl_x - 7, 16, C_GOLD)
    px(main, tl_x - 5, 16, C_GOLD_LIGHT)
    draw_pixel_word(main, "THE LAST", tl_x, 12, scale=1,
                    top_col=C_GOLD_LIGHT, mid_col=C_GOLD, bot_col=C_GOLD_DARK)
    px(main, tl_x + tl_w + 5, 16, C_GOLD_LIGHT)
    hline(main, tl_x + tl_w + 7, right_edge - 2, 16, C_GOLD)

    # Ornamental pixel underline bar aligned flush with SEMESTER
    hline(main, tx, right_edge, 52, C_OUTLINE)
    hline(main, tx, right_edge, 53, C_GOLD)
    hline(main, tx + 12, right_edge - 12, 54, C_GOLD_DARK)
    mid_x = tx + sem_w // 2
    rect(main, mid_x - 2, 51, mid_x + 2, 55, C_ROSE_LIGHT)
    px(main, mid_x, 53, C_CREAM)

    # Subtle twinkling stars & drifting petals
    draw_star(main, right_edge + 6, 15, C_GOLD_LIGHT, arm=2)
    draw_star(main, right_edge - 6, 63, C_GOLD, arm=1)
    draw_petal(main, right_edge - 22, 59)
    draw_petal(main, mid_x + 26, 62)

    main_4x = scale_nearest(main, 4)
    main_4x.save(os.path.join(DIRS["logos"], "logo_main.png"))

    # B. COMPACT LOGO (122x36 native -> 488x144 crisp 4x NEAREST, tightly balanced)
    comp = Image.new("RGBA", (122, 36), C_TRANS)
    draw_emblem(comp, 2, 2, size=30)
    draw_pixel_word(comp, "THE LAST", 38, 5, scale=1,
                    top_col=C_GOLD_LIGHT, mid_col=C_GOLD, bot_col=C_GOLD_DARK)
    cw = draw_pixel_word(comp, "SEMESTER", 38, 18, scale=1,
                         top_col=C_CREAM, mid_col=C_CREAM, bot_col=C_GOLD)
    hline(comp, 38, 38 + cw - 2, 30, C_GOLD)
    draw_star(comp, 38 + cw + 4, 9, C_GOLD_LIGHT, arm=1)
    scale_nearest(comp, 4).save(os.path.join(DIRS["logos"], "logo_compact.png"))

    # C. SQUARE GAME ICON (64x64 native -> 512x512 crisp 8x NEAREST)
    icon_native = Image.new("RGBA", (64, 64), C_TRANS)
    # Beveled Deep Navy rounded-pixel icon tile
    rect(icon_native, 3, 1, 60, 62, C_OUTLINE)
    rect(icon_native, 1, 3, 62, 60, C_OUTLINE)
    rect(icon_native, 2, 2, 61, 61, C_OUTLINE)
    rect(icon_native, 4, 3, 59, 60, C_DEEP_NAVY)
    rect(icon_native, 3, 4, 60, 59, C_DEEP_NAVY)
    # Subtle inner sky gradient
    for y in range(5, 59):
        t = (y - 5) / 53.0
        col = C_DEEP_NAVY if t < 0.45 else (C_DARK_NAVY if t < 0.78 else C_SUNSET_1)
        hline(icon_native, 5, 58, y, col)
    # Ornate Muted Gold pixel border + corner rivets
    hline(icon_native, 5, 58, 3, C_GOLD_LIGHT)
    hline(icon_native, 5, 58, 60, C_GOLD_DARK)
    vline(icon_native, 3, 5, 58, C_GOLD)
    vline(icon_native, 60, 5, 58, C_GOLD_DARK)
    for (rx, ry) in [(6, 6), (56, 6), (6, 56), (56, 56)]:
        rect(icon_native, rx, ry, rx + 1, ry + 1, C_GOLD_LIGHT)
    # Center clock & open journal emblem
    draw_emblem(icon_native, 9, 6, size=46)

    icon_512 = scale_nearest(icon_native, 8)
    icon_512.save(os.path.join(DIRS["logos"], "game_icon.png"))

    # D. WINDOWS ICO (multi-resolution crisp nearest-neighbor)
    ico_sizes = [16, 24, 32, 48, 64, 128, 256]
    ico_imgs = [icon_512.resize((s, s), Image.Resampling.NEAREST) for s in ico_sizes]
    ico_imgs[-1].save(
        os.path.join(DIRS["logos"], "windows_icon.ico"),
        format="ICO",
        sizes=[(s, s) for s in ico_sizes],
        append_images=ico_imgs[:-1],
    )

    # E. ANDROID LAUNCHER ICONS + ADAPTIVE FOREGROUND/BACKGROUND
    for s in [48, 72, 96, 144, 192, 512]:
        icon_512.resize((s, s), Image.Resampling.NEAREST).save(
            os.path.join(DIRS["android"], f"ic_launcher_{s}.png")
        )
    # Adaptive Background (432x432) — deep dusk navy gradient with gold corner stars
    bg_nat = Image.new("RGBA", (54, 54), C_DEEP_NAVY)
    for y in range(54):
        t = y / 53.0
        col = C_DEEP_NAVY if t < 0.4 else (C_DARK_NAVY if t < 0.72 else C_SUNSET_1)
        hline(bg_nat, 0, 53, y, col)
    draw_star(bg_nat, 10, 10, C_GOLD, arm=1)
    draw_star(bg_nat, 44, 12, C_GOLD_LIGHT, arm=1)
    bg_nat.resize((432, 432), Image.Resampling.NEAREST).save(
        os.path.join(DIRS["android"], "ic_launcher_background_432.png")
    )
    # Adaptive Foreground (432x432, centered safely in inner 66% safe zone)
    fg_nat = Image.new("RGBA", (54, 54), C_TRANS)
    draw_emblem(fg_nat, 9, 8, size=36)
    fg_nat.resize((432, 432), Image.Resampling.NEAREST).save(
        os.path.join(DIRS["android"], "ic_launcher_foreground_432.png")
    )


# ==========================================================
# 4. GENERATE 9-SLICE PIXEL ART UI COMPONENT LIBRARY
# ==========================================================
def make_9slice_panel(w: int, h: int, fill, border_outer, border_main, border_inner,
                      corner_gold=True, notch=1, scale=3) -> Image.Image:
    im = Image.new("RGBA", (w, h), C_TRANS)
    # Outer crisp silhouette with optional stepped pixel corners
    for y in range(h):
        for x in range(w):
            in_corner = (
                (x < notch and y < notch) or
                (x >= w - notch and y < notch) or
                (x < notch and y >= h - notch) or
                (x >= w - notch and y >= h - notch)
            )
            if in_corner:
                continue
            on_outer = (
                x == 0 or x == w - 1 or y == 0 or y == h - 1 or
                (notch > 0 and (
                    (x == notch and y == notch - 1) or (x == notch - 1 and y == notch) or
                    (x == w - 1 - notch and y == notch - 1) or (x == w - notch and y == notch) or
                    (x == notch and y == h - notch) or (x == notch - 1 and y == h - 1 - notch) or
                    (x == w - 1 - notch and y == h - notch) or (x == w - notch and y == h - 1 - notch)
                ))
            )
            if on_outer:
                px(im, x, y, border_outer)
            else:
                px(im, x, y, fill)

    # Main bevel frame (1px inset)
    hline(im, 1 + notch, w - 2 - notch, 1, border_main)
    hline(im, 1 + notch, w - 2 - notch, h - 2, border_inner)
    vline(im, 1, 1 + notch, h - 2 - notch, border_main)
    vline(im, w - 2, 1 + notch, h - 2 - notch, border_inner)

    # Inner subtle rim (2px inset)
    hline(im, 2 + notch, w - 3 - notch, 2, border_inner)
    hline(im, 2 + notch, w - 3 - notch, h - 3, border_outer)

    # Gold pixel filigree corner brackets
    if corner_gold:
        for (cx, cy, dx, dy) in [
            (2, 2, 1, 1),
            (w - 3, 2, -1, 1),
            (2, h - 3, 1, -1),
            (w - 3, h - 3, -1, -1),
        ]:
            px(im, cx, cy, C_GOLD_LIGHT)
            px(im, cx + dx, cy, C_GOLD)
            px(im, cx, cy + dy, C_GOLD)
            px(im, cx + dx * 2, cy, C_GOLD_DARK)
            px(im, cx, cy + dy * 2, C_GOLD_DARK)

    return scale_nearest(im, scale)


def generate_ui_library():
    # Panels (all 24x24 native -> 72x72 at 3x scale; patch margins = 18px)
    make_9slice_panel(24, 24, (16, 24, 39, 242), C_OUTLINE, C_SOFT_BLUE, C_BLUE_DARK, corner_gold=True).save(
        os.path.join(DIRS["panels"], "panel_window.png")
    )
    make_9slice_panel(24, 24, (23, 34, 56, 236), C_OUTLINE, C_BLUE_DARK, (34, 48, 74, 255), corner_gold=False).save(
        os.path.join(DIRS["panels"], "panel_card.png")
    )
    make_9slice_panel(28, 28, (16, 24, 39, 235), C_OUTLINE, C_GOLD, C_GOLD_DARK, corner_gold=True).save(
        os.path.join(DIRS["panels"], "panel_dialogue.png")
    )
    make_9slice_panel(20, 16, (23, 34, 56, 248), C_OUTLINE, C_GOLD_LIGHT, C_GOLD_DARK, corner_gold=True).save(
        os.path.join(DIRS["panels"], "panel_nameplate.png")
    )
    make_9slice_panel(24, 20, (16, 24, 39, 246), C_OUTLINE, C_GOLD_LIGHT, C_GOLD, corner_gold=True).save(
        os.path.join(DIRS["panels"], "panel_toast.png")
    )

    # Ornamental pixel horizontal divider (96x7 native -> 288x21 at 3x)
    div = Image.new("RGBA", (96, 7), C_TRANS)
    hline(div, 2, 42, 3, C_BLUE_DARK)
    hline(div, 53, 93, 3, C_BLUE_DARK)
    for x in range(6, 40, 4):
        px(div, x, 3, C_GOLD)
    for x in range(56, 90, 4):
        px(div, x, 3, C_GOLD)
    # Center pixel diamond star
    px(div, 48, 1, C_GOLD)
    hline(div, 47, 49, 2, C_GOLD_LIGHT)
    hline(div, 46, 50, 3, C_CREAM)
    hline(div, 47, 49, 4, C_GOLD)
    px(div, 48, 5, C_GOLD_DARK)
    scale_nearest(div, 3).save(os.path.join(DIRS["panels"], "panel_divider.png"))

    # Buttons (24x18 native -> 72x54 at 3x; patch margins = 15px)
    make_9slice_panel(24, 18, C_NAVY_MID, C_OUTLINE, C_SOFT_BLUE, C_BLUE_DARK, corner_gold=False).save(
        os.path.join(DIRS["buttons"], "btn_normal.png")
    )
    make_9slice_panel(24, 18, C_NAVY_HOVER, C_OUTLINE, C_GOLD_LIGHT, C_GOLD_DARK, corner_gold=True).save(
        os.path.join(DIRS["buttons"], "btn_hover.png")
    )
    make_9slice_panel(24, 18, C_DEEP_NAVY, C_OUTLINE, C_CREAM, C_GOLD, corner_gold=True).save(
        os.path.join(DIRS["buttons"], "btn_pressed.png")
    )
    make_9slice_panel(24, 18, C_NAVY_DIS, C_OUTLINE, (46, 58, 82, 255), (28, 38, 56, 255), corner_gold=False).save(
        os.path.join(DIRS["buttons"], "btn_disabled.png")
    )
    # Choice buttons with rose-gold highlight flavor
    make_9slice_panel(24, 18, (26, 38, 62, 245), C_OUTLINE, C_ROSE, C_ROSE_DARK, corner_gold=True).save(
        os.path.join(DIRS["buttons"], "btn_choice_hover.png")
    )

    # LineEdit inputs
    make_9slice_panel(20, 16, C_DEEP_NAVY, C_OUTLINE, C_BLUE_DARK, C_OUTLINE, corner_gold=False).save(
        os.path.join(DIRS["pixel"], "input_normal.png")
    )
    make_9slice_panel(20, 16, C_DARK_NAVY, C_OUTLINE, C_GOLD_LIGHT, C_GOLD_DARK, corner_gold=True).save(
        os.path.join(DIRS["pixel"], "input_focus.png")
    )

    # Sliders (track, fill, grabber, grabber_hover)
    track = Image.new("RGBA", (18, 6), C_TRANS)
    rect(track, 1, 0, 16, 5, C_OUTLINE)
    rect(track, 0, 1, 17, 4, C_OUTLINE)
    rect(track, 1, 1, 16, 4, C_DEEP_NAVY)
    hline(track, 2, 15, 2, C_DARK_NAVY)
    scale_nearest(track, 3).save(os.path.join(DIRS["pixel"], "slider_track.png"))

    sfill = Image.new("RGBA", (18, 6), C_TRANS)
    rect(sfill, 1, 1, 16, 4, C_GOLD)
    hline(sfill, 1, 16, 1, C_GOLD_LIGHT)
    hline(sfill, 1, 16, 4, C_GOLD_DARK)
    scale_nearest(sfill, 3).save(os.path.join(DIRS["pixel"], "slider_fill.png"))

    for fname, body, rim in [
        ("slider_grabber.png", C_CREAM, C_GOLD),
        ("slider_grabber_hover.png", C_GOLD_LIGHT, C_ROSE_LIGHT),
    ]:
        g = Image.new("RGBA", (10, 12), C_TRANS)
        rect(g, 2, 0, 7, 11, C_OUTLINE)
        rect(g, 0, 2, 9, 9, C_OUTLINE)
        rect(g, 1, 1, 8, 10, C_OUTLINE)
        rect(g, 2, 1, 7, 10, rim)
        rect(g, 1, 2, 8, 9, rim)
        rect(g, 2, 2, 7, 9, body)
        hline(g, 3, 6, 3, C_CREAM)
        hline(g, 3, 6, 8, C_GOLD_DARK)
        scale_nearest(g, 3).save(os.path.join(DIRS["pixel"], fname))

    # Toggles (20x10 native -> 60x30 at 3x)
    for fname, on in [("toggle_off.png", False), ("toggle_on.png", True)]:
        tg = Image.new("RGBA", (20, 10), C_TRANS)
        rect(tg, 2, 0, 17, 9, C_OUTLINE)
        rect(tg, 0, 2, 19, 7, C_OUTLINE)
        rect(tg, 1, 1, 18, 8, C_OUTLINE)
        bg = C_GOLD_DARK if on else C_DEEP_NAVY
        rim = C_GOLD if on else C_BLUE_DARK
        rect(tg, 2, 1, 17, 8, rim)
        rect(tg, 1, 2, 18, 7, rim)
        rect(tg, 2, 2, 17, 7, bg)
        # Pixel switch knob
        kx = 11 if on else 3
        rect(tg, kx, 2, kx + 5, 7, C_OUTLINE)
        rect(tg, kx + 1, 2, kx + 4, 7, C_CREAM if on else C_SOFT_BLUE)
        hline(tg, kx + 1, kx + 4, 3, C_GOLD_LIGHT if on else C_CREAM)
        scale_nearest(tg, 3).save(os.path.join(DIRS["pixel"], fname))

    # Scrollbars
    st = Image.new("RGBA", (8, 16), C_DEEP_NAVY)
    vline(st, 0, 0, 15, C_OUTLINE)
    vline(st, 7, 0, 15, C_OUTLINE)
    scale_nearest(st, 3).save(os.path.join(DIRS["pixel"], "scroll_track.png"))

    for fname, c1, c2 in [
        ("scroll_grabber.png", C_SOFT_BLUE, C_BLUE_DARK),
        ("scroll_grabber_hover.png", C_GOLD_LIGHT, C_GOLD_DARK),
    ]:
        sg = Image.new("RGBA", (8, 16), C_TRANS)
        rect(sg, 1, 1, 6, 14, C_OUTLINE)
        rect(sg, 2, 2, 5, 13, c1)
        vline(sg, 5, 2, 13, c2)
        scale_nearest(sg, 3).save(os.path.join(DIRS["pixel"], fname))

    # Progress Bar
    make_9slice_panel(18, 10, C_DEEP_NAVY, C_OUTLINE, C_BLUE_DARK, C_OUTLINE, corner_gold=False).save(
        os.path.join(DIRS["pixel"], "progress_bg.png")
    )
    pf = Image.new("RGBA", (14, 8), C_GOLD)
    hline(pf, 0, 13, 0, C_GOLD_LIGHT)
    hline(pf, 0, 13, 1, C_GOLD_LIGHT)
    hline(pf, 0, 13, 6, C_GOLD_DARK)
    hline(pf, 0, 13, 7, C_GOLD_DARK)
    scale_nearest(pf, 3).save(os.path.join(DIRS["pixel"], "progress_fill.png"))

    # Icons (12x12 native -> 36x36 at 3x)
    # Continue arrow
    arr = Image.new("RGBA", (12, 10), C_TRANS)
    for row_i, span in enumerate([(1, 10), (2, 9), (3, 8), (4, 7), (5, 6)]):
        hline(arr, span[0], span[1], row_i + 2, C_OUTLINE)
    for row_i, span in enumerate([(2, 9), (3, 8), (4, 7), (5, 6)]):
        c = C_GOLD_LIGHT if row_i == 0 else (C_GOLD if row_i < 3 else C_GOLD_DARK)
        hline(arr, span[0], span[1], row_i + 2, c)
    scale_nearest(arr, 3).save(os.path.join(DIRS["icons"], "icon_continue_arrow.png"))

    # Selection chevron
    chev = Image.new("RGBA", (10, 12), C_TRANS)
    for col_i, span in enumerate([(1, 10), (2, 9), (3, 8), (4, 7), (5, 6)]):
        vline(chev, col_i + 2, span[0], span[1], C_OUTLINE)
    for col_i, span in enumerate([(2, 9), (3, 8), (4, 7), (5, 6)]):
        c = C_GOLD_LIGHT if col_i == 0 else C_GOLD
        vline(chev, col_i + 2, span[0], span[1], c)
    scale_nearest(chev, 3).save(os.path.join(DIRS["icons"], "icon_selector.png"))

    # Pixel Padlock icon
    lk = Image.new("RGBA", (14, 16), C_TRANS)
    # Shackle
    hline(lk, 4, 9, 1, C_SOFT_BLUE)
    vline(lk, 3, 2, 6, C_SOFT_BLUE)
    vline(lk, 10, 2, 6, C_SOFT_BLUE)
    # Body
    rect(lk, 2, 6, 11, 14, C_OUTLINE)
    rect(lk, 3, 7, 10, 13, C_GOLD)
    hline(lk, 3, 10, 7, C_GOLD_LIGHT)
    hline(lk, 3, 10, 13, C_GOLD_DARK)
    # Keyhole
    rect(lk, 6, 9, 7, 10, C_OUTLINE)
    px(lk, 6, 11, C_OUTLINE)
    scale_nearest(lk, 3).save(os.path.join(DIRS["icons"], "icon_lock.png"))

    # Pixel Star icon
    st_im = Image.new("RGBA", (11, 11), C_TRANS)
    draw_star(st_im, 5, 5, C_GOLD_LIGHT, arm=4)
    scale_nearest(st_im, 3).save(os.path.join(DIRS["icons"], "icon_star.png"))

    # Pixel Rose Petal icon
    pt_im = Image.new("RGBA", (10, 10), C_TRANS)
    draw_petal(pt_im, 3, 3)
    scale_nearest(pt_im, 3).save(os.path.join(DIRS["icons"], "icon_petal.png"))


if __name__ == "__main__":
    generate_logos_and_icons()
    generate_ui_library()
    print("PHASE_16_ASSETS_GENERATED_OK")
