locals {
  # Plan 用サービスアカウントの API 呼び出しは system-a 側で有効化されている必要があるため、system-a にも IAM 系を含める
  apis = {
    seed = {
      project  = var.seed_project_id
      services = ["cloudresourcemanager", "storage"]
    }
    wif = {
      project  = var.wif_project_id
      services = ["cloudresourcemanager", "iam", "iamcredentials", "sts"]
    }
    system_a = {
      project  = var.system_a_project_id
      services = ["cloudresourcemanager", "iam", "iamcredentials", "pubsub", "storage"]
    }
  }

  project_services = merge([
    for key, v in local.apis : {
      for s in v.services : "${key}/${s}" => {
        project = v.project
        service = "${s}.googleapis.com"
      }
    }
  ]...)
}

resource "google_project_service" "this" {
  for_each = local.project_services

  project            = each.value.project
  service            = each.value.service
  disable_on_destroy = false
}
