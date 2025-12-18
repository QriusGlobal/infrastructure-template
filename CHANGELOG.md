# Changelog

All notable changes to this infrastructure template will be documented here.

## [0.0.1] - 2025-12-19

### Added
- Initial template release
- **terraform-cloudflare/** - ForwardEmail example configuration
  - DNS records (A, CNAME, MX, TXT)
  - ForwardEmail integration with aliases
  - DNSSEC, SSL strict mode
- **terraform-qrius-global/** - Purelymail example configuration
  - DNS records for Purelymail
  - DKIM keys (purelymail1-3._domainkey)
  - SPF, DMARC configuration
- **blueprints/core/** - Reusable Terraform modules
  - cloudflare-dns.tf
  - forwardemail.tf
  - google-workspace.tf
  - variables.tf
- Documentation (README.md, CLAUDE.md)
