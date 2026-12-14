variable "state_passphrase" {
  description = "Passphrase encrypting the state and plan files. At least 16 characters."
  type        = string
  sensitive   = true
}

variable "org_infra_app_id" {
  description = "ID of the org-infra GitHub App, the only actor allowed to bypass rulesets (REPO-005)."
  type        = number
}

variable "billing_email" {
  description = "Billing email of the organization, kept out of this public repository."
  type        = string
  sensitive   = true
}
