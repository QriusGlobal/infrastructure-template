# Complete Terraform configuration for flyrun.ai infrastructure
# Combines Cloudflare DNS management with ForwardEmail domain and aliases

terraform {
  required_version = ">= 1.6.0"

  required_providers {
    cloudflare = {
      source  = "cloudflare/cloudflare"
      version = "~> 4.0"
    }
    forwardemail = {
      source  = "abagayev/forwardemail"
      version = "~> 1.0"
    }
    external = {
      source  = "hashicorp/external"
      version = "~> 2.0"
    }
  }
}

# Configure the Cloudflare Provider
provider "cloudflare" {
  api_token = var.cloudflare_api_token
}

# Configure the ForwardEmail Provider
# NOTE: Requires Enhanced Protection plan ($3/month) for domain/alias management
provider "forwardemail" {
  api_key = var.forwardemail_api_key
}

# Use existing zone (flyrun.ai already exists)
data "cloudflare_zone" "main" {
  zone_id = var.zone_id
}

# DNS Records
resource "cloudflare_record" "root" {
  zone_id = data.cloudflare_zone.main.id
  name    = "flyrun.ai"
  content = "185.199.108.153"
  type    = "A"
  proxied = true
  comment = "Root domain for flyrun.ai"
}

resource "cloudflare_record" "www" {
  zone_id = data.cloudflare_zone.main.id
  name    = "www"
  content = "flyrun.ai"
  type    = "CNAME"
  proxied = true
  comment = "WWW redirect to root domain"
}

resource "cloudflare_record" "api" {
  zone_id = data.cloudflare_zone.main.id
  name    = "api"
  content = "185.199.108.153"
  type    = "A"
  proxied = true
  comment = "API server endpoint"
}

# Email DNS Records for ForwardEmail
resource "cloudflare_record" "mx_primary" {
  zone_id  = data.cloudflare_zone.main.id
  name     = "flyrun.ai"
  content  = "mx1.forwardemail.net"
  type     = "MX"
  priority = 10
  proxied  = false
  comment  = "ForwardEmail MX record primary"
}

resource "cloudflare_record" "mx_secondary" {
  zone_id  = data.cloudflare_zone.main.id
  name     = "flyrun.ai"
  content  = "mx2.forwardemail.net"
  type     = "MX"
  priority = 20
  proxied  = false
  comment  = "ForwardEmail MX record secondary"
}

resource "cloudflare_record" "spf" {
  zone_id = data.cloudflare_zone.main.id
  name    = "flyrun.ai"
  content = "v=spf1 include:spf.forwardemail.net -all"
  type    = "TXT"
  proxied = false
  comment = "SPF record for ForwardEmail"
}

resource "cloudflare_record" "forwardemail_verification" {
  zone_id = data.cloudflare_zone.main.id
  name    = "flyrun.ai"
  content = "forward-email-site-verification=Zh6Mb5VOeE"
  type    = "TXT"
  proxied = false
  comment = "ForwardEmail domain verification record"
}

resource "cloudflare_record" "dmarc" {
  zone_id = data.cloudflare_zone.main.id
  name    = "_dmarc"
  content = "v=DMARC1; p=reject; pct=100; rua=mailto:dmarc-68abcc96c2756290ed92b076@forwardemail.net;"
  type    = "TXT"
  proxied = false
  comment = "DMARC policy with ForwardEmail reporting endpoint"
}

# DKIM Records for ForwardEmail Authentication
resource "cloudflare_record" "dkim_1" {
  zone_id = data.cloudflare_zone.main.id
  name    = "fe1._domainkey"
  content = "fe1._domainkey.forwardemail.net"
  type    = "CNAME"
  proxied = false
  comment = "ForwardEmail DKIM key 1"
}

resource "cloudflare_record" "dkim_2" {
  zone_id = data.cloudflare_zone.main.id
  name    = "fe2._domainkey"
  content = "fe2._domainkey.forwardemail.net"
  type    = "CNAME"
  proxied = false
  comment = "ForwardEmail DKIM key 2"
}

resource "cloudflare_record" "dkim_3" {
  zone_id = data.cloudflare_zone.main.id
  name    = "fe3._domainkey"
  content = "fe3._domainkey.forwardemail.net"
  type    = "CNAME"
  proxied = false
  comment = "ForwardEmail DKIM key 3"
}

# =============================================================================
# SECURITY CONFIGURATION
# =============================================================================

# Enable DNSSEC for domain security and integrity
resource "cloudflare_zone_dnssec" "flyrun_ai_dnssec" {
  zone_id = data.cloudflare_zone.main.id
}

# Comprehensive Zone Security Settings Override
resource "cloudflare_zone_settings_override" "flyrun_ai_security" {
  zone_id = data.cloudflare_zone.main.id

  settings {
    # SSL/TLS Security Configuration
    always_use_https         = "on"
    ssl                      = "strict"
    min_tls_version         = "1.2"
    tls_1_3                 = "on"
    automatic_https_rewrites = "on"

    # Security & Protection
    security_level          = "medium"
    # Note: hotlink_protection and waf not available on Free plan

    # Performance & Optimization
    brotli                  = "on"
    ipv6                    = "on"

    # Additional Security Headers
    security_header {
      enabled = true
    }
  }
}

# =============================================================================
# EMAIL SECURITY - ForwardEmail with Enhanced Security Settings
# =============================================================================

resource "forwardemail_domain" "flyrun_ai" {
  name = "flyrun.ai"
  # Enhanced Protection plan features - requires $3/month plan
  has_adult_content_protection = true
  has_executable_protection    = true
  has_phishing_protection      = true
  has_recipient_verification   = true
  has_virus_protection         = true
}

# =============================================================================
# CORE AI AGENT - Single Point of Intelligence
# =============================================================================

resource "forwardemail_alias" "agent" {
  name       = "agent"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = [var.primary_email_recipient]
  # THE SINGLE AI BRAIN:
  # - Omnipotent LLM that understands ALL business functions
  # - Intent classification: orders, billing, support, returns, partnerships
  # - Context awareness: customer history, order status, account details
  # - Action execution: coordinate with all business systems
  # - Response generation: contextual, immediate, personalized
  # - Learning loop: improves from every interaction
}

# =============================================================================
# USER ABSTRACTION LAYER - Cognitive Ease Aliases
# All aliases route to single agent@ for unified intelligence
# =============================================================================

# Primary customer contact point
resource "forwardemail_alias" "support" {
  name       = "support"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = ["agent@flyrun.ai"]
}

# Business function abstractions for user mental models
resource "forwardemail_alias" "orders" {
  name       = "orders"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = ["agent@flyrun.ai"]
}

resource "forwardemail_alias" "billing" {
  name       = "billing"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = ["agent@flyrun.ai"]
}

resource "forwardemail_alias" "accounts" {
  name       = "accounts"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = ["agent@flyrun.ai"]
}

resource "forwardemail_alias" "returns" {
  name       = "returns"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = ["agent@flyrun.ai"]
}

# Gen Z / immediate response abstractions
resource "forwardemail_alias" "help" {
  name       = "help"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = ["agent@flyrun.ai"]
}

resource "forwardemail_alias" "hi" {
  name       = "hi"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = ["agent@flyrun.ai"]
}

# =============================================================================
# ADMINISTRATIVE ALIASES
# =============================================================================

resource "forwardemail_alias" "mishal" {
  name       = "mishal"
  domain     = forwardemail_domain.flyrun_ai.name
  recipients = [var.primary_email_recipient]
  # ADMIN ACCESS: Direct access for Mishal (founder/admin)
  # Security: Routes to external Gmail with 2FA protection
  # Use case: Administrative communications, founder access
}

# Catch-all alias already exists in ForwardEmail (created automatically)
# The existing catch-all routes to mishaal79@gmail.com
# This provides unified email handling as intended
