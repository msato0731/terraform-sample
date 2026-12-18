provider "aws" {
  region = var.aws_region
}

provider "google" {
  project = var.wif_project_id
}
