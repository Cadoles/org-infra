locals {
  members      = yamldecode(file("${path.module}/../members.yaml"))
  labels       = yamldecode(file("${path.module}/../labels.yaml"))
  repositories = yamldecode(file("${path.module}/../repositories.yaml"))

  # GitHub returns logins in lowercase.
  owners     = toset([for login in local.members.owners : lower(login)])
  developers = setunion(local.owners, [for login in local.members.members : lower(login)])

  managed_repositories  = local.repositories.repositories
  archived_repositories = toset(local.repositories.archived_repositories)

  # Values of Cadoles/standards profiles.yaml.
  types    = ["library", "service", "cli", "docs", "infra", "tooling", "template"]
  maturity = ["experimental", "stable", "maintenance"]
}
