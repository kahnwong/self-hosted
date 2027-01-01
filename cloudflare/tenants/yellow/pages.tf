module "card_a" {
  source = "../../modules/cloudflare-pages"

  account_id = var.cloudflare_account_id
  zone_id    = var.cloudflare_zone_id

  project_name = var.card_a_project_name
  subdomain    = "${var.card_a_subdomain}.${var.cloudflare_zone_name}"
  domain_name  = var.card_a_domain_name
}
