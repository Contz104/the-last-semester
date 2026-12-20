"""
Slices all 14 2x2 character expression sheets into 56 clean transparent PNG sprites
with zero magenta halo using the project's proven 2-pass chroma despill pipeline.
"""

import os
from collections import deque
from PIL import Image

SRC_DIR = r"C:\Users\dzulw\.gemini\antigravity\brain\8e7b5e54-0772-4fe5-acfb-fe6ab62c15a5\.user_uploaded"
DST_ROOT = r"d:\projectVN\project-vn\assets\characters"

# (filename, character_id, [TL, TR, BL, BR])
SHEETS = [
    ("media_1797524514259_5147de8e.jpg", "aisyah", ["happy", "smiling", "shy", "laughing"]),
    ("media_1797524517806_3a341c5d.jpg", "aisyah", ["worried", "sad", "crying", "serious"]),
    ("media_1797524521491_5e35bad5.jpg", "nadia", ["confident", "smiling", "annoyed", "angry"]),
    ("media_1797524524642_d22a0a66.jpg", "nadia", ["embarrassed", "surprised", "worried", "sad"]),
    ("media_1797524527858_5d332c75.jpg", "farah", ["happy", "laughing", "playful", "surprised"]),
    ("media_1797524531852_488f414f.jpg", "farah", ["smiling", "worried", "sad", "serious"]),
    ("media_1797524535847_758e94b6.jpg", "sofia", ["gentle_smile", "amused", "thoughtful", "surprised"]),
    ("media_1797524539468_3e5d44ec.jpg", "sofia", ["smiling", "serious", "worried", "sad"]),
    ("media_1797524542972_f08283cf.jpg", "aiman", ["smiling", "annoyed", "embarrassed", "sad"]),
    ("media_1797524546275_877dde3c.jpg", "aiman", ["confused", "surprised", "serious", "worried"]),
    ("media_1797524549842_34dcb41b.jpg", "daniel", ["happy", "surprised", "serious", "sad"]),
    ("media_1797524553765_3cfde014.jpg", "mira", ["smiling", "worried", "serious", "sad"]),
    ("media_1797524557520_1c01824b.jpg", "hakim", ["happy", "smiling", "serious", "surprised"]),
    ("media_1797524560943_7a09cfae.jpg", "dr_nadia_rahman", ["smiling", "serious", "sad", "worried"]),
]


def is_strong_magenta(r: int, g: int, b: int) -> bool:
    return r > 150 and b > 150 and g < 130 and (min(r, b) - g) > 55


def find_split_axes(img: Image.Image):
    """Finds cleanest all-magenta split column/row near center so zero character pixels are clipped."""
    w, h = img.size
    px = img.load()

    best_x = w // 2
    best_x_score = -1
    for x in range(int(w * 0.44), int(w * 0.56)):
        score = sum(1 for y in range(0, h, 4) if is_strong_magenta(*px[x, y][:3]))
        if score > best_x_score:
            best_x_score = score
            best_x = x

    best_y = h // 2
    best_y_score = -1
    for y in range(int(h * 0.44), int(h * 0.56)):
        score = sum(1 for x in range(0, w, 4) if is_strong_magenta(*px[x, y][:3]))
        if score > best_y_score:
            best_y_score = score
            best_y = y

    return best_x, best_y


def key_magenta_image(img: Image.Image) -> Image.Image:
    img = img.convert("RGBA")
    w, h = img.size
    px = img.load()

    corners = [px[0, 0], px[w - 1, 0], px[0, h - 1], px[w - 1, h - 1]]
    bg_r = sum(c[0] for c in corners) / 4.0
    bg_g = sum(c[1] for c in corners) / 4.0
    bg_b = sum(c[2] for c in corners) / 4.0

    def is_bg_color(r, g, b, tol=95.0):
        dist = ((r - bg_r) ** 2 + (g - bg_g) ** 2 + (b - bg_b) ** 2) ** 0.5
        if dist < tol:
            return True
        return is_strong_magenta(r, g, b)

    visited = [[False] * w for _ in range(h)]
    q = deque()
    for x in range(w):
        q.append((x, 0))
        q.append((x, h - 1))
    for y in range(h):
        q.append((0, y))
        q.append((w - 1, y))

    bg_mask = [[False] * w for _ in range(h)]
    while q:
        x, y = q.popleft()
        if visited[y][x]:
            continue
        visited[y][x] = True
        r, g, b, a = px[x, y]
        if is_bg_color(r, g, b):
            bg_mask[y][x] = True
            if x > 0 and not visited[y][x - 1]: q.append((x - 1, y))
            if x + 1 < w and not visited[y][x + 1]: q.append((x + 1, y))
            if y > 0 and not visited[y - 1][x]: q.append((x, y - 1))
            if y + 1 < h and not visited[y + 1][x]: q.append((x, y + 1))

    # Catch enclosed interior magenta pockets (between arms, stethoscope, hair strands)
    for y in range(h):
        for x in range(w):
            if not bg_mask[y][x]:
                r, g, b, a = px[x, y]
                if is_strong_magenta(r, g, b):
                    bg_mask[y][x] = True

    for y in range(h):
        for x in range(w):
            if bg_mask[y][x]:
                px[x, y] = (0, 0, 0, 0)

    # 2-pass edge despill to remove any pink JPEG fringe
    for _ in range(2):
        to_clear = []
        for y in range(h):
            for x in range(w):
                r, g, b, a = px[x, y]
                if a == 0:
                    continue
                adj_trans = False
                for dx, dy in ((-1, 0), (1, 0), (0, -1), (0, 1), (-1, -1), (1, -1), (-1, 1), (1, 1)):
                    nx, ny = x + dx, y + dy
                    if 0 <= nx < w and 0 <= ny < h and px[nx, ny][3] == 0:
                        adj_trans = True
                        break
                if adj_trans:
                    magenta_score = min(r, b) - g
                    if magenta_score > 35:
                        to_clear.append((x, y))
                    elif magenta_score > 14:
                        nr = max(0, r - int(magenta_score * 0.85))
                        nb = max(0, b - int(magenta_score * 0.85))
                        na = max(0, min(a, 255 - int(magenta_score * 3.2)))
                        px[x, y] = (nr, g, nb, na)
        for x, y in to_clear:
            px[x, y] = (0, 0, 0, 0)

    bbox = img.getbbox()
    if bbox:
        left, top, right, bottom = bbox
        pad = 10
        img = img.crop((max(0, left - pad), max(0, top - pad), min(w, right + pad), bottom))

    if img.height > 1080:
        ratio = 1080.0 / img.height
        img = img.resize((int(img.width * ratio), 1080), Image.Resampling.LANCZOS)

    return img


def main():
    total = 0
    for fname, char_id, exprs in SHEETS:
        src = os.path.join(SRC_DIR, fname)
        sheet = Image.open(src).convert("RGB")
        w, h = sheet.size
        mx, my = find_split_axes(sheet)
        quads = [
            sheet.crop((0, 0, mx, my)),
            sheet.crop((mx, 0, w, my)),
            sheet.crop((0, my, mx, h)),
            sheet.crop((mx, my, w, h)),
        ]
        out_dir = os.path.join(DST_ROOT, char_id)
        os.makedirs(out_dir, exist_ok=True)
        for q_img, expr in zip(quads, exprs):
            clean = key_magenta_image(q_img)
            dst = os.path.join(out_dir, f"{expr}.png")
            clean.save(dst, "PNG", optimize=True)
            total += 1
        print(f"OK {char_id:<16} -> {', '.join(exprs)} (split={mx},{my})")
    print(f"TOTAL_EXPRESSIONS_CREATED={total}")


if __name__ == "__main__":
    main()
