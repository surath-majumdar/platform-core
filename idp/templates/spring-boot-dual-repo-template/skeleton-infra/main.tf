terraform {
  required_providers {
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.30"
    }
  }
}

provider "kubernetes" {
  config_path    = "~/.kube/config"
  config_context = "orbstack"
}

variable "cost_center" {
  type    = string
  default = "${{ values.costCenter }}"
}

variable "image_tag" {
  type    = string
  default = "1.0.0"
}

resource "kubernetes_namespace_v1" "app_ns" {
  metadata {
    name = "${{ values.name }}"
    labels = {
      "app"         = "${{ values.name }}"
      "cost-center" = var.cost_center
      "managed-by"  = "terraform"
    }
  }
}

resource "kubernetes_deployment_v1" "app" {
  metadata {
    name      = "${{ values.name }}"
    namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
    labels = {
      "app"         = "${{ values.name }}"
      "cost-center" = var.cost_center
    }
  }

  spec {
    replicas = 1
    selector {
      match_labels = {
        app = "${{ values.name }}"
      }
    }
    template {
      metadata {
        labels = {
          app           = "${{ values.name }}"
          "cost-center" = var.cost_center
        }
      }
      spec {
        container {
          name              = "${{ values.name }}"
          image             = "${{ values.name }}:${var.image_tag}"
          image_pull_policy = "IfNotPresent"
          port {
            container_port = 8080
          }
        }
      }
    }
  }
}

resource "kubernetes_service_v1" "app_svc" {
  metadata {
    name      = "${{ values.name }}-svc"
    namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
  }
  spec {
    selector = {
      app = "${{ values.name }}"
    }
    type = "NodePort"
    port {
      port        = 8080
      target_port = 8080
      node_port   = 30080
    }
  }
}