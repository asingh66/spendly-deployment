# PostgreSQL Database Terraform Configuration

This Terraform configuration provisions a minimal PostgreSQL database on Google Cloud SQL for the Spendly application.

## Configuration

- **Instance Type:** db-f1-micro (0.6 GB RAM, shared CPU)
- **Storage:** 2 GB HDD
- **Database:** PostgreSQL 15
- **Region:** us-east4
- **Network:** Private (VPC-peered with GKE)
- **Backups:** Disabled

## Setup

### Prerequisites

1. Install Terraform >= 1.0
2. Install Google Cloud SDK (`gcloud`)
3. Authenticate with GCP:
   ```bash
   gcloud auth application-default login
   ```

### Variables

Edit `terraform.tfvars` to customize:
- `gcp_project_id` — GCP project ID
- `gcp_region` — GCP region
- `instance_name` — Cloud SQL instance name
- `database_name` — Database name
- `machine_type` — Instance type (default: db-f1-micro)
- `storage_size_gb` — Storage size (default: 2)

### Initialize Terraform

```bash
cd terraform/postgres
terraform init
```

### Plan Deployment

```bash
terraform plan
```

Review the planned changes.

### Apply Configuration

```bash
terraform apply
```

Enter `yes` to confirm.

### Outputs

After successful apply, Terraform will output:
- `instance_name` — Cloud SQL instance name
- `instance_connection_name` — Connection name for Cloud SQL Proxy
- `private_ip_address` — Private IP of the database
- `kubernetes_secret_name` — Kubernetes secret with credentials

## Kubernetes Integration

A Kubernetes Secret `postgres-credentials` is automatically created in the `spendly-dev` namespace with:
- `DATABASE_URL` — Full PostgreSQL connection string
- `DB_HOST` — Database host
- `DB_USER` — Database user (postgres)
- `DB_PASSWORD` — Database password
- `DB_NAME` — Database name
- `DB_PORT` — Database port (5432)

## Using the Database

In your Spendly deployment, reference the secret:

```yaml
env:
  - name: DATABASE_URL
    valueFrom:
      secretKeyRef:
        name: postgres-credentials
        key: DATABASE_URL
```

## Cleanup

To destroy the database:

```bash
terraform destroy
```

## State Management

Terraform state is stored locally in `.tfstate` files. For production, consider using remote state (Terraform Cloud or GCS bucket).

## Notes

- **No backups enabled** — Enable in `main.tf` if needed
- **Minimal specs** — Not suitable for production scale
- **Private network only** — Can only be accessed from within the VPC
- **No high availability** — Single zone deployment
