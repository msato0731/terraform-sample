resource "google_project_iam_member" "plan_pubsub_viewer" {
  project = var.system_a_project_id
  role    = "roles/pubsub.viewer"
  member  = google_service_account.plan.member
}
