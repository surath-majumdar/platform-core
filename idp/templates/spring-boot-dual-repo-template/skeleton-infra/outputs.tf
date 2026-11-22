output "namespace" {
  description = "Provisioned Kubernetes namespace"
  value       = module.microservice_runtime.namespace
}

output "service_endpoint" {
  description = "Local OrbStack endpoint"
  value       = "http://localhost:${module.microservice_runtime.node_port}/api/hello"
}