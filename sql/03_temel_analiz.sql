-- ============================================================
-- E-TİCARET SATIŞ ANALİZİ - TEMEL ANALİZ SORGULARI
-- Microsoft SQL Server
-- ============================================================

USE ETicaretSatisDB;
GO

-- ============================================================
-- A. GENEL SATIŞ METRİKLERİ
-- ============================================================

-- 1. Toplam Satış Özeti
SELECT 
    COUNT(DISTINCT SiparisID) AS ToplamSiparisSayisi,
    COUNT(*) AS ToplamSatirSayisi,
    SUM(Miktar) AS ToplamSatilanAdet,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtalamaSiparisTutari,
    FORMAT(SUM(IndirimTutari), 'N2') AS ToplamIndirim,
    COUNT(DISTINCT MusteriID) AS BenzersizMusteriSayisi
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı';

-- 2. Yıl Bazlı Karşılaştırma
SELECT 
    Yil,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparisTutari,
    COUNT(DISTINCT MusteriID) AS AktifMusteri
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY Yil
ORDER BY Yil;

-- 3. Aylık Satış Trendi
SELECT 
    Yil,
    Ay,
    FORMAT(SUM(ToplamTutar), 'N2') AS AylikCiro,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparisTutari,
    -- Önceki aya göre büyüme
    LAG(SUM(ToplamTutar)) OVER (ORDER BY Yil, Ay) AS OncekiAyCiro,
    CASE 
        WHEN LAG(SUM(ToplamTutar)) OVER (ORDER BY Yil, Ay) > 0 
        THEN FORMAT((SUM(ToplamTutar) - LAG(SUM(ToplamTutar)) OVER (ORDER BY Yil, Ay)) * 100.0 
             / LAG(SUM(ToplamTutar)) OVER (ORDER BY Yil, Ay), 'N1') + '%'
        ELSE 'N/A'
    END AS AylikBuyume
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY Yil, Ay
ORDER BY Yil, Ay;

-- 4. Çeyreklik Satış Performansı
SELECT 
    Yil,
    Ceyrek,
    FORMAT(SUM(ToplamTutar), 'N2') AS CeyreklikCiro,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    SUM(Miktar) AS SatilanAdet,
    FORMAT(SUM(IndirimTutari), 'N2') AS ToplamIndirim,
    FORMAT(SUM(IndirimTutari) * 100.0 / SUM(ToplamTutar + IndirimTutari), 'N1') + '%' AS IndirimOrani
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY Yil, Ceyrek
ORDER BY Yil, Ceyrek;

-- ============================================================
-- B. KATEGORİ ANALİZİ
-- ============================================================

-- 5. Kategori Bazlı Satış Performansı
SELECT 
    KategoriAdi,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    SUM(Miktar) AS SatilanAdet,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(SUM(ToplamTutar) * 100.0 / (SELECT SUM(ToplamTutar) FROM Satislar WHERE SiparisDurumu = 'Tamamlandı'), 'N1') + '%' AS CiroPayi,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparisTutari,
    RANK() OVER (ORDER BY SUM(ToplamTutar) DESC) AS CiroSiralamasi
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY KategoriAdi
ORDER BY SUM(ToplamTutar) DESC;

-- 6. Kategori Bazlı Aylık Trend
SELECT 
    KategoriAdi,
    Yil,
    Ay,
    FORMAT(SUM(ToplamTutar), 'N2') AS AylikCiro,
    SUM(Miktar) AS SatilanAdet
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY KategoriAdi, Yil, Ay
ORDER BY KategoriAdi, Yil, Ay;

-- ============================================================
-- C. ÜRÜN ANALİZİ
-- ============================================================

-- 7. En Çok Satan 10 Ürün (Ciro Bazlı)
SELECT TOP 10
    s.UrunID,
    u.UrunAdi,
    u.KategoriAdi,
    SUM(s.Miktar) AS ToplamSatilanAdet,
    FORMAT(SUM(s.ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(SUM(s.ToplamTutar - (u.Maliyet * s.Miktar)), 'N2') AS BrutKar,
    FORMAT((SUM(s.ToplamTutar - (u.Maliyet * s.Miktar))) * 100.0 / SUM(s.ToplamTutar), 'N1') + '%' AS KarMarji
FROM Satislar s
INNER JOIN Urunler u ON s.UrunID = u.UrunID
WHERE s.SiparisDurumu = 'Tamamlandı'
GROUP BY s.UrunID, u.UrunAdi, u.KategoriAdi
ORDER BY SUM(s.ToplamTutar) DESC;

-- 8. En Çok Satan 10 Ürün (Adet Bazlı)
SELECT TOP 10
    s.UrunID,
    u.UrunAdi,
    u.KategoriAdi,
    SUM(s.Miktar) AS ToplamSatilanAdet,
    FORMAT(SUM(s.ToplamTutar), 'N2') AS ToplamCiro,
    COUNT(DISTINCT s.MusteriID) AS BenzersizMusteri
FROM Satislar s
INNER JOIN Urunler u ON s.UrunID = u.UrunID
WHERE s.SiparisDurumu = 'Tamamlandı'
GROUP BY s.UrunID, u.UrunAdi, u.KategoriAdi
ORDER BY SUM(s.Miktar) DESC;

-- 9. Ürün Bazlı Kârlılık Analizi
SELECT 
    u.UrunAdi,
    u.KategoriAdi,
    u.BirimFiyat,
    u.Maliyet,
    u.KarMarji,
    u.KarMarjiYuzdesi,
    SUM(s.Miktar) AS ToplamSatilan,
    FORMAT(SUM(s.ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(SUM(s.ToplamTutar - (u.Maliyet * s.Miktar)), 'N2') AS ToplamKar
FROM Urunler u
LEFT JOIN Satislar s ON u.UrunID = s.UrunID AND s.SiparisDurumu = 'Tamamlandı'
GROUP BY u.UrunAdi, u.KategoriAdi, u.BirimFiyat, u.Maliyet, u.KarMarji, u.KarMarjiYuzdesi
ORDER BY SUM(s.ToplamTutar - (u.Maliyet * s.Miktar)) DESC;

-- ============================================================
-- D. BÖLGE ANALİZİ
-- ============================================================

-- 10. Bölge Bazlı Satış Performansı
SELECT 
    Bolge,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    COUNT(DISTINCT MusteriID) AS AktifMusteri,
    SUM(Miktar) AS SatilanAdet,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparisTutari,
    FORMAT(SUM(ToplamTutar) * 100.0 / (SELECT SUM(ToplamTutar) FROM Satislar WHERE SiparisDurumu = 'Tamamlandı'), 'N1') + '%' AS CiroPayi
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY Bolge
ORDER BY SUM(ToplamTutar) DESC;

-- 11. Şehir Bazlı En Çok Satış Yapılan 15 Şehir
SELECT TOP 15
    Sehir,
    Bolge,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparisTutari
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY Sehir, Bolge
ORDER BY SUM(ToplamTutar) DESC;

-- ============================================================
-- E. ÖDEME VE KARGO ANALİZİ
-- ============================================================

-- 12. Ödeme Yöntemi Analizi
SELECT 
    OdemeYontemi,
    COUNT(*) AS KullanimSayisi,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparisTutari,
    FORMAT(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Satislar WHERE SiparisDurumu = 'Tamamlandı'), 'N1') + '%' AS KullanimOrani
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY OdemeYontemi
ORDER BY COUNT(*) DESC;

-- 13. Kargo Şirketi Performansı
SELECT 
    KargoSirketi,
    COUNT(DISTINCT SiparisID) AS TasinanSiparis,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    SUM(CASE WHEN SiparisDurumu = 'İade Edildi' THEN 1 ELSE 0 END) AS IadeSayisi,
    FORMAT(SUM(CASE WHEN SiparisDurumu = 'İade Edildi' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS IadeOrani
FROM Satislar
GROUP BY KargoSirketi
ORDER BY COUNT(DISTINCT SiparisID) DESC;

-- ============================================================
-- F. SİPARİŞ DURUMU ANALİZİ
-- ============================================================

-- 14. Sipariş Durumu Dağılımı
SELECT 
    SiparisDurumu,
    COUNT(*) AS Sayi,
    FORMAT(SUM(ToplamTutar), 'N2') AS Tutar,
    FORMAT(COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Satislar), 'N1') + '%' AS Oran
FROM Satislar
GROUP BY SiparisDurumu
ORDER BY COUNT(*) DESC;

-- 15. İade Analizi - Kategori Bazlı
SELECT 
    KategoriAdi,
    COUNT(*) AS ToplamSatis,
    SUM(CASE WHEN SiparisDurumu = 'İade Edildi' THEN 1 ELSE 0 END) AS IadeSayisi,
    FORMAT(SUM(CASE WHEN SiparisDurumu = 'İade Edildi' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS IadeOrani,
    FORMAT(SUM(CASE WHEN SiparisDurumu = 'İade Edildi' THEN ToplamTutar ELSE 0 END), 'N2') AS IadeTutari
FROM Satislar
GROUP BY KategoriAdi
ORDER BY SUM(CASE WHEN SiparisDurumu = 'İade Edildi' THEN 1.0 ELSE 0 END) / COUNT(*) DESC;

PRINT '✅ Temel analiz sorguları tamamlandı.';
GO
