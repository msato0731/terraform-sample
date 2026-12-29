output "state_bucket_name" {
  value = google_storage_bucket.tfstate.name
}

output "workload_identity_provider" {
  value = google_iam_workload_identity_pool_provider.github.name
}

output "plan_service_account_email" {
  value = google_service_account.plan.email
}
