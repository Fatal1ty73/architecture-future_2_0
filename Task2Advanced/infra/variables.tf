variable "yc_token" {
  description = "OAuth или IAM-токен Yandex Cloud - для локального запуска человеком (yc iam create-token). Живет ~12ч, для CI не подходит - там используется yc_service_account_key_file. Передается через TF_VAR_yc_token, не хранится в *.tfvars"
  type        = string
  sensitive   = true
  default     = null
}

variable "yc_service_account_key_file" {
  description = "Путь к JSON-файлу авторизованного ключа сервисного аккаунта (yc iam key create). Не истекает, провайдер сам выпускает свежий IAM-токен на каждый запуск - основной способ аутентификации в CI. Передается через TF_VAR_yc_service_account_key_file, сам файл не хранится в репозитории"
  type        = string
  default     = null
}

variable "yc_cloud_id" {
  description = "Идентификатор облака Yandex Cloud (передается через TF_VAR_yc_cloud_id / секрет CI)"
  type        = string
  sensitive   = true
}

variable "yc_folder_id" {
  description = "Идентификатор каталога Yandex Cloud (передается через TF_VAR_yc_folder_id / секрет CI)"
  type        = string
  sensitive   = true
}

variable "zone" {
  description = "Зона доступности Yandex Cloud"
  type        = string
}

variable "vm_name" {
  description = "Имя виртуальной машины"
  type        = string
}

variable "cores" {
  description = "Количество vCPU ядер"
  type        = number
}

variable "memory_gb" {
  description = "Объем оперативной памяти в гигабайтах"
  type        = number
}

variable "boot_disk_image_id" {
  description = "Идентификатор образа ОС для загрузочного диска"
  type        = string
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

variable "ssh_user" {
  description = "Имя пользователя ОС для SSH-доступа"
  type        = string
  default     = "ubuntu"
}

variable "ssh_public_key" {
  description = "Публичный SSH-ключ для доступа к ВМ"
  type        = string
}
