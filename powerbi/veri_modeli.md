# 🔗 Power BI - Veri Modeli Tasarımı

## Genel Bakış

Bu belge, Power BI'da oluşturulacak veri modelinin yapısını, tablo ilişkilerini ve en iyi uygulamaları açıklamaktadır.

---

## Veri Modeli Diyagramı

```
┌─────────────────┐     ┌──────────────────┐     ┌─────────────────┐
│    Urunler       │     │    Satislar       │     │   Musteriler    │
│ (Boyut Tablosu)  │     │  (Fact Tablosu)   │     │(Boyut Tablosu)  │
├─────────────────┤     ├──────────────────┤     ├─────────────────┤
│ *UrunID (PK)    │◄────│  UrunID (FK)     │     │ *MusteriID (PK) │
│  UrunAdi        │     │  MusteriID (FK)  │────►│  Ad             │
│  KategoriID     │     │  SiparisID       │     │  Soyad          │
│  KategoriAdi    │     │  SiparisTarihi   │     │  Sehir          │
│  BirimFiyat     │     │  Miktar          │     │  Bolge          │
│  Maliyet        │     │  BirimFiyat      │     │  MusteriSegmenti│
│  StokMiktari    │     │  IndirimTutari   │     │  Cinsiyet       │
│  TedarikciID    │     │  ToplamTutar     │     │  KayitTarihi    │
└─────────────────┘     │  OdemeYontemi    │     └─────────────────┘
                        │  KargoSirketi    │
┌─────────────────┐     │  Bolge           │     ┌─────────────────┐
│   Kampanyalar    │     │  Sehir           │     │  BolgeHedefler  │
│ (Boyut Tablosu)  │     │  SiparisDurumu   │     │(Boyut Tablosu)  │
├─────────────────┤     │  KampanyaID (FK) │     ├─────────────────┤
│ *KampanyaID(PK) │◄────│  Yil             │     │ *BolgeID (PK)   │
│  KampanyaAdi    │     │  Ay              │     │  BolgeAdi       │
│  BaslangicTarihi│     │  Ceyrek          │     │  HedefQ1_2024   │
│  BitisTarihi    │     └──────────────────┘     │  HedefQ2_2024   │
│  IndirimOrani   │                               │  ...            │
│  KampanyaTipi   │     ┌──────────────────┐     └─────────────────┘
│  HedefKategori  │     │   Tarih Tablosu   │
└─────────────────┘     │ (Boyut Tablosu)   │
                        ├──────────────────┤
                        │ *Date (PK)       │
                        │  Yil             │
                        │  Ceyrek          │
                        │  Ay              │
                        │  AyAdi           │
                        │  Hafta           │
                        │  HaftaGunu       │
                        │  HaftaGunuAdi    │
                        │  GunSayisi       │
                        └──────────────────┘
```

---

## Tablo İlişkileri

| Kaynak Tablo | Kaynak Sütun | Hedef Tablo | Hedef Sütun | İlişki Tipi | Kardinalite |
|-------------|-------------|-------------|-------------|-------------|-------------|
| Satislar | UrunID | Urunler | UrunID | Aktif | Çok-Bir (N:1) |
| Satislar | MusteriID | Musteriler | MusteriID | Aktif | Çok-Bir (N:1) |
| Satislar | KampanyaID | Kampanyalar | KampanyaID | Aktif | Çok-Bir (N:1) |
| Satislar | SiparisTarihi | Tarih | Date | Aktif | Çok-Bir (N:1) |
| Satislar | Bolge | BolgeHedefler | BolgeAdi | Aktif | Çok-Bir (N:1) |

---

## Tarih Tablosu Oluşturma (DAX)

```dax
Tarih = 
VAR _MinDate = MIN(Satislar[SiparisTarihi])
VAR _MaxDate = MAX(Satislar[SiparisTarihi])
RETURN
ADDCOLUMNS(
    CALENDAR(_MinDate, _MaxDate),
    "Yil", YEAR([Date]),
    "Ceyrek", "Q" & QUARTER([Date]),
    "CeyrekNumara", QUARTER([Date]),
    "Ay", MONTH([Date]),
    "AyAdi", FORMAT([Date], "MMMM"),
    "AyKisa", FORMAT([Date], "MMM"),
    "YilAy", FORMAT([Date], "YYYY-MM"),
    "Hafta", WEEKNUM([Date]),
    "HaftaGunu", WEEKDAY([Date], 2),
    "HaftaGunuAdi", FORMAT([Date], "DDDD"),
    "GunSayisi", DAY([Date]),
    "YilCeyrek", YEAR([Date]) & "-Q" & QUARTER([Date]),
    "HaftaSonu", IF(WEEKDAY([Date], 2) > 5, "Evet", "Hayır"),
    "AySonu", IF([Date] = EOMONTH([Date], 0), "Evet", "Hayır")
)
```

### Tarih Tablosunu İşaretleme
```
Power BI'da Tarih tablosunu seçin → Modelling → Mark as Date Table → Date sütununu seçin
```

---

## Yıldız Şema (Star Schema) Yapısı

Bu veri modeli **Yıldız Şema** mimarisini kullanmaktadır:

### Fact (Gerçek) Tablosu
- **Satislar**: Tüm satış işlemlerinin detaylarını içerir

### Dimension (Boyut) Tabloları
1. **Urunler**: Ürün bilgileri
2. **Musteriler**: Müşteri bilgileri
3. **Kampanyalar**: Kampanya bilgileri
4. **BolgeHedefler**: Bölge hedef bilgileri
5. **Tarih**: Tarih boyut tablosu (DAX ile oluşturulacak)

---

## Power BI'da İlişkileri Kurma Adımları

1. Power BI Desktop'ı açın
2. **Model** görünümüne geçin (sol menüden)
3. Tabloları sürükleyerek düzenleyin
4. İlişkileri oluşturun:
   - Sürükle-bırak yöntemi: Bir tablodaki sütunu diğer tablodaki sütuna sürükleyin
   - Veya **İlişkileri Yönet** → **Yeni** butonunu kullanın
5. Her ilişki için:
   - Kardinaliteyi doğrulayın (Çok-Bir)
   - Çapraz filtre yönünü ayarlayın (Tek yön önerilen)
   - İlişkiyi aktif olarak işaretleyin

---

## Veri Modeli En İyi Uygulamaları

### ✅ Yapılması Gerekenler
- Yıldız şema kullanın (fact tablosu merkezde)
- Her boyut tablosunda benzersiz PK olsun
- Tarih tablosu DAX ile oluşturun ve işaretleyin
- Gereksiz sütunları gizleyin
- Anlamlı sütun adları kullanın
- Sayısal değerleri doğru formatta tutun

### ❌ Kaçınılması Gerekenler
- Çift yönlü filtre ilişkilerinden kaçının
- Circular (döngüsel) ilişkilerden kaçının
- Çok sayıda hesaplanan sütundan kaçının (DAX ölçü tercih edin)
- Gereksiz detay sütunlarını fact tablosunda tutmayın

---

## Hesaplanan Sütunlar (Urunler Tablosu İçin)

```dax
-- Kâr Marjı Hesaplama
Kâr Marjı = Urunler[BirimFiyat] - Urunler[Maliyet]

-- Kâr Marjı Yüzdesi
Kâr Marjı % = 
DIVIDE(
    Urunler[BirimFiyat] - Urunler[Maliyet],
    Urunler[BirimFiyat],
    0
)

-- Fiyat Segmenti
Fiyat Segmenti = 
SWITCH(
    TRUE(),
    Urunler[BirimFiyat] >= 50000, "Premium",
    Urunler[BirimFiyat] >= 10000, "Orta-Üst",
    Urunler[BirimFiyat] >= 3000, "Orta",
    "Ekonomik"
)
```

---

## Hesaplanan Sütunlar (Musteriler Tablosu İçin)

```dax
-- Yaş Hesaplama
Yaş = 
DATEDIFF(Musteriler[DogumTarihi], TODAY(), YEAR)

-- Yaş Grubu
Yaş Grubu = 
SWITCH(
    TRUE(),
    Musteriler[Yaş] < 25, "18-24",
    Musteriler[Yaş] < 35, "25-34",
    Musteriler[Yaş] < 45, "35-44",
    "45+"
)

-- Üyelik Süresi (Gün)
Üyelik Süresi = 
DATEDIFF(Musteriler[KayitTarihi], TODAY(), DAY)
```
