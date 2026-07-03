-- F.4 İlanların En Yakın Rayiçle Mekânsal Eşleştirilmesi
-- Her ilan için aynı yıla ait en yakın cadde/sokak rayici LATERAL
-- JOIN ve <-> operatörü ile seçilmiştir.

CREATE MATERIALIZED VIEW IF NOT EXISTS
    analiz.omerli_rayic_ve_ilan_degerleri_analizi AS
WITH ilanlar AS (
    SELECT id_seq_x, ilan_no, ad_lat, ad_lng, ad_date,
           EXTRACT(year FROM ad_date)::int AS ilan_yil,
           ad_square_int, ad_pure_price_int,
           ad_m2_price_int, geom
    FROM analiz.t_30_mahalle_omerli_ilanlar
    WHERE ad_status_int = 1 AND ad_category_int = 3
),
rayic AS (
    SELECT id AS rayic_id, mahalle_adi, yil, veri_yili,
           cadde_sokak_adi_edit,
           rayic_deger_tl_edit AS rayic_tl_m2, geom
    FROM analiz.omerli_rayic_listesi
    WHERE cadde_sokak_adi_edit IS NOT NULL
      AND geom IS NOT NULL
)
SELECT i.id_seq_x, i.ilan_no, i.ad_date, i.ilan_yil,
       i.ad_square_int, i.ad_pure_price_int,
       i.ad_m2_price_int AS ilan_tl_m2,
       i.geom AS ilan_geom,
       r.rayic_id, r.mahalle_adi,
       r.cadde_sokak_adi_edit AS en_yakin_cadde_sokak,
       r.rayic_tl_m2 AS en_yakin_rayic_tl_m2,
       r.veri_yili,
       ROUND(ST_Distance(
           ST_Transform(i.geom, 500000),
           ST_Transform(r.geom, 500000))::numeric, 2) AS mesafe_m,
       r.geom AS rayic_geom
FROM ilanlar i
JOIN LATERAL (
    SELECT rr.rayic_id, rr.mahalle_adi, rr.yil,
           rr.veri_yili, rr.cadde_sokak_adi_edit,
           rr.rayic_tl_m2, rr.geom
    FROM rayic rr
    WHERE rr.yil = i.ilan_yil
    ORDER BY (i.geom <-> rr.geom)
    LIMIT 1
) r ON true
WITH DATA;

CREATE INDEX ix_ilan_geom ON analiz.omerli_rayic_ve_ilan_degerleri_analizi
    USING GIST (ilan_geom);
CREATE INDEX ix_rayic_geom ON analiz.omerli_rayic_ve_ilan_degerleri_analizi
    USING GIST (rayic_geom);
CREATE INDEX ix_rayic_yil ON analiz.omerli_rayic_ve_ilan_degerleri_analizi
    USING BTREE (ilan_yil);
