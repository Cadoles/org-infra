module "repository" {
  source   = "./modules/repository"
  for_each = local.managed_repositories

  name        = each.key
  description = each.value.description
  type        = each.value.type
  maturity    = try(each.value.maturity, null)
  visibility  = try(each.value.visibility, "private")
  topics      = try(each.value.topics, [])
  homepage    = try(each.value.homepage, null)
  pages       = try(each.value.pages, false)
  template    = try(each.value.template, null)
  maintainers = [for login in try(each.value.maintainers, []) : lower(login)]
  checks      = try(each.value.checks, [])

  release_tags = try(each.value.release_tags, ["v*"])

  labels           = local.labels
  developers_team  = github_team.developers.id
  org_infra_app_id = var.org_infra_app_id

  depends_on = [
    github_organization_custom_properties.type,
    github_organization_custom_properties.maturity,
  ]
}

resource "github_repository" "archived" {
  for_each = local.archived_repositories

  name     = each.key
  archived = true

  lifecycle {
    prevent_destroy = true
    # Only the archived status is managed.
    ignore_changes = [
      allow_auto_merge, allow_merge_commit, allow_rebase_merge,
      allow_squash_merge, allow_update_branch, archive_on_destroy,
      delete_branch_on_merge, description, has_discussions, has_issues,
      has_projects, has_wiki, homepage_url,
      ignore_vulnerability_alerts_during_read, is_template,
      merge_commit_message, merge_commit_title, pages,
      security_and_analysis, squash_merge_commit_message,
      squash_merge_commit_title, topics, visibility,
      web_commit_signoff_required,
    ]
  }
}
