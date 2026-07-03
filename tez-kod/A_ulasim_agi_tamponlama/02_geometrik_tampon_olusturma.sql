-- Geometrik Tampon (Buffer) Oluşturma
-- Yol tiplerine göre standart genişlikler uygulanmıştır:
-- Sokak için 7,5 m, Cadde için 12,5 m.
-- Aşağıdaki örnek Tip ID 1 (Sokak) için 7.5 metre tamponu göstermektedir.

-- Tip ID 1 (Sokak) için 7.5 m tampon
UPDATE zzz_kontrol.t_20_mahalle_omerli_yollar_cizim t1
SET geom_buffer = t2.geom_buf
FROM (
    SELECT id,
           ST_Transform(
               ST_Buffer(ST_Transform(geom, 500000), 7.5),
               4326) AS geom_buf
    FROM zzz_kontrol.t_20_mahalle_omerli_yollar_cizim
    WHERE tip_id = 1
) t2
WHERE t1.id = t2.id;

-- NOT: Tip ID 2 (Cadde) için aynı sorgu 12.5 m tampon değeri ile,
-- Tip ID 3 (Bulvar) için ilgili genişlik değeri ile tekrarlanır.
