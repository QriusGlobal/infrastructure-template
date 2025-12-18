# =============================================================================
# CLOUDFLARE DNS CONFIGURATION
# Reusable DNS setup for any domain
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

# Use existing Cloudflare zone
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

# WWW redirect (optional)
resource "cloudflare_record" "www" {
  count   = var.enable_www_redirect ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = "www"
  content = var.domain
  type    = "CNAME"
  proxied = true
  comment = "WWW redirect to root domain"
}

# API subdomain (optional)
resource "cloudflare_record" "api" {
  count   = var.enable_api_subdomain ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = "api"
  content = var.api_ip != "" ? var.api_ip : var.root_ip
  type    = "A"
  proxied = true
  comment = "API endpoint subdomain"
}

# =============================================================================
# EMAIL DNS RECORDS - FORWARDEMAIL
# =============================================================================

# MX Records for ForwardEmail
resource "cloudflare_record" "mx_forwardemail" {
  count    = var.email_provider == "forwardemail" ? 2 : 0
  zone_id  = data.cloudflare_zone.main.id
  name     = var.domain
  content  = count.index == 0 ? "mx1.forwardemail.net" : "mx2.forwardemail.net"
  type     = "MX"
  priority = (count.index + 1) * 10
  proxied  = false
  comment  = "ForwardEmail MX record ${count.index == 0 ? "primary" : "secondary"}"
}

# SPF Record for ForwardEmail
resource "cloudflare_record" "spf_forwardemail" {
  count   = var.email_provider == "forwardemail" ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = var.domain
  content = "v=spf1 include:spf.forwardemail.net -all"
  type    = "TXT"
  proxied = false
  comment = "SPF record for ForwardEmail"
}

# DKIM Records for ForwardEmail
resource "cloudflare_record" "dkim_forwardemail" {
  count   = var.email_provider == "forwardemail" ? 3 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = "fe${count.index + 1}._domainkey"
  content = "fe${count.index + 1}._domainkey.forwardemail.net"
  type    = "CNAME"
  proxied = false
  comment = "ForwardEmail DKIM key ${count.index + 1}"
}

# =============================================================================
# EMAIL DNS RECORDS - GOOGLE WORKSPACE
# =============================================================================

# MX Records for Google Workspace
resource "cloudflare_record" "mx_google" {
  count   = var.email_provider == "google_workspace" ? 5 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = var.domain
  type    = "MX"
  content = [
    "aspmx.l.google.com",
    "alt1.aspmx.l.google.com",
    "alt2.aspmx.l.google.com",
    "alt3.aspmx.l.google.com",
    "alt4.aspmx.l.google.com"
  ][count.index]
  priority = count.index == 0 ? 1 : (count.index + 1) * 5
  proxied  = false
  comment  = "Google Workspace MX record ${count.index + 1}"
}

# SPF Record for Google Workspace
resource "cloudflare_record" "spf_google" {
  count   = var.email_provider == "google_workspace" ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = var.domain
  content = "v=spf1 include:_spf.google.com -all"
  type    = "TXT"
  proxied = false
  comment = "SPF record for Google Workspace"
}

# DKIM Record for Google Workspace (must be generated in Google Admin Console)
# This is a placeholder - actual DKIM key must be added after Google Workspace setup
resource "cloudflare_record" "dkim_google_placeholder" {
  count   = var.email_provider == "google_workspace" ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = "_domainkey"
  content = "google-site-verification=PLACEHOLDER"
  type    = "TXT"
  proxied = false
  comment = "Google Workspace DKIM - update with actual key from Admin Console"

  lifecycle {
    ignore_changes = [content]
  }
}

# =============================================================================
# DMARC RECORD (Common for both providers)
# =============================================================================

resource "cloudflare_record" "dmarc" {
  zone_id = data.cloudflare_zone.main.id
  name    = "_dmarc"
  content = var.email_provider == "forwardemail" ? "v=DMARC1; p=${var.dmarc_policy}; pct=100; rua=mailto:dmarc-reports@${var.domain};" : "v=DMARC1; p=${var.dmarc_policy}; rua=mailto:dmarc@${var.domain};"
  type    = "TXT"
  proxied = false
  comment = "DMARC policy for email security"
}

# =============================================================================
# SECURITY CONFIGURATION
# =============================================================================

# Enable DNSSEC
resource "cloudflare_zone_dnssec" "main" {
  count   = var.enable_dnssec ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
}

# Zone Security Settings
resource "cloudflare_zone_settings_override" "security" {
  zone_id = data.cloudflare_zone.main.id

  settings {
    # SSL/TLS Configuration
    always_use_https         = "on"
    ssl                      = var.ssl_mode
    min_tls_version         = var.min_tls_version
    tls_1_3                 = "on"
    automatic_https_rewrites = "on"

    # Security
    security_level = "medium"

    # Performance
    brotli = "on"
    ipv6   = "on"

    # Security Headers
    security_header {
      enabled = true
    }
  }
}

# =============================================================================
# OUTPUTS
# =============================================================================

output "zone_id" {
  description = "Cloudflare Zone ID"
  value       = data.cloudflare_zone.main.id
}

output "nameservers" {
  description = "Cloudflare nameservers for domain delegation"
  value       = data.cloudflare_zone.main.name_servers
}

output "dns_records_created" {
  description = "Count of DNS records created"
  value = {
    root_domain  = 1
    www_redirect = var.enable_www_redirect ? 1 : 0
    api_subdomain = var.enable_api_subdomain ? 1 : 0
    mx_records   = var.email_provider == "forwardemail" ? 2 : 5
    email_security = 1 + (var.email_provider == "forwardemail" ? 4 : 2)
  }
}
