# Local backend for OrbStack demo.
# In production, swap to S3 + DynamoDB locking or Terraform Cloud.
terraform {
  backend "local" {
    path = "terraform.tfstate"
  }
}