# Tapu Siciline Kayıtlı Olmayan Alanların Tescil ve Değerleme Analizi — Kod Deposu

Bu depo, **Elif YARAR** tarafından hazırlanan "Tapu Siciline Kayıtlı Olmayan
Alanların Tescil ve Değerleme Analizi: Arnavutköy Örneği" başlıklı Yüksek
Lisans tezinde kullanılan PostgreSQL/PostGIS sorguları ve Python veri temin
betiklerini içermektedir.

- **Üniversite:** Yıldız Teknik Üniversitesi, Fen Bilimleri Enstitüsü
- **Anabilim Dalı:** Harita Mühendisliği — Uzaktan Algılama ve CBS Programı
- **Danışman:** Doç. Dr. Uğur ACAR

Tez metninde bu kodlara ait ekler (Ek A–H) yer almamakta, bunun yerine
ilgili bölümlerden bu depoya link verilmektedir.

## İçindekiler

| Klasör | İçerik | Tezde İlgili Bölüm |
|---|---|---|
| [`A_ulasim_agi_tamponlama/`](./A_ulasim_agi_tamponlama) | Yol tablosuna sütun eklenmesi, hiyerarşik sınıflandırma, tampon (buffer) oluşturma | Bölüm 4.1.1 |
| [`B_mekansal_fark_analizi/`](./B_mekansal_fark_analizi) | Birleşik maske (Materialized View) oluşturma, fark analizi ile tescil harici alanların tespiti | Bölüm 3.3, 4.2 |
| [`C_grid_parselasyon/`](./C_grid_parselasyon) | 20 m × 30 m grid tabanlı parselasyon algoritması (tam SQL) | Bölüm 3.4, 4.3 |
| [`D_tkgm_megsis_api/`](./D_tkgm_megsis_api) | TKGM MEGSİS API entegrasyonu ve doğrulama döngüsü | Bölüm 3.6.2, 4.4 |
| [`F_ekonomik_degerleme/`](./F_ekonomik_degerleme) | İlan URL üretimi, rayiç–ilan eşleştirme, medyan çarpan ve tahmini piyasa değeri modeli | Bölüm 5 |
| [`G_edevlet_python_scraping/`](./G_edevlet_python_scraping) | e-Devlet üzerinden belediye rayiç verilerinin Python/Selenium ile temini | Bölüm 5.1.1 |
| [`H_emlak_python_scraping/`](./H_emlak_python_scraping) | Emlak ilan verilerinin Python ile ağ trafiği izlenerek temini | Bölüm 5.1.2 |

> **Not (E_raster_fiili_durum klasörü):** Bu klasördeki raster tabanlı fiili
> durum (işgal) analizi kodları, tezin nihai/jüri sürümünden çıkarılmıştır.
> Sadece arşiv amacıyla bu depoda tutulmaktadır; tez metninde bu klasöre
> referans verilmemektedir.

## Kullanılan Teknolojiler

- PostgreSQL 15+ / PostGIS 3.x
- Python 3.10+ (Selenium, pandas, webdriver-manager)
- QGIS 3.x (görselleştirme ve doğrulama)

## Lisans

Bu kod, akademik referans amacıyla paylaşılmıştır. Ticari kullanım için
yazarla iletişime geçiniz.
