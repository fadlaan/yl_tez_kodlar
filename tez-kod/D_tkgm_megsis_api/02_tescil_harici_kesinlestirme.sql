-- D.2 Tescil Harici Boşlukların Kesinleştirilmesi
-- API'nin boş yanıt döndürdüğü (HTML başlayan yanıt) noktalar
-- is_scrap = false olarak işaretlenerek tescil harici olarak
-- kesinleştirilmektedir.

DO $$
DECLARE
    affected_rows INTEGER;
BEGIN
LOOP
    UPDATE zzz_kontrol.t_50_mahalle_omerli_parselasyon_nokta t1
    SET is_scrap = false
    FROM (
        SELECT id_seq_x FROM (
            SELECT id_seq_x,
                   (SELECT content FROM http_get(
                       'https://cbsapi.tkgm.gov.tr/megsiswebapi.v3/api/parsel/'
                       || ST_Y(point_geom) || '/' || ST_X(point_geom) ||
                       '&geoCode=fr&super=false')
                   ) AS tkgm_return
            FROM zzz_kontrol.t_50_mahalle_omerli_parselasyon_nokta t1
            WHERE is_scrap IS NULL
            ORDER BY random() LIMIT 5
        ) t1
        WHERE left(tkgm_return, 1) ILIKE '<%'
    ) t2
    WHERE t1.id = t2.id;

    COMMIT;
    GET DIAGNOSTICS affected_rows = ROW_COUNT;
END LOOP;
END;
$$;
