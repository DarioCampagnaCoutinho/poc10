variable "name" {
  description = "Nome do cluster"
  type        = string
}

variable "region" {
  description = "Região do cluster"
  type        = string
}

variable "version_prefix" {
  description = "Versão minor do Kubernetes, com ponto no final (ex.: \"1.37.\")"
  type        = string
}

variable "node_size" {
  description = "Plano dos nós"
  type        = string
}

variable "node_count" {
  description = "Quantidade de nós"
  type        = number
}

variable "vpc_id" {
  description = "ID da VPC"
  type        = string
}

variable "api_node_port" {
  description = "Porta NodePort da API (a mesma de k8s/service.yaml)"
  type        = number
}

variable "api_allowed_cidrs" {
  description = "IPs liberados para acessar a API, em notação CIDR; vazio não libera ninguém"
  type        = list(string)
}
