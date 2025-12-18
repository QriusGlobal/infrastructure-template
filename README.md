# Infrastructure Template: Domain + Email

**Terraform templates for Cloudflare DNS + Email providers (ForwardEmail, Purelymail, Google Workspace)**

[![Terraform](https://img.shields.io/badge/Terraform-1.6+-purple.svg)](https://terraform.io)
[![Cloudflare](https://img.shields.io/badge/Cloudflare-DNS-orange.svg)](https://cloudflare.com)

## What This Template Provides

- **Cloudflare DNS** - A records, CNAMEs, MX, SPF, DKIM, DMARC
- **DNSSEC** - Domain security enabled
- **SSL/TLS** - Strict mode with TLS 1.2+
- **Email Providers** - ForwardEmail ($3/mo) or Purelymail or Google Workspace

## Quick Start

### 1. Use This Template

Click **"Use this template"** → Create a new repository

### 2. Choose Your Setup

| Setup | Email Provider | Cost | Directory |
|-------|---------------|------|-----------|
| ForwardEmail | Forwarding + sending | $3/month | `terraform-cloudflare/` |
| Purelymail | Full mailboxes | ~$10/year | `terraform-qrius-global/` |
| Blueprint | Modular/custom | Varies | `blueprints/core/` |

### 3. Configure

```bash
cd terraform-cloudflare  # or terraform-qrius-global

# Copy and edit credentials
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your Zone ID and API tokens
```

### 4. Deploy

```bash
terraform init
terraform plan
terraform apply
```

## Directory Structure

```
├── terraform-cloudflare/      # ForwardEmail example
│   ├── main.tf                # DNS + email configuration
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
│
├── terraform-qrius-global/    # Purelymail example
│   ├── main.tf                # DNS + Purelymail DKIM
│   ├── variables.tf
│   ├── outputs.tf
│   └── terraform.tfvars.example
│
└── blueprints/
    ├── core/                  # Reusable modules
    │   ├── cloudflare-dns.tf
    │   ├── forwardemail.tf
    │   └── google-workspace.tf
    └── examples/              # Use-case examples
```

## Requirements

- Terraform >= 1.6.0
- Cloudflare account with domain
- API tokens:
  - Cloudflare: Zone:DNS:Edit, Zone:Zone Settings:Edit, Zone:Zone:Read
  - ForwardEmail: API key (if using)

## Email Provider Comparison

| Feature | ForwardEmail | Purelymail | Google Workspace |
|---------|-------------|------------|------------------|
| Cost | $3/month | ~$10/year | $6/user/month |
| Domains | Unlimited | Unlimited | 1 per user |
| Mailboxes | Forwarding | Full IMAP | Full suite |
| Best for | Aliases/forwarding | Budget mailboxes | Teams |

## Customizing for Your Domain

1. Update `terraform.tfvars` with your:
   - Domain Zone ID (from Cloudflare dashboard)
   - API tokens
   - Email settings

2. Modify `main.tf`:
   - Add/remove email aliases
   - Adjust DNS records
   - Configure subdomains

3. Run `terraform plan` to preview, `terraform apply` to deploy

## Security

- All credentials in `terraform.tfvars` (gitignored)
- DNSSEC enabled by default
- DMARC policy: reject (strict)
- SSL/TLS: Strict mode

## License

MIT
