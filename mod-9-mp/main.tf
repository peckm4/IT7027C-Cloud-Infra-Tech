terraform {
    required_providers {
        kubernetes     = { source = "hashicorp/kubernetes" }
    }
}

provider "kubernetes" {
    config_path = "~/.kube/config"
    config_context = "minikube"
}

resource "kubernetes_deployment" "nginx_deployment" {
    metadata {
        name = "nginx-deployment"
        labels = {
            app = "nginx"
        }
    }
    spec {
        replicas = 3
        selector {
            match_labels = {
                app = "nginx"
            }
        }
        template {
            metadata {
                labels = {
                    app = "nginx"
                }
            }
            spec {
                container {
                    name  = "nginx"
                    image = "nginx:latest"
                    port {
                        container_port = 80
                    }
                }
            }
        }
    }
}

resource "kubernetes_service" "nginx_service" {
    metadata {
        name = "nginx-service"
    }
    spec {
        selector = {
            app = "nginx"
        }
        port {
            port        = 80
            target_port = 80
        }
        type = "NodePort"
    }
}