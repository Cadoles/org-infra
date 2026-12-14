# Pages of repositories configured through the deprecated pages block of
# github_repository. Remove once applied.
import {
  for_each = { for name, repo in local.managed_repositories : name => repo if try(repo.pages, false) }
  to       = module.repository[each.key].github_repository_pages.this[0]
  id       = each.key
}
