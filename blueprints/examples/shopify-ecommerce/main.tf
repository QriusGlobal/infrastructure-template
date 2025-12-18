# =============================================================================
# SHOPIFY E-COMMERCE STORE INFRASTRUCTURE
# Complete domain + email setup for Shopify stores
# =============================================================================

# Use core modules from blueprints/core/
module "dns" {
  source = "../../core"

  # Domain configuration
  domain                  = var.domain
  admin_email            = var.admin_email
  cloudflare_api_token   = var.cloudflare_api_token
  cloudflare_zone_id     = var.cloudflare_zone_id

  # Email provider (ForwardEmail recommended for cost)
  email_provider         = var.email_provider
  forwardemail_api_key   = var.forwardemail_api_key

  # DNS settings for Shopify
  root_ip                = var.shopify_ip  # Shopify's IP address
  enable_www_redirect    = true
  enable_api_subdomain   = false

  # Security (strict for e-commerce)
  enable_dnssec          = true
  ssl_mode               = "strict"
  min_tls_version        = "1.2"
  dmarc_policy           = "reject"

  # E-commerce specific aliases
  standard_aliases       = [
    "orders",      # Order confirmations
    "shipping",    # Shipping notifications
    "returns",     # Return requests
    "support",     # Customer support
    "billing",     # Billing inquiries
    "info"         # General inquiries
  ]

  # Custom routing for specific needs
  custom_aliases = {
    "wholesale" = {
      recipients  = [var.wholesale_email]
      description = "Wholesale inquiries"
    }
    "marketing" = {
      recipients  = [var.marketing_email]
      description = "Marketing and partnerships"
    }
  }

  tags = {
    Store       = var.store_name
    Platform    = "Shopify"
    Environment = var.environment
    ManagedBy   = "terraform"
  }
}

# =============================================================================
# SHOPIFY-SPECIFIC DNS RECORDS
# =============================================================================

# Shop subdomain (for shop.yourdomain.com)
resource "cloudflare_record" "shop" {
  count   = var.enable_shop_subdomain ? 1 : 0
  zone_id = var.cloudflare_zone_id
  name    = "shop"
  content = var.shopify_ip
  type    = "A"
  proxied = true
  comment = "Shopify store subdomain"
}

# =============================================================================
# EMAIL AUTOMATION WEBHOOKS
# (Integration with Shopify for order notifications)
# =============================================================================

# Note: Shopify webhook configuration happens in Shopify admin
# These DNS records enable webhook endpoints

resource "cloudflare_record" "webhooks" {
  count   = var.enable_webhooks ? 1 : 0
  zone_id = var.cloudflare_zone_id
  name    = "webhooks"
  content = var.webhook_endpoint_ip
  type    = "A"
  proxied = true
  comment = "Shopify webhooks endpoint"
}

# =============================================================================
# OUTPUTS
# =============================================================================

output "store_domain" {
  description = "Store domain name"
  value       = var.domain
}

output "email_addresses" {
  description = "All configured email addresses for the store"
  value = {
    orders    = "orders@${var.domain}"
    shipping  = "shipping@${var.domain}"
    returns   = "returns@${var.domain}"
    support   = "support@${var.domain}"
    billing   = "billing@${var.domain}"
    wholesale = "wholesale@${var.domain}"
    marketing = "marketing@${var.domain}"
  }
}

output "shopify_email_sender" {
  description = "Email sender address for Shopify notifications"
  value       = "orders@${var.domain}"
}

output "dns_status" {
  description = "DNS configuration status"
  value = {
    nameservers = module.dns.nameservers
    dnssec      = "enabled"
    ssl_mode    = "strict"
  }
}

output "next_steps" {
  description = "Post-deployment configuration steps"
  value = <<-EOT

    ✅ Infrastructure deployed successfully!

    Next steps:

    1. SHOPIFY SETUP:
       - Go to Shopify Admin → Settings → Domains
       - Add custom domain: ${var.domain}
       - Follow Shopify's verification process

    2. EMAIL CONFIGURATION:
       - Configure email sender in Shopify: orders@${var.domain}
       - Set up notification templates in Shopify Admin
       - Test order confirmation emails

    3. DNS VERIFICATION:
       - Update nameservers at your registrar to: ${join(", ", module.dns.nameservers)}
       - Wait 24-48 hours for propagation
       - Verify: dig ${var.domain} NS

    4. EMAIL TESTING:
       - Send test email to: support@${var.domain}
       - Should forward to: ${var.admin_email}
       - Test all aliases: orders@, shipping@, returns@

    5. SHOPIFY WEBHOOKS (Optional):
       - Set up webhooks in Shopify Admin
       - Configure order/created webhook → https://webhooks.${var.domain}/shopify
       - Enable inventory updates, customer creation, etc.

    6. CALENDAR INTEGRATION (ForwardEmail):
       - CalDAV URL: https://caldav.forwardemail.net
       - Use with Cal.com for appointment bookings

    📧 Email Provider: ${var.email_provider}
    💰 Monthly Cost: ${var.email_provider == "forwardemail" ? "$3" : "$6/user"}

  EOT
}
