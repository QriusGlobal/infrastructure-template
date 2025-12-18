# =============================================================================
# QRIUS.GLOBAL INFRASTRUCTURE
# DNS management via Cloudflare (Email managed by Purelymail - NOT Terraform)
# =============================================================================

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
  }
}

provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

# =============================================================================
# CLOUDFLARE ZONE
# =============================================================================

data "cloudflare_zone" "main" {
  zone_id = var.cloudflare_zone_id
}

# =============================================================================
# CORE DNS RECORDS
# =============================================================================

# Root domain A record
resource "cloudflare_record" "root" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.domain
  content = var.root_ip
  type    = "A"
  proxied = true
  comment = "Root domain - managed by Terraform"
}

# WWW points to Vercel (existing deployment)
resource "cloudflare_record" "www" {
  zone_id = data.cloudflare_zone.main.id
  name    = "www"
  content = "cname.vercel-dns.com"
  type    = "CNAME"
  proxied = true
  comment = "WWW - Vercel deployment"
}

# =============================================================================
# PURELYMAIL EMAIL INFRASTRUCTURE
# Full email setup managed via Terraform
# =============================================================================

# MX Record - Purelymail mail server
resource "cloudflare_record" "purelymail_mx" {
  zone_id  = data.cloudflare_zone.main.id
  name     = var.domain
  content  = "mailserver.purelymail.com"
  type     = "MX"
  priority = 10
  proxied  = false
  comment  = "Purelymail MX record"
}

# SPF Record - Email sender authorization
resource "cloudflare_record" "purelymail_spf" {
  zone_id = data.cloudflare_zone.main.id
  name    = var.domain
  content = "v=spf1 include:_spf.purelymail.com ~all"
  type    = "TXT"
  proxied = false
  comment = "Purelymail SPF record"
}

# DMARC Record - Email authentication policy
resource "cloudflare_record" "purelymail_dmarc" {
  zone_id = data.cloudflare_zone.main.id
  name    = "_dmarc"
  content = "dmarcroot.purelymail.com"
  type    = "CNAME"
  proxied = false
  comment = "Purelymail DMARC record"
}

# DKIM Records - Email signing keys
resource "cloudflare_record" "purelymail_dkim_1" {
  zone_id = data.cloudflare_zone.main.id
  name    = "purelymail1._domainkey"
  content = "key1.dkimroot.purelymail.com"
  type    = "CNAME"
  proxied = false
  comment = "Purelymail DKIM key 1"
}

resource "cloudflare_record" "purelymail_dkim_2" {
  zone_id = data.cloudflare_zone.main.id
  name    = "purelymail2._domainkey"
  content = "key2.dkimroot.purelymail.com"
  type    = "CNAME"
  proxied = false
  comment = "Purelymail DKIM key 2"
}

resource "cloudflare_record" "purelymail_dkim_3" {
  zone_id = data.cloudflare_zone.main.id
  name    = "purelymail3._domainkey"
  content = "key3.dkimroot.purelymail.com"
  type    = "CNAME"
  proxied = false
  comment = "Purelymail DKIM key 3"
}

# =============================================================================
# VERIFICATION RECORDS
# =============================================================================

# GitHub verification
resource "cloudflare_record" "github_verification" {
  zone_id = data.cloudflare_zone.main.id
  name    = "_gh-qriusglobal-o"
  content = "35fa022165"
  type    = "TXT"
  proxied = false
  comment = "GitHub organization verification"
}

# Google verification
resource "cloudflare_record" "google_verification" {
  zone_id = data.cloudflare_zone.main.id
  name    = "google83e8e74eeacdf3dc"
  content = "google.com"
  type    = "CNAME"
  proxied = false
  comment = "Google site verification"
}

# =============================================================================
# SECURITY CONFIGURATION
# =============================================================================

# DNSSEC
resource "cloudflare_zone_dnssec" "main" {
  zone_id = data.cloudflare_zone.main.id
}

# Zone Security Settings
resource "cloudflare_zone_settings_override" "security" {
  zone_id = data.cloudflare_zone.main.id

  settings {
    # SSL/TLS Configuration
    always_use_https         = "on"
    ssl                      = "strict"
    min_tls_version          = "1.2"
    tls_1_3                  = "on"
    automatic_https_rewrites = "on"

    # Security
    security_level = "medium"

    # Performance
    brotli = "on"
    ipv6   = "on"
  }
}

# =============================================================================
# NOTES
# =============================================================================
#
# EMAIL INFRASTRUCTURE (Purelymail - NOT managed here):
# - MX records: Configured in Purelymail dashboard
# - SPF record: Configured in Purelymail dashboard
# - DMARC record: Configured in Purelymail dashboard
# - Mailboxes: Managed via Purelymail
#
# When ready to migrate to ForwardEmail:
# 1. Add forwardemail provider to this file
# 2. Add MX, SPF, DKIM, DMARC records
# 3. Run terraform plan to preview changes
# 4. Migrate mailboxes before applying
#
