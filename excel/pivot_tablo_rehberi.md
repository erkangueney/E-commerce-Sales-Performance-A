# 📊 Excel Pivot Tablo ve Grafik Oluşturma Rehberi

## Adım 1: Verileri Excel'e Aktarma

### Yöntem 1: Doğrudan CSV Açma
1. Excel'i açın → **Dosya** → **Aç** → `satislar.csv` dosyasını seçin
2. Metin İçe Aktarma Sihirbazı açılacak:
   - Ayırıcı: **Virgül** seçin
   - Dosya kaynağı: **65001: Unicode (UTF-8)** seçin
   - **Bitir** butonuna tıklayın

### Yöntem 2: Power Query ile Aktarma (Önerilen)
1. **Veri** sekmesi → **Metinden/CSV'den** tıklayın
2. `satislar.csv` dosyasını seçin
3. Encoding: **UTF-8** seçin
4. **Yükle** butonuna tıklayın
5. Aynı işlemi `urunler.csv`, `musteriler.csv` için tekrarlayın

### Yöntem 3: Tüm Verileri Tek Seferde (Power Query)
1. **Veri** → **Veri Al** → **Klasörden**
2. `data/` klasörünü seçin
3. Tüm CSV dosyaları listelenecek
4. İstediğiniz dosyaları seçin ve yükleyin

---

## Adım 2: Veri Hazırlığı

### Sütun Formatları
Aşağıdaki sütunların formatlarını doğru ayarlayın:

| Sütun | Format |
|-------|--------|
| SiparisTarihi | Tarih (YYYY-AA-GG) |
| BirimFiyat | Para Birimi (₺) |
| IndirimTutari | Para Birimi (₺) |
| ToplamTutar | Para Birimi (₺) |
| Miktar | Sayı |
| Yil, Ay | Sayı |

### Yeni Hesaplanan Sütunlar Ekleyin
Satış verisine aşağıdaki sütunları ekleyin:

| Sütun Adı | Formül | Açıklama |
|-----------|--------|----------|
| AyAdi | `=METİN(B2;"AAAA")` | Ay adını getirir |
| HaftaGunu | `=METİN(B2;"GGGG")` | Haftanın gününü getirir |
| YilAy | `=METİN(B2;"YYYY-AA")` | Yıl-Ay formatı |
| GelirKategori | `=EĞER(I2>50000;"Yüksek";EĞER(I2>10000;"Orta";"Düşük"))` | Gelir segmentasyonu |

---

## Adım 3: Pivot Tablo Oluşturma

### Pivot Tablo 1: Aylık Satış Trendi
1. Veri aralığını seçin → **Ekle** → **PivotTable**
2. Yeni çalışma sayfasına ekleyin
3. Alanları sürükleyin:
   - **Satırlar**: `Yil`, `Ay`
   - **Değerler**: `ToplamTutar` (Toplam), `SiparisID` (Sayısı - Benzersiz)
4. Pivot tabloyu seçin → **PivotChart** ekleyin
5. Grafik tipi: **Çizgi grafik** seçin

### Pivot Tablo 2: Kategori Bazlı Satışlar
1. Yeni PivotTable oluşturun
2. Alanları sürükleyin:
   - **Satırlar**: `KategoriAdi`
   - **Değerler**: `ToplamTutar` (Toplam), `Miktar` (Toplam)
   - **Sütunlar**: `Yil`
3. Grafik tipi: **Yığılmış çubuk grafik** veya **Pasta grafik**

### Pivot Tablo 3: Bölge Performansı
1. Yeni PivotTable oluşturun
2. Alanları sürükleyin:
   - **Satırlar**: `Bolge`
   - **Sütunlar**: `Ceyrek`
   - **Değerler**: `ToplamTutar` (Toplam)
3. Grafik tipi: **Kümelenmiş sütun grafik**

### Pivot Tablo 4: Ürün Top 10
1. Yeni PivotTable oluşturun
2. Alanları sürükleyin:
   - **Satırlar**: `UrunID` (ve `KategoriAdi`)
   - **Değerler**: `ToplamTutar` (Toplam)
3. Sağ tık → **Sırala** → **Büyükten Küçüğe**
4. Sağ tık → **Filtre** → **İlk 10** → 10 öğe seçin
5. Grafik tipi: **Yatay çubuk grafik**

### Pivot Tablo 5: Ödeme Yöntemi Dağılımı
1. Yeni PivotTable oluşturun
2. Alanları sürükleyin:
   - **Satırlar**: `OdemeYontemi`
   - **Değerler**: `SiparisID` (Sayısı), `ToplamTutar` (Toplam)
3. Grafik tipi: **Halka grafik**

### Pivot Tablo 6: Kampanya Etkisi
1. Yeni PivotTable oluşturun
2. Alanları sürükleyin:
   - **Satırlar**: `KampanyaID`
   - **Değerler**: `ToplamTutar` (Toplam), `IndirimTutari` (Toplam), `Miktar` (Toplam)
   - **Filtreler**: `SiparisDurumu` = "Tamamlandı"
3. "Yok" değerini filtreden çıkarın

---

## Adım 4: Dashboard Sayfası Oluşturma

### Ana Metrikler (KPI Kartları)
Yeni bir sayfa oluşturun ve şu formülleri kullanın:

```
Toplam Ciro:     =ETOPLA(Satislar[ToplamTutar])
Sipariş Sayısı:  =EĞERSAY(Satislar[SiparisDurumu];"Tamamlandı")
Aktif Müşteri:   =EĞERSAYACIKLA(Satislar[MusteriID])  -- Benzersiz sayım
Ort. Sipariş:    =ETOPLA(Satislar[ToplamTutar])/EĞERSAY(Satislar[SiparisDurumu];"Tamamlandı")
İade Oranı:      =EĞERSAY(Satislar[SiparisDurumu];"İade Edildi")/SATIRSAY(Satislar[SiparisID])
```

### Grafikleri Dashboard'a Yerleştirme
1. Her pivot grafiği **Kopyala** ile kopyalayın
2. Dashboard sayfasına **Yapıştır (Bağlantılı)** ile yapıştırın
3. Grafikleri düzenli olarak yerleştirin
4. Dilimleyiciler (Slicer) ekleyin:
   - **Ekle** → **Dilimleyici** → `Yil`, `Bolge`, `KategoriAdi` seçin
   - Dilimleyicileri tüm pivot tablolara bağlayın

---

## Adım 5: Koşullu Biçimlendirme

### Satış Trendinde Renk Ölçeği
1. Aylık ciro sütununu seçin
2. **Giriş** → **Koşullu Biçimlendirme** → **Renk Ölçeği**
3. Kırmızı-Sarı-Yeşil skalası seçin

### Hedef Karşılaştırma
1. Hedef gerçekleşme yüzdelerini seçin
2. **Koşullu Biçimlendirme** → **Simge Kümeleri** → Trafik ışıkları
3. Kurallar:
   - 🟢 %100 ve üzeri
   - 🟡 %80-%100
   - 🔴 %80 altı

---

## Adım 6: Son Dokunuşlar

### Yazdırma Ayarları
1. **Sayfa Düzeni** → **Kenar Boşlukları** → Dar
2. **Yönlendirme** → Yatay
3. **Ölçekleme** → Sayfaya Sığdır

### Veri Doğrulama
1. Tüm formüllerin doğru çalıştığını kontrol edin
2. Pivot tablolarda filtreleri test edin
3. Dilimleyicilerin tüm grafikleri güncellediğini doğrulayın

### Dosyayı Kaydetme
- **Dosya** → **Farklı Kaydet** → `ETicaret_Satis_Analizi.xlsx` olarak kaydedin
- Format: **Excel Çalışma Kitabı (.xlsx)** seçin
