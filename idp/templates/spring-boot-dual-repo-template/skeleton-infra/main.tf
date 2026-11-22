module "microservice_runtime" {
  # Local module for self-contained demo; in enterprise, pin to a central Git module:
  # source = "git::https://github.com/${{ values.githubOwner }}/platform-terraform-modules.git//k8s-microservice?ref=v1.0.0"
  source       = "./modules/k8s-microservice"
  service_name = var.service_name
  environment  = var.environment
  cost_center  = var.cost_center
  image_tag    = var.image_tag
  replicas     = var.replicas
  node_port    = var.node_port
}