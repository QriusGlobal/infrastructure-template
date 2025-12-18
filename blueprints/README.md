# Infrastructure Blueprint for Domain & Email Setup

**Stop clicking through UIs. Declare your infrastructure once, reuse everywhere.**

## What This Solves

Setting up a new brand, store, or company requires:
- Domain DNS configuration (Cloudflare)
- Email addresses with proper routing
- Security records (SPF, DKIM, DMARC, DNSSEC)
- SSL/TLS certificates
- Calendar/contact integration (CalDAV/CardDAV)
- Email automation and webhooks

Doing this manually through UIs takes 2-3 hours per domain. With mistakes.

**This blueprint:** 5 minutes, zero mistakes, completely reproducible.

---

## Quick Start

### 1. Choose Your Use Case

```bash
cd blueprints/examples/

# E-commerce store (Shopify, WooCommerce, etc.)
cd shopify-ecommerce/

# SaaS startup
cd saas-startup/

# Agency managing multiple clients
cd agency-multibrand/
```

### 2. Configure Your Domain

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit with your domain, email, API tokens
```

### 3. Deploy

```bash
terraform init
terraform plan
terraform apply
```

**Done.** Your infrastructure is live in ~5 minutes.

---

## What Gets Created

### DNS (Cloudflare)
- A records (root, www, api, mail)
- MX records (email provider)
- TXT records (SPF, DMARC, domain verification)
- CNAME records (DKIM, subdomains)
- DNSSEC enabled
- SSL/TLS strict mode

### Email Infrastructure

**Option A: ForwardEmail** ($3/month)
- Unlimited domains
- Email forwarding + sending
- CalDAV/CardDAV support
- 10GB storage
- Spam/virus protection
- Perfect for: Agencies, multi-brand, cost-conscious

**Option B: Google Workspace** ($6/user/month)
- Full productivity suite
- 30GB storage
- Google Calendar (CalDAV)
- Google Contacts (CardDAV)
- Docs, Sheets, Meet
- Perfect for: Teams needing collaboration

### Pre-configured Email Aliases

**E-commerce:**
- orders@
- shipping@
- returns@
- support@
- billing@

**SaaS:**
- support@
- sales@
- api@
- security@
- billing@

**Agency:**
- Bulk setup for 50+ client domains
- Standardized alias structure
- Centralized management

---

## Email Provider Comparison

| Feature | ForwardEmail | Google Workspace |
|---------|--------------|------------------|
| **Cost** | $3/month | $6/user/month |
| **Domains** | ✅ Unlimited | 1 per user |
| **Storage** | 10GB | 30GB |
| **CalDAV/CardDAV** | ✅ Yes (REST API) | ✅ Yes (native) |
| **Collaboration** | ❌ No | ✅ Docs, Meet |
| **Best For** | Multi-brand, agencies | Teams, collaboration |

**ForwardEmail's killer feature:** Manage 100 domains for $3/month (vs $600/month with Google)

---

## Advanced Features

### Integrations

```hcl
# Cal.com calendar bookings
module "calendar" {
  source = "../../integrations/cal-com"
  domain = var.domain
}

# Shopify order notifications
module "shopify" {
  source = "../../integrations/shopify-webhooks"
  domain = var.domain
}

# Stripe payment alerts
module "payments" {
  source = "../../integrations/stripe-webhooks"
  domain = var.domain
}
```

### Email Automation Rules

```hcl
# Auto-route orders@ to fulfillment system
# Auto-tag support@ by keyword
# Auto-forward security@ to PagerDuty
# See examples for full configuration
```

---

## Architecture

```
blueprints/
├── core/                    # Reusable base modules
│   ├── cloudflare-dns.tf    (DNS, security records)
│   ├── forwardemail.tf      (Email provider A)
│   ├── google-workspace.tf  (Email provider B)
│   └── variables.tf         (Common configuration)
│
├── examples/                # Production-ready examples
│   ├── shopify-ecommerce/   (E-commerce setup)
│   ├── saas-startup/        (SaaS company)
│   └── agency-multibrand/   (50+ domains)
│
├── integrations/            # Third-party integrations
│   ├── cal-com.tf           (Calendar bookings)
│   ├── shopify-webhooks.tf  (Order notifications)
│   └── stripe-webhooks.tf   (Payment alerts)
│
└── docs/                    # Documentation
    └── API_USAGE.md         (Use with APIs, not CLI)
```

---

## API-Driven Usage

**Don't run terraform manually.** Use APIs:

```javascript
// Node.js example - onboard new client
const terraform = require('@terraform/cloud');

await terraform.workspaces.create({
  name: `client-${slug}`,
  variables: {
    domain: 'acme.com',
    admin_email: 'admin@acme.com',
    email_provider: 'forwardemail'
  }
});

await terraform.runs.apply();
// Done - client infrastructure live in 5 minutes
```

See `docs/API_USAGE.md` for complete examples.

---

## Real-World Examples

### Agency Managing 50 Shopify Stores

**Before:** 3 hours per store × 50 = 150 hours
**After:** 5 minutes per store × 50 = 4 hours (automated)
**Savings:** 146 hours = $14,600 @ $100/hr

**Cost:**
- ForwardEmail: $3/month (unlimited domains)
- Cloudflare: Free tier
- **Total:** $3/month for all 50 stores

### SaaS Startup Infrastructure

**Before:** Manual setup, inconsistent configuration, no audit trail
**After:**
- Entire email infrastructure in version control
- Changes reviewed via pull requests
- Rollback capability
- Zero configuration drift

---

## Why This Approach

### Manual UI Clicking:
- ❌ 2-3 hours per domain
- ❌ Prone to mistakes
- ❌ Not reproducible
- ❌ No audit trail
- ❌ Doesn't scale

### Infrastructure as Code:
- ✅ 5 minutes per domain
- ✅ Zero mistakes (validated)
- ✅ Perfectly reproducible
- ✅ Full audit trail in git
- ✅ Scales to 1000+ domains

---

## Support

- **Issues:** GitHub issues for bugs/features
- **Discussions:** GitHub discussions for questions
- **Examples:** See `examples/` for production configs
- **Docs:** See `docs/` for detailed guides

---

## License

MIT - Use freely, commercially, modify as needed.

---

## Next Steps

1. **Browse examples** - Find one matching your use case
2. **Copy & customize** - Update variables for your domain
3. **Deploy** - `terraform apply`
4. **Profit** - Save hundreds of hours

Questions? Open a GitHub issue.
