resource "google_storage_bucket" "tfstate" {
  project                     = var.seed_project_id
  name                        = var.state_bucket_name
  location                    = var.region
  uniform_bucket_level_access = true
  public_access_prevention    = "enforced"

  versioning {
    enabled = true
  }

  depends_on = [google_project_service.this]
}

resource "google_storage_managed_folder" "system" {
  for_each = toset(["system-a", "system-b"])

  bucket = google_storage_bucket.tfstate.name
  name   = "${each.key}/"
}

resource "google_service_account" "plan" {
  project    = var.system_a_project_id
  account_id = "tf-plan"

  depends_on = [google_project_service.this]
}

resource "google_storage_managed_folder_iam_member" "plan_state" {
  bucket         = google_storage_bucket.tfstate.name
  managed_folder = google_storage_managed_folder.system["system-a"].name
  role           = "roles/storage.objectViewer"
  member         = google_service_account.plan.member
}
