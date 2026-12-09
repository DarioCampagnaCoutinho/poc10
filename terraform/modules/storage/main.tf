resource "digitalocean_spaces_bucket" "this" {
  name   = var.name
  region = var.region
  acl    = "private"

  # Permite recuperar uma versão anterior do state.
  versioning {
    enabled = true
  }
}
