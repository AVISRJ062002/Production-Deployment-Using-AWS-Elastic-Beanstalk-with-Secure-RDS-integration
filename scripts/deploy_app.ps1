$ErrorActionPreference = "Stop"

Write-Host "Formatting Terraform files..."
terraform fmt -recursive

Write-Host "Validating Terraform configuration..."
terraform validate

Write-Host "Applying infrastructure and application changes..."
terraform apply -auto-approve
