-- EKONOMİK DEĞERLEME VE ZAMAN SERİSİ ANALİZ SORGULARI
-- Tez Ek F - Bölüm 5 ile ilişkili
--
-- F.1 İlan Tarayıcısı İçin URL Üretme Sorgusu
-- Farklı ilçe, durum ve kategori kombinasyonları için tarayıcıya
-- iletilecek harita arayüzü URL'leri PostgreSQL üzerinde üretilmiştir.

SELECT * FROM (
    SELECT DISTINCT ON (ad_status, ad_category,
        ad_province_name, ad_district_name)
        unaccent(lower(
            'https://www.emlakjet.com/' ||
            ad_status || '-' || ad_category || '/' ||
            ad_province_name || '-' || ad_district_name ||
            '?view_type=map'
        )) AS url
    FROM (
        SELECT 'istanbul' AS ad_province_name,
               'arnavutkoy' AS ad_district_name,
               'Satılık' AS ad_status, 'Konut' AS ad_category
        UNION ALL
        SELECT 'istanbul','arnavutkoy','Satılık','İşyeri'
        UNION ALL
        SELECT 'istanbul','arnavutkoy','Satılık','Arsa'
        UNION ALL
        SELECT 'istanbul','arnavutkoy','Kiralık','Konut'
    ) t1
    WHERE ad_status IN ('Kiralık','Satılık')
      AND ad_category IN ('Konut','İşyeri','Arsa')
) t1
WHERE url IS NOT NULL;
