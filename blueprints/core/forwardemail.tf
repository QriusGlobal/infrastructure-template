# =============================================================================
# FORWARDEMAIL CONFIGURATION
# Email forwarding + CalDAV/CardDAV support
# Cost: $3/month for unlimited domains
# =============================================================================

terraform {
  required_providers {
    forwardemail = {
      source  = "abagayev/forwardemail"
      version = "~> 1.0"
    }
  }
}

provider "forwardemail" {
  api_key = var.forwardemail_api_key
}

# =============================================================================
# DOMAIN SETUP
# =============================================================================

resource "forwardemail_domain" "main" {
  count = var.email_provider == "forwardemail" ? 1 : 0

  name = var.domain

  # Enhanced Protection plan features ($3/month)
  has_adult_content_protection = true
  has_executable_protection    = true
  has_phishing_protection      = true
  has_recipient_verification   = true
  has_virus_protection         = true
}

# =============================================================================
# DOMAIN VERIFICATION TXT RECORD
# =============================================================================

# Add domain verification record to Cloudflare
resource "cloudflare_record" "forwardemail_verification" {
  count   = var.email_provider == "forwardemail" ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = var.domain
  content = "forward-email-site-verification=${forwardemail_domain.main[0].id}"
  type    = "TXT"
  proxied = false
  comment = "ForwardEmail domain verification"
}

# =============================================================================
# STANDARD EMAIL ALIASES
# =============================================================================

# Create standard aliases (support, billing, etc.)
resource "forwardemail_alias" "standard" {
  for_each = var.email_provider == "forwardemail" ? toset(var.standard_aliases) : []

  name       = each.value
  domain     = forwardemail_domain.main[0].name
  recipients = [var.admin_email]
}

# =============================================================================
# CUSTOM EMAIL ALIASES
# =============================================================================

# Create custom aliases with specific routing
resource "forwardemail_alias" "custom" {
  for_each = var.email_provider == "forwardemail" ? var.custom_aliases : {}

  name       = each.key
  domain     = forwardemail_domain.main[0].name
  recipients = each.value.recipients
}

# =============================================================================
# OUTPUTS
# =============================================================================

output "forwardemail_domain_id" {
  description = "ForwardEmail domain ID"
  value       = var.email_provider == "forwardemail" ? forwardemail_domain.main[0].id : null
}

output "forwardemail_aliases_created" {
  description = "List of ForwardEmail aliases created"
  value       = var.email_provider == "forwardemail" ? concat(
    [for alias in forwardemail_alias.standard : "${alias.name}@${var.domain}"],
    [for alias in forwardemail_alias.custom : "${alias.name}@${var.domain}"]
  ) : []
}

output "forwardemail_caldav_url" {
  description = "CalDAV endpoint URL for calendar integration"
  value       = var.email_provider == "forwardemail" ? "https://caldav.forwardemail.net" : null
}

output "forwardemail_carddav_url" {
  description = "CardDAV endpoint URL for contacts integration"
  value       = var.email_provider == "forwardemail" ? "https://carddav.forwardemail.net" : null
}

output "forwardemail_api_docs" {
  description = "ForwardEmail API documentation URL"
  value       = var.email_provider == "forwardemail" ? "https://forwardemail.net/en/docs/api" : null
}

# =============================================================================
# NOTES
# =============================================================================

# ForwardEmail Features:
# - Unlimited domains for $3/month
# - Email forwarding + sending (SMTP)
# - CalDAV/CardDAV via REST API
# - 10GB storage per domain
# - Spam/virus/phishing protection
# - API for automation
#
# CalDAV/CardDAV Integration:
# - Works with Cal.com via API
# - Apple Calendar/Contacts
# - Thunderbird
# - Any CalDAV/CardDAV client
#
# API Endpoints:
# - REST API for messages, calendars, contacts
# - Webhooks for automation
# - See: https://forwardemail.net/en/blog/docs/complete-email-api-imap-carddav-caldav-rest-endpoints
