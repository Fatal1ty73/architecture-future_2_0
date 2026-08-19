terraform {
  required_version = ">= 1.5.0"

  backend "s3" {
    endpoints = {
      s3 = "https://storage.yandexcloud.net"
    }
    bucket = "future20-terraform-state"
    key    = "task2-advanced/infra.tfstate"
    region = "ru-central1"

    skip_credentials_validation = true
    skip_region_validation      = true
    skip_metadata_api_check     = true
    skip_requesting_account_id  = true
    use_path_style              = true
  }
}
