output "kubernetes_cluster_name" {
  value = module.kubernetes.name
}

output "api_url_hint" {
  description = "Como descobrir o endereço da API"
  value       = "kubectl get nodes -o wide  # use o EXTERNAL-IP: http://EXTERNAL-IP:30080"
}

output "kubeconfig" {
  value     = module.kubernetes.kubeconfig
  sensitive = true
}

output "database_host" {
  description = "Host privado, acessível de dentro do cluster"
  value       = module.database.private_host
}

output "database_port" {
  value = module.database.port
}

output "database_name" {
  value = module.database.database
}

output "database_user" {
  value = module.database.user
}

output "database_password" {
  value     = module.database.password
  sensitive = true
}

output "database_ca_certificate" {
  description = "CA para a conexão TLS com o MySQL"
  value       = module.database.ca_certificate
}
