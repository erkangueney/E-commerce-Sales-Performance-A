-- ============================================================
-- E-TİCARET SATIŞ ANALİZİ - VERİ YÜKLEME
-- Microsoft SQL Server - BULK INSERT
-- ============================================================

USE ETicaretSatisDB;
GO

-- ============================================================
-- 1. ÜRÜNLER VERİSİ YÜKLEME
-- ============================================================
BULK INSERT Urunler
FROM 'C:\Data\urunler.csv'  -- Dosya yolunu güncelleyin
WITH (
    FORMAT = 'CSV',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001',  -- UTF-8
    TABLOCK
);
GO

PRINT '✅ Ürünler tablosu yüklendi: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' kayıt';

-- ============================================================
-- 2. MÜŞTERİLER VERİSİ YÜKLEME
-- ============================================================
BULK INSERT Musteriler
FROM 'C:\Data\musteriler.csv'  -- Dosya yolunu güncelleyin
WITH (
    FORMAT = 'CSV',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    TABLOCK
);
GO

PRINT '✅ Müşteriler tablosu yüklendi: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' kayıt';

-- ============================================================
-- 3. SATIŞLAR VERİSİ YÜKLEME
-- ============================================================

-- Geçici tablo ile yükleme (SatisID otomatik arttığı için)
CREATE TABLE #TempSatislar (
    SiparisID NVARCHAR(10),
    SiparisTarihi DATE,
    MusteriID NVARCHAR(10),
    UrunID INT,
    KategoriAdi NVARCHAR(50),
    Miktar INT,
    BirimFiyat DECIMAL(10,2),
    IndirimTutari DECIMAL(10,2),
    ToplamTutar DECIMAL(12,2),
    OdemeYontemi NVARCHAR(30),
    KargoSirketi NVARCHAR(30),
    Bolge NVARCHAR(50),
    Sehir NVARCHAR(50),
    SiparisDurumu NVARCHAR(20),
    KampanyaID NVARCHAR(10),
    Yil INT,
    Ay INT,
    Ceyrek NVARCHAR(5)
);

BULK INSERT #TempSatislar
FROM 'C:\Data\satislar.csv'  -- Dosya yolunu güncelleyin
WITH (
    FORMAT = 'CSV',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    TABLOCK
);

-- Ana tabloya aktarma
INSERT INTO Satislar (
    SiparisID, SiparisTarihi, MusteriID, UrunID, KategoriAdi,
    Miktar, BirimFiyat, IndirimTutari, ToplamTutar,
    OdemeYontemi, KargoSirketi, Bolge, Sehir,
    SiparisDurumu, KampanyaID, Yil, Ay, Ceyrek
)
SELECT * FROM #TempSatislar;

DROP TABLE #TempSatislar;
GO

PRINT '✅ Satışlar tablosu yüklendi: ' + CAST(@@ROWCOUNT AS VARCHAR) + ' kayıt';

-- ============================================================
-- 4. BÖLGE HEDEFLER VERİSİ YÜKLEME
-- ============================================================
BULK INSERT BolgeHedefler
FROM 'C:\Data\bolge_hedefler.csv'  -- Dosya yolunu güncelleyin
WITH (
    FORMAT = 'CSV',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    TABLOCK
);
GO

PRINT '✅ Bölge hedefler tablosu yüklendi.';

-- ============================================================
-- 5. KAMPANYALAR VERİSİ YÜKLEME
-- ============================================================
BULK INSERT Kampanyalar
FROM 'C:\Data\kampanyalar.csv'  -- Dosya yolunu güncelleyin
WITH (
    FORMAT = 'CSV',
    FIELDTERMINATOR = ',',
    ROWTERMINATOR = '\n',
    FIRSTROW = 2,
    CODEPAGE = '65001',
    TABLOCK
);
GO

PRINT '✅ Kampanyalar tablosu yüklendi.';

-- ============================================================
-- VERİ DOĞRULAMA
-- ============================================================
SELECT 'Urunler' AS Tablo, COUNT(*) AS KayitSayisi FROM Urunler
UNION ALL
SELECT 'Musteriler', COUNT(*) FROM Musteriler
UNION ALL
SELECT 'Satislar', COUNT(*) FROM Satislar
UNION ALL
SELECT 'BolgeHedefler', COUNT(*) FROM BolgeHedefler
UNION ALL
SELECT 'Kampanyalar', COUNT(*) FROM Kampanyalar;
GO

-- ============================================================
-- ALTERNATIF: SSMS Import Wizard Kullanımı
-- ============================================================
/*
SSMS ile veri yüklemek için:
1. Veritabanına sağ tıklayın → Tasks → Import Data
2. Data source: Flat File Source
3. CSV dosyanızı seçin
4. Encoding: UTF-8 (65001)
5. Hedef tabloyu seçin
6. Column mappings'i kontrol edin
7. Finish
*/
