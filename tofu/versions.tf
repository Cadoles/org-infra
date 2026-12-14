terraform {
  required_version = ">= 1.10"

  required_providers {
    github = {
      source  = "integrations/github"
      version = "~> 6.13"
    }
  }

  # Temporary: the state is committed, encrypted, until it moves to an S3
  # bucket. Without a lock, applies are serialized by the workflow
  # concurrency group.
  backend "local" {
    path = "../state/terraform.tfstate"
  }

  encryption {
    key_provider "pbkdf2" "state" {
      passphrase = var.state_passphrase
    }

    method "aes_gcm" "state" {
      keys = key_provider.pbkdf2.state
    }

    state {
      method   = method.aes_gcm.state
      enforced = true
    }

    plan {
      method   = method.aes_gcm.state
      enforced = true
    }
  }
}

provider "github" {
  owner = "Cadoles"
  # Authenticates with the GITHUB_TOKEN environment variable, a GitHub App
  # installation token in CI (ORG-006).
}
