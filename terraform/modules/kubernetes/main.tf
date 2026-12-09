data "digitalocean_kubernetes_versions" "this" {
  version_prefix = var.version_prefix
}

resource "digitalocean_kubernetes_cluster" "this" {
  name     = var.name
  region   = var.region
  vpc_uuid = var.vpc_id
  version  = data.digitalocean_kubernetes_versions.this.latest_version

  # Precisa ser explícito: a partir da 1.36 o padrão é true, custa US$ 40/mês
  # e não pode ser desligado depois.
  ha = false

  node_pool {
    name       = "${var.name}-pool"
    size       = var.node_size
    node_count = var.node_count
  }
}
