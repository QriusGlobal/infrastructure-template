# Shopify E-Commerce Store Infrastructure

**Complete domain + email setup for Shopify stores in 5 minutes.**

## What This Does

Automatically configures:
- ✅ Custom domain DNS (Cloudflare)
- ✅ Professional email addresses (orders@, support@, returns@, etc.)
- ✅ Email security (SPF, DKIM, DMARC, DNSSEC)
- ✅ SSL/TLS strict mode
- ✅ Email forwarding to your personal email
- ✅ Calendar integration (CalDAV)
- ✅ Shopify-ready configuration

**Time:** 5 minutes to deploy
**Cost:** $3/month (ForwardEmail) or $6/month (Google Workspace)

---

## Quick Start

### 1. Prerequisites

- Shopify store (any plan)
- Domain name purchased (from any registrar)
- Cloudflare account (free)
- ForwardEmail account ($3/month) OR Google Workspace ($6/month)

### 2. Get API Credentials

**Cloudflare:**
```bash
# 1. Go to: https://dash.cloudflare.com/profile/api-tokens
# 2. Create token: Zone:DNS:Edit, Zone:Zone:Read
# 3. Copy token and zone ID
```

**ForwardEmail:**
```bash
# 1. Sign up: https://forwardemail.net (Enhanced Protection plan)
# 2. Get API key: https://forwardemail.net/en/my-account/security
```

### 3. Configure

```bash
cp terraform.tfvars.example terraform.tfvars
# Edit terraform.tfvars with your values
```

### 4. Deploy

```bash
terraform init
terraform plan
terraform apply
```

**Done!** Infrastructure deployed in ~3 minutes.

---

## Email Addresses Created

After deployment, you'll have:

- **orders@yourdomain.com** - Order confirmations (set as Shopify email sender)
- **shipping@yourdomain.com** - Shipping notifications
- **returns@yourdomain.com** - Return requests
- **support@yourdomain.com** - Customer support
- **billing@yourdomain.com** - Billing inquiries
- **wholesale@yourdomain.com** - Wholesale/B2B inquiries
- **marketing@yourdomain.com** - Marketing and partnerships
- **info@yourdomain.com** - General inquiries

All emails forward to your `admin_email`.

---

## Connect to Shopify

### 1. Add Custom Domain

```
Shopify Admin → Settings → Domains → Connect existing domain
→ Enter: yourdomain.com
→ Follow verification steps
```

### 2. Configure Email Sender

```
Shopify Admin → Settings → Notifications
→ Sender email: orders@yourdomain.com
→ Customer email: orders@yourdomain.com
```

### 3. Update Nameservers

At your domain registrar, update nameservers to Cloudflare:
```
(Get from terraform output: terraform output dns_status)
```

Wait 24-48 hours for DNS propagation.

### 4. Test Email

Send test email to `support@yourdomain.com` - should arrive at your admin email.

---

## Email Automation (Optional)

### Shopify Webhooks

Automate order processing:

```
Shopify Admin → Settings → Notifications → Webhooks
→ Create webhook
→ Event: Order creation
→ URL: https://webhooks.yourdomain.com/shopify
→ Format: JSON
```

Common webhooks:
- Order created → Send to fulfillment system
- Order paid → Trigger shipping label
- Order fulfilled → Send tracking email
- Customer created → Add to CRM

### Cal.com Integration

Enable appointment bookings (consultations, demos, etc.):

**With ForwardEmail:**
```
Cal.com → Settings → Calendar
→ Add calendar: CalDAV
→ URL: https://caldav.forwardemail.net
→ Username: your ForwardEmail email
→ Password: your ForwardEmail password
```

**With Google Workspace:**
```
Cal.com → Settings → Calendar
→ Connect Google Calendar (OAuth)
```

---

## Real-World Example: Fashion Brand

**Store:** vintage-threads.com (Shopify store)

**Setup:**
```hcl
store_name  = "Vintage Threads"
domain      = "vintage-threads.com"
admin_email = "founder@gmail.com"

email_provider = "forwardemail"  # $3/month vs $6/month Google
```

**Result:**
- orders@vintage-threads.com → founder@gmail.com
- support@vintage-threads.com → founder@gmail.com
- wholesale@vintage-threads.com → founder@gmail.com
- All emails centralized, professional sender addresses
- **Cost:** $3/month (vs $42/month for 7 Google Workspace accounts)

**Time saved:** 2 hours of manual setup → 5 minutes automated

---

## Troubleshooting

### Email not forwarding?

1. Check DNS propagation: `dig yourdomain.com MX`
2. Verify ForwardEmail domain: https://forwardemail.net/en/my-account/domains
3. Test SPF: `dig yourdomain.com TXT | grep spf`

### Shopify domain not connecting?

1. Verify nameservers: `dig yourdomain.com NS`
2. Wait 24-48 hours for DNS propagation
3. Check Cloudflare DNS records are correct

### DMARC/DKIM warnings?

Normal during first 48 hours. DNS records need time to propagate.

---

## Cost Breakdown

### ForwardEmail Option (Recommended for single brands)
- ForwardEmail Enhanced Protection: $3/month
- Cloudflare: Free
- **Total: $3/month**

### Google Workspace Option (Better for teams)
- Google Workspace Business Starter: $6/user/month
- Cloudflare: Free
- **Total: $6/month** (1 user)

### ROI
Manual setup time: 2-3 hours @ $50/hr = $100-150 value
Automation time: 5 minutes
**Time savings: $100-150 per store**

For agencies managing 50 stores:
- Savings: 50 × $125 = $6,250 in labor
- Plus: Standardized, reproducible setup

---

## Next Steps

**For your store:**
1. Deploy infrastructure (5 minutes)
2. Connect Shopify domain
3. Configure email sender
4. Test email flow
5. Set up webhooks (optional)

**For agencies (managing multiple stores):**
See `../agency-multibrand/` example for bulk setup automation.

**For advanced automation:**
See `../../integrations/` for Shopify webhooks, Stripe, Cal.com integrations.

---

## Support

- **Issues:** Open GitHub issue
- **Questions:** GitHub Discussions
- **Examples:** See other examples in `blueprints/examples/`

---

**That's it.** Professional email infrastructure for your Shopify store in 5 minutes.
