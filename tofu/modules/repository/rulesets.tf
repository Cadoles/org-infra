# Rulesets are free for public repositories only. A bypass skips every rule
# of a ruleset, so integrity and review are two rulesets (REPO-005).

moved {
  from = github_repository_ruleset.main
  to   = github_repository_ruleset.integrity
}

# REPO-005, GIT-003
resource "github_repository_ruleset" "integrity" {
  count = local.public ? 1 : 0

  repository  = github_repository.this.name
  name        = "integrity"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  bypass_actors {
    actor_type  = "Integration"
    actor_id    = var.org_infra_app_id
    bypass_mode = "always"
  }

  rules {
    deletion                = true
    non_fast_forward        = true
    required_linear_history = true
    required_signatures     = true

    # CI-002
    dynamic "required_status_checks" {
      for_each = length(var.checks) > 0 ? [1] : []
      content {
        strict_required_status_checks_policy = false

        dynamic "required_check" {
          for_each = toset(var.checks)
          content {
            context        = required_check.value
            integration_id = local.github_actions_app_id
          }
        }
      }
    }
  }
}

data "github_user" "single_maintainer" {
  count = local.public && local.single_maintainer != null ? 1 : 0

  username = local.single_maintainer
}

# REPO-005, REPO-006
resource "github_repository_ruleset" "review" {
  count = local.public ? 1 : 0

  repository  = github_repository.this.name
  name        = "review"
  target      = "branch"
  enforcement = "active"

  conditions {
    ref_name {
      include = ["~DEFAULT_BRANCH"]
      exclude = []
    }
  }

  bypass_actors {
    actor_type  = "Integration"
    actor_id    = var.org_infra_app_id
    bypass_mode = "always"
  }

  # A single maintainer merges their own pull requests, through a pull
  # request (REPO-006).
  dynamic "bypass_actors" {
    for_each = data.github_user.single_maintainer
    content {
      actor_type  = "User"
      actor_id    = tonumber(bypass_actors.value.id)
      bypass_mode = "pull_request"
    }
  }

  rules {
    pull_request {
      required_approving_review_count = local.review_required ? 1 : 0
      require_code_owner_review       = local.review_required
      dismiss_stale_reviews_on_push   = true
      allowed_merge_methods           = ["squash"]
    }
  }
}

# REPO-007: release tags cannot be moved or deleted.
resource "github_repository_ruleset" "tags" {
  count = local.public ? 1 : 0

  repository  = github_repository.this.name
  name        = "release tags"
  target      = "tag"
  enforcement = "active"

  conditions {
    ref_name {
      include = [for pattern in var.release_tags : "refs/tags/${pattern}"]
      exclude = []
    }
  }

  bypass_actors {
    actor_type  = "Integration"
    actor_id    = var.org_infra_app_id
    bypass_mode = "always"
  }

  rules {
    update           = true
    deletion         = true
    non_fast_forward = true
  }
}
