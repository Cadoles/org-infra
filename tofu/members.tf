resource "github_membership" "this" {
  for_each = local.developers

  username = each.key
  role     = contains(local.owners, each.key) ? "admin" : "member"
}

# ORG-004: a single team holds every developer.
resource "github_team" "developers" {
  name        = "Developer"
  description = "Every developer of the organization, with write access to every active repository."
  privacy     = "closed"
}

resource "github_team_members" "developers" {
  team_slug = github_team.developers.slug

  dynamic "members" {
    for_each = local.developers
    content {
      username = members.key
      # GitHub makes organization owners maintainers of every team.
      role = contains(local.owners, members.key) ? "maintainer" : "member"
    }
  }
}
