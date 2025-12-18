# =============================================================================
# SHOPIFY E-COMMERCE VARIABLES
# =============================================================================

# Store Information
variable "store_name" {
  description = "Store name (for tagging and organization)"
  type        = string
}

variable "domain" {
  description = "Custom domain for Shopify store (e.g., shop.acme.com)"
  type        = string
}

variable "environment" {
  description = "Environment (production, staging)"
  type        = string
  default     = "production"
}

# Email Configuration
variable "admin_email" {
  description = "Primary admin email (where all store emails forward to)"
  type        = string
}

variable "wholesale_email" {
  description = "Email for wholesale inquiries (defaults to admin_email)"
  type        = string
  default     = ""
}

variable "marketing_email" {
  description = "Email for marketing/partnerships (defaults to admin_email)"
  type        = string
  default     = ""
}

# Email Provider Selection
variable "email_provider" {
  description = "Email provider: 'forwardemail' ($3/month) or 'google_workspace' ($6/user)"
  type        = string
  default     = "forwardemail"

  validation {
    condition     = contains(["forwardemail", "google_workspace"], var.email_provider)
    error_message = "email_provider must be 'forwardemail' or 'google_workspace'"
  }
}

# API Credentials
variable "cloudflare_api_token" {
  description = "Cloudflare API token"
  type        = string
  sensitive   = true
}

variable "cloudflare_zone_id" {
  description = "Cloudflare zone ID"
  type        = string
}

variable "forwardemail_api_key" {
  description = "ForwardEmail API key (required if using ForwardEmail)"
  type        = string
  default     = ""
  sensitive   = true
}

# Shopify Configuration
variable "shopify_ip" {
  description = "Shopify IP address for A record"
  type        = string
  default     = "23.227.38.32"  # Shopify's default IP (verify in your Shopify admin)
}

variable "enable_shop_subdomain" {
  description = "Enable shop.domain.com subdomain"
  type        = bool
  default     = false
}

# Webhook Configuration
variable "enable_webhooks" {
  description = "Enable webhook endpoint for Shopify automation"
  type        = bool
  default     = false
}

variable "webhook_endpoint_ip" {
  description = "IP address for webhook endpoint (if enabled)"
  type        = string
  default     = ""
}

# Locals for defaults
locals {
  wholesale_email = var.wholesale_email != "" ? var.wholesale_email : var.admin_email
  marketing_email = var.marketing_email != "" ? var.marketing_email : var.admin_email
}
