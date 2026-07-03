-- TKGM MEGSİS API ENTEGRASYONU VE DOĞRULAMA DÖNGÜSÜ
-- Tez Ek D - Bölüm 3.6.2 ve 4.4 ile ilişkili
--
-- D.1 API Yanıtlarının İşlenmesi ve Mekânsal Kesişim Kontrolü
-- Aşağıdaki döngü her turda rastgele 5 kayıt seçmekte, MEGSİS'e HTTP
-- sorgusu göndermekte ve dönen parsel geometrisiyle merkez noktanın
-- kesişip kesişmediğini denetlemektedir. Kesişim varsa hücre
-- is_scrap = true olarak işaretlenmektedir.

DO $$
DECLARE
    affected_rows INTEGER;
BEGIN
LOOP
    -- Adım 1: API'den veri çekme ve geometriye dönüştürme
    INSERT INTO zzz_kontrol.t_50_mahalle_omerli_parselasyon_nokta_open_tkgm(
        point_geom, is_scrap, id_seq_x, tkgm_return, geom_tkgm, aciklama, md5
    )
    SELECT point_geom, is_scrap, id AS id_seq_x, tkgm_return,
           geom_tkgm, aciklama,
           md5(geom_tkgm::text)
    FROM (
        SELECT point_geom, is_scrap, id, tkgm_return,
               ST_GeomFromGeoJSON(tkgm_return::json->'geometry') AS geom_tkgm,
               null::text AS aciklama
        FROM (
            SELECT ST_SetSRID(ST_Point(lng, lat), 4326) AS point_geom,
                   geom_4326, is_scrap, id,
                   (SELECT content FROM http_get(
                       'https://cbsapi.tkgm.gov.tr/megsiswebapi.v3/api/parsel/'
                       || lng || '/' || lat ||
                       '&geoCode=tr&super=false')
                   ) AS tkgm_return
            FROM zzz_kontrol.t_50_mahalle_omerli_parselasyon_nokta t1
            WHERE is_scrap IS NULL
            ORDER BY random() LIMIT 5
        ) t1
        WHERE left(tkgm_return, 1) NOT ILIKE '<%' LIMIT 1
    ) t1 ON CONFLICT DO NOTHING;

    -- Adım 2: Mekânsal kesişim varsa is_scrap = true
    UPDATE zzz_kontrol.t_50_mahalle_omerli_parselasyon_nokta t1
    SET is_scrap = true
    FROM (
        SELECT DISTINCT t1.id
        FROM zzz_kontrol.t_50_mahalle_omerli_parselasyon_nokta t1
        JOIN zzz_kontrol.t_50_mahalle_omerli_parselasyon_nokta_open_tkgm t2
            ON ST_Intersects(
                ST_SetSRID(ST_Point(t1.lng, t1.lat), 4326),
                t2.geom_tkgm)
        WHERE t1.is_scrap IS NULL
    ) t2
    WHERE t1.id = t2.id;

    COMMIT;
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
    RAISE NOTICE 'İşlenen satır: %', affected_rows;
END LOOP;
END;
$$;
