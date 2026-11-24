import os
import json
import io
import urllib.request
from concurrent.futures import ThreadPoolExecutor
from PIL import Image, ImageDraw

OUTPUT_DIR = os.path.join(os.path.dirname(__file__), "..", "public", "spots")
os.makedirs(OUTPUT_DIR, exist_ok=True)

with open(os.path.join(os.path.dirname(__file__), "..", "data", "db_spots.json"), "r", encoding="utf-8") as f:
    spots = json.load(f)

def create_fallback(spot_id, name, path):
    img = Image.new("RGB", (800, 500), color=(20, 61, 43))
    draw = ImageDraw.Draw(img)
    draw.rectangle([20, 20, 780, 480], outline=(228, 231, 226), width=2)
    img.save(path, "WEBP", quality=80)

def process_spot(spot):
    spot_id = spot["id"]
    url = spot.get("imageUrl", "")
    name = spot.get("name", "Study Spot")
    out_path = os.path.join(OUTPUT_DIR, f"spot_{spot_id}.webp")

    if os.path.exists(out_path) and os.path.getsize(out_path) > 1000:
        return spot_id, True

    if not url or not url.startswith("http"):
        create_fallback(spot_id, name, out_path)
        return spot_id, True

    try:
        req = urllib.request.Request(
            url,
            headers={"User-Agent": "Mozilla/5.0 (Windows NT 10.0; Win64; x64) StudySpot/1.0"}
        )
        with urllib.request.urlopen(req, timeout=8) as response:
            data = response.read()
            with Image.open(io.BytesIO(data)) as img:
                img = img.convert("RGB")
                img.thumbnail((800, 600), Image.Resampling.LANCZOS)
                img.save(out_path, "WEBP", quality=82, method=6)
                return spot_id, True
    except Exception as e:
        create_fallback(spot_id, name, out_path)
        return spot_id, False

print(f"Processing {len(spots)} spots images to WebP...")
with ThreadPoolExecutor(max_workers=8) as executor:
    results = list(executor.map(process_spot, spots))

success_count = sum(1 for _, s in results if s)
print(f"Completed! {success_count}/{len(spots)} images optimized and saved to {OUTPUT_DIR}")
