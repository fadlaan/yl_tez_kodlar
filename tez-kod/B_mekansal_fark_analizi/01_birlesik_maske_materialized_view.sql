-- MEKÂNSAL FARK ANALİZİ (TESCİL DIŞI ALANLARIN TESPİTİ)
-- Tez Ek B - Bölüm 3.3 ve 4.2 ile ilişkili

-- B.1 Birleşik Maske (Materialized View) Oluşturma
-- Performansı artırmak amacıyla parseller ve yollar tek bir birleşik
-- geometri altında toplanmış ve GiST indeksi eklenmiştir.

CREATE MATERIALIZED VIEW zzz_kontrol.mv_diger_geom_3857 AS
SELECT ST_Union(geom) AS geom
FROM (
    SELECT ST_Transform(geom, 3857) AS geom
    FROM zzz_kontrol.t_01_mahalle_omerli_parsel
    UNION ALL
    SELECT ST_Transform(geom_buffer, 3857)
    FROM zzz_kontrol.t_20_mahalle_omerli_yollar_cizim
) x;

CREATE INDEX ON zzz_kontrol.mv_diger_geom_3857 USING GIST (geom);
