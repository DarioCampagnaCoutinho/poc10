output "backend_config" {
  description = "Conteúdo do backend.hcl do projeto principal"
  value       = <<-EOT
    bucket    = "${module.storage.name}"
    endpoints = { s3 = "https://${module.storage.region}.digitaloceanspaces.com" }
  EOT
}
