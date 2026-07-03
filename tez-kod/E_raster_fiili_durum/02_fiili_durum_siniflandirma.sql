-- E.2 Tescil Harici Hücrelerin Fiili Duruma Göre Sınıflandırılması
-- Bina poligonları ile tescil harici hücreler ST_Intersects ile
-- çakıştırılmış; kesişim bulunan hücreler "İşgalli", bulunmayanlar
-- "Boş (Tescil Harici)" olarak etiketlenmiştir.

DROP TABLE IF EXISTS analiz.final_isgal_listesi;
CREATE TABLE analiz.final_isgal_listesi AS
SELECT
    p.id,
    p.geom_3857,
    CASE
        WHEN COUNT(b.geom) > 0 THEN 'İşgalli (Yapı Mevcut)'
        ELSE 'Boş (Tescil Harici)'
    END AS durum,
    COUNT(b.geom) AS bina_parcasi_sayisi
FROM analiz.temp_tescil_harici p
LEFT JOIN analiz.bina_poligonlari b
    ON ST_Intersects(p.geom_3857, b.geom)
GROUP BY p.id, p.geom_3857;
