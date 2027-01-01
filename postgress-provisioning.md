# PostgreSQL Database Provisioning Plan

## Configuration

### Instance Details
- **Machine Type:** db-f1-micro (shared vCPU, 0.6 GB RAM)
- **Storage:** 2 GB
- **Backups:** Disabled
- **High Availability:** No (single zone)
- **Region:** us-east4 (same as spendly cluster)
- **Database Version:** PostgreSQL 15 (latest stable)

### Network Configuration
- **Private IP:** Yes (VPC peering with GKE cluster)
- **Public IP:** No (keep private for security)
- **Firewall Rules:** Only allow traffic from spendly namespace

### Database Setup
- **Database Name:** spendly_db
- **Root User:** postgres
- **Password:** Auto-generated, store in Kubernetes Secret

## Estimated Monthly Cost

| Item | Cost |
|------|------|
| db-f1-micro instance | $7.50 |
| Storage (2 GB) | $0.34 |
| Backup storage | $0.00 |
| Network ingress | $0.00 |
| Network egress | ~$0.05 |
| **Total Monthly** | **~$7.89** |

**Annual Cost:** ~$95/year

## Provisioning Steps

### Step 1: Create Cloud SQL Instance
```bash
gcloud sql instances create spendly-postgres \
  --database-version=POSTGRES_15 \
  --tier=db-f1-micro \
  --region=us-east4 \
  --storage-size=2GB \
  --storage-type=PD_HDD \
  --no-backup \
  --availability-type=ZONAL \
  --network=default
```

### Step 2: Create Database
```bash
gcloud sql databases create spendly_db \
  --instance=spendly-postgres
```

### Step 3: Create Root User & Get Password
```bash
gcloud sql users set-password postgres \
  --instance=spendly-postgres \
  --password=<AUTO_GENERATED_PASSWORD>
```

### Step 4: Store Credentials in Kubernetes
```yaml
apiVersion: v1
kind: Secret
metadata:
  name: postgres-credentials
  namespace: spendly-dev
type: Opaque
stringData:
  DATABASE_URL: postgresql://postgres:PASSWORD@PRIVATE_IP:5432/spendly_db
  DB_HOST: <PRIVATE_IP>
  DB_USER: postgres
  DB_PASSWORD: <PASSWORD>
  DB_NAME: spendly_db
```

### Step 5: Update Spendly Deployment
Add environment variables to `deployment-dev.yaml`:
```yaml
env:
  - name: DATABASE_URL
    valueFrom:
      secretKeyRef:
        name: postgres-credentials
        key: DATABASE_URL
```

### Step 6: Configure Network Access
```bash
# Allow GKE cluster to access Cloud SQL
gcloud sql instances patch spendly-postgres \
  --require-ssl=false \
  --database-flags=cloudsql_iam_authentication=on
```

## Considerations

### Pros
- ✅ Extremely cheap (~$8/month)
- ✅ Fully managed by Google
- ✅ Automatic updates
- ✅ Private network (secure)
- ✅ No ops/maintenance

### Cons
- ❌ No backups (manual only)
- ❌ Limited CPU/RAM (not for production scale)
- ❌ No auto-scaling
- ❌ Single availability zone (no HA)

### Not Suitable For
- Production workloads with critical data
- High transaction volume
- Multi-region requirements

## Alternative: Postgres in Kubernetes

If you want even cheaper:
```yaml
# PostgreSQL as pod in Kubernetes (using spendly cluster resources)
# Cost: $0 (included in existing node costs)
# Trade-off: You manage backups, updates, storage
```

## Next Steps

1. Review this plan
2. Confirm the region/network configuration
3. Decide on backup strategy (even minimal)
4. I can provision it when ready
