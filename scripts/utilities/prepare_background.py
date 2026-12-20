import sys
from PIL import Image

def prepare_background(src_path: str, dst_path: str, target_w: int = 1920, target_h: int = 1080) -> None:
    img = Image.open(src_path).convert("RGB")
    w, h = img.size
    target_ratio = target_w / target_h
    src_ratio = w / h

    # Center-crop to exact 16:9 without stretching
    if src_ratio > target_ratio:
        new_w = int(round(h * target_ratio))
        left = (w - new_w) // 2
        img = img.crop((left, 0, left + new_w, h))
    elif src_ratio < target_ratio:
        new_h = int(round(w / target_ratio))
        top = (h - new_h) // 2
        img = img.crop((0, top, w, top + new_h))

    img = img.resize((target_w, target_h), Image.Resampling.LANCZOS)
    if dst_path.lower().endswith(".png"):
        img.save(dst_path, "PNG", optimize=True)
    else:
        img.save(dst_path, "JPEG", quality=92, optimize=True)
    print(f"PREPARED_BG {dst_path} ({img.width}x{img.height})")

if __name__ == "__main__":
    prepare_background(sys.argv[1], sys.argv[2])
