terraform {
  required_providers {
    docker = {
        source = "kreuzwerker/docker"
        version = "~> 3.0.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

resource "docker_network" "prometheus_network" {
  name = "prometheus_network"
}

resource "docker_image" "prometheus_image" {
  name         = "prom/prometheus:latest"
  keep_locally = false
}

resource "docker_image" "node_exporter_image" {
  name         = "prom/node-exporter:latest"
  keep_locally = false
}
resource "docker_image" "grafana_image" {
  name         = "grafana/grafana:latest"
  keep_locally = false
}

resource "docker_container" "node_exporter_container" {
  name  = "node-exporter"
  image = docker_image.node_exporter_image.image_id

  command = [
    "--path.rootfs=/host"
  ]

  volumes {
    host_path      = "/"
    container_path = "/host"
    read_only      = true
  }

  networks_advanced {
    name = docker_network.prometheus_network.name
  }

  ports {
    internal = 9100
    external = 9100
  }
}

resource "docker_container" "prometheus_container" {
  name  = "prometheus"
  image = docker_image.prometheus_image.image_id

  ports {
    internal = 9090
    external = 9090
  }

  volumes {
    host_path      = "/home/mp/IT7020C-Cloud-Infra-Tech/mod-12-mp/prometheus.yml"
    container_path = "/etc/prometheus/prometheus.yml"
  }

  networks_advanced {
    name = docker_network.prometheus_network.name
  }

  depends_on = [
    docker_container.node_exporter_container
  ]
}

resource "docker_container" "grafana_container" {
  name  = "grafana"
  image = docker_image.grafana_image.image_id

  ports {
    internal = 3000
    external = 3000
  }

  networks_advanced {
    name = docker_network.prometheus_network.name
  }

  depends_on = [
    docker_container.prometheus_container
  ]
}

output "grafana_url" {
  value = "http://localhost:3000"
}

output "prometheus_url" {
  value = "http://localhost:9090"
}