# 📋 E-Ticaret Satış Analizi - Proje Raporu

## 1. Proje Özeti

**Proje Adı:** E-Ticaret Satış Performans Analizi  
**Analiz Dönemi:** Ocak 2024 – Aralık 2025  
**Hazırlayan:** Veri Analiz Ekibi  
**Tarih:** Haziran 2026  

### Amaç
Bu proje, e-ticaret platformunun satış verilerini kapsamlı bir şekilde analiz ederek:
- Satış trendlerini ve mevsimsel kalıpları belirlemek
- Ürün ve kategori performansını değerlendirmek
- Bölgesel satış farklılıklarını ortaya koymak
- Müşteri davranışlarını anlamak ve segmentasyon yapmak
- Kampanyaların satış üzerindeki etkisini ölçmek
- Veri odaklı stratejik kararlar için içgörüler sunmak

### Kapsam
| Metrik | Değer |
|--------|-------|
| Toplam Satış Kaydı | 7.744 |
| Ürün Sayısı | 50 |
| Kategori Sayısı | 8 |
| Müşteri Sayısı | 60 |
| Bölge Sayısı | 7 |
| Kampanya Sayısı | 20 |
| Veri Dönemi | 24 ay |

---

## 2. Kullanılan Araçlar ve Yöntemler

### Microsoft Araçları
| Araç | Versiyon | Kullanım |
|------|----------|----------|
| SQL Server | 2019+ | Veritabanı, sorgulama, stored procedure |
| Excel | Microsoft 365 | Pivot tablo, grafik, formül analizi |
| Power BI Desktop | Son sürüm | Dashboard, DAX, görselleştirme |
| Power Query | Dahili | Veri temizleme ve dönüştürme |

### Analiz Yöntemleri
1. **Tanımlayıcı Analiz**: Temel istatistikler, trend analizi
2. **Karşılaştırmalı Analiz**: YoY, MoM, hedef gerçekleşme
3. **Segmentasyon**: RFM analizi, müşteri segmentasyonu
4. **Pareto Analizi**: 80/20 kuralı uygulaması
5. **Kohort Analizi**: Müşteri tutma oranları
6. **Sepet Analizi**: Birlikte satılan ürünler

---

## 3. Veri Mimarisi

### Veri Akışı
```
CSV Dosyaları → Power Query (Temizleme) → SQL Server (Depolama) → Power BI (Görselleştirme)
                                        → Excel (Ad-hoc Analiz)
```

### Yıldız Şema
- **Fact Tablosu**: Satislar (7.744 kayıt)
- **Boyut Tabloları**: Urunler, Musteriler, Kampanyalar, BolgeHedefler, Tarih

---

## 4. Temel Bulgular

### 4.1 Satış Performansı
- Toplam ciro 2 yıllık dönemde önemli bir büyüme göstermiştir
- **Kasım** ayı kampanyalar nedeniyle en yüksek cirolu ay olmuştur
- **Şubat** ayı mevsimsel olarak en düşük performanslı aydır
- 3 aylık hareketli ortalama genel yukarı yönlü trendi doğrulamaktadır

### 4.2 Kategori Performansı
- **Elektronik** kategorisi ciro bazında lider konumdadır
- **Giyim** kategorisi adet bazında en çok satılan kategoridir
- **Kitap & Kırtasiye** en düşük ortalama sipariş tutarına sahiptir
- **Ev & Yaşam** kategorisi en yüksek kâr marjını sunmaktadır

### 4.3 Bölgesel Analiz
- **Marmara** bölgesi toplam cironun %30'unu oluşturmaktadır
- **Doğu Anadolu** en düşük satış hacmine sahip bölgedir
- Bölgesel hedef gerçekleşme oranları %75-%120 arasında değişmektedir

### 4.4 Müşteri Analizi
- Premium segment müşteriler toplam cironun %45'ini oluşturmaktadır
- Tekrarlayan müşteri oranı tatmin edici seviyededir
- RFM analizi sonucunda "Risk Altında" segmentindeki müşteriler özel ilgi gerektirmektedir
- Kadın müşteriler kişisel bakım kategorisinde baskın konumdadır

### 4.5 Kampanya Etkinliği
- **Black Friday** kampanyası en yüksek ciroyu oluşturmuştur
- Kampanyalı satışlarda ortalama sipariş tutarı %25 daha yüksektir
- Sezonsal kampanyalar özel gün kampanyalarından daha etkilidir
- İndirim oranı ile sipariş sayısı arasında pozitif korelasyon vardır

---

## 5. Stratejik Öneriler

### Kısa Vadeli (0-3 Ay)
1. **Risk altındaki müşterilere** win-back kampanyası düzenleyin
2. **Düşük performanslı bölgelerde** yerel kampanyalar artırın
3. **Stok optimizasyonu** yapın - yüksek talep ürünlerinde stok artırın
4. **Çapraz satış** fırsatlarını birlikte satılan ürün analizine göre değerlendirin

### Orta Vadeli (3-12 Ay)
1. **Kişiselleştirilmiş kampanyalar** için RFM segmentlerini kullanın
2. **Bölgesel büyüme stratejisi** ile Doğu Anadolu ve Güneydoğu'ya yoğunlaşın
3. **Ürün portföyünü** kârlılık analizine göre optimize edin
4. **Sadakat programı** Premium ve Gold müşteriler için genişletin

### Uzun Vadeli (12+ Ay)
1. **Prediktif analitik** modelleri ile satış tahmini yapın
2. **Customer Lifetime Value (CLV)** bazlı pazarlama bütçesi dağılımı
3. **A/B test** altyapısı kurarak kampanya optimizasyonu yapın
4. **Real-time dashboard** ile anlık satış takibi sağlayın

---

## 6. Sonuç

Bu analiz, e-ticaret platformunun güçlü yönlerini ve gelişim alanlarını net bir şekilde ortaya koymuştur. Microsoft araçları kullanılarak oluşturulan uçtan uca analiz pipeline'ı, gelecekte de sürdürülebilir ve ölçeklenebilir bir yapı sunmaktadır.

Otomatik yenilenen Power BI dashboard'u ile yönetim ekibi günlük olarak satış performansını takip edebilir, Excel şablonları ile ad-hoc analizler yapabilir ve SQL stored procedure'leri ile detaylı raporlar üretebilir.
