import os
import shutil
import subprocess
import streamlit as st

TEMPLATES_DIR = "templates"
WORKSPACES_ROOT = "workspaces"

st.set_page_config(page_title="IaC Ortam Olusturucu", page_icon="amblem.ico", layout="wide")
head_col1, head_col2 = st.columns([1, 11])
with head_col1:
    if os.path.exists("amblem.svg"):
        st.image("amblem.svg", width=85)
with head_col2:
    st.title("Infrastructure as Code (IaC) Ortam Olusturucu")
    st.markdown("Her ortam kendi izole klasorunde calisir; ayni anda birden fazla sunucu ve veritabani kurabilirsiniz.")

def komut_calistir(cmd, cwd):
    r = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    return r.returncode, r.stdout, r.stderr

os.makedirs(WORKSPACES_ROOT, exist_ok=True)
mevcut_ortamlar = [d for d in os.listdir(WORKSPACES_ROOT) if os.path.isdir(os.path.join(WORKSPACES_ROOT, d))]

with st.sidebar:
    if os.path.exists("amblem.svg"):
        st.image("amblem.svg", width=64)
    st.header("1. Yeni Ortam Olustur")
    sablonlar = {
        "Sadece Web Sunucusu (Nginx)": "web-sunucusu",
        "Web + Veritabani (Nginx + PostgreSQL)": "web-ve-db"
    }
    secilen = st.selectbox("Altyapi Sablonu Secin:", list(sablonlar.keys()))
    klasor = sablonlar[secilen]

    ortam_adi = st.text_input("Benzersiz Ortam Adi:", value=f"ortam-{len(mevcut_ortamlar)+1}")
    port = st.number_input("Dis Port Numarasi:", min_value=1024, max_value=65535, value=8085 + len(mevcut_ortamlar))
    db_sifresi = st.text_input("Veritabani Sifresi:", value="Admin1234", type="password") if klasor == "web-ve-db" else None

    kur = st.button("Ortami Kur (Apply)", use_container_width=True, type="primary")

    st.divider()
    st.header("2. Aktif Ortamlari Yonet")
    if mevcut_ortamlar:
        silinecek_ortam = st.selectbox("Silinecek Ortami Secin:", mevcut_ortamlar)
        sil = st.button("Secili Ortami Sil (Destroy)", use_container_width=True)
    else:
        st.caption("Henuz kurulu bir ortam yok.")
        sil = False

col1, col2 = st.columns([1, 1])

with col1:
    st.subheader("Secilen Altyapi Kodu (main.tf)")
    yol = os.path.join(TEMPLATES_DIR, klasor, "main.tf")
    st.code(open(yol, encoding="utf-8").read(), language="hcl")

with col2:
    st.subheader("Sistem Gunlugu ve Aktif Ortamlar")
    if mevcut_ortamlar:
        st.info(f"Aktif Ortam Klasorleri ({len(mevcut_ortamlar)} adet): " + ", ".join(mevcut_ortamlar))

    if kur:
        hedef_dizin = os.path.join(WORKSPACES_ROOT, ortam_adi)
        if os.path.exists(hedef_dizin):
            st.error(f"'{ortam_adi}' isminde bir ortam zaten var! Lutfen farkli bir ortam adi ve port girin.")
        else:
            os.makedirs(hedef_dizin, exist_ok=True)
            shutil.copy(yol, os.path.join(hedef_dizin, "main.tf"))
            with st.spinner("IaC motoru hazirlaniyor (init)..."):
                c, o, e = komut_calistir(["tofu", "init"], hedef_dizin)
                if c != 0:
                    st.error(e)
                    st.stop()

            cmd = ["tofu", "apply", "-auto-approve", f"-var=ortam_adi={ortam_adi}", f"-var=port={port}"]
            if db_sifresi:
                cmd.append(f"-var=db_sifresi={db_sifresi}")

            with st.spinner(f"'{ortam_adi}' altyapisi kuruluyor (apply)..."):
                c, o, e = komut_calistir(cmd, hedef_dizin)
                if c == 0:
                    st.success(f"'{ortam_adi}' kuruldu! Erisim: http://localhost:{port}")
                    st.text_area("Motor Ciktisi:", o, height=250)
                else:
                    st.error(e)

    if sil and mevcut_ortamlar:
        silinecek_dizin = os.path.join(WORKSPACES_ROOT, silinecek_ortam)
        with st.spinner(f"'{silinecek_ortam}' temizleniyor (destroy)..."):
            c, o, e = komut_calistir(["tofu", "destroy", "-auto-approve"], silinecek_dizin)
            if c == 0:
                shutil.rmtree(silinecek_dizin, ignore_errors=True)
                st.success(f"'{silinecek_ortam}' konteynerleri ve ag kaynaklari tamamen silindi! Listeyi guncellemek icin F5'e basin.")
                st.text_area("Motor Ciktisi:", o, height=250)
            else:
                st.error(e)
