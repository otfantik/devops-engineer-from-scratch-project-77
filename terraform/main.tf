locals {
  project  = "devops-project-77"
  vm_count = 2
}

resource "yandex_vpc_network" "main" {
  name = "${local.project}-network"
}

resource "yandex_vpc_subnet" "main" {
  name           = "${local.project}-subnet"
  zone           = var.yc_zone
  network_id     = yandex_vpc_network.main.id
  v4_cidr_blocks = ["10.10.0.0/24"]
}

resource "yandex_vpc_security_group" "alb" {
  name       = "${local.project}-alb-sg"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol       = "TCP"
    description    = "HTTPS"
    port           = 443
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol       = "TCP"
    description    = "HTTP"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    protocol          = "TCP"
    description       = "ALB node healthchecks"
    port              = 30080
    predefined_target = "loadbalancer_healthchecks"
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all egress"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

resource "yandex_vpc_security_group" "vm" {
  name       = "${local.project}-vm-sg"
  network_id = yandex_vpc_network.main.id

  ingress {
    protocol          = "TCP"
    description       = "App from ALB"
    port              = 80
    security_group_id = yandex_vpc_security_group.alb.id
  }

  ingress {
    protocol       = "TCP"
    description    = "App from ALB subnet"
    port           = 80
    v4_cidr_blocks = yandex_vpc_subnet.main.v4_cidr_blocks
  }

  ingress {
    protocol       = "TCP"
    description    = "SSH"
    port           = 22
    v4_cidr_blocks = var.ssh_allowed_cidrs
  }

  egress {
    protocol       = "ANY"
    description    = "Allow all egress"
    v4_cidr_blocks = ["0.0.0.0/0"]
    from_port      = 0
    to_port        = 65535
  }
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

resource "yandex_compute_instance" "web" {
  count = local.vm_count

  name        = "${local.project}-web-${count.index + 1}"
  platform_id = "standard-v3"
  zone        = var.yc_zone
  allow_stopping_for_update  = true

  resources {
    cores  = var.vm_cores
    memory = var.vm_memory
    core_fraction = var.vm_core_fraction

  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = var.vm_disk_size
    }
  }

  network_interface {
    subnet_id          = yandex_vpc_subnet.main.id
    nat                = true
    security_group_ids = [yandex_vpc_security_group.vm.id]
  }

  metadata = {
    ssh-keys = "ubuntu:${trimspace(var.ssh_public_key)}"
    user-data = templatefile("${path.module}/cloud-init.yaml.tpl", {
      hostname       = "${local.project}-web-${count.index + 1}"
      ssh_public_key = trimspace(var.ssh_public_key)
      app_image      = var.app_image
    })
  }
}