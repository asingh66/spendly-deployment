terraform {
  required_version = ">= 1.0"
  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "~> 5.0"
    }
    kubernetes = {
      source  = "hashicorp/kubernetes"
      version = "~> 2.0"
    }
  }
}

provider "google" {
  project = var.gcp_project_id
  region  = var.gcp_region
}

provider "kubernetes" {
  host                   = "https://${data.google_container_cluster.primary.endpoint}"
  token                  = data.google_client_config.default.access_token
  cluster_ca_certificate = base64decode(data.google_container_cluster.primary.master_auth[0].cluster_ca_certificate)
}

data "google_client_config" "default" {}

data "google_container_cluster" "primary" {
  name     = var.gke_cluster_name
  location = var.gcp_region
  project  = var.gcp_project_id
}

# Cloud SQL Instance
resource "google_sql_database_instance" "postgres" {
  name                = var.instance_name
  database_version    = "POSTGRES_15"
  region              = var.gcp_region
  deletion_protection = false

  settings {
    tier              = var.machine_type
    availability_type = "ZONAL"

    backup_configuration {
      enabled = false
    }

    ip_configuration {
      require_ssl     = false
      ipv4_enabled    = false
      private_network = data.google_compute_network.default.id
    }

    database_flags {
      name  = "cloudsql_iam_authentication"
      value = "on"
    }

    disk_type       = "PD_HDD"
    disk_size       = var.storage_size_gb
    disk_autoresize = false
  }
}

# Database
resource "google_sql_database" "database" {
  name     = var.database_name
  instance = google_sql_database_instance.postgres.name
}

# Root user password
resource "random_password" "db_password" {
  length  = 32
  special = true
}

# Database user
resource "google_sql_user" "postgres_user" {
  name     = "postgres"
  instance = google_sql_database_instance.postgres.name
  password = random_password.db_password.result
}

# Get default VPC
data "google_compute_network" "default" {
  name = "default"
}

# Kubernetes Secret for database credentials
resource "kubernetes_secret" "postgres_credentials" {
  metadata {
    name      = "postgres-credentials"
    namespace = var.kubernetes_namespace
  }

  type = "Opaque"

  data = {
    DATABASE_URL = "postgresql://${google_sql_user.postgres_user.name}:${google_sql_user.postgres_user.password}@${google_sql_database_instance.postgres.private_ip_address}:5432/${var.database_name}"
    DB_HOST      = google_sql_database_instance.postgres.private_ip_address
    DB_USER      = google_sql_user.postgres_user.name
    DB_PASSWORD  = google_sql_user.postgres_user.password
    DB_NAME      = var.database_name
    DB_PORT      = "5432"
  }

  depends_on = [
    google_sql_database_instance.postgres,
    google_sql_user.postgres_user
  ]
}
