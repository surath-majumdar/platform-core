output "namespace" {
  value = kubernetes_namespace_v1.app_ns.metadata[0].name
}

output "node_port" {
  value = kubernetes_service_v1.app_svc.spec[0].port[0].node_port
}
output "https_url" {
  value = var.ingress_enabled ? "https://${var.service_name}-${var.environment}.${var.ingress_domain}" : null
}
