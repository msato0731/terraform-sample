terraform {
  required_version = "~> 1.17.3"

  # bucket は -backend-config で渡す
  backend "gcs" {
    prefix = "system-b"
  }
}

# system-b の state を作るためだけのリソース
resource "terraform_data" "system_b" {
  input = "system-b"
}
