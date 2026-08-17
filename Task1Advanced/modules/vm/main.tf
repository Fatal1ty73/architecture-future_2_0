terraform {
  required_providers {
    yandex = {
      source = "yandex-cloud/yandex"
    }
  }
}

# Дополнительный (подключаемый) диск ВМ.
# Заводится отдельным ресурсом, чтобы его можно было переиспользовать
# или пересоздавать независимо от загрузочного диска ВМ.
resource "yandex_compute_disk" "data" {
  name = "${var.vm_name}-data"
  zone = var.zone
  size = var.data_disk_size_gb
  type = var.data_disk_type

  labels = var.labels
}

resource "yandex_compute_instance" "vm" {
  name        = var.vm_name
  zone        = var.zone
  platform_id = var.platform_id

  resources {
    cores         = var.cores
    core_fraction = var.core_fraction
    memory        = var.memory_gb
  }

  boot_disk {
    initialize_params {
      image_id = var.boot_disk_image_id
      size     = var.boot_disk_size_gb
      type     = var.boot_disk_type
    }
  }

  secondary_disk {
    disk_id = yandex_compute_disk.data.id
  }

  network_interface {
    subnet_id          = var.subnet_id
    nat                = var.assign_public_ip
    security_group_ids = var.security_group_ids
  }

  metadata = {
    ssh-keys = "${var.ssh_user}:${var.ssh_public_key}"
  }

  labels = var.labels
}
