output "zone_id" {
  description = "Cloudflare Zone ID"
  value       = data.cloudflare_zone.main.id
}

output "zone_name" {
  description = "Cloudflare Zone Name"
  value       = data.cloudflare_zone.main.name
}

output "forwardemail_domain" {
  description = "ForwardEmail domain name"
  value       = forwardemail_domain.flyrun_ai.name
}

output "email_aliases" {
  description = "All configured email aliases"
  value = {
    agent    = forwardemail_alias.agent.name
    support  = forwardemail_alias.support.name
    billing  = forwardemail_alias.billing.name
    orders   = forwardemail_alias.orders.name
    returns  = forwardemail_alias.returns.name
    accounts = forwardemail_alias.accounts.name
    help     = forwardemail_alias.help.name
    hi       = forwardemail_alias.hi.name
    mishal   = forwardemail_alias.mishal.name
  }
}

output "dns_records_summary" {
  description = "Summary of DNS records"
  value = {
    mx_records = "mx1.forwardemail.net (10), mx2.forwardemail.net (20)"
    spf = cloudflare_record.spf.content
    dmarc = cloudflare_record.dmarc.content
  }
}
