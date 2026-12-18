variable "aws_region" {
  type    = string
  default = "ap-northeast-1"
}

variable "wif_project_id" {
  description = "Google Cloud project that holds the Workload Identity pool"
  type        = string
}

variable "bigquery_project_id" {
  description = "Google Cloud project that holds BigQuery"
  type        = string
}

variable "cluster_name" {
  type    = string
  default = "wif-bq-eks"
}

variable "k8s_namespace" {
  type    = string
  default = "bq-reader"
}

variable "k8s_service_account" {
  type    = string
  default = "bq-reader"
}

variable "kubernetes_version" {
  description = "Required: the node group module cannot resolve the default version at plan time"
  type        = string
  default     = "1.37"
}

variable "endpoint_public_access_cidrs" {
  description = "CIDR blocks allowed to reach the public EKS API endpoint"
  type        = list(string)
}

variable "availability_zones" {
  type    = list(string)
  default = ["ap-northeast-1a", "ap-northeast-1c"]
}
