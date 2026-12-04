terraform {
  required_providers {
    docker = {
        source = "kreuzwerker/docker"
    }
    vault = {
        source = "hashicorp/vault"
    }
    local = {
        source = "hashicorp/local"
    }
    time = {
        source = "hashicorp/time"
    }
  }


  backend "s3" {
        bucket = "capstone-state-bucket"
        key    = "terraform.tfstate"
        region = "us-east-1"

        endpoints                   = { s3 = "http://localhost:4566" }
        access_key                  = "test"
        secret_key                  = "test"
        use_path_style              = true
        skip_credentials_validation = true
        skip_requesting_account_id  = true
        skip_metadata_api_check     = true
        skip_region_validation      = true
    }
}

provider "docker" {
    host = "unix:///var/run/docker.sock"
}

provider "vault" {
    address = "http://localhost:8200"
    token   = "myroot"
}
  
# Network and Vault Access
resource "docker_network" "production" {
    name = "capstone_production_network"
}

data "vault_generic_secret" "database" {
    path = "secret/capstone"
}

# PostgreSQL Database Container
resource "docker_image" "postgres" {
    name = "postgres:14-alpine"
}

resource "docker_container" "database" {
    name  = "capstone_db"
    image = docker_image.postgres.image_id

    env = ["POSTGRES_PASSWORD=${data.vault_generic_secret.database.data["db_password"]}",]

    networks_advanced {
        name = docker_network.production.name
    }
}

# Dynamic Web Server Containers

resource "docker_image" "nginx" {
    name = "nginxdemos/hello:latest"
}

resource "docker_container" "web" {
    count = var.web_server_count
    
    name  = "capstone_web_${count.index + 1}"
    image = docker_image.nginx.image_id
    networks_advanced {
        name = docker_network.production.name
    }
}

# Dynamic HAProxy Configuration
resource "local_file" "haproxy_cfg" {
    filename = "/home/mp/IT7020C-Cloud-Infra-Tech/mod-15-mp/haproxy.cfg"

    content = templatefile("/home/mp/IT7020C-Cloud-Infra-Tech/mod-15-mp/haproxy.cfg.tftpl", {
        backends = docker_container.web
    })
}

resource "time_sleep" "wait_for_haproxy_cfg" {
    depends_on = [local_file.haproxy_cfg]
    create_duration = "10s"
}

# HAProxy Load Balancer Container
resource "docker_image" "haproxy" {
    name = "haproxy:latest"
}

resource "docker_container" "load_balancer" {
    name  = "capstone_lb"
    image = docker_image.haproxy.image_id

    ports {
        internal = 80
        external = 8800
    }

    volumes {
        host_path      = local_file.haproxy_cfg.filename
        container_path = "/usr/local/etc/haproxy/haproxy.cfg"
        read_only       = true
    }

    networks_advanced {
        name = docker_network.production.name
    }

    depends_on = [time_sleep.wait_for_haproxy_cfg]
}