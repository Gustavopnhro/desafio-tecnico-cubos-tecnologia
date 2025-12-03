terraform {
  required_version = ">= 1.6"

  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

provider "docker" {}

locals {
  backend_context  = "${path.module}/../backend"
  frontend_context = "${path.module}/../frontend"
  init_sql_path    = abspath("${path.module}/../sql/script.sql")
}

resource "docker_network" "public" {
  name = "tf_public"
}

resource "docker_network" "private" {
  name = "tf_private"
}

resource "docker_volume" "postgres_data" {
  name = "tf_postgres_data"
}

resource "docker_image" "backend" {
  name = "desafio-tecnico-backend:tf"

  build {
    context    = local.backend_context
    dockerfile = "Dockerfile"
  }
}

resource "docker_image" "frontend" {
  name = "desafio-tecnico-frontend:tf"

  build {
    context    = local.frontend_context
    dockerfile = "Dockerfile"
  }
}

resource "docker_container" "postgres" {
  name  = "tf-postgres"
  image = "postgres:15.8-alpine"

  env = [
    "POSTGRES_DB=${var.db_name}",
    "POSTGRES_USER=${var.db_user}",
    "POSTGRES_PASSWORD=${var.db_password}",
  ]

  restart = "always"

  healthcheck {
    test     = ["CMD-SHELL", "pg_isready -U ${var.db_user} -d ${var.db_name}"]
    interval = "10s"
    timeout  = "5s"
    retries  = 5
  }

  networks_advanced {
    name    = docker_network.private.name
    aliases = ["postgres"]
  }

  mounts {
    target = "/var/lib/postgresql/data"
    source = docker_volume.postgres_data.name
    type   = "volume"
  }

  mounts {
    target    = "/docker-entrypoint-initdb.d/init.sql"
    source    = local.init_sql_path
    type      = "bind"
    read_only = true
  }
}

resource "docker_container" "backend" {
  name  = "tf-backend"
  image = docker_image.backend.image_id

  env = [
    "DB_USER=${var.db_user}",
    "DB_PASSWORD=${var.db_password}",
    "DB_HOST=${var.db_host}",
    "DB_PORT=${var.db_port}",
    "DB_NAME=${var.db_name}",
    "BACKEND_PORT=${var.backend_port}",
    "PGDATABASE=${var.db_name}",
  ]

  restart = "always"

  networks_advanced {
    name    = docker_network.private.name
    aliases = ["backend"]
  }

  depends_on = [docker_container.postgres]
}

resource "docker_container" "frontend" {
  name  = "tf-frontend"
  image = docker_image.frontend.image_id

  restart = "always"

  networks_advanced {
    name = docker_network.public.name
  }

  networks_advanced {
    name = docker_network.private.name
  }

  ports {
    internal = 80
    external = var.frontend_port
  }

  depends_on = [docker_container.backend]
}
