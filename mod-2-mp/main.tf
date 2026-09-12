terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.0"
    }
  }
}

provider "docker" {}

# ==========================================
# 1. IAAS SIMULATION: Raw Linux Container
# Requires manual setup via a provisioning script
# ==========================================
resource "docker_image" "ubuntu" {
  name = "ubuntu:22.04"
}

resource "docker_container" "iaas_sim" {
  name  = "iaas_vm_simulation"
  image = docker_image.ubuntu.image_id
  
  # Keeping the container alive to simulate an active VM instance
  command = ["tail", "-f", "/dev/null"]

  # Provisioner simulating an administrator installing packages manually
  provisioner "local-exec" {
    command = "docker exec ${self.name} apt-get update && docker exec ${self.name} apt-get install -y curl"
  }
}

# ==========================================
# 2. PAAS SIMULATION: Pre-configured Platform
# Ready out of the box with zero system provisioning
# ==========================================
resource "docker_image" "wordpress" {
  name = "wordpress:latest"
}

resource "docker_container" "paas_sim" {
  name  = "paas_platform_simulation"
  image = docker_image.wordpress.image_id
  ports {
    internal = 80
    external = 8080
  }
}

