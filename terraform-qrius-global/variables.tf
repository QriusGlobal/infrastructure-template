# =============================================================================
# VARIABLES - qrius.global Infrastructure
# =============================================================================

# Domain Configuration
variable "domain" {
  description = "Primary domain name"
  type        = string
  default     = "qrius.global"
}

# Cloudflare Configuration
variable "cloudflare_api_token" {
  description = "Cloudflare API token with Zone:DNS:Edit, Zone:Zone Settings:Edit, Zone:Zone:Read permissions"
  type        = string
  sensitive   = true
}

variable "cloudflare_zone_id" {
  description = "Cloudflare Zone ID for qrius.global"
  type        = string
}

# DNS Configuration
variable "root_ip" {
  description = "IP address for root domain A record (GitHub Pages default)"
  type        = string
  default     = "185.199.108.153"
}

# =============================================================================
# EMAIL PROVIDER (Disabled - using Purelymail)
# =============================================================================
# Uncomment when ready to migrate from Purelymail to ForwardEmail
#
# variable "email_provider" {
#   description = "Email provider: 'forwardemail', 'google_workspace', or 'none'"
#   type        = string
#   default     = "none"
# }
#
# variable "forwardemail_api_key" {
#   description = "ForwardEmail API key"
#   type        = string
#   default     = ""
#   sensitive   = true
# }
#
# variable "admin_email" {
#   description = "Primary admin email for forwarding"
#   type        = string
#   default     = "mishal@qrius.global"
# }
