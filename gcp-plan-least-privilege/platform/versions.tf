# state は手元（ローカル）に置く
terraform {
  required_version = "~> 1.17.3"

  required_providers {
    google = {
      source  = "hashicorp/google"
      version = "8.12.0"
    }
  }
}

# 3つのプロジェクトを扱うため、project はリソース毎に指定する
provider "google" {
  region = var.region
}
