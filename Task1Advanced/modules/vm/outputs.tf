output "vm_id" {
  description = "Идентификатор созданной ВМ"
  value       = yandex_compute_instance.vm.id
}

output "vm_name" {
  description = "Имя созданной ВМ"
  value       = yandex_compute_instance.vm.name
}

output "vm_internal_ip" {
  description = "Внутренний IP-адрес ВМ"
  value       = yandex_compute_instance.vm.network_interface[0].ip_address
}

output "vm_external_ip" {
  description = "Внешний (NAT) IP-адрес ВМ, если он назначен"
  value       = try(yandex_compute_instance.vm.network_interface[0].nat_ip_address, null)
}

output "data_disk_id" {
  description = "Идентификатор подключаемого диска"
  value       = yandex_compute_disk.data.id
}

output "data_disk_name" {
  description = "Имя подключаемого диска"
  value       = yandex_compute_disk.data.name
}
