variable "zone_id" {
  description = "Cloudflare Zone ID for flyrun.ai"
  type        = string
  default     = "17e6a3f6d5ca18ef55df0beb2004e141"
}

variable "primary_email_recipient" {
  description = "Primary email recipient for forwarded emails"
  type        = string
  default     = "mishal@qrius.global"
}

variable "cloudflare_api_token" {
  description = "Cloudflare API Token"
  type        = string
  sensitive   = true
}

variable "forwardemail_api_key" {
  description = "ForwardEmail API Key"
  type        = string
  sensitive   = true
}
