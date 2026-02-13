# Strapped Backend - Azure PostgreSQL

## Database Setup

### Prerequisites
- Azure PostgreSQL Flexible Server
- psql CLI or Azure Data Studio

### Azure PostgreSQL Configuration

1. **Create Azure PostgreSQL Flexible Server:**
```bash
az postgres flexible-server create \
  --resource-group strapped-rg \
  --name strapped-db \
  --location westus2 \
  --admin-user strappedadmin \
  --admin-password '<your-secure-password>' \
  --sku-name Standard_B1ms \
  --tier Burstable \
  --storage-size 32 \
  --version 15
```

2. **Configure Firewall:**
```bash
az postgres flexible-server firewall-rule create \
  --resource-group strapped-rg \
  --name strapped-db \
  --rule-name AllowMyIP \
  --start-ip-address <your-ip> \
  --end-ip-address <your-ip>
```

3. **Create Database:**
```bash
az postgres flexible-server db create \
  --resource-group strapped-rg \
  --server-name strapped-db \
  --database-name strapped_production
```

4. **Run Schema:**
```bash
psql "host=strapped-db.postgres.database.azure.com \
  port=5432 \
  dbname=strapped_production \
  user=strappedadmin \
  password=<your-password> \
  sslmode=require" \
  -f database/schema.sql
```

### Connection String
```
postgresql://strappedadmin:<password>@strapped-db.postgres.database.azure.com:5432/strapped_production?sslmode=require
```

### Environment Variables (for API server)
```env
DATABASE_URL=postgresql://strappedadmin:<password>@strapped-db.postgres.database.azure.com:5432/strapped_production?sslmode=require
JWT_SECRET=<your-jwt-secret>
AZURE_STORAGE_CONNECTION_STRING=<your-blob-storage-connection>
AZURE_COGNITIVE_SERVICES_KEY=<your-key>
```
