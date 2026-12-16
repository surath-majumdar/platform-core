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
  depends_on = [kubernetes_manifest.ghcr_pull_secret]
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
        image_pull_secrets {
          name = "ghcr-pull-secret"
        }
        container {
          name              = var.service_name
          image             = "ghcr.io/smtech-io/${var.service_name}:${var.image_tag}"
          image_pull_policy = "Always"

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
      name        = "http"
      port        = 8080
      target_port = 8080
      # Omit node_port so Kubernetes auto-assigns a free port for each new service
    }

    type = "NodePort"
  }
}
resource "kubernetes_manifest" "app_service_monitor" {
  manifest = {
    apiVersion = "monitoring.coreos.com/v1"
    kind       = "ServiceMonitor"
    metadata = {
      name      = "${kubernetes_service_v1.app_svc.metadata[0].labels["app"]}-monitor"
      namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
      labels = {
        app           = kubernetes_service_v1.app_svc.metadata[0].labels["app"]
        "cost-center" = kubernetes_service_v1.app_svc.metadata[0].labels["cost-center"]
      }
    }
    spec = {
      selector = {
        matchLabels = {
          app = kubernetes_service_v1.app_svc.metadata[0].labels["app"]
        }
      }
      endpoints = [
        {
          port     = "http"
          path     = "/actuator/prometheus"
          interval = "15s"
        }
      ]
    }
  }
}

resource "kubernetes_manifest" "ghcr_pull_secret" {
  manifest = {
    apiVersion = "external-secrets.io/v1"
    kind       = "ExternalSecret"
    metadata = {
      name      = "ghcr-pull-secret"
      namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
    }
    spec = {
      refreshInterval = "1h"
      secretStoreRef = {
        name = "vault-backend"
        kind = "ClusterSecretStore"
      }
      target = {
        name           = "ghcr-pull-secret"
        creationPolicy = "Owner"
        template = {
          type = "kubernetes.io/dockerconfigjson"
          data = {
            ".dockerconfigjson" = "{{ .dockerconfigjson }}"
          }
        }
      }
      data = [
        {
          secretKey = "dockerconfigjson"
          remoteRef = {
            key      = "workloads/ghcr"
            property = "dockerconfigjson"
          }
        }
      ]
    }
  }
}
# ------------------------------------------------------------------------------
# HTTPS endpoint: https://<service>-<environment>.<ingress_domain>
# Traefik routes the host; cert-manager issues the certificate from the
# platform ClusterIssuer. Developers write no TLS code or config.
# ------------------------------------------------------------------------------
resource "kubernetes_ingress_v1" "app_ingress" {
  count = var.ingress_enabled ? 1 : 0

  metadata {
    name      = "${var.service_name}-ingress"
    namespace = kubernetes_namespace_v1.app_ns.metadata[0].name
    labels    = local.common_labels
    annotations = {
      "cert-manager.io/cluster-issuer" = var.cluster_issuer
    }
  }

  spec {
    ingress_class_name = var.ingress_class

    tls {
      hosts       = ["${var.service_name}-${var.environment}.${var.ingress_domain}"]
      secret_name = "${var.service_name}-tls"
    }

    rule {
      host = "${var.service_name}-${var.environment}.${var.ingress_domain}"
      http {
        path {
          path      = "/"
          path_type = "Prefix"
          backend {
            service {
              name = kubernetes_service_v1.app_svc.metadata[0].name
              port {
                number = 8080
              }
            }
          }
        }
      }
    }
  }
}
