-- F.2 Filtrelenmiş İlan Verisi Sorgusu
-- Aktif durumda olan ve ilgili alt kategoriye ait ilanlar analize
-- dahil edilmek üzere filtrelenmiştir (ad_status_int = 1,
-- ad_subcategory_int = 3).

SELECT id_seq_x, ilan_no, ad_lat, ad_lng,
       ad_source_int, ad_status_int, ad_category_int,
       ad_subcategory_int, ad_pure_price_int,
       ad_square_int, ad_m2_price_int,
       ad_date, ad_province_id, ad_district_id,
       ad_neighborhood_id, ad_from_int,
       record_date, geom
FROM analiz.t_30_mahalle_omerli_ilanlar
WHERE ad_status_int = 1
  AND ad_subcategory_int = 3;
