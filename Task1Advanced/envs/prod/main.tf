terraform {
  required_version = ">= 1.5.0"

  required_providers {
    yandex = {
      source  = "yandex-cloud/yandex"
      version = "~> 0.127"
    }
  }
}

provider "yandex" {
  zone = var.zone
}

module "vm" {
  source = "../../modules/vm"

  vm_name            = var.vm_name
  zone               = var.zone
  platform_id        = var.platform_id
  cores              = var.cores
  core_fraction      = var.core_fraction
  memory_gb          = var.memory_gb
  boot_disk_image_id = var.boot_disk_image_id
  boot_disk_size_gb  = var.boot_disk_size_gb
  data_disk_size_gb  = var.data_disk_size_gb
  subnet_id          = var.subnet_id
  security_group_ids = var.security_group_ids
  assign_public_ip   = var.assign_public_ip
  ssh_user           = var.ssh_user
  ssh_public_key     = var.ssh_public_key
  labels             = var.labels
}
