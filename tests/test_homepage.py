import os
import unittest
from selenium import webdriver
from selenium.webdriver.common.by import By
from selenium.webdriver.chrome.options import Options
from selenium.webdriver.support.ui import WebDriverWait

BASE_URL = os.environ.get("BASE_URL", "http://127.0.0.1:8000")

class MacjohnzonHomepageTests(unittest.TestCase):
    @classmethod
    def setUpClass(cls):
        options = Options()
        options.add_argument("--headless=new")
        options.add_argument("--no-sandbox")
        options.add_argument("--disable-dev-shm-usage")
        options.add_argument("--window-size=1440,1000")
        cls.driver = webdriver.Chrome(options=options)
        cls.driver.get(BASE_URL)
        WebDriverWait(cls.driver, 10).until(lambda d: d.title.startswith("Macjohnzon"))

    @classmethod
    def tearDownClass(cls):
        cls.driver.quit()

    def test_homepage_and_search_controls_render(self):
        self.assertIn("Macjohnzon Holiday Travels", self.driver.title)
        self.assertTrue(self.driver.find_element(By.ID, "destination").is_displayed())
        self.assertTrue(self.driver.find_element(By.ID, "origin").is_displayed())
        self.assertTrue(self.driver.find_element(By.ID, "departure").is_displayed())

    def test_sample_stays_render(self):
        cards = self.driver.find_elements(By.CSS_SELECTOR, ".stay-card")
        self.assertGreaterEqual(len(cards), 3)

    def test_save_stay_updates_shortlist_count(self):
        save = self.driver.find_element(By.CSS_SELECTOR, ".save-stay")
        self.driver.execute_script("arguments[0].scrollIntoView({block: 'center'});", save)
        save.click()
        count = self.driver.find_element(By.ID, "savedCount").text
        self.assertGreaterEqual(int(count), 1)

    def test_search_requires_departure_city(self):
        self.driver.find_element(By.ID, "origin").send_keys("")
        self.driver.find_element(By.ID, "departure").send_keys("12/25/2027")
        self.driver.find_element(By.CSS_SELECTOR, "#holidaySearch button[type='submit']").click()
        self.assertTrue(self.driver.find_element(By.ID, "toast").is_displayed())

if __name__ == "__main__":
    unittest.main()
