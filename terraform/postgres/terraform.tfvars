gcp_project_id   = "ai-lab-509305"
gcp_region       = "us-east4"
gke_cluster_name = "spendly-dev-cluster"

instance_name   = "spendly-postgres"
database_name   = "spendly_db"
machine_type    = "db-f1-micro"
storage_size_gb = 10

kubernetes_namespace = "spendly-dev"
vpc_name             = "day1-vpc"
