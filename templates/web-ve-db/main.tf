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
  default = 8086
}

variable "ortam_adi" {
  type    = string
  default = "fullstack-ortami"
}

variable "db_sifresi" {
  type    = string
  default = "Admin1234"
}

resource "docker_network" "ozel_ag" {
  name = "${var.ortam_adi}-network"
}

resource "docker_image" "nginx" {
  name         = "nginx:alpine"
  keep_locally = true
}

resource "docker_image" "postgres" {
  name         = "postgres:15-alpine"
  keep_locally = true
}

resource "docker_image" "adminer" {
  name         = "adminer:latest"
  keep_locally = true
}

resource "docker_container" "db" {
  name  = "${var.ortam_adi}-postgres"
  image = docker_image.postgres.image_id
  env   = ["POSTGRES_PASSWORD=${var.db_sifresi}"]
  networks_advanced {
    name = docker_network.ozel_ag.name
  }
}

resource "docker_container" "db_panel" {
  name  = "${var.ortam_adi}-adminer"
  image = docker_image.adminer.image_id
  ports {
    internal = 8080
    external = var.port + 100
  }
  networks_advanced {
    name = docker_network.ozel_ag.name
  }
  depends_on = [docker_container.db]
}

resource "docker_container" "web" {
  name  = "${var.ortam_adi}-nginx"
  image = docker_image.nginx.image_id
  ports {
    internal = 80
    external = var.port
  }
  networks_advanced {
    name = docker_network.ozel_ag.name
  }
  depends_on = [docker_container.db]

  upload {
    file    = "/usr/share/nginx/html/index.html"
    content = <<-HTML
      <!DOCTYPE html>
      <html lang="tr">
      <head>
        <meta charset="UTF-8">
        <title>${var.ortam_adi} - Fullstack IaC Ortami</title>
        <style>
          body { font-family: 'Segoe UI', sans-serif; background: #0f172a; color: #f8fafc; display: flex; justify-content: center; align-items: center; height: 100vh; margin: 0; }
          .card { background: #1e293b; border: 2px solid #10b981; border-radius: 16px; padding: 40px; max-width: 560px; text-align: center; box-shadow: 0 10px 30px rgba(0,0,0,0.5); }
          .badge { background: #38bdf8; color: #0f172a; padding: 6px 14px; border-radius: 20px; font-weight: bold; font-size: 14px; display: inline-block; margin-bottom: 16px; }
          h1 { color: #10b981; margin: 10px 0; }
          .info { background: #0f172a; padding: 16px; border-radius: 10px; margin: 20px 0; text-align: left; font-family: monospace; line-height: 1.9; }
          .btn { display: inline-block; background: #10b981; color: #022c22; text-decoration: none; padding: 12px 24px; border-radius: 8px; font-weight: bold; margin-top: 10px; }
          .btn:hover { background: #34d399; }
        </style>
      </head>
      <body>
        <div class="card">
          <div class="badge">● FULLSTACK ALTYAPI AKTIF</div>
          <h1>${var.ortam_adi}</h1>
          <p>Web Sunucusu, PostgreSQL Veritabani ve Veritabani Yonetim Paneli ozel ag uzerinde birbirine baglandi.</p>
          <div class="info">
            <div><b>Veritabani Sunucusu:</b> ${var.ortam_adi}-postgres</div>
            <div><b>Kullanici Adi:</b> postgres</div>
            <div><b>Sifre:</b> Belirlediginiz sifre</div>
            <div><b>Ozel Docker Agi:</b> ${var.ortam_adi}-network</div>
          </div>
          <a class="btn" href="http://localhost:${var.port + 100}" target="_blank">Veritabani Paneline Git (Adminer) →</a>
        </div>
      </body>
      </html>
    HTML
  }
}
