variable "name" {
  description = "Nome do cluster de banco"
  type        = string
}

variable "region" {
  description = "Região do banco"
  type        = string
}

variable "mysql_version" {
  description = "Versão do MySQL aceita pela API da DigitalOcean"
  type        = string
}

variable "size" {
  description = "Plano do banco"
  type        = string
}

variable "database_name" {
  description = "Nome do banco da aplicação"
  type        = string
}

variable "database_user" {
  description = "Usuário da aplicação"
  type        = string
}

variable "allowed_kubernetes_cluster_id" {
  description = "ID do único cluster Kubernetes autorizado a conectar"
  type        = string
}

variable "vpc_id" {
  description = "ID da VPC"
  type        = string
}
