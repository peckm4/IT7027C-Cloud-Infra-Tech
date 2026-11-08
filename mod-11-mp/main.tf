#Configure docker, AWS and Kubernetes providers. AWS Endpoints are configured to http://localhost:4566. Kubernetes configuration at ~/.kube/config is used to connect to the local Kubernetes cluster. The HA Proxy configuration file is mounted into the HA Proxy container to configure it as a load balancer for the backend containers.
terraform {
  required_providers {
    docker = {
      source  = "kreuzwerker/docker"
      version = "~> 3.0.0"
    }
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

# Docker Provider Configuration
provider "docker" {
  host = "unix:///var/run/docker.sock"
}

# AWS/Ministack Provider Configuration
provider "aws" {
  region = "us-east-1"

  # LocalStack/Ministack accepts any non-empty credentials.
  access_key                  = "test"
  secret_key                  = "test"
  s3_use_path_style           = true
  skip_credentials_validation = true
  skip_requesting_account_id  = true
  skip_metadata_api_check     = true
  skip_region_validation      = true

  endpoints {
    iam      = "http://localhost:4566"
  }
}

#Kubernetes Provider Configuration
provider "kubernetes" {
  config_path = "~/.kube/config"
}

#Docker Redis Container Configuration
resource "docker_image" "redis_image" {
  name         = "redis:latest"
}

resource "docker_container" "redis_container" {
  name  = "redis_container"
  image = docker_image.redis_image.image_id
}

#AWS - IAM Role
resource "aws_iam_role" "lambda_iam" {
  name = "local_lambda_iam_role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect = "Allow"
      Action = "sts:AssumeRole"
      Principal = {
        Service = "lambda.amazonaws.com"
      }
    }]
  })
}

#Kubernetes - Namespace Configuration
resource "kubernetes_namespace" "hybrid_dev" {
  metadata {
    name = "hybrid-dev-mp"
  }
}