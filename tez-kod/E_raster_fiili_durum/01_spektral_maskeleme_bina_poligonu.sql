-- RASTER TABANLI FİİLİ DURUM ANALİZİ
-- (NOT: Bu klasördeki analiz, tezin nihai sürümünden çıkarılmıştır.
-- Arşiv amaçlı burada tutulmaktadır.)
--
-- E.1 Spektral Maskeleme ve Bina Poligonu Üretimi
-- Kırmızı (Band 1) ve Yeşil (Band 2) bantlarda parlaklık değeri 180
-- eşiğini aşan pikseller yapay yapı olarak işaretlenmiş; ardından
-- ikili raster poligonlara dönüştürülmüştür.

-- 1. Adım: Map Algebra ile yapı maskesinin üretilmesi
DROP TABLE IF EXISTS analiz.omerli_maske;
CREATE TABLE analiz.omerli_maske AS
SELECT ST_MapAlgebra(
    rast, 1, rast, 2,
    'CASE WHEN [rast1] > 180 AND [rast2] > 180 THEN 1 ELSE 0 END'
) AS rast
FROM analiz.omerli_raster_v2;

-- 2. Adım: Rasterın poligonlara dönüştürülmesi (yalnızca değer=1)
DROP TABLE IF EXISTS analiz.bina_poligonlari;
CREATE TABLE analiz.bina_poligonlari AS
SELECT (gv).geom
FROM (
    SELECT ST_DumpAsPolygons(rast) AS gv
    FROM analiz.omerli_maske
) AS subquery
WHERE (gv).val = 1;

-- 3. Adım: GiST indeks
CREATE INDEX idx_bina_poligon_geom
    ON analiz.bina_poligonlari USING GIST (geom);
