resource "digitalocean_database_cluster" "this" {
  name       = var.name
  engine     = "mysql"
  version    = var.mysql_version
  size       = var.size
  region     = var.region
  node_count = 1

  private_network_uuid = var.vpc_id
}

resource "digitalocean_database_db" "this" {
  cluster_id = digitalocean_database_cluster.this.id
  name       = var.database_name
}

resource "digitalocean_database_user" "this" {
  cluster_id = digitalocean_database_cluster.this.id
  name       = var.database_user
}

data "digitalocean_database_ca" "this" {
  cluster_id = digitalocean_database_cluster.this.id
}

# Sem regras, o banco aceita conexões de qualquer IP.
resource "digitalocean_database_firewall" "this" {
  cluster_id = digitalocean_database_cluster.this.id

  rule {
    type  = "k8s"
    value = var.allowed_kubernetes_cluster_id
  }
}
