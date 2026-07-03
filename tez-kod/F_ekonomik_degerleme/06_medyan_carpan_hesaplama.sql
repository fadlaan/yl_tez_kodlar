-- F.6 Medyan Çarpan Hesaplama (Rayiç-Piyasa Oranı)
-- Piyasa m² fiyatının rayiç m² değerine oranının medyanı yıl ve
-- referans geometri bazında hesaplanmıştır.

DROP MATERIALIZED VIEW IF EXISTS analiz.mv_rayicgeom_yil_carpan;

CREATE MATERIALIZED VIEW analiz.mv_rayicgeom_yil_carpan AS
SELECT
    ilan_yil::int AS yil,
    rayic_geom,
    COUNT(*) AS n,
    PERCENTILE_CONT(0.50) WITHIN GROUP (
        ORDER BY (ilan_tl_m2::numeric /
                  NULLIF(en_yakin_rayic_tl_m2::numeric, 0))
    ) AS medyan_carpan
FROM analiz.omerli_rayic_ve_ilan_degerleri_analizi
WHERE ilan_tl_m2 IS NOT NULL
  AND en_yakin_rayic_tl_m2 IS NOT NULL
  AND en_yakin_rayic_tl_m2::numeric > 0
GROUP BY ilan_yil::int, rayic_geom;
