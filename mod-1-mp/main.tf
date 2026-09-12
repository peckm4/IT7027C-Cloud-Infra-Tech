# Start of a terraform file. Tells terraform that we need to include a docker plugin and that Terraform needs to download it.
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0"
    }
  }
}

#Tells this Terraform to use to Docker provider from the first part of the script.
provider "docker" {}

# Creates a terraform resource that terraform will reference as "docker_image.hello-world".
# Using docker_image.hello-world will allow Terraform to know to reference the "nginxdemos/hello:latest" docker image.
resource "docker_image" "hello-world" {
  name = "nginxdemos/hello:latest"
}

# docker_container is the name of the resource as used by Terraform. 
# "hello_world" is the name that Terraform will use to reference the docker container going forward.
# The default port for Nginx listening is 80. We are mapping port 80 to 8080 for external web traffic from the docker host.
resource "docker_container" "hello-world" {
  name  = "hello-world"
  image = docker_image.hello-world.image_id

  ports {
    internal = 80
    external = 8080
  }
}