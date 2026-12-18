output "oidc_issuer" {
  value = module.eks.cluster_oidc_issuer_url
}

output "pool_id" {
  value = local.pool_id
}

output "provider_name" {
  value = local.provider_name
}

output "k8s_token_audience" {
  value = "https://iam.googleapis.com/${local.provider_name}"
}

output "cred_config_audience" {
  value = "//iam.googleapis.com/${local.provider_name}"
}

output "principal" {
  value = local.principal
}

output "credential_configuration_json" {
  value = jsonencode({
    universe_domain    = "googleapis.com"
    type               = "external_account"
    audience           = "//iam.googleapis.com/${local.provider_name}"
    subject_token_type = "urn:ietf:params:oauth:token-type:jwt"
    token_url          = "https://sts.googleapis.com/v1/token"
    token_info_url     = "https://sts.googleapis.com/v1/introspect"
    credential_source = {
      file = "/var/run/service-account/token"
      format = {
        type = "text"
      }
    }
  })
}

output "cluster_name" {
  value = module.eks.cluster_name
}

output "bigquery_project_id" {
  value = var.bigquery_project_id
}

output "dataset_id" {
  value = google_bigquery_dataset.wif_eks_test.dataset_id
}

output "project_number" {
  value = local.project_number
}
