variable "kube_context" {
  description = "Kubernetes context to target"
  type        = string
  default     = "orbstack"
}

variable "environment" {
  description = "Deployment environment (dev, uat, prod)"
  type        = string
}

variable "service_name" {
  description = "Microservice name"
  type        = string
  default     = "${{ values.name }}"
}

variable "cost_center" {
  description = "FinOps cost center (enforced by centralized OPA/Rego)"
  type        = string
  default     = "${{ values.costCenter }}"
}

variable "image_tag" {
  description = "Immutable Docker image tag to deploy"
  type        = string
  default     = "latest"
}

variable "replicas" {
  description = "Number of pod replicas"
  type        = number
  default     = 1
}

variable "node_port" {
  description = "NodePort exposed on OrbStack"
  type        = number
  default     = 30080
}