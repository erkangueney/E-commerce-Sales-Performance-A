# ⚙️ Power Query (M) Kodları

## 1. Satışlar Tablosu - Veri Temizleme ve Dönüştürme

```powerquery
let
    // CSV dosyasını yükle
    Kaynak = Csv.Document(
        File.Contents("C:\Data\satislar.csv"),
        [Delimiter=",", Columns=18, Encoding=65001, QuoteStyle=QuoteStyle.None]
    ),
    
    // İlk satırı başlık olarak kullan
    BasliklariYukselt = Table.PromoteHeaders(Kaynak, [PromoteAllScalars=true]),
    
    // Veri tiplerini ayarla
    TipDegistir = Table.TransformColumnTypes(BasliklariYukselt, {
        {"SiparisID", type text},
        {"SiparisTarihi", type date},
        {"MusteriID", type text},
        {"UrunID", Int64.Type},
        {"KategoriAdi", type text},
        {"Miktar", Int64.Type},
        {"BirimFiyat", type number},
        {"IndirimTutari", type number},
        {"ToplamTutar", type number},
        {"OdemeYontemi", type text},
        {"KargoSirketi", type text},
        {"Bolge", type text},
        {"Sehir", type text},
        {"SiparisDurumu", type text},
        {"KampanyaID", type text},
        {"Yil", Int64.Type},
        {"Ay", Int64.Type},
        {"Ceyrek", type text}
    }),
    
    // Boş satırları kaldır
    BosKaldir = Table.SelectRows(TipDegistir, each [SiparisID] <> null and [SiparisID] <> ""),
    
    // Yeni sütunlar ekle
    AyAdiEkle = Table.AddColumn(BosKaldir, "AyAdi", each Date.MonthName([SiparisTarihi], "tr-TR"), type text),
    HaftaGunuEkle = Table.AddColumn(AyAdiEkle, "HaftaGunuAdi", each Date.DayOfWeekName([SiparisTarihi], "tr-TR"), type text),
    HaftaNumarasi = Table.AddColumn(HaftaGunuEkle, "HaftaNumarasi", each Date.WeekOfYear([SiparisTarihi]), Int64.Type),
    YilAyEkle = Table.AddColumn(HaftaNumarasi, "YilAy", each Date.ToText([SiparisTarihi], "yyyy-MM"), type text),
    
    // Kampanya durumu sütunu
    KampanyaDurum = Table.AddColumn(YilAyEkle, "KampanyaliMi", 
        each if [KampanyaID] = "Yok" then "Hayır" else "Evet", type text),
    
    // Gelir segmenti
    GelirSegmenti = Table.AddColumn(KampanyaDurum, "SiparisBuyuklugu",
        each if [ToplamTutar] >= 50000 then "Büyük"
        else if [ToplamTutar] >= 10000 then "Orta"
        else if [ToplamTutar] >= 3000 then "Küçük"
        else "Mikro", type text)
    
in
    GelirSegmenti
```

---

## 2. Ürünler Tablosu

```powerquery
let
    Kaynak = Csv.Document(
        File.Contents("C:\Data\urunler.csv"),
        [Delimiter=",", Columns=8, Encoding=65001, QuoteStyle=QuoteStyle.None]
    ),
    BasliklariYukselt = Table.PromoteHeaders(Kaynak, [PromoteAllScalars=true]),
    TipDegistir = Table.TransformColumnTypes(BasliklariYukselt, {
        {"UrunID", Int64.Type},
        {"UrunAdi", type text},
        {"KategoriID", Int64.Type},
        {"KategoriAdi", type text},
        {"BirimFiyat", type number},
        {"Maliyet", type number},
        {"StokMiktari", Int64.Type},
        {"TedarikciID", type text}
    }),
    
    // Hesaplanan sütunlar
    KarMarji = Table.AddColumn(TipDegistir, "KarMarji", 
        each [BirimFiyat] - [Maliyet], type number),
    KarMarjiYuzdesi = Table.AddColumn(KarMarji, "KarMarjiYuzdesi", 
        each ([BirimFiyat] - [Maliyet]) / [BirimFiyat], Percentage.Type),
    
    // Fiyat segmenti
    FiyatSegmenti = Table.AddColumn(KarMarjiYuzdesi, "FiyatSegmenti",
        each if [BirimFiyat] >= 50000 then "Premium"
        else if [BirimFiyat] >= 10000 then "Orta-Üst"
        else if [BirimFiyat] >= 3000 then "Orta"
        else "Ekonomik", type text)
    
in
    FiyatSegmenti
```

---

## 3. Müşteriler Tablosu

```powerquery
let
    Kaynak = Csv.Document(
        File.Contents("C:\Data\musteriler.csv"),
        [Delimiter=",", Columns=11, Encoding=65001, QuoteStyle=QuoteStyle.None]
    ),
    BasliklariYukselt = Table.PromoteHeaders(Kaynak, [PromoteAllScalars=true]),
    TipDegistir = Table.TransformColumnTypes(BasliklariYukselt, {
        {"MusteriID", type text},
        {"Ad", type text},
        {"Soyad", type text},
        {"Email", type text},
        {"Telefon", type text},
        {"Sehir", type text},
        {"Bolge", type text},
        {"KayitTarihi", type date},
        {"MusteriSegmenti", type text},
        {"Cinsiyet", type text},
        {"DogumTarihi", type date}
    }),
    
    // Ad Soyad birleştirme
    AdSoyad = Table.AddColumn(TipDegistir, "AdSoyad", 
        each [Ad] & " " & [Soyad], type text),
    
    // Yaş hesaplama
    Yas = Table.AddColumn(AdSoyad, "Yas", 
        each Duration.TotalDays(DateTime.LocalNow() - DateTime.From([DogumTarihi])) / 365.25, Int64.Type),
    
    // Yaş grubu
    YasGrubu = Table.AddColumn(Yas, "YasGrubu",
        each if [Yas] < 25 then "18-24"
        else if [Yas] < 35 then "25-34"
        else if [Yas] < 45 then "35-44"
        else "45+", type text),
    
    // Üyelik süresi (gün)
    UyelikSuresi = Table.AddColumn(YasGrubu, "UyelikGunSayisi",
        each Duration.TotalDays(DateTime.LocalNow() - DateTime.From([KayitTarihi])), Int64.Type)
    
in
    UyelikSuresi
```

---

## 4. Kampanyalar Tablosu

```powerquery
let
    Kaynak = Csv.Document(
        File.Contents("C:\Data\kampanyalar.csv"),
        [Delimiter=",", Columns=8, Encoding=65001, QuoteStyle=QuoteStyle.None]
    ),
    BasliklariYukselt = Table.PromoteHeaders(Kaynak, [PromoteAllScalars=true]),
    TipDegistir = Table.TransformColumnTypes(BasliklariYukselt, {
        {"KampanyaID", type text},
        {"KampanyaAdi", type text},
        {"BaslangicTarihi", type date},
        {"BitisTarihi", type date},
        {"IndirimOrani", type number},
        {"KampanyaTipi", type text},
        {"HedefKategori", type text},
        {"MinSepetTutari", type number}
    }),
    
    // Kampanya süresi
    KampanyaSuresi = Table.AddColumn(TipDegistir, "KampanyaSuresi",
        each Duration.TotalDays([BitisTarihi] - [BaslangicTarihi]) + 1, Int64.Type),
    
    // Kampanya yılı
    KampanyaYili = Table.AddColumn(KampanyaSuresi, "KampanyaYili",
        each Date.Year([BaslangicTarihi]), Int64.Type)
    
in
    KampanyaYili
```

---

## 5. Bölge Hedefler Tablosu (Unpivot)

```powerquery
let
    Kaynak = Csv.Document(
        File.Contents("C:\Data\bolge_hedefler.csv"),
        [Delimiter=",", Columns=10, Encoding=65001, QuoteStyle=QuoteStyle.None]
    ),
    BasliklariYukselt = Table.PromoteHeaders(Kaynak, [PromoteAllScalars=true]),
    TipDegistir = Table.TransformColumnTypes(BasliklariYukselt, {
        {"BolgeID", type text},
        {"BolgeAdi", type text},
        {"HedefQ1_2024", type number},
        {"HedefQ2_2024", type number},
        {"HedefQ3_2024", type number},
        {"HedefQ4_2024", type number},
        {"HedefQ1_2025", type number},
        {"HedefQ2_2025", type number},
        {"HedefQ3_2025", type number},
        {"HedefQ4_2025", type number}
    }),
    
    // Unpivot: Sütunları satırlara çevir
    Unpivot = Table.UnpivotOtherColumns(TipDegistir, {"BolgeID", "BolgeAdi"}, "HedefDonem", "HedefTutar"),
    
    // Dönem bilgilerini ayır
    CeyrekEkle = Table.AddColumn(Unpivot, "Ceyrek", 
        each Text.Middle([HedefDonem], 5, 2), type text),
    YilEkle = Table.AddColumn(CeyrekEkle, "Yil",
        each Number.FromText(Text.End([HedefDonem], 4)), Int64.Type),
    
    // Gereksiz sütunu kaldır
    SutunKaldir = Table.RemoveColumns(YilEkle, {"HedefDonem"})
    
in
    SutunKaldir
```

---

## 6. Veri Yenileme Ayarları

### Power BI Service'te Otomatik Yenileme
1. Veri kümesini seçin → **Ayarlar**
2. **Zamanlanmış Yenileme** bölümüne gidin
3. Yenileme sıklığı: **Günlük** veya **Haftalık**
4. Saat: İş saatleri dışında (ör. 06:00)
5. Bildirim: Başarısızlık durumunda e-posta gönder

### Gateway Ayarları (Yerel Dosyalar İçin)
1. **On-premises data gateway** kurun
2. Gateway'i Power BI Service'e kaydedin
3. Veri kaynağı olarak dosya yollarını ekleyin
4. Kimlik bilgilerini yapılandırın
