import csv
import random
from datetime import datetime, timedelta

random.seed(42)

# Müşteri ID listesi
musteri_ids = [f"M{str(i).zfill(3)}" for i in range(1, 61)]

# Ürün bilgileri (ID, Fiyat, Kategori)
urunler = {
    1: (64999, "Elektronik"), 2: (49999, "Elektronik"), 3: (54999, "Elektronik"),
    4: (42999, "Elektronik"), 5: (12999, "Elektronik"), 6: (17999, "Elektronik"),
    7: (89999, "Elektronik"), 8: (4299, "Giyim"), 9: (5199, "Giyim"),
    10: (2499, "Giyim"), 11: (3299, "Giyim"), 12: (1899, "Giyim"),
    13: (8999, "Giyim"), 14: (24999, "Ev & Yaşam"), 15: (8499, "Ev & Yaşam"),
    16: (19999, "Ev & Yaşam"), 17: (4999, "Ev & Yaşam"), 18: (29999, "Ev & Yaşam"),
    19: (34999, "Ev & Yaşam"), 20: (6999, "Kişisel Bakım"), 21: (14999, "Kişisel Bakım"),
    22: (1299, "Kişisel Bakım"), 23: (3499, "Kişisel Bakım"), 24: (899, "Kişisel Bakım"),
    25: (549, "Kişisel Bakım"), 26: (22999, "Oyun & Hobi"), 27: (19999, "Oyun & Hobi"),
    28: (12999, "Oyun & Hobi"), 29: (3499, "Oyun & Hobi"), 30: (449, "Oyun & Hobi"),
    31: (89999, "Oyun & Hobi"), 32: (1299, "Kitap & Kırtasiye"), 33: (189, "Kitap & Kırtasiye"),
    34: (449, "Kitap & Kırtasiye"), 35: (699, "Kitap & Kırtasiye"), 36: (349, "Kitap & Kırtasiye"),
    37: (1299, "Spor & Outdoor"), 38: (1799, "Spor & Outdoor"), 39: (14999, "Spor & Outdoor"),
    40: (599, "Spor & Outdoor"), 41: (2499, "Spor & Outdoor"), 42: (5999, "Spor & Outdoor"),
    43: (649, "Anne & Bebek"), 44: (12999, "Anne & Bebek"), 45: (549, "Anne & Bebek"),
    46: (1899, "Anne & Bebek"), 47: (899, "Anne & Bebek"), 48: (399, "Anne & Bebek"),
    49: (32999, "Elektronik"), 50: (4999, "Elektronik")
}

bolgeler = ["Marmara", "İç Anadolu", "Ege", "Akdeniz", "Karadeniz", "Güneydoğu Anadolu", "Doğu Anadolu"]
bolge_agirliklari = [0.30, 0.20, 0.15, 0.12, 0.10, 0.08, 0.05]

sehirler_bolge = {
    "Marmara": ["İstanbul", "Bursa", "Kocaeli", "Tekirdağ"],
    "İç Anadolu": ["Ankara", "Konya", "Eskişehir", "Kayseri"],
    "Ege": ["İzmir", "Denizli", "Aydın", "Muğla"],
    "Akdeniz": ["Antalya", "Adana", "Mersin", "Hatay"],
    "Karadeniz": ["Trabzon", "Samsun", "Rize", "Ordu"],
    "Güneydoğu Anadolu": ["Gaziantep", "Diyarbakır", "Şanlıurfa", "Mardin"],
    "Doğu Anadolu": ["Erzurum", "Van", "Malatya", "Elazığ"]
}

odeme_yontemleri = ["Kredi Kartı", "Banka Kartı", "Havale/EFT", "Kapıda Ödeme", "Dijital Cüzdan"]
odeme_agirliklari = [0.40, 0.25, 0.15, 0.10, 0.10]

kargo_sirketleri = ["Yurtiçi Kargo", "Aras Kargo", "MNG Kargo", "PTT Kargo", "Sürat Kargo"]

durumlar = ["Tamamlandı", "Tamamlandı", "Tamamlandı", "Tamamlandı", "Tamamlandı",
            "Tamamlandı", "Tamamlandı", "Tamamlandı", "İade Edildi", "İptal"]

# Kampanya dönemleri
kampanya_donemleri = [
    ("K001", datetime(2024,1,1), datetime(2024,1,15), 0.15),
    ("K002", datetime(2024,2,10), datetime(2024,2,14), 0.10),
    ("K003", datetime(2024,3,5), datetime(2024,3,8), 0.20),
    ("K004", datetime(2024,3,20), datetime(2024,4,10), 0.12),
    ("K005", datetime(2024,5,5), datetime(2024,5,12), 0.15),
    ("K006", datetime(2024,6,15), datetime(2024,7,15), 0.25),
    ("K007", datetime(2024,8,25), datetime(2024,9,15), 0.18),
    ("K008", datetime(2024,10,25), datetime(2024,10,31), 0.20),
    ("K009", datetime(2024,11,11), datetime(2024,11,11), 0.30),
    ("K010", datetime(2024,11,25), datetime(2024,12,1), 0.35),
    ("K011", datetime(2024,12,15), datetime(2024,12,31), 0.25),
    ("K012", datetime(2025,1,1), datetime(2025,1,10), 0.15),
    ("K013", datetime(2025,2,10), datetime(2025,2,14), 0.12),
    ("K014", datetime(2025,3,20), datetime(2025,4,15), 0.15),
    ("K015", datetime(2025,3,28), datetime(2025,4,5), 0.20),
    ("K016", datetime(2025,6,15), datetime(2025,7,20), 0.28),
    ("K017", datetime(2025,6,15), datetime(2025,6,20), 0.15),
    ("K018", datetime(2025,9,1), datetime(2025,9,10), 0.20),
    ("K019", datetime(2025,11,24), datetime(2025,11,30), 0.40),
    ("K020", datetime(2025,12,15), datetime(2025,12,31), 0.30),
]

# Ay bazlı mevsimsellik çarpanları
mevsimsellik = {1: 0.85, 2: 0.80, 3: 0.90, 4: 0.95, 5: 1.0, 6: 1.10,
                7: 0.95, 8: 0.90, 9: 1.05, 10: 1.0, 11: 1.30, 12: 1.20}

start_date = datetime(2024, 1, 1)
end_date = datetime(2025, 12, 31)
total_days = (end_date - start_date).days

rows = []
siparis_id = 1

for _ in range(5200):
    # Tarih seçimi (mevsimselliğe göre ağırlıklı)
    while True:
        day_offset = random.randint(0, total_days)
        tarih = start_date + timedelta(days=day_offset)
        ay = tarih.month
        if random.random() < mevsimsellik[ay] / 1.30:
            break

    # Bölge seçimi
    bolge = random.choices(bolgeler, weights=bolge_agirliklari, k=1)[0]
    sehir = random.choice(sehirler_bolge[bolge])

    # Müşteri seçimi
    musteri = random.choice(musteri_ids)

    # Ürün seçimi (1-3 ürün per sipariş)
    urun_sayisi = random.choices([1, 2, 3], weights=[0.60, 0.30, 0.10], k=1)[0]
    secilen_urunler = random.sample(list(urunler.keys()), urun_sayisi)

    for urun_id in secilen_urunler:
        birim_fiyat = urunler[urun_id][0]
        kategori = urunler[urun_id][1]
        miktar = random.choices([1, 2, 3, 4, 5], weights=[0.55, 0.25, 0.12, 0.05, 0.03], k=1)[0]

        # Kampanya kontrolü
        kampanya_id = ""
        indirim_orani = 0
        for k_id, k_bas, k_bit, k_oran in kampanya_donemleri:
            if k_bas <= tarih <= k_bit:
                kampanya_id = k_id
                indirim_orani = k_oran
                break

        indirim_tutari = round(birim_fiyat * miktar * indirim_orani, 2)
        toplam_tutar = round(birim_fiyat * miktar - indirim_tutari, 2)

        odeme = random.choices(odeme_yontemleri, weights=odeme_agirliklari, k=1)[0]
        kargo = random.choice(kargo_sirketleri)
        durum = random.choice(durumlar)

        rows.append([
            f"S{str(siparis_id).zfill(5)}",
            tarih.strftime("%Y-%m-%d"),
            musteri,
            urun_id,
            kategori,
            miktar,
            birim_fiyat,
            indirim_tutari,
            toplam_tutar,
            odeme,
            kargo,
            bolge,
            sehir,
            durum,
            kampanya_id if kampanya_id else "Yok",
            tarih.strftime("%Y"),
            tarih.strftime("%m"),
            f"Q{(tarih.month - 1) // 3 + 1}"
        ])

    siparis_id += 1

# Sort by date
rows.sort(key=lambda x: x[1])

output_path = "/Users/haticeerkanguney/Desktop/BI/Proje1-ETicaret-Satis-Analizi/data/satislar.csv"
with open(output_path, 'w', newline='', encoding='utf-8') as f:
    writer = csv.writer(f)
    writer.writerow([
        "SiparisID", "SiparisTarihi", "MusteriID", "UrunID", "KategoriAdi",
        "Miktar", "BirimFiyat", "IndirimTutari", "ToplamTutar",
        "OdemeYontemi", "KargoSirketi", "Bolge", "Sehir",
        "SiparisDurumu", "KampanyaID", "Yil", "Ay", "Ceyrek"
    ])
    writer.writerows(rows)

print(f"✅ {len(rows)} satış kaydı oluşturuldu: {output_path}")
