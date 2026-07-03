"""
EMLAK İLAN VERİLERİNİN PYTHON İLE TEMİNİ
Tez Ek H - Bölüm 5.1.2 ile ilişkili

Selenium WebDriver ile ağ (network) çağrıları izlenmiş; JSON
formatındaki ilan verileri yakalanarak yapılandırılmış biçimde
kaydedilmiştir.
"""

import json
import time
import os
from urllib.parse import urlparse
from selenium import webdriver
from selenium.webdriver.chrome.service import Service
from webdriver_manager.chrome import ChromeDriverManager

URLS = [
    'https://www.emlakjet.com/kiralik-konut/istanbul-arnavutkoy?view_type=map',
    'https://www.emlakjet.com/satilik-arsa/istanbul-arnavutkoy?view_type=map',
    'https://www.emlakjet.com/satilik-isyeri/istanbul-arnavutkoy?view_type=map',
    'https://www.emlakjet.com/satilik-konut/istanbul-arnavutkoy?view_type=map',
]

TARGET_XHR_KEY = '/search/v1/selection'
SAVE_DIR = 'json_output'
os.makedirs(SAVE_DIR, exist_ok=True)

# Chrome ayarları
options = webdriver.ChromeOptions()
options.add_argument('--disable-blink-features=AutomationControlled')
options.add_argument('--start-maximized')
options.add_argument('--lang=tr-TR')
options.set_capability('goog:loggingPrefs', {'performance': 'ALL'})

driver = webdriver.Chrome(
    service=Service(ChromeDriverManager().install()),
    options=options
)
driver.execute_cdp_cmd('Network.enable', {})


def get_first_json(timeout=5):
    """Ağ trafiğinden JSON yakalama"""
    end_time = time.time() + timeout
    while time.time() < end_time:
        for entry in driver.get_log('performance'):
            msg = json.loads(entry['message'])['message']
            if msg.get('method') != 'Network.responseReceived':
                continue
            url = msg.get('params', {}).get('response', {}).get('url', '')
            if TARGET_XHR_KEY not in url:
                continue
            req_id = msg['params'].get('requestId')
            try:
                body = driver.execute_cdp_cmd(
                    'Network.getResponseBody', {'requestId': req_id})
                if body and body.get('body'):
                    return body['body']
            except Exception:
                pass
        time.sleep(0.1)
    return None


# Ana döngü: her URL için JSON yakala ve kaydet
for page_url in URLS:
    driver.get(page_url)
    json_text = get_first_json(timeout=5)
    if not json_text:
        continue

    parsed = urlparse(page_url)
    file_name = parsed.path.strip('/').replace('/', '_') + '.json'
    with open(os.path.join(SAVE_DIR, file_name), 'w', encoding='utf-8') as f:
        f.write(json_text)

driver.quit()
