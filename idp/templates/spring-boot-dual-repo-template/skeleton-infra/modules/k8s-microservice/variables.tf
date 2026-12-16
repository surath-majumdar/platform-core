variable "service_name" { type = string }
variable "environment" { type = string }
variable "cost_center" { type = string }
variable "image_tag" {
  type    = string
  default = "latest"
}
variable "replicas" {
  type    = number
  default = 1
}
variable "node_port" {
  type    = number
  default = null
}
# --- HTTPS ingress (platform default: every service gets a TLS endpoint) ---
variable "ingress_enabled" {
  description = "Expose the service over HTTPS through the platform ingress controller"
  type        = bool
  default     = true
}
variable "ingress_domain" {
  description = "Base domain; host becomes <service>-<environment>.<ingress_domain>"
  type        = string
  default     = "k8s.orb.local"
}
variable "ingress_class" {
  description = "IngressClass of the platform ingress controller"
  type        = string
  default     = "traefik"
}
variable "cluster_issuer" {
  description = "cert-manager ClusterIssuer that signs the service certificate"
  type        = string
  default     = "smtech-local-ca"
}
