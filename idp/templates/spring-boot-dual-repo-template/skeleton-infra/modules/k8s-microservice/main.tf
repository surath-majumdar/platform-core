locals {
  common_labels = {
    app           = var.service_name
    environment   = var.environment
    "cost-center" = var.cost_center
    "managed-by"  = "terraform"
  }
}

resource "kubernetes_namespace_v1" "app_ns" {
  metadata {
    name   = "${var.service_name}-${var.environment}"
    labels = local.common_labels
  }
}

resource "kubernetes_deployment_v1" "app_deploy" {
  metadata {
    name      = var.service_name
    namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
    labels    = local.common_labels
  }

  spec {
    replicas = var.replicas

    selector {
      match_labels = {
        app = var.service_name
      }
    }

    template {
      metadata {
        labels = local.common_labels
      }

      spec {
        container {
          name              = var.service_name
          image             = "${var.service_name}:${var.image_tag}"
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
    name      = "${var.service_name}-svc"
    namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
    labels    = local.common_labels
  }

  spec {
    selector = {
      app = var.service_name
    }

    port {
      port        = 8080
      target_port = 8080
      node_port   = var.node_port
    }

    type = "NodePort"
  }
}