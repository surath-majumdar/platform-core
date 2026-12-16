output "namespace" {
  description = "Provisioned Kubernetes namespace"
  value       = module.microservice_runtime.namespace
}

output "service_url" {
  description = "HTTPS endpoint (Traefik ingress + cert-manager certificate)"
  value       = "${module.microservice_runtime.https_url}/api/hello"
}

output "service_endpoint" {
  description = "Direct NodePort endpoint (plain HTTP, for troubleshooting)"
  value       = "http://localhost:${module.microservice_runtime.node_port}/api/hello"
}