# Existing resources, imported by the first apply. Remove this file once the
# state holds them.

import {
  to = github_organization_settings.this
  id = "Cadoles"
}

import {
  to = github_actions_organization_permissions.this
  id = "Cadoles"
}

import {
  for_each = local.developers
  to       = github_membership.this[each.key]
  id       = "Cadoles:${each.key}"
}

import {
  to = github_team.developers
  id = "21039810"
}

import {
  to = github_team_members.developers
  id = "21039810"
}

import {
  for_each = local.managed_repositories
  to       = module.repository[each.key].github_repository.this
  id       = each.key
}

import {
  for_each = local.archived_repositories
  to       = github_repository.archived[each.key]
  id       = each.key
}
