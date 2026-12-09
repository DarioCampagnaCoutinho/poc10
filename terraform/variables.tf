variable "project" {
  description = "Prefixo do nome dos recursos"
  type        = string
  default     = "poc10"
}

variable "region" {
  description = "Região da VPC, do banco e do cluster (precisa oferecer o nó do cluster)"
  type        = string
  default     = "nyc1"
}

variable "vpc_ip_range" {
  description = "Faixa de IPs da VPC; não pode se sobrepor a outras VPCs da conta"
  type        = string
  default     = "192.168.32.0/20"
}

variable "kubernetes_version_prefix" {
  description = "Versão minor do Kubernetes; usa o patch mais recente dela"
  type        = string
  default     = "1.37."
}

variable "kubernetes_node_size" {
  description = "Plano dos nós"
  type        = string
  default     = "s-1vcpu-2gb"
}

variable "kubernetes_node_count" {
  description = "Quantidade de nós"
  type        = number
  default     = 1
}

variable "api_allowed_cidrs" {
  description = "IPs liberados para acessar a API pelo IP do nó (ex.: [\"203.0.113.10/32\"]); defina em terraform.tfvars"
  type        = list(string)
  default     = []

  validation {
    condition     = alltrue([for c in var.api_allowed_cidrs : can(cidrhost(c, 0))])
    error_message = "Use endereços em notação CIDR, como 203.0.113.10/32."
  }
}

variable "mysql_version" {
  description = "Versão do MySQL aceita pela API da DigitalOcean"
  type        = string
  default     = "8.4"
}

variable "database_size" {
  description = "Plano do MySQL"
  type        = string
  default     = "db-s-1vcpu-1gb"
}
