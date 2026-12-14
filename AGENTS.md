# AGENTS.md

## Project

Settings, members, teams and repositories of the Cadoles GitHub
organization, managed with OpenTofu. A merge to `main` applies to the live
organization: every change here has effects outside this repository.

## Layout

- `repositories.yaml`, `members.yaml`, `labels.yaml`: the data most changes
  touch.
- `tofu/`: root module. `organization.tf` (settings, Actions policy, custom
  properties), `members.tf`, `repositories.tf`. One-time imports of
  existing resources go in `imports.tf`, removed once applied.
- `tofu/modules/repository/`: everything applied to one repository,
  rulesets included.
- `state/`: encrypted state, written by the `apply` job only.
- `scripts/commit-state.sh`: commits the state through the GitHub API.

## Commands

Dependencies: OpenTofu, `pip install -r requirements.txt`, Node.js for
`npx`.

- `make fmt`: format the OpenTofu files.
- `make lint`: check formatting, lint YAML and Markdown.
- `make test`: validate the configuration, without credentials.
- `make plan`: plan against the organization; needs the variables and
  token listed in the README.

## Conventions

- Values come from the Cadoles standards: types and maturity from
  `profiles.yaml`, settings from the rules. Comments name the rule a setting
  implements, for example `# REPO-005`.
- GitHub returns logins in lowercase; compare them in lowercase.
- Repositories are never destroyed: removing one is archiving it (see the
  README).

## Do not

- Run `tofu apply`, or edit `state/`: only the `apply` job does.
- Add a secret, token, billing data or personal data to a file: they come
  from the workflow secrets.
- Weaken a ruleset or an organization setting without saying so in the pull
  request description.
