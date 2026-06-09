# 📊 E-Ticaret Satış Performans Analizi

## Proje Hakkında
Bu proje, bir e-ticaret şirketinin satış verilerini uçtan uca Microsoft araçları kullanarak analiz etmektedir. Proje kapsamında veri hazırlama, SQL ile sorgulama, Excel ile analiz ve Power BI ile görselleştirme adımları yer almaktadır.

## 📁 Proje Yapısı

```
Proje1-ETicaret-Satis-Analizi/
├── data/                          # Ham ve işlenmiş veri dosyaları
│   ├── satislar.csv               # Ana satış verileri (5000+ kayıt)
│   ├── urunler.csv                # Ürün kataloğu
│   ├── musteriler.csv             # Müşteri bilgileri
│   ├── bolge_hedefler.csv         # Bölgesel satış hedefleri
│   └── kampanyalar.csv            # Kampanya bilgileri
├── sql/                           # SQL Server sorguları
│   ├── 01_veritabani_olusturma.sql    # Veritabanı ve tablo oluşturma
│   ├── 02_veri_yukleme.sql            # Veri yükleme prosedürleri
│   ├── 03_temel_analiz.sql            # Temel analiz sorguları
│   ├── 04_ileri_analiz.sql            # İleri düzey analiz sorguları
│   └── 05_stored_procedures.sql       # Stored procedure'ler
├── excel/                         # Excel analiz dosyaları
│   ├── satis_analiz_sablonu.csv       # Excel'de açılacak analiz şablonu
│   ├── pivot_tablo_rehberi.md         # Pivot tablo oluşturma rehberi
│   └── excel_formulleri.md            # Kullanılan Excel formülleri
├── powerbi/                       # Power BI dosyaları
│   ├── veri_modeli.md                 # Veri modeli tasarımı
│   ├── dax_olculeri.md                # DAX ölçü formülleri
│   ├── dashboard_tasarimi.md          # Dashboard tasarım rehberi
│   └── powerquery_m_kodlari.md        # Power Query M kodları
├── docs/                          # Dokümantasyon
│   ├── proje_raporu.md                # Detaylı proje raporu
│   ├── metodoloji.md                  # Analiz metodolojisi
│   └── bulgular_ve_oneriler.md        # Analiz bulguları ve öneriler
└── README.md                      # Bu dosya
```

## 🛠️ Kullanılan Microsoft Araçları

| Araç | Kullanım Amacı |
|------|----------------|
| **SQL Server** | Veritabanı oluşturma, veri yükleme, sorgu analizi |
| **Excel** | Pivot tablolar, grafikler, formül bazlı analiz |
| **Power BI** | İnteraktif dashboard, DAX ölçüleri, görselleştirme |
| **Power Query** | Veri temizleme ve dönüştürme |

## 🚀 Başlangıç Rehberi

### 1. SQL Server'da Veritabanı Kurulumu
1. `sql/01_veritabani_olusturma.sql` dosyasını SQL Server Management Studio'da açın
2. Sorguları çalıştırarak veritabanı ve tabloları oluşturun
3. `sql/02_veri_yukleme.sql` ile CSV verilerini yükleyin

### 2. Excel Analizi
1. `data/` klasöründeki CSV dosyalarını Excel'de açın
2. `excel/pivot_tablo_rehberi.md` adımlarını takip edin
3. Pivot tablolar ve grafikler oluşturun

### 3. Power BI Dashboard
1. Power BI Desktop'ı açın
2. `powerbi/powerquery_m_kodlari.md` ile verileri içe aktarın
3. `powerbi/veri_modeli.md` ile ilişkileri kurun
4. `powerbi/dax_olculeri.md` ile ölçüleri ekleyin
5. `powerbi/dashboard_tasarimi.md` ile görselleştirmeleri oluşturun

## 📈 Analiz Kapsamı

- **Satış Trendi Analizi**: Aylık, çeyreklik, yıllık satış trendleri
- **Ürün Performansı**: En çok satan ürünler, kategori bazlı analiz
- **Bölgesel Analiz**: Bölge bazlı satış performansı ve hedef karşılaştırma
- **Müşteri Segmentasyonu**: RFM analizi, müşteri yaşam boyu değeri
- **Kampanya Etkisi**: Kampanyaların satışa etkisinin ölçülmesi
- **Tahminleme**: Satış tahmini ve trend analizi

## 📅 Veri Dönemi
- **Dönem**: Ocak 2024 – Aralık 2025
- **Kayıt Sayısı**: 5.000+ satış kaydı
- **Ürün Sayısı**: 50 ürün, 8 kategori
- **Müşteri Sayısı**: 500+ müşteri
- **Bölge Sayısı**: 7 coğrafi bölge
