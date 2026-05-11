variable "cloud_id" {
  description = "ID облака Yandex Cloud"
  type        = string
}

variable "folder_id" {
  description = "ID каталога Yandex Cloud"
  type        = string
}

variable "zone" {
  description = "Зона размещения ресурсов"
  type        = string
  default     = "ru-central1-a"
}

variable "subnet_id" {
  description = "ID существующей подсети. Зона и сеть будут определены автоматически."
  type        = string
}
