resource "random_id" "pool" {
  byte_length = 3
}

data "google_project" "wif" {
  project_id = var.wif_project_id
}

locals {
  project_number = data.google_project.wif.number
  pool_id        = "eks-bq-${random_id.pool.hex}"
  provider_id    = "eks-oidc"

  principal = "principal://iam.googleapis.com/projects/${local.project_number}/locations/global/workloadIdentityPools/${local.pool_id}/subject/system:serviceaccount:${var.k8s_namespace}:${var.k8s_service_account}"

  provider_name = "projects/${local.project_number}/locations/global/workloadIdentityPools/${local.pool_id}/providers/${local.provider_id}"
}

resource "google_iam_workload_identity_pool" "eks" {
  workload_identity_pool_id = local.pool_id
  display_name              = "EKS BigQuery test"
}

resource "google_iam_workload_identity_pool_provider" "eks" {
  workload_identity_pool_id          = google_iam_workload_identity_pool.eks.workload_identity_pool_id
  workload_identity_pool_provider_id = local.provider_id
  display_name                       = var.cluster_name

  attribute_mapping = {
    "google.subject"      = "assertion.sub"
    "attribute.namespace" = "assertion['kubernetes.io']['namespace']"
  }
  attribute_condition = "assertion['kubernetes.io']['namespace'] in ['${var.k8s_namespace}']"

  oidc {
    issuer_uri = module.eks.cluster_oidc_issuer_url
  }
}

resource "google_bigquery_dataset" "wif_eks_test" {
  project                    = var.bigquery_project_id
  dataset_id                 = "wif_eks_test"
  location                   = "asia-northeast1"
  delete_contents_on_destroy = true
}

resource "google_bigquery_table" "items" {
  project             = var.bigquery_project_id
  dataset_id          = google_bigquery_dataset.wif_eks_test.dataset_id
  table_id            = "items"
  deletion_protection = false

  schema = jsonencode([
    { name = "id", type = "INT64", mode = "NULLABLE" },
    { name = "name", type = "STRING", mode = "NULLABLE" },
  ])
}

resource "google_bigquery_dataset_iam_member" "data_viewer" {
  project    = var.bigquery_project_id
  dataset_id = google_bigquery_dataset.wif_eks_test.dataset_id
  role       = "roles/bigquery.dataViewer"
  # データセットの IAM はデータセットの access リストとして書き込まれるため、
  # principal:// は iamMember: を前に付けないとパースエラーになる
  member = "iamMember:${local.principal}"
}

resource "google_project_iam_member" "job_user" {
  project = var.bigquery_project_id
  role    = "roles/bigquery.jobUser"
  member  = local.principal
}
