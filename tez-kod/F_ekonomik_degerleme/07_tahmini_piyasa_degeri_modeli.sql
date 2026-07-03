-- F.7 Tahmini Piyasa Değeri Modeli
-- Her parsel için yıllık tahmini m² fiyatı (rayiç × medyan çarpan)
-- ve tahmini toplam değer (alan × tahmini m²) hesaplanmıştır.

DROP MATERIALIZED VIEW IF EXISTS analiz.mv_parsel_tahmini_deger;

CREATE MATERIALIZED VIEW analiz.mv_parsel_tahmini_deger AS
WITH carp AS (
    SELECT rayic_geom, medyan_carpan
    FROM analiz.mv_rayicgeom_yil_carpan
    WHERE yil = 2025
)
SELECT
    p.id, p.mahkoy_adi, p.referans_sokak,
    p.mesafe_metre, p.parsel_geom, p.rayic_geom,
    ROUND(ST_Area(ST_Transform(p.parsel_geom,500000))::numeric,2) AS parsel_alan_m2,
    p.rayic_2021, p.rayic_2022, p.rayic_2023,
    p.rayic_2024, p.rayic_2025, p.rayic_2026,
    c.medyan_carpan AS piyasa_rayic_carpan_2025,
    -- Tahmini m² fiyatları (rayiç × çarpan)
    ROUND((p.rayic_2021::numeric * c.medyan_carpan)::numeric,2) AS tahmini_m2_2021,
    ROUND((p.rayic_2022::numeric * c.medyan_carpan)::numeric,2) AS tahmini_m2_2022,
    ROUND((p.rayic_2023::numeric * c.medyan_carpan)::numeric,2) AS tahmini_m2_2023,
    ROUND((p.rayic_2024::numeric * c.medyan_carpan)::numeric,2) AS tahmini_m2_2024,
    ROUND((p.rayic_2025::numeric * c.medyan_carpan)::numeric,2) AS tahmini_m2_2025,
    ROUND((p.rayic_2026::numeric * c.medyan_carpan)::numeric,2) AS tahmini_m2_2026,
    -- Tahmini toplam değerler (alan × tahmini m²)
    ROUND((ST_Area(ST_Transform(p.parsel_geom,500000))::numeric
        * p.rayic_2021::numeric * c.medyan_carpan)::numeric,2) AS toplam_2021,
    ROUND((ST_Area(ST_Transform(p.parsel_geom,500000))::numeric
        * p.rayic_2022::numeric * c.medyan_carpan)::numeric,2) AS toplam_2022,
    ROUND((ST_Area(ST_Transform(p.parsel_geom,500000))::numeric
        * p.rayic_2023::numeric * c.medyan_carpan)::numeric,2) AS toplam_2023,
    ROUND((ST_Area(ST_Transform(p.parsel_geom,500000))::numeric
        * p.rayic_2024::numeric * c.medyan_carpan)::numeric,2) AS toplam_2024,
    ROUND((ST_Area(ST_Transform(p.parsel_geom,500000))::numeric
        * p.rayic_2025::numeric * c.medyan_carpan)::numeric,2) AS toplam_2025,
    ROUND((ST_Area(ST_Transform(p.parsel_geom,500000))::numeric
        * p.rayic_2026::numeric * c.medyan_carpan)::numeric,2) AS toplam_2026
FROM analiz.t_001_t_001_tescil_edilebilir_arazi_rayic_degerler p
LEFT JOIN carp c ON ST_Equals(p.rayic_geom, c.rayic_geom);
