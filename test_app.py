import os
import unittest

class TestIaCPlatform(unittest.TestCase):
    def test_sablon_dosyalari_mevcut(self):
        self.assertTrue(os.path.exists("templates/web-sunucusu/main.tf"))
        self.assertTrue(os.path.exists("templates/web-ve-db/main.tf"))

    def test_hcl_zorunlu_degiskenler(self):
        for yol in ["templates/web-sunucusu/main.tf", "templates/web-ve-db/main.tf"]:
            with open(yol, encoding="utf-8") as f:
                icerik = f.read()
            self.assertIn('variable "port"', icerik)
            self.assertIn('variable "ortam_adi"', icerik)

    def test_ana_uygulama_ve_baslatici(self):
        self.assertTrue(os.path.exists("app.py"))
        self.assertTrue(os.path.exists("Baslat.bat"))

if __name__ == "__main__":
    unittest.main()
