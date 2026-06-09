# 📐 Analiz Metodolojisi

## 1. Veri Toplama ve Hazırlama

### 1.1 Veri Kaynakları
- **Satış verileri**: ERP sisteminden çekilen sipariş kayıtları
- **Ürün verileri**: Ürün yönetim sisteminden alınan katalog bilgileri
- **Müşteri verileri**: CRM sisteminden alınan müşteri profilleri
- **Hedef verileri**: Planlama departmanından alınan bölgesel hedefler
- **Kampanya verileri**: Pazarlama departmanından alınan kampanya bilgileri

### 1.2 Veri Temizleme Adımları
1. **Eksik veri kontrolü**: NULL değerlerin tespiti ve yönetimi
2. **Veri tipi doğrulama**: Tarih, sayısal ve metin alanların doğrulanması
3. **Duplikasyon kontrolü**: Tekrar eden kayıtların tespiti
4. **Aykırı değer analizi**: IQR yöntemi ile aykırı değerlerin belirlenmesi
5. **Tutarlılık kontrolü**: Referans bütünlüğünün doğrulanması

### 1.3 Veri Dönüştürme
- Power Query ile ETL (Extract, Transform, Load) süreci
- Tarih boyut tablosu oluşturma
- Kategorik değişkenlerin standardizasyonu
- Hesaplanan sütunların eklenmesi

---

## 2. Analiz Yöntemleri

### 2.1 Tanımlayıcı İstatistikler
- Merkezi eğilim ölçüleri (ortalama, medyan, mod)
- Dağılım ölçüleri (standart sapma, varyans, aralık)
- Dağılım şekli (çarpıklık, basıklık)

### 2.2 Trend Analizi
- Aylık ve çeyreklik satış trendleri
- 3 ve 6 aylık hareketli ortalamalar
- Yıldan yıla (YoY) ve aydan aya (MoM) büyüme oranları
- Kümülatif ciro takibi (YTD)
- Mevsimsellik analizi

### 2.3 RFM Müşteri Segmentasyonu
| Metrik | Açıklama | Hesaplama |
|--------|----------|-----------|
| **Recency** | Son alışverişten geçen gün | DATEDIFF(MAX(SiparisTarihi), Bugün) |
| **Frequency** | Toplam sipariş sayısı | COUNT(DISTINCT SiparisID) |
| **Monetary** | Toplam harcama tutarı | SUM(ToplamTutar) |

**Segmentler:**
- **Şampiyon**: R≥4, F≥4, M≥4 - En değerli müşteriler
- **Sadık**: R≥3, F≥3, M≥3 - Düzenli alıcılar
- **Potansiyel Sadık**: R≥3, M≥3 - Potansiyeli yüksek
- **Yeni Müşteri**: R≥4, F≤2 - Yeni kazanılan
- **Risk Altında**: R≤2, F≥3 - Eskiden aktif, şimdi uzaklaşan
- **Kaybedilen Değerli**: R≤2, F≤2, M≥3 - Kaybedilmek üzere olan
- **Kayıp**: R≤2, F≤2 - Kaybedilmiş müşteriler

### 2.4 Kohort Analizi
- Müşterilerin ilk alışveriş ayına göre gruplanması
- Aylık müşteri tutma oranlarının hesaplanması
- Kohort bazlı yaşam boyu değer tahmini

### 2.5 Pareto Analizi (80/20)
- Müşteri bazlı: Cironun %80'ini oluşturan müşteri yüzdesi
- Ürün bazlı: Satışın %80'ini oluşturan ürün sayısı
- ABC sınıflandırması (A: %80, B: %15, C: %5)

### 2.6 Sepet Analizi (Market Basket)
- Birlikte satılan ürün çiftlerinin belirlenmesi
- Destek oranı hesaplama
- Kategori bazlı cross-selling fırsatları

### 2.7 Kampanya Etkililik Analizi
- Kampanya öncesi/sırası/sonrası satış karşılaştırması
- Kampanyalı vs kampanyasız sipariş karşılaştırması
- İndirim oranı - sipariş hacmi ilişkisi
- Kampanya ROI hesaplaması

---

## 3. Görselleştirme Standartları

### Grafik Seçim Kriterleri
| Analiz Tipi | Önerilen Grafik |
|-------------|----------------|
| Trend | Çizgi / Alan grafik |
| Karşılaştırma | Sütun / Çubuk grafik |
| Dağılım | Pasta / Halka grafik |
| İlişki | Scatter plot |
| Hiyerarşi | Treemap |
| Coğrafi | Harita / Filled map |
| KPI | Kart / Gauge |
| Detay | Tablo / Matrix |

### Renk Kullanım İlkeleri
- Tutarlı renk paleti kullanılması
- Renk körlüğüne uygun tasarım
- Vurgulama için kontrast renkler
- Pozitif/negatif için yeşil/kırmızı

---

## 4. Kalite Güvence

### Veri Doğrulama Kontrolleri
1. ✅ Kaynak veri ile hedef veri arasında kayıt sayısı eşleşmesi
2. ✅ Toplam değerlerin kaynakla tutarlılığı
3. ✅ Referans bütünlüğü kontrolü (FK ilişkileri)
4. ✅ Tarih aralığı doğrulaması
5. ✅ Aykırı değerlerin incelenmesi ve dokümantasyonu

### Rapor Doğrulama
1. ✅ KPI değerlerinin farklı araçlarda tutarlılığı (SQL = Excel = Power BI)
2. ✅ Grafiklerin doğru veriyi yansıtması
3. ✅ Filtrelerin doğru çalışması
4. ✅ Drill-through navigasyonunun kontrolü
