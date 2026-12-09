terraform {
  # bucket e endpoints vêm do backend.hcl, gerado pelo bootstrap.
  backend "s3" {
    key          = "poc10/terraform.tfstate"
    region       = "us-east-1" # exigido pelo Terraform, ignorado pelo Spaces
    use_lockfile = true

    skip_credentials_validation = true
    skip_requesting_account_id  = true
    skip_metadata_api_check     = true
    skip_region_validation      = true
    skip_s3_checksum            = true
  }
}
