variable "gcp_project_id" {
  description = "GCP project ID"
  type        = string
}

variable "gcp_region" {
  description = "GCP region"
  type        = string
  default     = "us-east4"
}

variable "gke_cluster_name" {
  description = "GKE cluster name"
  type        = string
  default     = "spendly-dev-cluster"
}

variable "instance_name" {
  description = "Cloud SQL instance name"
  type        = string
  default     = "spendly-postgres"
}

variable "database_name" {
  description = "Database name"
  type        = string
  default     = "spendly_db"
}

variable "machine_type" {
  description = "Cloud SQL machine type"
  type        = string
  default     = "db-f1-micro"
}

variable "storage_size_gb" {
  description = "Storage size in GB"
  type        = number
  default     = 10
}

variable "kubernetes_namespace" {
  description = "Kubernetes namespace for storing secrets"
  type        = string
  default     = "spendly-dev"
}

variable "vpc_name" {
  description = "VPC network name"
  type        = string
  default     = "day1-vpc"
}
