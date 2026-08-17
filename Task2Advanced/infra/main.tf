terraform {
  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.127"
    }
  }
}

provider "yandex" {
  # Ровно один из двух способов аутентификации должен быть задан -
  # для CI используется service_account_key_file (авторизованный
  # ключ сервисного аккаунта не истекает, провайдер сам обновляет
  # IAM-токен на каждый запуск), yc_token оставлен для локального
  # запуска человеком (yc iam create-token, живет ~12ч, для
  # автоматизации не годится). Значение null в блоке provider
  # равносильно отсутствию аргумента.
  token                    = var.yc_token
  service_account_key_file = var.yc_service_account_key_file
  cloud_id                 = var.yc_cloud_id
  folder_id                = var.yc_folder_id
  zone                     = var.zone
}

# Переиспользуем тот же модуль vm, что и в Task1Advanced -
# конвейер CI/CD управляет тем же переиспользуемым модулем.
module "vm" {
  source = "../../Task1Advanced/modules/vm"

  vm_name            = var.vm_name
  zone               = var.zone
  cores              = var.cores
  memory_gb          = var.memory_gb
  boot_disk_image_id = var.boot_disk_image_id
  data_disk_size_gb  = var.data_disk_size_gb
  subnet_id          = var.subnet_id
  security_group_ids = var.security_group_ids
  ssh_user           = var.ssh_user
  ssh_public_key     = var.ssh_public_key
}
