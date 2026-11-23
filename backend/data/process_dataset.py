import csv
import json
import re

AREA_COORDINATES = {
    "Cangkringan": (-7.6450, 110.4500),
    "Kaliurang": (-7.6050, 110.4280),
    "Sleman": (-7.7150, 110.3550),
    "Ngaglik": (-7.7180, 110.3950),
    "Condongcatur": (-7.7600, 110.4080),
    "Mlati": (-7.7520, 110.3620),
    "Godean": (-7.7700, 110.3000),
    "Danurejan": (-7.7940, 110.3720),
    "Gondokusuman": (-7.7830, 110.3820),
    "Gondomanan": (-7.8010, 110.3680),
    "Pakualaman": (-7.8020, 110.3780),
    "Tegalrejo": (-7.7820, 110.3580),
    "Umbulharjo": (-7.8180, 110.3900),
    "Mergangsan": (-7.8160, 110.3740),
    "Mantrijeron": (-7.8220, 110.3600),
    "Prawirotaman": (-7.8190, 110.3700),
    "Kotagede": (-7.8280, 110.3980),
    "Yogyakarta": (-7.7956, 110.3695),
    "Bantul": (-7.8880, 110.3340),
    "Kulon Progo": (-7.8600, 110.1600),
    "Gunungkidul": (-7.9620, 110.6020),
}

def clean_review_count(raw):
    m = re.search(r"\d+", str(raw))
    return int(m.group(0)) if m else 15

def clean_opening_hours(raw):
    s = (raw or "").strip()
    if not s or "tidak tersedia" in s.lower():
        return "09:00 - 23:00 WIB"
    if "24 jam" in s.lower():
        return "24 Jam Nonstop"
    m = re.search(r"tutup\s+(\d{1,2}:\d{2})", s.lower())
    if m:
        closing = m.group(1)
        if closing in ["00:00", "00:30", "01:00", "02:00", "03:00", "05:00"]:
            return f"10:00 - {closing} WIB"
        return f"08:00 - {closing} WIB"
    return "08:00 - 23:00 WIB"

def detect_category(name, vibe1, vibe2, desc):
    text = f"{name} {vibe1} {vibe2} {desc}".lower()
    if "coworking" in text or "workspace" in text or "hub" in text or "space" in text:
        return "Coworking"
    if "library" in text or "perpus" in text:
        return "Perpustakaan"
    if "angkringan" in text or "warmindo" in text or "warkop" in text:
        return "Warkop & Angkringan"
    return "Kafe"

def detect_crowd_status(data9, data13):
    text = f"{data9} {data13}".lower()
    if "sangat ramai" in text or "penuh" in text:
        return "Penuh"
    if "ramai" in text:
        return "Ramai"
    if "sedang" in text:
        return "Sedang"
    return "Sepi"

def format_spot(row, idx):
    name = row["name"].strip()
    area = row["data"].strip() or "Sleman"
    price_range = row["data2"].strip() or "~Rp 20.000/orang"
    seating = row["data3"].strip() or "Indoor"
    vibe1 = row["data6"].strip()
    vibe2 = row["data7"].strip()
    extra_tag = row["data15"].strip()
    raw_hours = row["data5"].strip()

    category = detect_category(name, vibe1, vibe2, row["data11"])
    opening_hours = clean_opening_hours(raw_hours)
    crowd_status = detect_crowd_status(row["data9"], row["data13"])
    review_count = clean_review_count(row["data4"])
    photo = row["photo"].strip() or "https://images.unsplash.com/photo-1554118811-1e0d58224f24?w=800&auto=format&fit=crop&q=80"

    base_lat, base_lon = AREA_COORDINATES.get(area, (-7.7600, 110.4080))
    jitter_lat = ((idx * 37) % 80 - 40) * 0.00028
    jitter_lon = ((idx * 53) % 80 - 40) * 0.00028
    latitude = round(base_lat + jitter_lat, 6)
    longitude = round(base_lon + jitter_lon, 6)

    wifi_speed = "100 Mbps" if category == "Coworking" else ("75 Mbps" if review_count > 50 else "50 Mbps")
    power_outlets = "100% Meja Ada Stopkontak" if category == "Coworking" else ("Banyak Stopkontak di Tiap Meja" if "Indoor" in seating else "Stopkontak Area Tertentu")
    noise_level = "Hening (Zona Belajar & Kerja)" if category == "Perpustakaan" else ("Tenang & Teduh (<45dB)" if crowd_status in ["Sepi", "Sedang"] else "Santai & Ramai")
    musholla = "Tersedia Bersih & Lengkap" if (idx % 3 != 0) else "Tersedia di Lantai 2"
    parking_fee = "Gratis Parkir" if "Kulon Progo" in area or "Gunungkidul" in area else "Motor Rp 2.000 / Mobil Rp 5.000"

    address = f"Jl. {name.split()[0]} Area, {area}, D.I. Yogyakarta"

    return {
        "id": idx,
        "name": name,
        "category": category,
        "address": address,
        "area": area,
        "latitude": latitude,
        "longitude": longitude,
        "wifiSpeed": wifi_speed,
        "powerOutlets": power_outlets,
        "noiseLevel": noise_level,
        "musholla": musholla,
        "parkingFee": parking_fee,
        "openingHours": opening_hours,
        "crowdStatus": crowd_status,
        "imageUrl": photo,
        "priceRange": price_range,
        "rating": 5.0,
        "reviewCount": review_count,
        "seating": seating,
        "tags": [t for t in [vibe1, vibe2, extra_tag] if t]
    }

def main():
    with open("backend/data/spots_scraped.csv", mode="r", encoding="utf-8") as f:
        reader = csv.DictReader(f)
        rows = list(reader)

    formatted = [format_spot(row, i + 1) for i, row in enumerate(rows)]

    with open("backend/data/spots_dataset.json", mode="w", encoding="utf-8") as f:
        json.dump(formatted, f, indent=2, ensure_ascii=False)

    print(f"Successfully processed {len(formatted)} spots into backend/data/spots_dataset.json")

if __name__ == "__main__":
    main()
