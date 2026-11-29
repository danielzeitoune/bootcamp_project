variable "project_id" {
  type        = string
  description = "GCP project ID"
}

variable "region" {
  type        = string
  default     = "southamerica-east1"
  description = "GCP region"
}

variable "environment" {
  type        = string
  default     = "dev"
  description = "environment name"
}

variable "project_name" {
  type        = string
  default     = "healthier-swap"
  description = "project name"
}
