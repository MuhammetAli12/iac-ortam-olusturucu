# Infrastructure as Code (IaC) Yerel Ortam Oluşturucu

OpenTofu, Docker ve Streamlit kullanılarak geliştirilmiş; karmaşık sunucu ve veritabanı altyapılarını **tek tıkla izole konteynerler halinde ayağa kaldıran** ve işi bittiğinde **iz bırakmadan temizleyen** yerel bir Infrastructure as Code (IaC) otomasyon platformudur.

## Mimari Yapı

Sistem 3 temel katmandan oluşmaktadır:
1. **Şablon Katmanı (`templates/`):** Deklaratif HCL (`main.tf`) dosyaları ile tanımlanmış hazır altyapı reçeteleri.
   - `web-sunucusu`: Dinamik HTML/CSS arayüzü enjekte edilmiş izole Nginx web sunucusu.
   - `web-ve-db`: Özel Docker sanal ağı (`docker_network`) üzerinde birbirine bağlı Nginx web sunucusu, PostgreSQL veritabanı ve Adminer görsel veritabanı yönetim paneli.
2. **Altyapı Motoru (`OpenTofu` + `Docker`):** İstenen durum (desired state) ile mevcut durumu karşılaştırarak konteyner, imaj ve sanal ağ yaşam döngüsünü (`init`, `apply`, `destroy`) yönetir.
3. **Kontrol Paneli (`app.py` - Streamlit):** Komut satırı bilgisi gerektirmeden çoklu izole ortam (`workspaces/<ortam_adi>`) oluşturmayı ve yönetmeyi sağlayan web arayüzü.

## Gereksinimler
- **Docker Desktop** (Çalışır durumda olmalıdır)
- **OpenTofu** (`tofu` CLI sistem PATH'ine ekli olmalıdır)
- **Python 3.10+** (`streamlit` ve `pillow` kütüphaneleri)

## Kurulum ve Çalıştırma
1. Masaüstündeki **IaC Ortam Oluşturucu** kısayoluna (veya proje klasöründeki `Baslat.bat` dosyasına) çift tıklayın.
2. Tarayıcıda otomatik açılan `http://localhost:8501` adresinden istediğiniz şablonu, ortam adını ve port numarasını seçin.
3. **Ortamı Kur (Apply)** butonuna basarak altyapıyı ayağa kaldırın; işiniz bittiğinde **Ortamı Sil (Destroy)** butonu ile tüm kaynakları temizleyin.

## CI/CD Otomasyonu
Depoya yapılan her `push` ve `pull_request` işleminde GitHub Actions (`.github/workflows/ci.yml`) otomatik olarak tetiklenir; Python arayüz kodunun derlenebilirliğini (`py_compile`) ve tüm HCL şablonlarının geçerliliğini (`tofu validate`) test eder.
