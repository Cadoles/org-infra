resource "github_organization_settings" "this" {
  name          = "Cadoles"
  description   = "Libérez votre IT"
  blog          = "https://www.cadoles.com/"
  email         = "contact@cadoles.com"
  location      = "Dijon, France"
  billing_email = var.billing_email

  # ORG-004: members read everything and write through the developers team.
  default_repository_permission = "read"

  # ORG-002: repositories are created through org-infra only.
  members_can_create_repositories          = false
  members_can_create_public_repositories   = false
  members_can_create_private_repositories  = false
  members_can_create_internal_repositories = false
  members_can_fork_private_repositories    = false

  members_can_create_pages         = true
  members_can_create_public_pages  = true
  members_can_create_private_pages = true

  has_organization_projects = true
  has_repository_projects   = true

  # GIT-006: commits made in the web interface carry a sign-off.
  web_commit_signoff_required = true

  # SEC-004, SEC-005 for new repositories.
  dependency_graph_enabled_for_new_repositories                = true
  dependabot_alerts_enabled_for_new_repositories               = true
  dependabot_security_updates_enabled_for_new_repositories     = true
  secret_scanning_enabled_for_new_repositories                 = true
  secret_scanning_push_protection_enabled_for_new_repositories = true
  advanced_security_enabled_for_new_repositories               = false
}

# ORG-005: all actions are allowed, pinned to a full commit SHA.
resource "github_actions_organization_permissions" "this" {
  enabled_repositories = "all"
  allowed_actions      = "all"
  sha_pinning_required = true
}

# GEN-005: repository profile.
resource "github_organization_custom_properties" "type" {
  property_name      = "cadoles-type"
  value_type         = "single_select"
  allowed_values     = local.types
  required           = false
  description        = "Repository type, from the Cadoles standards profiles."
  values_editable_by = "org_actors"
}

resource "github_organization_custom_properties" "maturity" {
  property_name      = "cadoles-maturity"
  value_type         = "single_select"
  allowed_values     = local.maturity
  required           = false
  description        = "Repository maturity, from the Cadoles standards profiles."
  values_editable_by = "org_actors"
}
