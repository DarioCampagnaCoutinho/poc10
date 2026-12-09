output "id" {
  value = digitalocean_kubernetes_cluster.this.id
}

output "name" {
  value = digitalocean_kubernetes_cluster.this.name
}

output "ha" {
  value = digitalocean_kubernetes_cluster.this.ha
}

output "node_pool" {
  value = {
    size       = digitalocean_kubernetes_cluster.this.node_pool[0].size
    node_count = digitalocean_kubernetes_cluster.this.node_pool[0].node_count
  }
}

output "kubeconfig" {
  value     = digitalocean_kubernetes_cluster.this.kube_config[0].raw_config
  sensitive = true
}

output "vpc_id" {
  value = digitalocean_kubernetes_cluster.this.vpc_uuid
}
