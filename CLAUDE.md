# Infrastructure Template

Terraform templates for Cloudflare DNS + Email (ForwardEmail, Purelymail, Google Workspace).

## Quick Commands

```bash
# ForwardEmail setup
cd terraform-cloudflare && terraform init && terraform plan

# Purelymail setup
cd terraform-qrius-global && terraform init && terraform plan
```

## Structure

| Directory | Purpose |
|-----------|---------|
| `terraform-cloudflare/` | ForwardEmail example |
| `terraform-qrius-global/` | Purelymail example |
| `blueprints/core/` | Reusable modules |

## Setup Steps

1. Copy `terraform.tfvars.example` → `terraform.tfvars`
2. Add Cloudflare Zone ID + API token
3. Add email provider API key
4. Run `terraform apply`

## API Tokens Required

- **Cloudflare**: Zone:DNS:Edit, Zone:Zone Settings:Edit, Zone:Zone:Read
- **ForwardEmail**: API key from dashboard
- **Purelymail**: No API needed (DNS only)
