terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.0"
    }
  }
}

provider "docker" {}

# New docker network for both internal and external communication.
resource "docker_network" "public_network" {
    name = "public_network"
}

# New docker network for internal communication only.
resource "docker_network" "private_network" {
    name = "private_network"
    internal = true
}

# NGINX CONATINER - Will be joined to both the public and private network.
resource "docker_container" "nginx" {
    name = "frontend"
    image = "nginx:latest"

    ports {
        internal = 80
        external = 8080
    }

    networks_advanced {
        name = docker_network.public_network.name
    }

    networks_advanced {
        name = docker_network.private_network.name
    }
}

# DATABASE CONTAINER - Will be private only.
resource "docker_container" "database" {
    name = "database"
    image = "postgres:16"

    env = [
        "POSTGRES_PASSWORD=testpw",
        "POSTGRES_USER=application",
        "POSTGRES_DB=applicationdb"
    ]

    networks_advanced {
        name = docker_network.private_network.name
    }
}