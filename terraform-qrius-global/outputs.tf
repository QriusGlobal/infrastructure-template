# =============================================================================
# OUTPUTS - qrius.global Infrastructure
# =============================================================================

output "zone_id" {
  description = "Cloudflare Zone ID"
  value       = data.cloudflare_zone.main.id
}

output "domain" {
  description = "Domain name"
  value       = var.domain
}

output "nameservers" {
  description = "Cloudflare nameservers for domain delegation"
  value       = data.cloudflare_zone.main.name_servers
}

output "dns_records" {
  description = "DNS records managed by Terraform"
  value = {
    root_a_record   = "${var.domain} → ${var.root_ip}"
    www_cname       = "www.${var.domain} → cname.vercel-dns.com"
    github_verify   = "_gh-qriusglobal-o.${var.domain}"
    google_verify   = "google83e8e74eeacdf3dc.${var.domain}"
  }
}

output "email_records" {
  description = "Purelymail email infrastructure"
  value = {
    mx_record       = "mailserver.purelymail.com (priority 10)"
    spf_record      = "v=spf1 include:_spf.purelymail.com ~all"
    dmarc_record    = "_dmarc → dmarcroot.purelymail.com"
    dkim_records    = ["purelymail1._domainkey", "purelymail2._domainkey", "purelymail3._domainkey"]
  }
}

output "security_status" {
  description = "Security configuration status"
  value = {
    dnssec_enabled = true
    ssl_mode       = "strict"
    tls_minimum    = "1.2"
    https_forced   = true
  }
}

output "email_provider" {
  description = "Email provider"
  value       = "Purelymail (fully managed via Terraform)"
}
