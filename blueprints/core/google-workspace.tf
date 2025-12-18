# =============================================================================
# GOOGLE WORKSPACE CONFIGURATION
# Full productivity suite with email, calendar, docs
# Cost: $6/user/month (Business Starter)
# =============================================================================

terraform {
  required_providers {
    googleworkspace = {
      source  = "hashicorp/googleworkspace"
      version = "~> 0.7"
    }
    random = {
      source  = "hashicorp/random"
      version = "~> 3.0"
    }
  }
}

provider "googleworkspace" {
  credentials             = var.google_workspace_credentials
  customer_id             = var.google_workspace_customer_id
  impersonated_user_email = var.google_workspace_impersonated_user
}

# =============================================================================
# DOMAIN SETUP
# =============================================================================

resource "googleworkspace_domain" "primary" {
  count = var.email_provider == "google_workspace" ? 1 : 0

  domain_name = var.domain
}

# =============================================================================
# ADMIN USER
# =============================================================================

# Generate secure password for admin user
resource "random_password" "workspace_admin" {
  count   = var.email_provider == "google_workspace" ? 1 : 0
  length  = 24
  special = true
}

resource "googleworkspace_user" "admin" {
  count = var.email_provider == "google_workspace" ? 1 : 0

  primary_email = "admin@${var.domain}"
  password      = random_password.workspace_admin[0].result

  name {
    family_name = "Administrator"
    given_name  = "System"
  }

  # Admin roles
  is_admin = true

  # Account settings
  change_password_at_next_login = true
  include_in_global_address_list = false
}

# =============================================================================
# EMAIL GROUPS (ALIASES)
# =============================================================================

# Create groups for standard aliases
resource "googleworkspace_group" "standard" {
  for_each = var.email_provider == "google_workspace" ? toset(var.standard_aliases) : []

  email = "${each.value}@${var.domain}"
  name  = title(each.value)

  # Group settings
  description = "${title(each.value)} email group"
}

# Add admin as member of all groups
resource "googleworkspace_group_member" "admin_membership" {
  for_each = var.email_provider == "google_workspace" ? toset(var.standard_aliases) : []

  group_id = googleworkspace_group.standard[each.key].id
  email    = googleworkspace_user.admin[0].primary_email
  role     = "MEMBER"
}

# =============================================================================
# CUSTOM GROUPS
# =============================================================================

resource "googleworkspace_group" "custom" {
  for_each = var.email_provider == "google_workspace" ? var.custom_aliases : {}

  email       = "${each.key}@${var.domain}"
  name        = each.value.description
  description = each.value.description
}

# =============================================================================
# DOMAIN VERIFICATION TXT RECORD
# =============================================================================

# Google Workspace domain verification
# Note: Actual verification code must be obtained from Google Admin Console
resource "cloudflare_record" "google_verification" {
  count   = var.email_provider == "google_workspace" ? 1 : 0
  zone_id = data.cloudflare_zone.main.id
  name    = var.domain
  content = "google-site-verification=PLACEHOLDER"
  type    = "TXT"
  proxied = false
  comment = "Google Workspace domain verification - update with actual code"

  lifecycle {
    ignore_changes = [content]
  }
}

# =============================================================================
# OUTPUTS
# =============================================================================

output "google_workspace_domain" {
  description = "Google Workspace domain name"
  value       = var.email_provider == "google_workspace" ? googleworkspace_domain.primary[0].domain_name : null
}

output "google_workspace_admin_email" {
  description = "Google Workspace admin email"
  value       = var.email_provider == "google_workspace" ? googleworkspace_user.admin[0].primary_email : null
}

output "google_workspace_admin_password" {
  description = "Google Workspace admin initial password (change on first login)"
  value       = var.email_provider == "google_workspace" ? random_password.workspace_admin[0].result : null
  sensitive   = true
}

output "google_workspace_groups_created" {
  description = "List of Google Workspace groups (email aliases) created"
  value       = var.email_provider == "google_workspace" ? concat(
    [for group in googleworkspace_group.standard : group.email],
    [for group in googleworkspace_group.custom : group.email]
  ) : []
}

output "google_calendar_caldav_url" {
  description = "Google Calendar CalDAV URL"
  value       = var.email_provider == "google_workspace" ? "https://www.google.com/calendar/dav" : null
}

output "google_contacts_carddav_url" {
  description = "Google Contacts CardDAV URL"
  value       = var.email_provider == "google_workspace" ? "https://www.googleapis.com/.well-known/carddav" : null
}

output "google_admin_console_url" {
  description = "Google Admin Console URL"
  value       = var.email_provider == "google_workspace" ? "https://admin.google.com" : null
}

# =============================================================================
# NOTES
# =============================================================================

# Google Workspace Features:
# - Full email hosting (not just forwarding)
# - 30GB storage per user (Business Starter)
# - Google Calendar (native CalDAV)
# - Google Contacts (native CardDAV)
# - Google Drive, Docs, Sheets, Slides
# - Google Meet (video conferencing)
# - Mobile device management
#
# CalDAV/CardDAV Integration:
# - Native support (no additional setup)
# - Works with all CalDAV/CardDAV clients
# - Cal.com integration via OAuth
# - Apple Calendar/Contacts
# - Thunderbird
#
# Post-Setup Steps:
# 1. Login to Google Admin Console (admin@domain.com)
# 2. Complete domain verification
# 3. Generate DKIM key and add to DNS
# 4. Configure organization settings
# 5. Add additional users if needed
#
# Pricing (2024):
# - Business Starter: $6/user/month
# - Business Standard: $12/user/month (2TB storage)
# - Business Plus: $18/user/month (5TB storage + advanced security)
