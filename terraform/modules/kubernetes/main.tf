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

# Libera a porta do Ingress Controller nos nós, só para os IPs informados.
resource "digitalocean_firewall" "api" {
  count = length(var.api_allowed_cidrs) > 0 ? 1 : 0

  name = "${var.name}-api"
  # A DigitalOcean marca os nós do cluster com esta tag.
  tags = ["k8s:${digitalocean_kubernetes_cluster.this.id}"]

  inbound_rule {
    protocol         = "tcp"
    port_range       = tostring(var.api_port)
    source_addresses = var.api_allowed_cidrs
  }
}
