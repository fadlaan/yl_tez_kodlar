-- GRİD TABANLI PARSELASYON ALGORİTMASI
-- Tez Ek C - Bölüm 3.4 ve 4.3 ile ilişkili
--
-- Tespit edilen boşluk alanları üzerinde 20 m × 30 m (600 m²)
-- boyutlarında ızgara hücreleri üretilmiş; yalnızca tam 600 m²
-- büyüklüğündeki hücreler korunmuştur.
--
-- Algoritma dört CTE (Common Table Expression) aşamasında çalışmaktadır:
-- fark (boşluk geometrisi), extent (sınırlayıcı dikdörtgen),
-- grid_cells (hücre üretimi) ve kesisim (boşlukla çakıştırma).

DROP TABLE IF EXISTS zzz_kontrol.t_50_mahalle_omerli_parselasyon;

CREATE TABLE zzz_kontrol.t_50_mahalle_omerli_parselasyon AS
WITH
-- 1. Aşama: Boşluk geometrisinin hesaplanması
fark AS (
    SELECT
        t1.il_adi, t1.ilce_adi, t1.mahkoy_adi,
        ST_Difference(
            ST_Transform(t1.geom, 3857),
            d.geom
        ) AS geom_3857
    FROM zzz_kontrol.t_10_mahalle_sinir_idari_omerli t1
    CROSS JOIN zzz_kontrol.mv_diger_geom_3857 d
    WHERE ST_Intersects(ST_Transform(t1.geom, 3857), d.geom)
),
-- 2. Aşama: Sınırlayıcı dikdörtgenin (bounding box) belirlenmesi
extent AS (
    SELECT
        ST_XMin(bbox) AS xmin,
        ST_YMin(bbox) AS ymin,
        CEIL((ST_XMax(bbox) - ST_XMin(bbox)) / 20.0)::int AS nx,
        CEIL((ST_YMax(bbox) - ST_YMin(bbox)) / 30.0)::int AS ny
    FROM (
        SELECT ST_Extent(geom_3857) AS bbox
        FROM fark
        WHERE NOT ST_IsEmpty(geom_3857)
    ) e
),
-- 3. Aşama: 20m × 30m hücre geometrilerinin üretilmesi
grid_cells AS (
    SELECT
        f.il_adi, f.ilce_adi, f.mahkoy_adi,
        ST_MakeEnvelope(
            e.xmin + i * 20.0, e.ymin + j * 30.0,
            e.xmin + (i+1)*20.0, e.ymin + (j+1)*30.0,
            3857
        ) AS cell_3857,
        f.geom_3857 AS fark_3857
    FROM fark f
    CROSS JOIN extent e
    CROSS JOIN generate_series(0, e.nx - 1) AS i
    CROSS JOIN generate_series(0, e.ny - 1) AS j
    WHERE NOT ST_IsEmpty(f.geom_3857)
),
-- 4. Aşama: Hücrelerin boşluk alanıyla çakıştırılması
kesisim AS (
    SELECT
        il_adi, ilce_adi, mahkoy_adi,
        ST_Intersection(fark_3857, cell_3857) AS geom_3857
    FROM grid_cells
    WHERE ST_Intersects(fark_3857, cell_3857)
)
-- Nihai seçim: yalnızca tam 600 m² hücreler korunur
SELECT
    row_number() OVER () AS id,
    il_adi, ilce_adi, mahkoy_adi,
    geom_3857,
    ST_Transform(geom_3857, 4326) AS geom_4326,
    ST_Area(geom_3857) AS alan_m2,
    ST_X(ST_Centroid(ST_Transform(geom_3857, 4326))) AS lng,
    ST_Y(ST_Centroid(ST_Transform(geom_3857, 4326))) AS lat
FROM kesisim
WHERE ST_Area(geom_3857) = 600;

-- GiST uzamsal indeks (sorgu performansı için)
CREATE INDEX t_50_parselasyon_gix
    ON zzz_kontrol.t_50_mahalle_omerli_parselasyon
    USING GIST (geom_3857);
