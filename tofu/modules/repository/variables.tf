variable "name" {
  type = string
}

variable "description" {
  type = string
}

variable "type" {
  type = string
}

variable "maturity" {
  type     = string
  nullable = true
}

variable "visibility" {
  type = string

  validation {
    condition     = contains(["public", "private"], var.visibility)
    error_message = "Visibility is public or private."
  }
}

variable "topics" {
  type = list(string)
}

variable "homepage" {
  type     = string
  nullable = true
}

variable "pages" {
  description = "A workflow publishes GitHub Pages."
  type        = bool
}

variable "template" {
  description = "owner/name of the template of a new repository."
  type        = string
  nullable    = true
}

variable "maintainers" {
  description = "GitHub logins, in lowercase."
  type        = list(string)
}

variable "labels" {
  type = map(object({
    color       = string
    description = string
  }))
}

variable "developers_team" {
  type = string
}

variable "org_infra_app_id" {
  type = number
}

variable "checks" {
  description = "GitHub Actions job names required on pull requests to main."
  type        = list(string)
}

variable "release_tags" {
  description = "Patterns of the release tags, under refs/tags/."
  type        = list(string)
}
