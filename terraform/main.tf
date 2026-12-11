provider "digitalocean" {}

module "network" {
  source = "./modules/network"

  name     = "${var.project}-vpc"
  region   = var.region
  ip_range = var.vpc_ip_range
}

module "kubernetes" {
  source = "./modules/kubernetes"

  name           = "${var.project}-k8s"
  region         = var.region
  vpc_id         = module.network.id
  version_prefix = var.kubernetes_version_prefix
  node_size      = var.kubernetes_node_size
  node_count     = var.kubernetes_node_count

  api_port          = 80 # porta do NGINX Ingress Controller no nó (hostNetwork)
  api_allowed_cidrs = var.api_allowed_cidrs
}

module "database" {
  source = "./modules/database"

  name                          = "${var.project}-mysql"
  region                        = var.region
  vpc_id                        = module.network.id
  mysql_version                 = var.mysql_version
  size                          = var.database_size
  database_name                 = "tasks"
  database_user                 = "tasks"
  allowed_kubernetes_cluster_id = module.kubernetes.id
}
