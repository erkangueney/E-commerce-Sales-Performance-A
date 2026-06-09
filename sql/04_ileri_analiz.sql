-- ============================================================
-- E-TİCARET SATIŞ ANALİZİ - İLERİ DÜZEY ANALİZ SORGULARI
-- Microsoft SQL Server
-- ============================================================

USE ETicaretSatisDB;
GO

-- ============================================================
-- A. MÜŞTERİ SEGMENTASYONU (RFM ANALİZİ)
-- ============================================================

-- RFM (Recency, Frequency, Monetary) Analizi
WITH RFM_Base AS (
    SELECT 
        MusteriID,
        DATEDIFF(DAY, MAX(SiparisTarihi), '2025-12-31') AS Recency,
        COUNT(DISTINCT SiparisID) AS Frequency,
        SUM(ToplamTutar) AS Monetary
    FROM Satislar
    WHERE SiparisDurumu = 'Tamamlandı'
    GROUP BY MusteriID
),
RFM_Scores AS (
    SELECT 
        MusteriID,
        Recency,
        Frequency,
        Monetary,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R_Score,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F_Score,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M_Score
    FROM RFM_Base
)
SELECT 
    MusteriID,
    Recency AS GunOnceSonAlisveris,
    Frequency AS SiparisSayisi,
    FORMAT(Monetary, 'N2') AS ToplamHarcama,
    R_Score,
    F_Score,
    M_Score,
    CAST(R_Score AS VARCHAR) + CAST(F_Score AS VARCHAR) + CAST(M_Score AS VARCHAR) AS RFM_Skor,
    CASE 
        WHEN R_Score >= 4 AND F_Score >= 4 AND M_Score >= 4 THEN 'Şampiyon Müşteri'
        WHEN R_Score >= 3 AND F_Score >= 3 AND M_Score >= 3 THEN 'Sadık Müşteri'
        WHEN R_Score >= 4 AND F_Score <= 2 THEN 'Yeni Müşteri'
        WHEN R_Score <= 2 AND F_Score >= 3 THEN 'Risk Altında'
        WHEN R_Score <= 2 AND F_Score <= 2 AND M_Score >= 3 THEN 'Kaybedilen Değerli'
        WHEN R_Score <= 2 AND F_Score <= 2 THEN 'Kayıp Müşteri'
        WHEN R_Score >= 3 AND M_Score >= 3 THEN 'Potansiyel Sadık'
        ELSE 'Diğer'
    END AS MusteriSegmenti
FROM RFM_Scores
ORDER BY Monetary DESC;

-- RFM Segment Özeti
WITH RFM_Base AS (
    SELECT 
        MusteriID,
        DATEDIFF(DAY, MAX(SiparisTarihi), '2025-12-31') AS Recency,
        COUNT(DISTINCT SiparisID) AS Frequency,
        SUM(ToplamTutar) AS Monetary
    FROM Satislar WHERE SiparisDurumu = 'Tamamlandı'
    GROUP BY MusteriID
),
RFM_Scores AS (
    SELECT *,
        NTILE(5) OVER (ORDER BY Recency DESC) AS R,
        NTILE(5) OVER (ORDER BY Frequency ASC) AS F,
        NTILE(5) OVER (ORDER BY Monetary ASC) AS M
    FROM RFM_Base
),
RFM_Segments AS (
    SELECT *,
        CASE 
            WHEN R >= 4 AND F >= 4 AND M >= 4 THEN 'Şampiyon'
            WHEN R >= 3 AND F >= 3 AND M >= 3 THEN 'Sadık'
            WHEN R >= 4 AND F <= 2 THEN 'Yeni'
            WHEN R <= 2 AND F >= 3 THEN 'Risk Altında'
            WHEN R <= 2 AND F <= 2 AND M >= 3 THEN 'Kaybedilen Değerli'
            WHEN R <= 2 AND F <= 2 THEN 'Kayıp'
            ELSE 'Potansiyel'
        END AS Segment
    FROM RFM_Scores
)
SELECT 
    Segment,
    COUNT(*) AS MusteriSayisi,
    FORMAT(AVG(CAST(Monetary AS FLOAT)), 'N2') AS OrtHarcama,
    FORMAT(AVG(CAST(Frequency AS FLOAT)), 'N1') AS OrtSiparis,
    FORMAT(AVG(CAST(Recency AS FLOAT)), 'N0') AS OrtRecency
FROM RFM_Segments
GROUP BY Segment
ORDER BY AVG(Monetary) DESC;

-- ============================================================
-- B. KOHORT ANALİZİ (MÜŞTERİ TUTMA)
-- ============================================================

-- Müşteri ilk alışveriş ayına göre kohort analizi
WITH FirstPurchase AS (
    SELECT 
        MusteriID,
        MIN(SiparisTarihi) AS IlkAlisveris,
        DATEFROMPARTS(YEAR(MIN(SiparisTarihi)), MONTH(MIN(SiparisTarihi)), 1) AS KohortAy
    FROM Satislar
    WHERE SiparisDurumu = 'Tamamlandı'
    GROUP BY MusteriID
),
CohortData AS (
    SELECT 
        fp.KohortAy,
        DATEFROMPARTS(YEAR(s.SiparisTarihi), MONTH(s.SiparisTarihi), 1) AS SatisAy,
        s.MusteriID,
        DATEDIFF(MONTH, fp.KohortAy, DATEFROMPARTS(YEAR(s.SiparisTarihi), MONTH(s.SiparisTarihi), 1)) AS AyFarki
    FROM Satislar s
    INNER JOIN FirstPurchase fp ON s.MusteriID = fp.MusteriID
    WHERE s.SiparisDurumu = 'Tamamlandı'
)
SELECT 
    FORMAT(KohortAy, 'yyyy-MM') AS KohortAy,
    COUNT(DISTINCT CASE WHEN AyFarki = 0 THEN MusteriID END) AS Ay0,
    COUNT(DISTINCT CASE WHEN AyFarki = 1 THEN MusteriID END) AS Ay1,
    COUNT(DISTINCT CASE WHEN AyFarki = 2 THEN MusteriID END) AS Ay2,
    COUNT(DISTINCT CASE WHEN AyFarki = 3 THEN MusteriID END) AS Ay3,
    COUNT(DISTINCT CASE WHEN AyFarki = 6 THEN MusteriID END) AS Ay6,
    COUNT(DISTINCT CASE WHEN AyFarki = 12 THEN MusteriID END) AS Ay12
FROM CohortData
GROUP BY KohortAy
ORDER BY KohortAy;

-- ============================================================
-- C. SEPET ANALİZİ (MARKET BASKET)
-- ============================================================

-- Birlikte satılan ürünler
WITH SiparisUrunleri AS (
    SELECT DISTINCT SiparisID, UrunID
    FROM Satislar
    WHERE SiparisDurumu = 'Tamamlandı'
)
SELECT TOP 20
    u1.UrunAdi AS Urun1,
    u2.UrunAdi AS Urun2,
    COUNT(*) AS BirlikteAlimSayisi,
    FORMAT(COUNT(*) * 100.0 / (SELECT COUNT(DISTINCT SiparisID) FROM Satislar WHERE SiparisDurumu = 'Tamamlandı'), 'N2') + '%' AS DesktekOrani
FROM SiparisUrunleri a
INNER JOIN SiparisUrunleri b ON a.SiparisID = b.SiparisID AND a.UrunID < b.UrunID
INNER JOIN Urunler u1 ON a.UrunID = u1.UrunID
INNER JOIN Urunler u2 ON b.UrunID = u2.UrunID
GROUP BY u1.UrunAdi, u2.UrunAdi
HAVING COUNT(*) >= 5
ORDER BY COUNT(*) DESC;

-- Kategori bazlı cross-selling analizi
WITH SiparisKategorileri AS (
    SELECT DISTINCT SiparisID, KategoriAdi
    FROM Satislar
    WHERE SiparisDurumu = 'Tamamlandı'
)
SELECT 
    a.KategoriAdi AS Kategori1,
    b.KategoriAdi AS Kategori2,
    COUNT(*) AS BirlikteAlimSayisi
FROM SiparisKategorileri a
INNER JOIN SiparisKategorileri b ON a.SiparisID = b.SiparisID AND a.KategoriAdi < b.KategoriAdi
GROUP BY a.KategoriAdi, b.KategoriAdi
ORDER BY COUNT(*) DESC;

-- ============================================================
-- D. HEDEF KARŞILAŞTIRMA ANALİZİ
-- ============================================================

-- Bölge bazlı hedef gerçekleşme analizi (2024)
SELECT 
    bh.BolgeAdi,
    -- Q1 2024
    FORMAT(bh.HedefQ1_2024, 'N0') AS HedefQ1,
    FORMAT(ISNULL(q1.Gerceklesen, 0), 'N0') AS GerQ1,
    FORMAT(ISNULL(q1.Gerceklesen * 100.0 / NULLIF(bh.HedefQ1_2024, 0), 0), 'N1') + '%' AS BasQ1,
    -- Q2 2024
    FORMAT(bh.HedefQ2_2024, 'N0') AS HedefQ2,
    FORMAT(ISNULL(q2.Gerceklesen, 0), 'N0') AS GerQ2,
    FORMAT(ISNULL(q2.Gerceklesen * 100.0 / NULLIF(bh.HedefQ2_2024, 0), 0), 'N1') + '%' AS BasQ2,
    -- Q3 2024
    FORMAT(bh.HedefQ3_2024, 'N0') AS HedefQ3,
    FORMAT(ISNULL(q3.Gerceklesen, 0), 'N0') AS GerQ3,
    FORMAT(ISNULL(q3.Gerceklesen * 100.0 / NULLIF(bh.HedefQ3_2024, 0), 0), 'N1') + '%' AS BasQ3,
    -- Q4 2024
    FORMAT(bh.HedefQ4_2024, 'N0') AS HedefQ4,
    FORMAT(ISNULL(q4.Gerceklesen, 0), 'N0') AS GerQ4,
    FORMAT(ISNULL(q4.Gerceklesen * 100.0 / NULLIF(bh.HedefQ4_2024, 0), 0), 'N1') + '%' AS BasQ4
FROM BolgeHedefler bh
LEFT JOIN (SELECT Bolge, SUM(ToplamTutar) AS Gerceklesen FROM Satislar WHERE Yil=2024 AND Ceyrek='Q1' AND SiparisDurumu='Tamamlandı' GROUP BY Bolge) q1 ON bh.BolgeAdi = q1.Bolge
LEFT JOIN (SELECT Bolge, SUM(ToplamTutar) AS Gerceklesen FROM Satislar WHERE Yil=2024 AND Ceyrek='Q2' AND SiparisDurumu='Tamamlandı' GROUP BY Bolge) q2 ON bh.BolgeAdi = q2.Bolge
LEFT JOIN (SELECT Bolge, SUM(ToplamTutar) AS Gerceklesen FROM Satislar WHERE Yil=2024 AND Ceyrek='Q3' AND SiparisDurumu='Tamamlandı' GROUP BY Bolge) q3 ON bh.BolgeAdi = q3.Bolge
LEFT JOIN (SELECT Bolge, SUM(ToplamTutar) AS Gerceklesen FROM Satislar WHERE Yil=2024 AND Ceyrek='Q4' AND SiparisDurumu='Tamamlandı' GROUP BY Bolge) q4 ON bh.BolgeAdi = q4.Bolge
ORDER BY bh.BolgeAdi;

-- ============================================================
-- E. KAMPANYA ETKİ ANALİZİ
-- ============================================================

-- Kampanya performansı
SELECT 
    k.KampanyaID,
    k.KampanyaAdi,
    k.KampanyaTipi,
    FORMAT(k.IndirimOrani, 'N0') + '%' AS IndirimOrani,
    COUNT(DISTINCT s.SiparisID) AS SiparisSayisi,
    FORMAT(SUM(s.ToplamTutar), 'N2') AS KampanyaCirosu,
    FORMAT(SUM(s.IndirimTutari), 'N2') AS YapilanIndirim,
    FORMAT(AVG(s.ToplamTutar), 'N2') AS OrtSiparisTutari
FROM Kampanyalar k
LEFT JOIN Satislar s ON s.KampanyaID = k.KampanyaID AND s.SiparisDurumu = 'Tamamlandı'
GROUP BY k.KampanyaID, k.KampanyaAdi, k.KampanyaTipi, k.IndirimOrani
ORDER BY SUM(s.ToplamTutar) DESC;

-- Kampanyalı vs Kampanyasız satış karşılaştırması
SELECT 
    CASE WHEN KampanyaID != 'Yok' THEN 'Kampanyalı' ELSE 'Kampanyasız' END AS SatisTipi,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    FORMAT(SUM(ToplamTutar), 'N2') AS ToplamCiro,
    FORMAT(AVG(ToplamTutar), 'N2') AS OrtSiparisTutari,
    FORMAT(AVG(CAST(Miktar AS FLOAT)), 'N1') AS OrtUrunAdedi
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY CASE WHEN KampanyaID != 'Yok' THEN 'Kampanyalı' ELSE 'Kampanyasız' END;

-- ============================================================
-- F. HAREKETLI ORTALAMA VE TREND ANALİZİ
-- ============================================================

-- 3 Aylık Hareketli Ortalama
WITH AylikCiro AS (
    SELECT 
        Yil,
        Ay,
        SUM(ToplamTutar) AS AylikToplam
    FROM Satislar
    WHERE SiparisDurumu = 'Tamamlandı'
    GROUP BY Yil, Ay
)
SELECT 
    Yil,
    Ay,
    FORMAT(AylikToplam, 'N2') AS AylikCiro,
    FORMAT(AVG(AylikToplam) OVER (ORDER BY Yil, Ay ROWS BETWEEN 2 PRECEDING AND CURRENT ROW), 'N2') AS HareketliOrt3Ay,
    FORMAT(AVG(AylikToplam) OVER (ORDER BY Yil, Ay ROWS BETWEEN 5 PRECEDING AND CURRENT ROW), 'N2') AS HareketliOrt6Ay,
    FORMAT(SUM(AylikToplam) OVER (ORDER BY Yil, Ay), 'N2') AS KumulatifToplam
FROM AylikCiro
ORDER BY Yil, Ay;

-- ============================================================
-- G. PARETO ANALİZİ (80/20 KURALI)
-- ============================================================

-- Müşteri bazlı Pareto analizi
WITH MusteriCiro AS (
    SELECT 
        MusteriID,
        SUM(ToplamTutar) AS ToplamHarcama,
        ROW_NUMBER() OVER (ORDER BY SUM(ToplamTutar) DESC) AS Sira
    FROM Satislar
    WHERE SiparisDurumu = 'Tamamlandı'
    GROUP BY MusteriID
),
ToplamBilgi AS (
    SELECT 
        COUNT(*) AS ToplamMusteri,
        SUM(ToplamHarcama) AS GenelToplam
    FROM MusteriCiro
)
SELECT 
    mc.Sira,
    mc.MusteriID,
    FORMAT(mc.ToplamHarcama, 'N2') AS ToplamHarcama,
    FORMAT(mc.Sira * 100.0 / tb.ToplamMusteri, 'N1') + '%' AS MusteriYuzdesi,
    FORMAT(SUM(mc.ToplamHarcama) OVER (ORDER BY mc.Sira) * 100.0 / tb.GenelToplam, 'N1') + '%' AS KumulatifCiroYuzdesi
FROM MusteriCiro mc
CROSS JOIN ToplamBilgi tb
ORDER BY mc.Sira;

-- Ürün bazlı Pareto analizi
WITH UrunCiro AS (
    SELECT 
        s.UrunID,
        u.UrunAdi,
        SUM(s.ToplamTutar) AS ToplamCiro,
        ROW_NUMBER() OVER (ORDER BY SUM(s.ToplamTutar) DESC) AS Sira
    FROM Satislar s
    INNER JOIN Urunler u ON s.UrunID = u.UrunID
    WHERE s.SiparisDurumu = 'Tamamlandı'
    GROUP BY s.UrunID, u.UrunAdi
)
SELECT 
    Sira,
    UrunAdi,
    FORMAT(ToplamCiro, 'N2') AS ToplamCiro,
    FORMAT(SUM(ToplamCiro) OVER (ORDER BY Sira) * 100.0 / SUM(ToplamCiro) OVER (), 'N1') + '%' AS KumulatifYuzde
FROM UrunCiro
ORDER BY Sira;

PRINT '✅ İleri düzey analiz sorguları tamamlandı.';
GO
