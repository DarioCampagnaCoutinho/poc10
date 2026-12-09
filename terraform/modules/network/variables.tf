variable "name" {
  description = "Nome da VPC"
  type        = string
}

variable "region" {
  description = "Região da VPC"
  type        = string
}

variable "ip_range" {
  description = "Faixa de IPs da VPC, em notação CIDR"
  type        = string
}
