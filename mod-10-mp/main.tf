terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.0"
    }
  }
}

provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# Create a custom Docker Network
resource "docker_network" "backend_network" {
  name = "terraform-lb-network"

  ipam_config {
    subnet = "172.28.0.0/16"
  }
}

# Pull backend image
resource "docker_image" "backend_image" {
  name         = "nginx:latest"
  keep_locally = false
}

# Create three backend containers
resource "docker_container" "backend_containers" {
    count = 3

    name  = "backend_container_${count.index + 1}"
    image = docker_image.backend_image.image_id

    networks_advanced {
        name = docker_network.backend_network.name
        ipv4_address = "172.28.0.${count.index + 11}"
    }
}

# Pull HA Proxy Image
resource "docker_image" "haproxy_image" {
  name         = "haproxy:latest"
  keep_locally = false
}

# Create HA Proxy load balancer container
resource "docker_container" "haproxy_container" {
    name  = "haproxy_container"
  image = docker_image.haproxy_image.image_id

    ports {
        internal = 80
        external = 8080
    }

    networks_advanced {
        name = docker_network.backend_network.name
        ipv4_address = "172.28.0.10"
    }

    # Mount the HA Proxy configuration file
    mounts {
        target = "/usr/local/etc/haproxy/haproxy.cfg"
      source = abspath("${path.module}/haproxy.cfg")
        type   = "bind"
        read_only = true
    }

    depends_on = [docker_container.backend_containers]
}

# Display the HA Proxy container's URL
output "haproxy_url" {
  value = "http://localhost:8080"
}

#Disply the backend containers' IP addresses
output "backend_containers_ips" {
  value = [for container in docker_container.backend_containers : container.network_data[0].ip_address]
}