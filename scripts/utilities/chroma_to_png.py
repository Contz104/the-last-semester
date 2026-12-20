import sys
from collections import deque
from PIL import Image

def remove_magenta_bg(src_path: str, dst_path: str) -> None:
    img = Image.open(src_path).convert("RGBA")
    w, h = img.size
    px = img.load()

    # Sample corner background color (handles slight JPEG shift around #FF00FF)
    corners = [px[0, 0], px[w - 1, 0], px[0, h - 1], px[w - 1, h - 1]]
    bg_r = sum(c[0] for c in corners) / 4.0
    bg_g = sum(c[1] for c in corners) / 4.0
    bg_b = sum(c[2] for c in corners) / 4.0

    def is_strong_magenta(r, g, b):
        return r > 150 and b > 150 and g < 130 and (min(r, b) - g) > 55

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

    # Catch ALL enclosed interior magenta pockets (e.g. between arm and waist / hair gaps)
    for y in range(h):
        for x in range(w):
            if not bg_mask[y][x]:
                r, g, b, a = px[x, y]
                if is_strong_magenta(r, g, b):
                    bg_mask[y][x] = True

    # Apply transparency first
    for y in range(h):
        for x in range(w):
            if bg_mask[y][x]:
                px[x, y] = (0, 0, 0, 0)

    # 2-pass edge despill: remove any leftover pink JPEG compression halo within 2px of transparency
    for _pass in range(2):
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
                        # Neutralize pink spill into dark outline/natural tone + soften edge alpha
                        nr = max(0, r - int(magenta_score * 0.85))
                        nb = max(0, b - int(magenta_score * 0.85))
                        na = max(0, min(a, 255 - int(magenta_score * 3.2)))
                        px[x, y] = (nr, g, nb, na)
        for x, y in to_clear:
            px[x, y] = (0, 0, 0, 0)

    # Crop horizontally/top with tiny breathing room while keeping bottom anchored
    bbox = img.getbbox()
    if bbox:
        left, top, right, bottom = bbox
        pad = 12
        img = img.crop((max(0, left - pad), max(0, top - pad), min(w, right + pad), h))

    # Resize cleanly to max height 1080px for crisp 1080p PC + low-RAM Android
    if img.height > 1080:
        ratio = 1080.0 / img.height
        img = img.resize((int(img.width * ratio), 1080), Image.Resampling.LANCZOS)

    img.save(dst_path, "PNG", optimize=True)
    print(f"CONVERTED {dst_path} ({img.width}x{img.height})")

if __name__ == "__main__":
    remove_magenta_bg(sys.argv[1], sys.argv[2])
