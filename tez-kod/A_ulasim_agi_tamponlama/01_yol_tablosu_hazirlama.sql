-- ULAŞIM AĞI MODELLEMESİ VE TAMPON BÖLGE İŞLEMLERİ
-- Tez Ek A - Bölüm 4.1.1 ile ilişkili
-- Amaç: Yol verilerini analiz edilebilir poligon yapılarına dönüştürmek ve
-- yol tiplerine göre hiyerarşik sınıflandırma ile standart tampon
-- genişlikleri uygulamak.

-- 1. Adım: Yol tablosuna gerekli sütunların eklenmesi
ALTER TABLE zzz_kontrol.t_20_mahalle_omerli_yollar
    ADD COLUMN tip character varying;
ALTER TABLE zzz_kontrol.t_20_mahalle_omerli_yollar
    ADD COLUMN id serial;
ALTER TABLE zzz_kontrol.t_20_mahalle_omerli_yollar
    ADD COLUMN geom_buffer geometry(Multipolygon, 4326);

-- 2. Adım: Yol isimlerine göre hiyerarşik sınıflandırma
UPDATE zzz_kontrol.t_20_mahalle_omerli_yollar
    SET tip = 'Sokak', tip_id = 1
    WHERE adi ILIKE '%sokak%';

UPDATE zzz_kontrol.t_20_mahalle_omerli_yollar
    SET tip = 'Cadde', tip_id = 2
    WHERE adi ILIKE '%cadde%' AND tip_id IS NULL;

UPDATE zzz_kontrol.t_20_mahalle_omerli_yollar
    SET tip = 'Bulvar', tip_id = 3
    WHERE adi ILIKE '%Bulvar%' AND tip_id IS NULL;
