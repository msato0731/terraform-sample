terraform {
  required_version = "~> 1.17.3"

  # bucket は -backend-config で渡す
  backend "gcs" {
    prefix = "system-a"
  }

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
  }
}

provider "google" {
  project = var.project_id
  region  = var.region
}
