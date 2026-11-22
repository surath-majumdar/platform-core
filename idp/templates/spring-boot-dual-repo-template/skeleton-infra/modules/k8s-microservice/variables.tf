variable "service_name" { type = string }
variable "environment"  { type = string }
variable "cost_center"  { type = string }
variable "image_tag"    {
  type    = string
  default = "latest"
}
variable "replicas"     {
  type    = number
  default = 1
}
variable "node_port"    {
  type    = number
  default = null
}