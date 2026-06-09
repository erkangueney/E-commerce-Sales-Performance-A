-- ============================================================
-- E-TİCARET SATIŞ ANALİZİ - VERİTABANI OLUŞTURMA
-- Microsoft SQL Server
-- ============================================================

-- Veritabanı oluşturma
CREATE DATABASE ETicaretSatisDB;
GO

USE ETicaretSatisDB;
GO

-- ============================================================
-- TABLO OLUŞTURMA
-- ============================================================

-- 1. Ürünler Tablosu
CREATE TABLE Urunler (
    UrunID INT PRIMARY KEY,
    UrunAdi NVARCHAR(100) NOT NULL,
    KategoriID INT NOT NULL,
    KategoriAdi NVARCHAR(50) NOT NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,
    Maliyet DECIMAL(10,2) NOT NULL,
    StokMiktari INT DEFAULT 0,
    TedarikciID NVARCHAR(10),
    KarMarji AS (BirimFiyat - Maliyet), -- Hesaplanan sütun
    KarMarjiYuzdesi AS (CAST((BirimFiyat - Maliyet) * 100.0 / BirimFiyat AS DECIMAL(5,2))) -- Hesaplanan sütun
);
GO

-- 2. Müşteriler Tablosu
CREATE TABLE Musteriler (
    MusteriID NVARCHAR(10) PRIMARY KEY,
    Ad NVARCHAR(50) NOT NULL,
    Soyad NVARCHAR(50) NOT NULL,
    Email NVARCHAR(100),
    Telefon NVARCHAR(15),
    Sehir NVARCHAR(50),
    Bolge NVARCHAR(50),
    KayitTarihi DATE,
    MusteriSegmenti NVARCHAR(20),
    Cinsiyet NVARCHAR(10),
    DogumTarihi DATE,
    Yas AS (DATEDIFF(YEAR, DogumTarihi, GETDATE())) -- Hesaplanan sütun
);
GO

-- 3. Satışlar Tablosu
CREATE TABLE Satislar (
    SatisID INT IDENTITY(1,1) PRIMARY KEY,
    SiparisID NVARCHAR(10) NOT NULL,
    SiparisTarihi DATE NOT NULL,
    MusteriID NVARCHAR(10) NOT NULL,
    UrunID INT NOT NULL,
    KategoriAdi NVARCHAR(50),
    Miktar INT NOT NULL,
    BirimFiyat DECIMAL(10,2) NOT NULL,
    IndirimTutari DECIMAL(10,2) DEFAULT 0,
    ToplamTutar DECIMAL(12,2) NOT NULL,
    OdemeYontemi NVARCHAR(30),
    KargoSirketi NVARCHAR(30),
    Bolge NVARCHAR(50),
    Sehir NVARCHAR(50),
    SiparisDurumu NVARCHAR(20),
    KampanyaID NVARCHAR(10),
    Yil INT,
    Ay INT,
    Ceyrek NVARCHAR(5),
    FOREIGN KEY (MusteriID) REFERENCES Musteriler(MusteriID),
    FOREIGN KEY (UrunID) REFERENCES Urunler(UrunID)
);
GO

-- 4. Bölge Hedefler Tablosu
CREATE TABLE BolgeHedefler (
    BolgeID NVARCHAR(5) PRIMARY KEY,
    BolgeAdi NVARCHAR(50) NOT NULL,
    HedefQ1_2024 DECIMAL(12,2),
    HedefQ2_2024 DECIMAL(12,2),
    HedefQ3_2024 DECIMAL(12,2),
    HedefQ4_2024 DECIMAL(12,2),
    HedefQ1_2025 DECIMAL(12,2),
    HedefQ2_2025 DECIMAL(12,2),
    HedefQ3_2025 DECIMAL(12,2),
    HedefQ4_2025 DECIMAL(12,2)
);
GO

-- 5. Kampanyalar Tablosu
CREATE TABLE Kampanyalar (
    KampanyaID NVARCHAR(10) PRIMARY KEY,
    KampanyaAdi NVARCHAR(100) NOT NULL,
    BaslangicTarihi DATE NOT NULL,
    BitisTarihi DATE NOT NULL,
    IndirimOrani DECIMAL(5,2),
    KampanyaTipi NVARCHAR(20),
    HedefKategori NVARCHAR(50),
    MinSepetTutari DECIMAL(10,2)
);
GO

-- ============================================================
-- İNDEXLER
-- ============================================================

CREATE INDEX IX_Satislar_Tarih ON Satislar(SiparisTarihi);
CREATE INDEX IX_Satislar_Musteri ON Satislar(MusteriID);
CREATE INDEX IX_Satislar_Urun ON Satislar(UrunID);
CREATE INDEX IX_Satislar_Bolge ON Satislar(Bolge);
CREATE INDEX IX_Satislar_Durum ON Satislar(SiparisDurumu);
CREATE INDEX IX_Satislar_Kampanya ON Satislar(KampanyaID);
CREATE INDEX IX_Satislar_Ceyrek ON Satislar(Yil, Ceyrek);
GO

-- ============================================================
-- VIEW'LAR
-- ============================================================

-- 1. Satış Detay View'ı
CREATE VIEW vw_SatisDetay AS
SELECT 
    s.SatisID,
    s.SiparisID,
    s.SiparisTarihi,
    s.MusteriID,
    m.Ad + ' ' + m.Soyad AS MusteriAdSoyad,
    m.MusteriSegmenti,
    m.Cinsiyet,
    s.UrunID,
    u.UrunAdi,
    s.KategoriAdi,
    s.Miktar,
    s.BirimFiyat,
    u.Maliyet,
    s.IndirimTutari,
    s.ToplamTutar,
    (s.ToplamTutar - (u.Maliyet * s.Miktar)) AS BrutKar,
    s.OdemeYontemi,
    s.KargoSirketi,
    s.Bolge,
    s.Sehir,
    s.SiparisDurumu,
    s.KampanyaID,
    CASE WHEN s.KampanyaID != 'Yok' THEN 'Evet' ELSE 'Hayır' END AS KampanyaliMi,
    s.Yil,
    s.Ay,
    s.Ceyrek,
    DATENAME(MONTH, s.SiparisTarihi) AS AyAdi,
    DATEPART(WEEKDAY, s.SiparisTarihi) AS HaftaGunu,
    DATENAME(WEEKDAY, s.SiparisTarihi) AS HaftaGunuAdi
FROM Satislar s
INNER JOIN Musteriler m ON s.MusteriID = m.MusteriID
INNER JOIN Urunler u ON s.UrunID = u.UrunID;
GO

-- 2. Aylık Satış Özet View'ı
CREATE VIEW vw_AylikSatisOzet AS
SELECT 
    Yil,
    Ay,
    Ceyrek,
    COUNT(DISTINCT SiparisID) AS SiparisSayisi,
    COUNT(*) AS SatirSayisi,
    SUM(Miktar) AS ToplamAdet,
    SUM(ToplamTutar) AS ToplamCiro,
    SUM(IndirimTutari) AS ToplamIndirim,
    AVG(ToplamTutar) AS OrtalamaSiparisTutari,
    COUNT(DISTINCT MusteriID) AS BenzersizMusteriSayisi
FROM Satislar
WHERE SiparisDurumu = 'Tamamlandı'
GROUP BY Yil, Ay, Ceyrek;
GO

PRINT '✅ Veritabanı ve tablolar başarıyla oluşturuldu.';
GO
