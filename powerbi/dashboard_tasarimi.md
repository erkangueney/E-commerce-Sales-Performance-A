# 🎨 Power BI - Dashboard Tasarım Rehberi

## Dashboard Genel Yapısı

### Sayfa 1: Yönetici Özeti (Executive Summary)
### Sayfa 2: Satış Trendi Analizi
### Sayfa 3: Ürün & Kategori Performansı
### Sayfa 4: Bölgesel Analiz
### Sayfa 5: Müşteri Analizi
### Sayfa 6: Kampanya Performansı

---

## 🎨 Renk Paleti

| Kullanım | Renk | Hex Kodu |
|----------|------|----------|
| Ana Renk (Primary) | Koyu Mavi | #1B2838 |
| Vurgu Rengi | Turuncu | #FF6B35 |
| Pozitif / Artış | Yeşil | #2ECC71 |
| Negatif / Azalış | Kırmızı | #E74C3C |
| Nötr | Gri | #95A5A6 |
| Arka Plan | Açık Gri | #F5F6FA |
| Kart Arka Plan | Beyaz | #FFFFFF |
| Metin | Koyu | #2C3E50 |
| Alt Metin | Orta Gri | #7F8C8D |

### Kategori Renkleri
| Kategori | Renk |
|----------|------|
| Elektronik | #3498DB |
| Giyim | #E74C3C |
| Ev & Yaşam | #2ECC71 |
| Kişisel Bakım | #9B59B6 |
| Oyun & Hobi | #F39C12 |
| Kitap & Kırtasiye | #1ABC9C |
| Spor & Outdoor | #E67E22 |
| Anne & Bebek | #FF6B9D |

---

## 📄 Sayfa 1: Yönetici Özeti

### Düzen (1280x720)

```
┌─────────────────────────────────────────────────────────────────┐
│ [Logo]  E-Ticaret Satış Dashboard'u     [Yıl Dilimleyici]     │
├─────────┬──────────┬──────────┬──────────┬─────────────────────┤
│ 💰      │ 📦       │ 👥       │ 🛒       │ 📈                  │
│ Toplam  │ Sipariş  │ Aktif    │ Ort.     │ YoY                 │
│ Ciro    │ Sayısı   │ Müşteri  │ Sipariş  │ Büyüme              │
│ 45.2M ₺ │ 5,200    │ 58       │ 8,692 ₺  │ +12.5%              │
├─────────┴──────────┴──────────┴──────────┴─────────────────────┤
│                                         │                      │
│  📊 Aylık Ciro Trendi                  │  🥧 Kategori         │
│  (Çizgi Grafik + Alan Grafik)          │  Dağılımı            │
│                                         │  (Halka Grafik)      │
│                                         │                      │
├─────────────────────────────────────────┤──────────────────────┤
│                                         │                      │
│  📊 Bölge Bazlı Satışlar              │  📋 Top 5 Ürün       │
│  (Yatay Çubuk Grafik)                  │  (Tablo)             │
│                                         │                      │
└─────────────────────────────────────────┴──────────────────────┘
```

### Görseller Detayı:

#### KPI Kartları (5 adet - üst satır)
- **Görsel Tipi**: Card veya Multi-row Card
- **Stil**: 
  - Arka plan: Beyaz
  - Gölge: Hafif drop shadow
  - Köşe yuvarlatma: 8px
  - Başlık: 12px, gri renk
  - Değer: 28px, koyu, kalın
  - Alt değer (değişim): 14px, yeşil/kırmızı

#### Aylık Ciro Trendi
- **Görsel Tipi**: Line and Clustered Column Chart
- **X Ekseni**: Tarih[AyAdi]
- **Çubuklar**: [Toplam Ciro]
- **Çizgi**: [3 Aylık Hareketli Ortalama]
- **Veri Etiketi**: Açık
- **Stil**: Gradient dolgu

#### Kategori Dağılımı
- **Görsel Tipi**: Donut Chart
- **Lejand**: KategoriAdi
- **Değer**: [Toplam Ciro]
- **İç yarıçap**: %60
- **Veri etiketi**: Yüzde göster

---

## 📄 Sayfa 2: Satış Trendi Analizi

```
┌─────────────────────────────────────────────────────────────────┐
│ Satış Trendi Analizi          [Yıl] [Çeyrek] [Kategori]       │
├─────────────────────────────────────────────────────────────────┤
│                                                                 │
│  📈 Aylık Satış Trendi (Büyük Alan Grafik)                    │
│  - Ciro (Alan)                                                  │
│  - Önceki Yıl (Kesikli çizgi)                                 │
│  - Hedef (Düz çizgi)                                           │
│                                                                 │
├──────────────────────────┬──────────────────────────────────────┤
│                          │                                      │
│  Çeyreklik Performans   │  Haftalık Satış Deseni               │
│  (Kümelenmiş Sütun)     │  (Isı Haritası / Matrix)            │
│  Q1, Q2, Q3, Q4         │  Gün x Saat bazlı yoğunluk         │
│                          │                                      │
├──────────────────────────┼──────────────────────────────────────┤
│                          │                                      │
│  YoY Büyüme Oranları   │  MoM Büyüme Trend                   │
│  (Waterfall Chart)       │  (Ribbon Chart)                      │
│                          │                                      │
└──────────────────────────┴──────────────────────────────────────┘
```

---

## 📄 Sayfa 3: Ürün & Kategori Performansı

```
┌─────────────────────────────────────────────────────────────────┐
│ Ürün Performansı              [Kategori Dilimleyici]           │
├───────────────────────────────┬─────────────────────────────────┤
│                               │                                 │
│  Top 10 Ürün (Ciro)          │  Kategori Karşılaştırma         │
│  (Yatay Çubuk - Gradient)    │  (Treemap)                      │
│                               │                                 │
├───────────────────────────────┤─────────────────────────────────┤
│                               │                                 │
│  Ürün Kârlılık Matrisi       │  Kategori Trend                 │
│  (Scatter Plot)               │  (Stacked Area Chart)           │
│  X: Ciro, Y: Kâr Marjı       │  Aylık kategori ciro payları   │
│  Boyut: Satılan Adet         │                                 │
│                               │                                 │
├───────────────────────────────┴─────────────────────────────────┤
│  📋 Ürün Detay Tablosu                                         │
│  UrunAdi | Kategori | Satış | Ciro | Kâr | Kâr Marjı | Trend  │
│  (Koşullu biçimlendirme + veri çubukları ile)                  │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📄 Sayfa 4: Bölgesel Analiz

```
┌─────────────────────────────────────────────────────────────────┐
│ Bölgesel Satış Analizi         [Bölge Dilimleyici]             │
├───────────────────────────────┬─────────────────────────────────┤
│                               │                                 │
│  🗺️ Türkiye Haritası         │  Bölge KPI Kartları            │
│  (Filled Map / Shape Map)    │  - Seçili bölge detayı          │
│  Renk: Ciro yoğunluğu        │  - Ciro, Sipariş, Müşteri      │
│                               │  - Hedef başarı oranı           │
│                               │                                 │
├───────────────────────────────┼─────────────────────────────────┤
│                               │                                 │
│  Hedef Gerçekleşme            │  Bölge Bazlı Kategori          │
│  (Bullet Chart veya           │  (100% Stacked Bar)            │
│   Gauge + KPI)               │  Her bölgede hangi kategori     │
│  Bölge vs Hedef               │  daha çok satıyor              │
│                               │                                 │
├───────────────────────────────┴─────────────────────────────────┤
│  Şehir Bazlı Detay Tablosu (Drill-through ile)                │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📄 Sayfa 5: Müşteri Analizi

```
┌─────────────────────────────────────────────────────────────────┐
│ Müşteri Analizi               [Segment] [Cinsiyet] [Bolge]    │
├──────────┬──────────┬──────────┬────────────────────────────────┤
│ 👥 Toplam│ 🆕 Yeni  │ 🔄 Tekrar│ 💰 Ort. Harcama              │
│ Müşteri  │ Müşteri  │ Oranı    │                                │
├──────────┴──────────┴──────────┴────────────────────────────────┤
│                               │                                 │
│  Müşteri Segmentasyonu        │  RFM Dağılımı                  │
│  (Pasta/Halka Grafik)         │  (Scatter Plot)                │
│  Premium/Gold/Standart        │  X: Frequency, Y: Monetary     │
│                               │  Renk: Recency                 │
│                               │                                 │
├───────────────────────────────┼─────────────────────────────────┤
│                               │                                 │
│  Cinsiyet Bazlı Analiz       │  Yaş Grubu Dağılımı            │
│  (Kümelenmiş Sütun)          │  (Histogram)                    │
│  Erkek vs Kadın harcama       │                                 │
│                               │                                 │
├───────────────────────────────┴─────────────────────────────────┤
│  Top 20 Müşteri Tablosu (Drill-through bağlantılı)            │
└─────────────────────────────────────────────────────────────────┘
```

---

## 📄 Sayfa 6: Kampanya Performansı

```
┌─────────────────────────────────────────────────────────────────┐
│ Kampanya Analizi              [Kampanya Tipi] [Dönem]          │
├──────────┬──────────┬──────────┬────────────────────────────────┤
│Kampanyalı│ Kampanya │ Toplam   │ Kampanya                       │
│Ciro      │ Sayısı   │ İndirim  │ ROI                            │
├──────────┴──────────┴──────────┴────────────────────────────────┤
│                                                                 │
│  Kampanya Karşılaştırma (Yatay Çubuk Grafik)                   │
│  Her kampanya: Ciro | İndirim | Sipariş sayısı                │
│                                                                 │
├───────────────────────────────┬─────────────────────────────────┤
│                               │                                 │
│  Kampanyalı vs Kampanyasız   │  Kampanya Takvimi               │
│  (Karşılaştırmalı Sütun)     │  (Gantt benzeri timeline)       │
│  AOV, Miktar, Ciro            │                                 │
│                               │                                 │
└───────────────────────────────┴─────────────────────────────────┘
```

---

## 🔧 Genel Tasarım Kuralları

### Yazı Tipleri
- **Başlık**: Segoe UI Semibold, 18px
- **Alt Başlık**: Segoe UI, 14px
- **Gövde**: Segoe UI, 11px
- **KPI Değeri**: Segoe UI Bold, 28px
- **KPI Etiketi**: Segoe UI Light, 11px

### Arka Plan
- Sayfa arka planı: `#F5F6FA`
- Kart arka planı: `#FFFFFF`
- Header: `#1B2838` (koyu mavi)

### Boşluklar
- Görseller arası boşluk: 8px
- Kart iç dolgusu: 16px
- Sayfa kenar boşluğu: 20px

### İnteraktivite
- Tüm görsellerde **çapraz filtreleme** aktif
- Dilimleyiciler (Slicer): Yıl, Bölge, Kategori, Segment
- Drill-through: Müşteri detay sayfası
- Tooltip: Özel tooltip sayfaları oluşturun
- Yer işaretleri (Bookmarks): "2024 Görünümü", "2025 Görünümü"

### Koşullu Biçimlendirme
- Büyüme oranları: Yeşil (pozitif), Kırmızı (negatif)
- Veri çubukları: Tablolarda ciro sütununda
- Simgeler: Hedef başarı durumunda ✅⚠️❌
- Arka plan rengi: Isı haritası efekti

---

## 📱 Mobil Düzen

Her sayfa için mobil düzen oluşturun:
1. **Görünüm** → **Mobil Düzen**
2. KPI kartlarını üste yerleştirin
3. En önemli grafiği ortaya koyun
4. Filtreleri en alta taşıyın
5. Detay tablolarını mobilde gizleyin
