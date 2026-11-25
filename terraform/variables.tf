variable "yc_cloud_id" {
  type        = string
  description = "Yandex Cloud ID"
}

variable "yc_folder_id" {
  type        = string
  description = "Yandex Cloud folder ID"
}

variable "yc_zone" {
  type        = string
  description = "Yandex Cloud availability zone"
  default     = "ru-central1-a"
}

variable "ssh_public_key" {
  type        = string
  description = "SSH public key for VM access"
}

variable "ssh_allowed_cidrs" {
  type        = list(string)
  description = "CIDRs allowed to SSH to VMs"
  default     = ["0.0.0.0/0"]
}

variable "app_image" {
  type        = string
  description = "Docker image for the web app"
  default     = "traefik/whoami"
}

variable "vm_cores" {
  type    = number
  default = 2
}

variable "vm_memory" {
  type    = number
  default = 2
}

variable "vm_disk_size" {
  type    = number
  default = 10
}

variable "domain_name" {
  type        = string
  description = "Domain name for the application and certificate"
  default     = "project77.techease.ru"
}

variable "datadog_api_key" {
  type      = string
  sensitive = true
}

variable "datadog_app_key" {
  type      = string
  sensitive = true
}

variable "vm_core_fraction" {
  type        = number
  description = "Guaranteed vCPU share"
  default     = 20
}

variable "certificate_id" {
  type        = string
  description = "Yandex Certificate Manager Certificate ID"
}