variable "db_user" {
  type        = string
  description = "Database username"
  default     = "admin_database"
}

variable "db_password" {
  type        = string
  description = "Database password"
  default     = "strong_password"
}

variable "db_host" {
  type        = string
  description = "Database hostname as seen by backend"
  default     = "postgres"
}

variable "db_port" {
  type        = number
  description = "Database port"
  default     = 5432
}

variable "db_name" {
  type        = string
  description = "Database name"
  default     = "cubos_database"
}

variable "backend_port" {
  type        = number
  description = "Backend listening port (internal)"
  default     = 3030
}

variable "frontend_port" {
  type        = number
  description = "Host port to expose the frontend"
  default     = 80
}
