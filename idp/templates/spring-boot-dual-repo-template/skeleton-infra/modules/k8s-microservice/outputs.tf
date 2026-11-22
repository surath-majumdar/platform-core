output "node_port" {
  value = kubernetes_service_v1.app_svc.spec[0].port[0].node_port
}