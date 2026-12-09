# Cria o bucket que guarda o state do projeto principal. O state deste
# diretório é local, pois o bucket ainda não existe quando ele roda.

provider "digitalocean" {}

module "storage" {
  source = "../modules/storage"

  name   = var.bucket_name
  region = var.region
}
