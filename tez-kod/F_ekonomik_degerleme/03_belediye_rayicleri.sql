-- F.3 Belediye Rayiçleri Sorgusu
-- Cadde/sokak adı normalize edilmiş ve geometrisi bulunan rayiç
-- kayıtları seçilmiştir.

SELECT id, mahalle_adi, yil, veri_yili,
       cadde_sokak_adi_edit, geom,
       rayic_deger_tl_edit
FROM analiz.omerli_rayic_listesi
WHERE cadde_sokak_adi_edit IS NOT NULL;
