variable "bucket_name" {
  description = "Nome do bucket do state (precisa ser único na região do Spaces)"
  type        = string

  validation {
    condition     = can(regex("^[a-z0-9][a-z0-9-]{1,61}[a-z0-9]$", var.bucket_name))
    error_message = "Use de 3 a 63 caracteres: letras minúsculas, números e hífens, sem hífen no início ou no fim."
  }
}

variable "region" {
  description = "Região do Spaces"
  type        = string
  default     = "nyc3"
}
