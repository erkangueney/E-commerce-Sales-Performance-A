# 📐 Excel Formülleri Referans Kılavuzu

## 1. Temel Satış Metrikleri

### Toplam Ciro (Tamamlanan Siparişler)
```excel
=ETOPLAM(ToplamTutar_Sütunu; SiparisDurumu_Sütunu; "Tamamlandı")
```

### Benzersiz Müşteri Sayısı
```excel
=ETOPLA(1/EĞERSAY(MusteriID_Aralığı; MusteriID_Aralığı))
```
> **Not**: Bu bir dizi formülüdür. Ctrl+Shift+Enter ile onaylayın.

### Ortalama Sipariş Tutarı
```excel
=ORTALAMAEĞER(ToplamTutar; SiparisDurumu; "Tamamlandı")
```

### İade Oranı
```excel
=EĞERSAY(SiparisDurumu;"İade Edildi")/SATIRSAY(SiparisDurumu)
```

---

## 2. Tarih Bazlı Formüller

### Belirli Ay Cirosu
```excel
=ÇOKETOPLAM(ToplamTutar; Yil; 2025; Ay; 6; SiparisDurumu; "Tamamlandı")
```

### Yıldan Yıla Büyüme (YoY)
```excel
=((BuYılCiro - GeçenYılCiro) / GeçenYılCiro) * 100
```

### Aylık Büyüme Oranı (MoM)
```excel
=(BuAyCiro - ÖncekiAyCiro) / ÖncekiAyCiro * 100
```

### Ay Adı Getirme
```excel
=METİN(SiparisTarihi;"AAAA")
```

### Haftanın Günü
```excel
=METİN(SiparisTarihi;"GGGG")
```

### Çeyrek Hesaplama
```excel
="Q" & TAVANAYUVARLA(AY(SiparisTarihi)/3;0)
```

---

## 3. Kategori ve Ürün Analizi

### Kategori Bazlı Toplam
```excel
=ETOPLAM(ToplamTutar; KategoriAdi; "Elektronik"; SiparisDurumu; "Tamamlandı")
```

### Kategori Ciro Payı
```excel
=ETOPLAM(ToplamTutar; KategoriAdi; "Elektronik") / ETOPLA(ToplamTutar) * 100
```

### En Çok Satan Ürün
```excel
=İNDİS(UrunAdi_Aralığı; KAÇINCI(MAK(EĞER(SiparisDurumu="Tamamlandı"; ToplamTutar)); 
 EĞER(SiparisDurumu="Tamamlandı"; ToplamTutar); 0))
```

---

## 4. Bölgesel Analiz Formülleri

### Bölge Bazlı Sipariş Sayısı
```excel
=EĞERSAY(Bolge; "Marmara")
```

### Bölge Ciro + Durum Filtresi
```excel
=ÇOKETOPLAM(ToplamTutar; Bolge; "Marmara"; SiparisDurumu; "Tamamlandı")
```

### Bölge Ortalama Sipariş
```excel
=ORTALAMAÇOKETOPLAM(ToplamTutar; Bolge; "Marmara"; SiparisDurumu; "Tamamlandı")
```

---

## 5. Hedef Gerçekleşme

### Hedef Başarı Oranı
```excel
=GerçekleşenCiro / HedefCiro * 100
```

### Hedefe Kalan Tutar
```excel
=MAKS(HedefCiro - GerçekleşenCiro; 0)
```

### Hedef Durumu (Koşullu)
```excel
=EĞER(GerçekleşenCiro >= HedefCiro; "✅ Başarılı"; 
  EĞER(GerçekleşenCiro >= HedefCiro*0.8; "⚠️ Yaklaşıyor"; "❌ Geride"))
```

---

## 6. Kampanya Analizi

### Kampanyalı Satış Toplamı
```excel
=ETOPLAM(ToplamTutar; KampanyaID; "<>Yok"; SiparisDurumu; "Tamamlandı")
```

### Kampanya Dönüşüm Oranı
```excel
=EĞERSAY(KampanyaID; "<>Yok") / SATIRSAY(KampanyaID) * 100
```

### Kampanya ROI
```excel
=(KampanyaCirosu - KampanyaMaliyeti) / KampanyaMaliyeti * 100
```

---

## 7. İstatistiksel Formüller

### Standart Sapma
```excel
=STDSAPMA(ToplamTutar)
```

### Medyan Sipariş Tutarı
```excel
=ORTANCA(ToplamTutar)
```

### Yüzdelik Dilim (90. Persentil)
```excel
=YÜZDEBİRLİK(ToplamTutar; 0.9)
```

### Korelasyon (İndirim vs Satış)
```excel
=KORELASYON(IndirimTutari; ToplamTutar)
```

---

## 8. Dinamik Arama Formülleri

### Ürün Fiyatını Getirme
```excel
=DÜŞEYARA(UrunID; Urunler_Tablosu; 5; YANLIŞ)
```

### Müşteri Adını Getirme (INDEX-MATCH)
```excel
=İNDİS(Musteriler[Ad]; KAÇINCI(MusteriID; Musteriler[MusteriID]; 0)) & " " & 
 İNDİS(Musteriler[Soyad]; KAÇINCI(MusteriID; Musteriler[MusteriID]; 0))
```

### XLOOKUP (Office 365)
```excel
=XARA(MusteriID; Musteriler[MusteriID]; Musteriler[Ad] & " " & Musteriler[Soyad]; "Bulunamadı")
```

---

## 9. Koşullu Biçimlendirme Formülleri

### Ortalamanın Üstü (Yeşil Renk)
```excel
=ToplamTutar > ORTALAMA($I:$I)
```

### Son 30 Gün Satışları (Vurgulama)
```excel
=SiparisTarihi >= BUGÜN()-30
```

### Yüksek İade Oranı (Kırmızı)
```excel
=EĞERSAY(SiparisDurumu;"İade Edildi")/EĞERSAY(SiparisDurumu;"<>") > 0.15
```

---

## 10. Dashboard KPI Formülleri

### Sparkline (Mini Grafik)
```excel
-- Aylık ciro için sparkline
=MİNİGRAFİK.ÇİZGİ(AylıkCiroAralığı)
```

### Yıllık Büyüme Simgesi
```excel
=EĞER(BuyumeOrani>0; "📈 +" & METİN(BuyumeOrani;"#0.0") & "%";
  "📉 " & METİN(BuyumeOrani;"#0.0") & "%")
```

### Dinamik Başlık
```excel
="E-Ticaret Satış Raporu - " & METİN(BUGÜN();"GG.AA.YYYY")
```

---

## 💡 İpuçları

1. **Tablo Kullanın**: Verileri `Ctrl+T` ile tabloya dönüştürün. Formüller otomatik güncellenir.
2. **Adlandırılmış Aralıklar**: Sık kullanılan aralıklara isim verin (**Formüller** → **Ad Tanımla**)
3. **Veri Doğrulama**: Dropdown listeler için **Veri** → **Veri Doğrulama** kullanın
4. **Dizi Formülleri**: `Ctrl+Shift+Enter` ile onaylayın (Office 365'te otomatik)
5. **ETOPLAM vs ÇOKETOPLAM**: Çoklu kriterlerde ÇOKETOPLAM tercih edin
