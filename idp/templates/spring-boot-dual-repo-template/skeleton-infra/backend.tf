# Remote Kubernetes backend for OrbStack CI/CD.
# In production, swap to S3 + DynamoDB locking or Terraform Cloud.
terraform {
  backend "kubernetes" {
    secret_suffix     = "${{ values.name }}"
    namespace         = "terraform-state"
    in_cluster_config = true
  }
}