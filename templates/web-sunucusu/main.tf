terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

variable "port" {
  type    = number
  default = 8085
}

variable "ortam_adi" {
  type    = string
  default = "web-ortami"
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_container" "web" {
  name  = "${var.ortam_adi}-nginx"
  image = docker_image.nginx.image_id
  ports {
    internal = 80
    external = var.port
  }

  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = <<-HTML
      <!DOCTYPE html>
      <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <meta name="viewport" content="width=device-width, initial-scale=1.0">
        <title>${var.ortam_adi} | IaC Ortam Olusturucu</title>
        <style>
          * { box-sizing: border-box; margin: 0; padding: 0; }
          body {
            font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif;
            background: radial-gradient(circle at top right, #1e3a8a, #0f172a 60%);
            color: #f8fafc;
            display: flex;
            justify-content: center;
            align-items: center;
            min-height: 100vh;
            padding: 20px;
          }
          .container {
            background: rgba(30, 41, 59, 0.85);
            backdrop-filter: blur(12px);
            border: 1px solid rgba(56, 189, 248, 0.4);
            border-radius: 20px;
            padding: 45px;
            max-width: 620px;
            width: 100%;
            box-shadow: 0 20px 50px rgba(0, 0, 0, 0.6);
            text-align: center;
          }
          .status {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            background: rgba(16, 185, 129, 0.15);
            color: #34d399;
            border: 1px solid #10b981;
            padding: 6px 16px;
            border-radius: 999px;
            font-size: 13px;
            font-weight: 600;
            letter-spacing: 0.5px;
            margin-bottom: 24px;
          }
          .dot {
            width: 8px;
            height: 8px;
            background: #10b981;
            border-radius: 50%;
            box-shadow: 0 0 8px #10b981;
          }
          h1 {
            font-size: 32px;
            background: linear-gradient(90deg, #38bdf8, #34d399);
            -webkit-background-clip: text;
            -webkit-text-fill-color: transparent;
            margin-bottom: 14px;
          }
          p.subtitle {
            color: #cbd5e1;
            font-size: 16px;
            line-height: 1.6;
            margin-bottom: 30px;
          }
          .specs {
            background: #0f172a;
            border: 1px solid #334155;
            border-radius: 12px;
            padding: 20px;
            text-align: left;
            display: grid;
            gap: 12px;
          }
          .spec-row {
            display: flex;
            justify-content: space-between;
            border-bottom: 1px solid #1e293b;
            padding-bottom: 8px;
            font-size: 14px;
          }
          .spec-row:last-child { border-bottom: none; padding-bottom: 0; }
          .spec-label { color: #94a3b8; }
          .spec-val { color: #38bdf8; font-family: Consolas, monospace; font-weight: bold; }
          .footer {
            margin-top: 28px;
            font-size: 12px;
            color: #64748b;
          }
        </style>
      </head>
      <body>
        <div class="container">
          <div class="status"><span class="dot"></span> ALTYAPI CANLI VE AKTIF</div>
          <h1>${var.ortam_adi}</h1>
          <p class="subtitle">
            Bu sayfa <strong>OpenTofu + Docker</strong> altyapi otomasyonu tarafindan
            sifir manuel mudahale ile otomatik olarak olusturuldu ve yayina alindi.
          </p>
          <div class="specs">
            <div class="spec-row">
              <span class="spec-label">Ortam Adi:</span>
              <span class="spec-val">${var.ortam_adi}</span>
            </div>
            <div class="spec-row">
              <span class="spec-label">Konteyner Adi:</span>
              <span class="spec-val">${var.ortam_adi}-nginx</span>
            </div>
            <div class="spec-row">
              <span class="spec-label">Aktif Yayin Portu:</span>
              <span class="spec-val">http://localhost:${var.port}</span>
            </div>
            <div class="spec-row">
              <span class="spec-label">Altyapi Motoru:</span>
              <span class="spec-val">OpenTofu (HCL) + Nginx Alpine</span>
            </div>
          </div>
          <div class="footer">
            Infrastructure as Code (IaC) Yerel Ortam Olusturucu &bull; Otomatik Provisioning
          </div>
        </div>
      </body>
      </html>
    HTML
  }
}
