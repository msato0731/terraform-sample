variable "seed_project_id" {
  type = string
}

variable "wif_project_id" {
  type = string
}

variable "system_a_project_id" {
  type = string
}

variable "region" {
  type    = string
  default = "asia-northeast1"
}

variable "state_bucket_name" {
  type = string
}

variable "github_repository" {
  description = "<OWNER>@<OWNER_ID>/<REPO>@<REPO_ID> の形式。2026-07-15 以前に作成し、新形式になっていないリポジトリは <OWNER>/<REPO>"
  type        = string
}

variable "github_repository_owner_id" {
  type = string
}
