terraform {
  required_providers {
    github = {
      source = "integrations/github"
    }
  }
}

locals {
  public = var.visibility == "public"

  # REPO-006: approvals on public stable and maintenance repositories; a
  # repository without maturity is stable.
  review_required   = local.public && contains(["stable", "maintenance"], coalesce(var.maturity, "stable"))
  single_maintainer = length(var.maintainers) == 1 ? var.maintainers[0] : null

  # Only GitHub Actions may report a required check.
  github_actions_app_id = 15368
}

resource "github_repository" "this" {
  name         = var.name
  description  = var.description
  homepage_url = var.homepage
  visibility   = var.visibility
  topics       = sort(distinct(concat(var.topics, [var.type]))) # REPO-002

  has_issues      = true # REPO-013
  has_wiki        = false
  has_projects    = true
  has_discussions = false

  # REPO-004: squash merge with the pull request title and description.
  allow_squash_merge          = true
  allow_merge_commit          = false
  allow_rebase_merge          = false
  squash_merge_commit_title   = "PR_TITLE"
  squash_merge_commit_message = "PR_BODY"
  delete_branch_on_merge      = true
  allow_update_branch         = true
  allow_auto_merge            = false

  # GIT-006: web commit sign-off is enforced by the organization settings;
  # GitHub rejects setting it on a repository.

  archive_on_destroy = true

  dynamic "template" {
    for_each = var.template == null ? [] : [split("/", var.template)]
    content {
      owner      = template.value[0]
      repository = template.value[1]
    }
  }

  # SEC-005: free for public repositories only.
  dynamic "security_and_analysis" {
    for_each = local.public ? [1] : []
    content {
      secret_scanning {
        status = "enabled"
      }
      secret_scanning_push_protection {
        status = "enabled"
      }
    }
  }

  lifecycle {
    prevent_destroy = true
    # Pages moved to github_repository_pages: removing the deprecated block
    # from this resource would disable Pages.
    ignore_changes = [pages]
  }
}

resource "github_repository_pages" "this" {
  count = var.pages ? 1 : 0

  repository = github_repository.this.name
  build_type = "workflow"
}

# GEN-005
resource "github_repository_custom_property" "type" {
  repository     = github_repository.this.name
  property_name  = "cadoles-type"
  property_type  = "single_select"
  property_value = [var.type]
}

resource "github_repository_custom_property" "maturity" {
  count = var.maturity == null ? 0 : 1

  repository     = github_repository.this.name
  property_name  = "cadoles-maturity"
  property_type  = "single_select"
  property_value = [var.maturity]
}

# ORG-004
resource "github_team_repository" "developers" {
  team_id    = var.developers_team
  repository = github_repository.this.name
  permission = "push"
}

# SEC-004
resource "github_repository_vulnerability_alerts" "this" {
  repository = github_repository.this.name
  enabled    = true
}

resource "github_repository_dependabot_security_updates" "this" {
  repository = github_repository.this.name
  enabled    = true

  depends_on = [github_repository_vulnerability_alerts.this]
}

# COMM-005: created or updated, never deleted, so `area/` labels stay.
resource "github_issue_label" "standard" {
  for_each = var.labels

  repository  = github_repository.this.name
  name        = each.key
  color       = each.value.color
  description = each.value.description
}

# REPO-008
resource "github_repository_file" "codeowners" {
  count = length(var.maintainers) > 0 ? 1 : 0

  repository          = github_repository.this.name
  branch              = "main"
  file                = ".github/CODEOWNERS"
  content             = "# Managed by Cadoles/org-infra (REPO-008).\n* ${join(" ", formatlist("@%s", var.maintainers))}\n"
  commit_message      = "chore: update CODEOWNERS from org-infra"
  overwrite_on_create = true
}
