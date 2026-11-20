output "namespace" {
  value = kubernetes_namespace_v1.app_ns.metadata[0].name
}