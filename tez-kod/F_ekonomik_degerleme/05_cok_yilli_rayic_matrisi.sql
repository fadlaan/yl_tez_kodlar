-- F.5 Tescil Edilebilir Araziler İçin Çok Yıllı Rayiç Matrisi
-- Her tescil edilebilir parsel için 2026 referans sokağı üzerinden
-- 2021-2026 yıllarına ait rayiç değerleri tek sorguda satır
-- genişlemesiyle alınmıştır.

CREATE MATERIALIZED VIEW IF NOT EXISTS
    analiz.t_001_t_001_tescil_edilebilir_arazi_rayic_degerler AS
SELECT p.id, p.geom AS parsel_geom,
       r_ref.geom AS rayic_geom,
       p.mahkoy_adi, p.lat, p.lng,
       r_ref.cadde_sokak_adi_edit AS referans_sokak,
       r_ref.mesafe_metre,
       r_ref.rayic_deger_tl_edit AS rayic_2026,
       (SELECT rayic_deger_tl_edit FROM analiz.omerli_rayic_listesi
        WHERE cadde_sokak_adi_edit = r_ref.cadde_sokak_adi_edit
          AND yil = 2025 LIMIT 1) AS rayic_2025,
       (SELECT rayic_deger_tl_edit FROM analiz.omerli_rayic_listesi
        WHERE cadde_sokak_adi_edit = r_ref.cadde_sokak_adi_edit
          AND yil = 2024 LIMIT 1) AS rayic_2024,
       (SELECT rayic_deger_tl_edit FROM analiz.omerli_rayic_listesi
        WHERE cadde_sokak_adi_edit = r_ref.cadde_sokak_adi_edit
          AND yil = 2023 LIMIT 1) AS rayic_2023,
       (SELECT rayic_deger_tl_edit FROM analiz.omerli_rayic_listesi
        WHERE cadde_sokak_adi_edit = r_ref.cadde_sokak_adi_edit
          AND yil = 2022 LIMIT 1) AS rayic_2022,
       (SELECT rayic_deger_tl_edit FROM analiz.omerli_rayic_listesi
        WHERE cadde_sokak_adi_edit = r_ref.cadde_sokak_adi_edit
          AND yil = 2021 LIMIT 1) AS rayic_2021
FROM analiz.t_001_tescil_edilebilir_arazi p
LEFT JOIN LATERAL (
    SELECT geom, cadde_sokak_adi_edit,
           rayic_deger_tl_edit,
           ROUND(ST_Distance(
               ST_Transform(ST_SetSRID(ST_MakePoint(p.lng,p.lat),4326),500000),
               ST_Transform(geom, 500000))::numeric, 2) AS mesafe_metre
    FROM analiz.omerli_rayic_listesi
    WHERE yil = 2026
    ORDER BY (ST_SetSRID(ST_MakePoint(p.lng,p.lat),4326) <-> geom)
    LIMIT 1
) r_ref ON true
WITH DATA;
