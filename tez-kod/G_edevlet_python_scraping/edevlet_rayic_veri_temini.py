"""
E-DEVLET RAYIÇ VERİLERİNİN PYTHON İLE TEMİNİ
Tez Ek G - Bölüm 5.1.1 ile ilişkili

Selenium WebDriver aracılığıyla e-Devlet arayüzüne bağlanılmakta;
ÖMERLİ mahallesi için 2021-2026 yılları arasındaki belediye rayiç
değerleri otomatik olarak tablo hâlinde çekilmekte ve Excel dosyasına
kaydedilmektedir.
"""

from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.support.ui import Select
import pandas as pd
import os
import time


def veri_cek_ve_kapat(yil, mahalle_id):
    driver = webdriver.Chrome()
    driver.get(
        'https://www.turkiye.gov.tr/arnavutkoy-belediyesi-arsa-rayic-degeri'
        '-sorgulama-v2?islem=liste'
    )
    print(f'\n>>> {yil} yili icin tarayici acildi.')
    input(f'Hazırsanız ENTER basiniz...')

    try:
        # Mahalle ve yıl parametrelerinin seçimi
        Select(driver.find_element(By.ID, 'mahalle')) \
            .select_by_value(mahalle_id)
        time.sleep(1)
        Select(driver.find_element(By.ID, 'yil')) \
            .select_by_value(yil)

        print(f'-> {yil} ve OMERLI secildi. SORGULA butonuna basin.')
        input('-> Tablo geldiyse ENTER basiniz...')

        # HTML tablosunun ayrıştırılması
        tablo = driver.find_element(By.CLASS_NAME, 'resultTable')
        df = pd.read_html(tablo.get_attribute('outerHTML'))[0]
        df['Veri Yili'] = yil

        driver.quit()
        return df

    except Exception as e:
        print(f'Hata: {e}')
        driver.quit()
        return None


def ana_dongu():
    dosya_yolu = r'C:\tez\Omerli_Rayic_Listesi.xlsx'
    mahalle_id = '40906'  # Ömerli Mahallesi kodu
    yillar = ['2026', '2025', '2024', '2023', '2022', '2021']
    tum_veriler = []

    for yil in yillar:
        df_yil = veri_cek_ve_kapat(yil, mahalle_id)
        if df_yil is not None:
            tum_veriler.append(df_yil)
            print(f'✓ {yil} verisi alindi.')

        devam = input('Sonraki yila gec? (E/H): ')
        if devam.lower() == 'h':
            break

    if tum_veriler:
        final_df = pd.concat(tum_veriler, ignore_index=True)
        os.makedirs(os.path.dirname(dosya_yolu), exist_ok=True)
        final_df.to_excel(dosya_yolu, index=False)
        print(f'TAMAMLANDI. {len(tum_veriler)} yil kaydedildi.')


if __name__ == '__main__':
    ana_dongu()
