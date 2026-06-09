-- ============================================================
-- E-TİCARET SATIŞ ANALİZİ - STORED PROCEDURE'LER
-- Microsoft SQL Server
-- ============================================================

USE ETicaretSatisDB;
GO

-- ============================================================
-- 1. DÖNEMSEL SATIŞ RAPORU
-- ============================================================
CREATE OR ALTER PROCEDURE sp_DonemselSatisRaporu
    @BaslangicTarihi DATE,
    @BitisTarihi DATE,
    @Bolge NVARCHAR(50) = NULL
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        'Dönem Özeti' AS RaporTipi,
        COUNT(DISTINCT SiparisID) AS ToplamSiparis,
        COUNT(DISTINCT MusteriID) AS AktifMusteri,
        SUM(Miktar) AS SatilanAdet,
        FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
        FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparis,
        FORMAT(SUM(IndirimTutari), 'N2') AS ToplamIndirim
    FROM Satislar
    WHERE SiparisTarihi BETWEEN @BaslangicTarihi AND @BitisTarihi
      AND SiparisDurumu = 'Tamamlandı'
      AND (@Bolge IS NULL OR Bolge = @Bolge);
    
    -- Kategori detayı
    SELECT 
        KategoriAdi,
        COUNT(DISTINCT SiparisID) AS SiparisSayisi,
        SUM(Miktar) AS Adet,
        FORMAT(SUM(ToplamTutar), 'N2') AS Ciro,
        FORMAT(SUM(ToplamTutar) * 100.0 / 
            (SELECT SUM(ToplamTutar) FROM Satislar 
             WHERE SiparisTarihi BETWEEN @BaslangicTarihi AND @BitisTarihi
             AND SiparisDurumu = 'Tamamlandı'
             AND (@Bolge IS NULL OR Bolge = @Bolge)), 'N1') + '%' AS CiroPayi
    FROM Satislar
    WHERE SiparisTarihi BETWEEN @BaslangicTarihi AND @BitisTarihi
      AND SiparisDurumu = 'Tamamlandı'
      AND (@Bolge IS NULL OR Bolge = @Bolge)
    GROUP BY KategoriAdi
    ORDER BY SUM(ToplamTutar) DESC;
END;
GO

-- Kullanım: EXEC sp_DonemselSatisRaporu '2024-01-01', '2024-12-31', 'Marmara'

-- ============================================================
-- 2. MÜŞTERİ DETAY RAPORU
-- ============================================================
CREATE OR ALTER PROCEDURE sp_MusteriDetayRaporu
    @MusteriID NVARCHAR(10)
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Müşteri bilgileri
    SELECT 
        m.MusteriID,
        m.Ad + ' ' + m.Soyad AS AdSoyad,
        m.Email,
        m.Sehir,
        m.Bolge,
        m.MusteriSegmenti,
        m.KayitTarihi,
        DATEDIFF(DAY, m.KayitTarihi, GETDATE()) AS UyelikGunSayisi
    FROM Musteriler m
    WHERE m.MusteriID = @MusteriID;
    
    -- Alışveriş özeti
    SELECT 
        COUNT(DISTINCT SiparisID) AS ToplamSiparis,
        SUM(Miktar) AS ToplamAdet,
        FORMAT(SUM(ToplamTutar), 'N2') AS ToplamHarcama,
        FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparis,
        MIN(SiparisTarihi) AS IlkAlisveris,
        MAX(SiparisTarihi) AS SonAlisveris,
        DATEDIFF(DAY, MAX(SiparisTarihi), GETDATE()) AS GunOnceSonAlisveris
    FROM Satislar
    WHERE MusteriID = @MusteriID AND SiparisDurumu = 'Tamamlandı';
    
    -- Favori kategoriler
    SELECT TOP 5
        KategoriAdi,
        COUNT(*) AS AlimSayisi,
        FORMAT(SUM(ToplamTutar), 'N2') AS KategoriHarcamasi
    FROM Satislar
    WHERE MusteriID = @MusteriID AND SiparisDurumu = 'Tamamlandı'
    GROUP BY KategoriAdi
    ORDER BY SUM(ToplamTutar) DESC;
    
    -- Son 10 sipariş
    SELECT TOP 10
        SiparisID,
        SiparisTarihi,
        KategoriAdi,
        Miktar,
        FORMAT(ToplamTutar, 'N2') AS Tutar,
        SiparisDurumu
    FROM Satislar
    WHERE MusteriID = @MusteriID
    ORDER BY SiparisTarihi DESC;
END;
GO

-- ============================================================
-- 3. STOK UYARI RAPORU
-- ============================================================
CREATE OR ALTER PROCEDURE sp_StokUyariRaporu
    @MinStokSeviyesi INT = 50
AS
BEGIN
    SET NOCOUNT ON;
    
    SELECT 
        u.UrunID,
        u.UrunAdi,
        u.KategoriAdi,
        u.StokMiktari AS MevcutStok,
        ISNULL(son30.SatilanAdet, 0) AS Son30GunSatis,
        CASE 
            WHEN ISNULL(son30.SatilanAdet, 0) > 0 
            THEN CAST(u.StokMiktari / (son30.SatilanAdet / 30.0) AS INT)
            ELSE 999
        END AS TahminiKalanGun,
        CASE 
            WHEN u.StokMiktari <= @MinStokSeviyesi THEN '🔴 Kritik'
            WHEN u.StokMiktari <= @MinStokSeviyesi * 2 THEN '🟡 Düşük'
            ELSE '🟢 Yeterli'
        END AS StokDurumu
    FROM Urunler u
    LEFT JOIN (
        SELECT UrunID, SUM(Miktar) AS SatilanAdet
        FROM Satislar
        WHERE SiparisTarihi >= DATEADD(DAY, -30, '2025-12-31')
          AND SiparisDurumu = 'Tamamlandı'
        GROUP BY UrunID
    ) son30 ON u.UrunID = son30.UrunID
    WHERE u.StokMiktari <= @MinStokSeviyesi * 2
    ORDER BY u.StokMiktari ASC;
END;
GO

-- ============================================================
-- 4. KPI DASHBOARD STORED PROCEDURE
-- ============================================================
CREATE OR ALTER PROCEDURE sp_KPIDashboard
    @Yil INT = 2025
AS
BEGIN
    SET NOCOUNT ON;
    
    -- Ana KPI'lar
    SELECT 
        FORMAT(SUM(ToplamTutar), 'N0') AS ToplamCiro,
        COUNT(DISTINCT SiparisID) AS SiparisSayisi,
        COUNT(DISTINCT MusteriID) AS AktifMusteri,
        FORMAT(AVG(ToplamTutar), 'N0') AS OrtSiparis,
        FORMAT(SUM(IndirimTutari), 'N0') AS ToplamIndirim,
        FORMAT(SUM(CASE WHEN SiparisDurumu = 'İade Edildi' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS IadeOrani,
        FORMAT(SUM(CASE WHEN SiparisDurumu = 'İptal' THEN 1.0 ELSE 0 END) * 100.0 / COUNT(*), 'N1') + '%' AS IptalOrani
    FROM Satislar
    WHERE Yil = @Yil;
    
    -- Önceki yıl ile karşılaştırma
    SELECT 
        'Bu Yıl' AS Donem,
        FORMAT(SUM(CASE WHEN Yil = @Yil THEN ToplamTutar ELSE 0 END), 'N0') AS Ciro,
        COUNT(DISTINCT CASE WHEN Yil = @Yil THEN SiparisID END) AS Siparis,
        'Önceki Yıl' AS OncekiDonem,
        FORMAT(SUM(CASE WHEN Yil = @Yil - 1 THEN ToplamTutar ELSE 0 END), 'N0') AS OncekiCiro,
        COUNT(DISTINCT CASE WHEN Yil = @Yil - 1 THEN SiparisID END) AS OncekiSiparis,
        FORMAT((SUM(CASE WHEN Yil = @Yil THEN ToplamTutar ELSE 0 END) - 
                SUM(CASE WHEN Yil = @Yil - 1 THEN ToplamTutar ELSE 0 END)) * 100.0 /
                NULLIF(SUM(CASE WHEN Yil = @Yil - 1 THEN ToplamTutar ELSE 0 END), 0), 'N1') + '%' AS BuyumeOrani
    FROM Satislar
    WHERE SiparisDurumu = 'Tamamlandı';
END;
GO

-- Kullanım örnekleri:
-- EXEC sp_DonemselSatisRaporu '2025-01-01', '2025-12-31'
-- EXEC sp_DonemselSatisRaporu '2025-01-01', '2025-03-31', 'Marmara'
-- EXEC sp_MusteriDetayRaporu 'M001'
-- EXEC sp_StokUyariRaporu 100
-- EXEC sp_KPIDashboard 2025

PRINT '✅ Stored procedure''ler başarıyla oluşturuldu.';
GO
