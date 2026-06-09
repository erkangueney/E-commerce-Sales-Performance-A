# 📊 Power BI - DAX Ölçü Formülleri

## 1. Temel Satış Metrikleri

### Toplam Ciro
```dax
Toplam Ciro = 
CALCULATE(
    SUM(Satislar[ToplamTutar]),
    Satislar[SiparisDurumu] = "Tamamlandı"
)
```

### Toplam Sipariş Sayısı
```dax
Sipariş Sayısı = 
CALCULATE(
    DISTINCTCOUNT(Satislar[SiparisID]),
    Satislar[SiparisDurumu] = "Tamamlandı"
)
```

### Toplam Satılan Adet
```dax
Satılan Adet = 
CALCULATE(
    SUM(Satislar[Miktar]),
    Satislar[SiparisDurumu] = "Tamamlandı"
)
```

### Ortalama Sipariş Tutarı (AOV)
```dax
Ortalama Sipariş Tutarı = 
DIVIDE(
    [Toplam Ciro],
    [Sipariş Sayısı],
    0
)
```

### Aktif Müşteri Sayısı
```dax
Aktif Müşteri = 
CALCULATE(
    DISTINCTCOUNT(Satislar[MusteriID]),
    Satislar[SiparisDurumu] = "Tamamlandı"
)
```

### Toplam İndirim
```dax
Toplam İndirim = 
CALCULATE(
    SUM(Satislar[IndirimTutari]),
    Satislar[SiparisDurumu] = "Tamamlandı"
)
```

### İndirim Oranı
```dax
İndirim Oranı = 
DIVIDE(
    [Toplam İndirim],
    [Toplam Ciro] + [Toplam İndirim],
    0
)
```

---

## 2. Brüt Kâr Metrikleri

### Brüt Kâr
```dax
Brüt Kâr = 
CALCULATE(
    SUMX(
        Satislar,
        Satislar[ToplamTutar] - (RELATED(Urunler[Maliyet]) * Satislar[Miktar])
    ),
    Satislar[SiparisDurumu] = "Tamamlandı"
)
```

### Brüt Kâr Marjı
```dax
Brüt Kâr Marjı = 
DIVIDE(
    [Brüt Kâr],
    [Toplam Ciro],
    0
)
```

---

## 3. Yıllık Karşılaştırma (YoY)

### Önceki Yıl Ciro
```dax
Önceki Yıl Ciro = 
CALCULATE(
    [Toplam Ciro],
    SAMEPERIODLASTYEAR('Tarih'[Date])
)
```

### YoY Büyüme
```dax
YoY Büyüme = 
VAR _BuYil = [Toplam Ciro]
VAR _GecenYil = [Önceki Yıl Ciro]
RETURN
DIVIDE(
    _BuYil - _GecenYil,
    _GecenYil,
    0
)
```

### YoY Büyüme Simgesi
```dax
YoY Büyüme Simgesi = 
VAR _Buyume = [YoY Büyüme]
RETURN
IF(
    _Buyume > 0,
    "📈 +" & FORMAT(_Buyume, "0.0%"),
    "📉 " & FORMAT(_Buyume, "0.0%")
)
```

---

## 4. Aylık Karşılaştırma (MoM)

### Önceki Ay Ciro
```dax
Önceki Ay Ciro = 
CALCULATE(
    [Toplam Ciro],
    DATEADD('Tarih'[Date], -1, MONTH)
)
```

### MoM Büyüme
```dax
MoM Büyüme = 
DIVIDE(
    [Toplam Ciro] - [Önceki Ay Ciro],
    [Önceki Ay Ciro],
    0
)
```

---

## 5. Kümülatif ve Hareketli Metrikler

### Yılbaşından İtibaren Kümülatif (YTD)
```dax
YTD Ciro = 
TOTALYTD(
    [Toplam Ciro],
    'Tarih'[Date]
)
```

### 3 Aylık Hareketli Ortalama
```dax
3 Aylık Hareketli Ortalama = 
AVERAGEX(
    DATESINPERIOD(
        'Tarih'[Date],
        MAX('Tarih'[Date]),
        -3,
        MONTH
    ),
    [Toplam Ciro]
)
```

### Kümülatif Sipariş
```dax
Kümülatif Sipariş = 
CALCULATE(
    [Sipariş Sayısı],
    FILTER(
        ALL('Tarih'),
        'Tarih'[Date] <= MAX('Tarih'[Date])
    )
)
```

---

## 6. İade ve İptal Metrikleri

### İade Sayısı
```dax
İade Sayısı = 
CALCULATE(
    COUNTROWS(Satislar),
    Satislar[SiparisDurumu] = "İade Edildi"
)
```

### İade Oranı
```dax
İade Oranı = 
DIVIDE(
    [İade Sayısı],
    COUNTROWS(Satislar),
    0
)
```

### İptal Tutarı
```dax
İptal Tutarı = 
CALCULATE(
    SUM(Satislar[ToplamTutar]),
    Satislar[SiparisDurumu] = "İptal"
)
```

### Net Ciro
```dax
Net Ciro = 
[Toplam Ciro] - 
CALCULATE(
    SUM(Satislar[ToplamTutar]),
    Satislar[SiparisDurumu] = "İade Edildi"
)
```

---

## 7. Müşteri Metrikleri

### Müşteri Başına Ortalama Harcama
```dax
Müşteri Başına Ort. Harcama = 
DIVIDE(
    [Toplam Ciro],
    [Aktif Müşteri],
    0
)
```

### Yeni Müşteri Sayısı
```dax
Yeni Müşteri = 
VAR _MinTarih = MIN('Tarih'[Date])
VAR _MaxTarih = MAX('Tarih'[Date])
RETURN
CALCULATE(
    DISTINCTCOUNT(Satislar[MusteriID]),
    FILTER(
        VALUES(Satislar[MusteriID]),
        CALCULATE(
            MIN(Satislar[SiparisTarihi])
        ) >= _MinTarih &&
        CALCULATE(
            MIN(Satislar[SiparisTarihi])
        ) <= _MaxTarih
    )
)
```

### Tekrarlayan Müşteri Oranı
```dax
Tekrarlayan Müşteri Oranı = 
VAR _TekrarlayanMusteri = 
    COUNTROWS(
        FILTER(
            SUMMARIZE(Satislar, Satislar[MusteriID], "SiparisSayisi", DISTINCTCOUNT(Satislar[SiparisID])),
            [SiparisSayisi] > 1
        )
    )
RETURN
DIVIDE(
    _TekrarlayanMusteri,
    [Aktif Müşteri],
    0
)
```

---

## 8. Kampanya Metrikleri

### Kampanyalı Satış Cirosu
```dax
Kampanyalı Ciro = 
CALCULATE(
    [Toplam Ciro],
    Satislar[KampanyaID] <> "Yok"
)
```

### Kampanya Penetrasyon Oranı
```dax
Kampanya Penetrasyonu = 
DIVIDE(
    [Kampanyalı Ciro],
    [Toplam Ciro],
    0
)
```

### Kampanya Başına Ortalama Ciro
```dax
Kampanya Başına Ort. Ciro = 
DIVIDE(
    [Kampanyalı Ciro],
    CALCULATE(
        DISTINCTCOUNT(Satislar[KampanyaID]),
        Satislar[KampanyaID] <> "Yok"
    ),
    0
)
```

---

## 9. Hedef Karşılaştırma

### Hedef Başarı Oranı
```dax
Hedef Başarı Oranı = 
VAR _Gerceklesen = [Toplam Ciro]
VAR _Hedef = SUM(BolgeHedefler[Hedef])
RETURN
DIVIDE(_Gerceklesen, _Hedef, 0)
```

### Hedef Farkı
```dax
Hedef Farkı = 
[Toplam Ciro] - SUM(BolgeHedefler[Hedef])
```

### Hedef Durumu
```dax
Hedef Durumu = 
VAR _Oran = [Hedef Başarı Oranı]
RETURN
SWITCH(
    TRUE(),
    _Oran >= 1, "✅ Başarılı",
    _Oran >= 0.8, "⚠️ Yaklaşıyor",
    "❌ Geride"
)
```

---

## 10. Dinamik Başlık ve Format

### Dinamik Sayfa Başlığı
```dax
Sayfa Başlığı = 
"E-Ticaret Satış Raporu | " & 
FORMAT(MIN('Tarih'[Date]), "MMM YYYY") & " - " & 
FORMAT(MAX('Tarih'[Date]), "MMM YYYY")
```

### Para Birimi Formatı
```dax
Ciro Gösterimi = 
VAR _Ciro = [Toplam Ciro]
RETURN
IF(
    _Ciro >= 1000000,
    FORMAT(_Ciro / 1000000, "0.0") & "M ₺",
    IF(
        _Ciro >= 1000,
        FORMAT(_Ciro / 1000, "0.0") & "K ₺",
        FORMAT(_Ciro, "#,##0") & " ₺"
    )
)
```

### KPI Renk Kodu (Koşullu Biçimlendirme İçin)
```dax
KPI Renk = 
VAR _Buyume = [YoY Büyüme]
RETURN
SWITCH(
    TRUE(),
    _Buyume > 0.1, "#2ECC71",   -- Koyu Yeşil
    _Buyume > 0, "#27AE60",     -- Yeşil
    _Buyume > -0.1, "#F39C12",  -- Turuncu
    "#E74C3C"                    -- Kırmızı
)
```
