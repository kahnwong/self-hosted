
resource "cloudflare_dns_record" "txt" {
  name    = var.cloudflare_zone_name
  proxied = false
  ttl     = 1
  type    = "TXT"
  content = data.sops_file.secrets.data["TXT_VALUE"]
  zone_id = var.cloudflare_zone_id
}

resource "cloudflare_dns_record" "mx" {
  name     = var.cloudflare_zone_name
  priority = 1
  proxied  = false
  ttl      = 1
  type     = "MX"
  content  = "smtp.google.com"
  zone_id  = var.cloudflare_zone_id
}
