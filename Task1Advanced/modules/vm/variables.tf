variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "zone" {
  description = "Зона доступности Yandex Cloud, в которой создается ВМ"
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
  description = "Гарантированная доля vCPU в процентах (5, 20, 50, 100)"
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

variable "boot_disk_type" {
  description = "Тип загрузочного диска"
  type        = string
  default     = "network-ssd"
}

variable "data_disk_size_gb" {
  description = "Размер подключаемого (дополнительного) диска в гигабайтах"
  type        = number
}

variable "data_disk_type" {
  description = "Тип подключаемого диска"
  type        = string
  default     = "network-ssd"
}

variable "subnet_id" {
  description = "Идентификатор подсети, к которой подключается ВМ"
  type        = string
}

variable "security_group_ids" {
  description = "Идентификаторы групп безопасности для сетевого интерфейса ВМ. Если не заданы, применяется пустой список, что при отсутствии явной привязки default security group сети может привести к недоступности ВМ по сети - рекомендуется явно указывать хотя бы default security group"
  type        = list(string)
  default     = []
}

variable "assign_public_ip" {
  description = "Назначать ли ВМ публичный IP-адрес (NAT)"
  type        = bool
  default     = false
}

variable "ssh_user" {
  description = "Имя пользователя ОС, для которого прописывается SSH-ключ"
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
