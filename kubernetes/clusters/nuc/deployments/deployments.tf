# to test locally, run
# helm template ntfy  ../../charts/base/chart --values helm/deployments/default/ntfy.yaml

locals {
  deployments_base = tomap({
    default = []
    infrastructure = [
      "authentik-valkey",
      "bifrost",
      "forgejo",
      "forgejo-anubis",
      "garage",
      "llm-honeypot",
      "ntfy",
    ]
    services = [
      "cloud",
      "cpubench",
      "crabfit-api",
      "dashboard",
      "fava",
      "freellmapi",
      # "fusion",
      "golinks",
      "golinks-anubis",
      "immich",
      "immich-machine-learning",
      "immich-valkey",
      "invidious",
      "invidious-companion",
      "koito",
      "koreader-sync-server",
      "ladder",
      "linkding",
      "livegrep-backend", "livegrep-frontend",
      "miniflux",
      "navidrome",
      "notes",
      "qrcode-api",
      "readeck",
      "redlib",
      "retrooo",
      "sloptotal",
      "sshx",
      "supersecretmessage", "supersecretmessage-vault",
      "todotxt",
      "wabbajack",
      "wakapi",
      "weather-api",
    ]
  })
  deployments_knative = tomap({
    infrastructure = [
    ]
    playground = [
    ]
    services = [
      "crabfit",
      "jellyfin",
      "opengist",
      "rustpad",
      "stirling-pdf",
      "thai-tech-cal",
    ]
  })
  deployments_cloudnative_pg = tomap({
    default = [
    ]
    # harbor = ["harbor-postgres"]
    infrastructure = [
      "authentik-postgres",
      "forgejo-postgres",
    ]
    playground = ["postgres-playground"]
    services = [
      "immich-postgres",
      "invidious-postgres",
      "miniflux-postgres",
      "wakapi-postgres",
    ]
  })
}

module "base" {
  source = "../../../modules/deployments"

  deployments   = local.deployments_base
  chart_name    = "base"
  chart_version = "0.4.1"
  values_extras = []
}


module "knative" {
  source = "../../../modules/deployments"

  deployments   = local.deployments_knative
  chart_name    = "base-knative"
  chart_version = "0.3.0"
  values_extras = [
    # "./resources/valuesTaintNodeSelector.yaml",
  ]
}

module "cloudnative_pg" {
  source = "../../../modules/deployments"

  deployments   = local.deployments_cloudnative_pg
  chart_name    = "cloudnative-pg"
  chart_version = "0.2.4"
  values_extras = [
    # "./resources/valuesTaintNodeSelector.yaml",
  ]
}

# ------ notes-sync ------ #
resource "kubernetes_manifest" "notes" {
  manifest = yamldecode(file("../../../specs/deployments/services/notes-sync.yaml"))
}

# # ------ harbor ------ #
# resource "helm_release" "harbor" {
#   name       = "harbor"
#   namespace  = "harbor"
#   repository = "https://helm.goharbor.io"
#   version    = "1.19.1"
#   chart      = "harbor"
#
#   values = [
#     file("../../../specs/deployments/harbor/values.yaml")
#   ]
#
#   set = [{
#     name  = "harborAdminPassword"
#     value = var.registry_password
#   }]
# }

# ------ authentik ------ #
resource "helm_release" "authentik" {
  name       = "authentik"
  namespace  = "infrastructure"
  repository = "https://charts.goauthentik.io"
  version    = "2026.11.1"
  chart      = "authentik"

  values = [
    file("../../../specs/deployments/infrastructure/authentik.values.yaml"),
  ]
}

# ------ agent-sandbox ------ #
resource "helm_release" "sandbox" {
  name       = "sandbox"
  namespace  = "agent-sandboxes"
  repository = "oci://ghcr.io/kahnwong/charts"
  version    = "0.6.0"
  chart      = "base"

  values = [
    file("../../../specs/deployments/agent-sandboxes/sandbox.yaml"),
  ]
}




resource "kubernetes_manifest" "sandbox_network_policy" {
  manifest = yamldecode(file("../../../specs/deployments/agent-sandboxes/network-policy.yaml"))
}

# ------ kubevirt ------ #
resource "kubernetes_manifest" "kubevirt_network_policy" {
  manifest = yamldecode(file("../../../specs/deployments/vms/network-policy.yaml"))
}
