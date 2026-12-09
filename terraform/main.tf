provider "digitalocean" {}

module "kubernetes" {
  source = "./modules/kubernetes"

  name           = "${var.project}-k8s"
  region         = var.region
  version_prefix = var.kubernetes_version_prefix
  node_size      = var.kubernetes_node_size
  node_count     = var.kubernetes_node_count
}

module "database" {
  source = "./modules/database"

  name                          = "${var.project}-mysql"
  region                        = var.region
  mysql_version                 = var.mysql_version
  size                          = var.database_size
  database_name                 = "tasks"
  database_user                 = "tasks"
  allowed_kubernetes_cluster_id = module.kubernetes.id
}
