output "private_host" {
  value = digitalocean_database_cluster.this.private_host
}

output "port" {
  value = digitalocean_database_cluster.this.port
}

output "database" {
  value = digitalocean_database_db.this.name
}

output "user" {
  value = digitalocean_database_user.this.name
}

output "password" {
  value     = digitalocean_database_user.this.password
  sensitive = true
}

output "size" {
  value = digitalocean_database_cluster.this.size
}

output "node_count" {
  value = digitalocean_database_cluster.this.node_count
}

output "firewall_rules" {
  value = [for r in digitalocean_database_firewall.this.rule : { type = r.type, value = r.value }]
}

output "vpc_id" {
  value = digitalocean_database_cluster.this.private_network_uuid
}

output "ca_certificate" {
  value = data.digitalocean_database_ca.this.certificate
}
