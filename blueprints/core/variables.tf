# =============================================================================
# CORE VARIABLES - Reusable across all blueprint examples
# =============================================================================

# Domain Configuration
variable "domain" {
  description = "Primary domain name (e.g., acme.com)"
  type        = string
}

variable "subdomain_prefix" {
  description = "Optional subdomain prefix (e.g., 'shop' for shop.acme.com)"
  type        = string
  default     = ""
}

variable "admin_email" {
  description = "Primary admin email for forwarding"
  type        = string
}

# Email Provider Selection
variable "email_provider" {
  description = "Email provider to use: 'forwardemail' or 'google_workspace'"
  type        = string
  default     = "forwardemail"

  validation {
    condition     = contains(["forwardemail", "google_workspace"], var.email_provider)
    error_message = "email_provider must be either 'forwardemail' or 'google_workspace'"
  }
}

# Cloudflare Configuration
variable "cloudflare_api_token" {
  description = "Cloudflare API token with Zone:DNS:Edit permissions"
  type        = string
  sensitive   = true
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID (found in dashboard)"
  type        = string
}

# ForwardEmail Configuration
variable "forwardemail_api_key" {
  description = "ForwardEmail API key (required if email_provider = forwardemail)"
  type        = string
  default     = ""
  sensitive   = true
}

# Google Workspace Configuration
variable "google_workspace_customer_id" {
  description = "Google Workspace customer ID (required if email_provider = google_workspace)"
  type        = string
  default     = ""
}

variable "google_workspace_credentials" {
  description = "Path to Google service account JSON (required if email_provider = google_workspace)"
  type        = string
  default     = ""
  sensitive   = true
}

variable "google_workspace_impersonated_user" {
  description = "Google Workspace admin email for impersonation"
  type        = string
  default     = ""
}

# DNS Configuration
variable "root_ip" {
  description = "IP address for root domain A record"
  type        = string
  default     = "185.199.108.153"  # GitHub Pages default
}

variable "enable_www_redirect" {
  description = "Enable www subdomain redirect to root"
  type        = bool
  default     = true
}

variable "enable_api_subdomain" {
  description = "Enable api subdomain"
  type        = bool
  default     = false
}

variable "api_ip" {
  description = "IP address for API subdomain"
  type        = string
  default     = ""
}

# Security Configuration
variable "enable_dnssec" {
  description = "Enable DNSSEC for domain security"
  type        = bool
  default     = true
}

variable "ssl_mode" {
  description = "Cloudflare SSL mode: off, flexible, full, strict"
  type        = string
  default     = "strict"

  validation {
    condition     = contains(["off", "flexible", "full", "strict"], var.ssl_mode)
    error_message = "ssl_mode must be one of: off, flexible, full, strict"
  }
}

variable "min_tls_version" {
  description = "Minimum TLS version: 1.0, 1.1, 1.2, 1.3"
  type        = string
  default     = "1.2"
}

variable "dmarc_policy" {
  description = "DMARC policy: none, quarantine, reject"
  type        = string
  default     = "reject"

  validation {
    condition     = contains(["none", "quarantine", "reject"], var.dmarc_policy)
    error_message = "dmarc_policy must be one of: none, quarantine, reject"
  }
}

# Email Aliases Configuration
variable "standard_aliases" {
  description = "Standard email aliases to create"
  type        = list(string)
  default     = ["support", "billing", "info"]
}

variable "custom_aliases" {
  description = "Custom email aliases with routing configuration"
  type = map(object({
    recipients = list(string)
    description = string
  }))
  default = {}
}

# Tags for Resource Organization
variable "tags" {
  description = "Tags to apply to all resources"
  type        = map(string)
  default     = {
    ManagedBy = "terraform"
    Project   = "email-infrastructure"
  }
}

# Organization Metadata
variable "org_name" {
  description = "Organization name for billing and management"
  type        = string
  default     = ""
}

variable "org_slug" {
  description = "Organization slug (URL-safe identifier)"
  type        = string
  default     = ""
}
