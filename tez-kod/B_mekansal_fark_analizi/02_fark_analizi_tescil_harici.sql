-- B.2 Fark Analizi ile Tescil Harici Boşlukların Tespiti
-- Mahalle idari sınırından birleşik maske çıkarılarak tescil dışı
-- alanlar izole edilmiştir. Çıktı EPSG:4326'ya dönüştürülerek
-- raporlanmıştır.

SELECT
    t1.il_adi,
    t1.ilce_adi,
    t1.mahkoy_adi,
    ST_Transform(
        ST_Difference(
            ST_Transform(t1.geom, 3857),
            d.geom
        ),
        4326) AS fark_geom
FROM zzz_kontrol.t_10_mahalle_sinir_idari_omerli t1
CROSS JOIN zzz_kontrol.mv_diger_geom_3857 d
WHERE ST_Intersects(t1.geom, ST_Transform(d.geom, 4326));
