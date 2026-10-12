terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.0"
    }
    vault = {
        source = "hashicorp/vault"
        version = "~> 4.0"
    }
  }
}

#CONNECT TO THE VAULT
provider "vault" {
    address = "http://127.0.0.1:8200"
    token = "myroot"
}

#CONNECT TO THE LOCLA DOCKER INSTANCE
provider "docker" {
    host = "unix:///var/run/docker.sock"
}

#GET PASSWORD FROM THE VAULT
data "vault_kv_secret_v2" "db" {
    mount = "secret"
    name = "db"
}

#PULL POSTGRESSQL IMAGE
resource "docker_image" "postgres" {
    name = "postgres:16"
    keep_locally = true
}

#CREATE POSTGRESSQL CONTAINER
resource "docker_container" "postgres_sql_container" {
    name = "postgres_vault_auth"
    image = docker_image.postgres.image_id

    env = [
        "POSTGRES_USER=admin",
        "POSTGRES_DB=application_db",
        "POSTGRES_PASSWORD=${data.vault_kv_secret_v2.db.data["config_password"]}"
    ]
    
    ports {
        internal = 5432
        external = 5432
    }
}