variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "zone" {
  description = "Зона доступности Yandex Cloud"
  type        = string
}

variable "platform_id" {
  description = "Идентификатор платформы (поколение процессора)"
  type        = string
  default     = "standard-v3"
}

variable "cores" {
  description = "Количество vCPU ядер"
  type        = number
}

variable "core_fraction" {
  description = "Гарантированная доля vCPU в процентах"
  type        = number
  default     = 100
}

variable "memory_gb" {
  description = "Объем оперативной памяти в гигабайтах"
  type        = number
}

variable "boot_disk_image_id" {
  description = "Идентификатор образа ОС для загрузочного диска"
  type        = string
}

variable "boot_disk_size_gb" {
  description = "Размер загрузочного диска в гигабайтах"
  type        = number
  default     = 20
}

variable "data_disk_size_gb" {
  description = "Размер подключаемого диска в гигабайтах"
  type        = number
}

variable "subnet_id" {
  description = "Идентификатор подсети"
  type        = string
}

variable "security_group_ids" {
  description = "Идентификаторы групп безопасности для сетевого интерфейса ВМ"
  type        = list(string)
  default     = []
}

variable "assign_public_ip" {
  description = "Назначать ли ВМ публичный IP-адрес"
  type        = bool
  default     = false
}

variable "ssh_user" {
  description = "Имя пользователя ОС для SSH-доступа"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}

variable "labels" {
  description = "Произвольные метки ресурсов"
  type        = map(string)
  default     = {}
}
