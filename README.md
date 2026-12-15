# org-infra

Settings, members, teams and repositories of the Cadoles GitHub organization,
managed as code with OpenTofu
([ORG-001](https://cadoles.github.io/standards/rules/organization/#org-001)).
Every change to the organization is a pull request to this repository.

![License: GPL-3.0-or-later](https://img.shields.io/badge/license-GPL--3.0--or--later-blue)

> [!WARNING]
> Experimental. The state is committed, encrypted, until it moves to an S3
> bucket.

## Getting started

Most changes only touch the YAML files at the root:

| File | Content |
|---|---|
| [`repositories.yaml`](repositories.yaml) | Repositories, with their type, maturity, visibility and topics. |
| [`members.yaml`](members.yaml) | Owners and members of the organization. |
| [`labels.yaml`](labels.yaml) | Standard labels of every repository. |

Open a pull request: the `tofu` workflow comments the plan on it. Once the
pull request is merged, the workflow applies it.

To check a change locally, install OpenTofu, Python and Node.js, then run:

```sh
pip install -r requirements.txt
make lint test
```

## Usage

### Create a repository

Add an entry to `repositories.yaml` with its `description`, `type`,
`maturity` and `template`, for example `template: Cadoles/template-go`.
Add its `maintainers` once the template has created its first commit:
org-infra writes them to `CODEOWNERS` on `main`.
Repositories start private
([ORG-002](https://cadoles.github.io/standards/rules/organization/#org-002)).

### Import a repository from another forge

Add an entry with its `origin` and `visibility: private`, then follow the
[migration guide](https://cadoles.github.io/standards/migrating/).

### Make a repository public

Set `visibility: public`, and state in the pull request description that
the history was checked
([SEC-012](https://cadoles.github.io/standards/rules/security/#sec-012)).

### Archive a repository

Add a notice at the top of its README
([REPO-011](https://cadoles.github.io/standards/rules/repository/#repo-011)),
then move it to `archived_repositories`, with a `moved` block from
`module.repository["<name>"].github_repository.this` to
`github_repository.archived["<name>"]` in
[`tofu/repositories.tf`](tofu/repositories.tf).

### What is applied

- Organization settings, Actions policy and custom properties:
  [`tofu/organization.tf`](tofu/organization.tf).
- Memberships and the developers team: [`tofu/members.tf`](tofu/members.tf).
- For each repository: settings, custom properties, team access, Dependabot,
  labels, `CODEOWNERS` from its maintainers, and, for public repositories,
  secret scanning and three rulesets:
  [`tofu/modules/repository/`](tofu/modules/repository/).
  - `integrity` on `main`: the GitHub Actions jobs listed in `checks` pass,
    signed commits, linear history, no force push or deletion; only the
    org-infra App bypasses it.
  - `review` on `main`: pull requests, squash merge, and for stable and
    maintenance repositories one code owner approval; a single maintainer
    bypasses it to merge their own pull requests.
  - `release tags`: `v*` tags cannot be moved or deleted.

Private vulnerability reporting is not supported by the OpenTofu provider
yet: it is enabled for all repositories in the organization settings.

### Workflow and credentials

The [`tofu` workflow](.github/workflows/tofu.yml) lints and validates every
change, plans on pull requests, plans every Monday to detect drift, and
applies on `main`. It authenticates with two GitHub Apps owned by the organization
([ORG-006](https://cadoles.github.io/standards/rules/organization/#org-006)):

| App | Permissions | Used by |
|---|---|---|
| org-infra | Write on what is listed below | `apply` and `drift` jobs, in the `apply` environment restricted to `main` |
| org-infra reader | Read on the same, except Contents | `plan` job |

Permissions, both Apps installed on all repositories:

- Organization: Administration, Members, Custom properties (admin for
  org-infra).
- Repository: Administration, Contents (org-infra only, to commit the
  state), Custom properties, Issues, Pages, Metadata (read).

| Name | Kind | Where |
|---|---|---|
| `ORG_INFRA_APP_ID` | Variable | Repository |
| `ORG_INFRA_APP_CLIENT_ID` | Variable | Repository |
| `ORG_INFRA_APP_PRIVATE_KEY` | Secret | `apply` environment |
| `ORG_INFRA_READER_CLIENT_ID` | Variable | Repository |
| `ORG_INFRA_READER_PRIVATE_KEY` | Secret | Repository |
| `STATE_PASSPHRASE` | Secret | Repository |
| `BILLING_EMAIL` | Secret | Repository |

GitHub hides ruleset bypass actors and merge settings from the reader App,
so the plan of a pull request always shows them as changes: a
`bypass_actors` block added to every ruleset, and `allow_squash_merge`,
`allow_update_branch` and `delete_branch_on_merge` on every repository. The
drift detection runs with the org-infra App, in the `apply` environment, and
sees them.

The apply commits the encrypted state to `state/` through the GitHub API, as
the org-infra App, which is the only actor allowed to bypass the rulesets.

## Contributing

See the [contributing guide](https://github.com/Cadoles/.github/blob/main/CONTRIBUTING.md).
Changes here apply to the whole organization: the pull request description
explains their effect, and the plan comment shows it.

## License

[GPL-3.0-or-later](LICENSE).
