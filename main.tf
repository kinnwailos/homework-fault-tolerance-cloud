provider "yandex" {
  cloud_id  = var.cloud_id
  folder_id = var.folder_id
  zone      = var.zone
}

data "yandex_compute_image" "ubuntu" {
  family = "ubuntu-2204-lts"
}

data "yandex_vpc_subnet" "selected" {
  subnet_id = var.subnet_id
}

resource "yandex_vpc_security_group" "web" {
  name        = "hw-ft-nginx-sg"
  description = "HTTP для балансировщика и проверок работоспособности"
  network_id  = data.yandex_vpc_subnet.selected.network_id

  ingress {
    protocol       = "TCP"
    description    = "HTTP с любых адресов (клиенты и health check NLB)"
    port           = 80
    v4_cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    protocol       = "ANY"
    description    = "Исходящий трафик (apt и т.д.)"
    v4_cidr_blocks = ["0.0.0.0/0"]
  }
}

resource "yandex_compute_instance" "nginx" {
  count = 2

  name        = "hw-ft-nginx-${count.index + 1}"
  hostname    = "nginx-${count.index + 1}"
  platform_id = "standard-v3"
  zone        = data.yandex_vpc_subnet.selected.zone

  resources {
    cores  = 2
    memory = 2
  }

  boot_disk {
    initialize_params {
      image_id = data.yandex_compute_image.ubuntu.id
      size     = 10
      type     = "network-ssd"
    }
  }

  network_interface {
    subnet_id = var.subnet_id
    nat       = true

    security_group_ids = [
      yandex_vpc_security_group.web.id,
    ]
  }

  metadata = {
    user-data = <<-EOT
      #cloud-config
      package_update: true
      packages:
        - nginx
      runcmd:
        - [ systemctl, enable, nginx.service ]
        - [ systemctl, restart, nginx.service ]
    EOT
  }
}

resource "yandex_lb_target_group" "nginx" {
  name = "hw-ft-nginx-tg"

  dynamic "target" {
    for_each = yandex_compute_instance.nginx
    content {
      subnet_id = var.subnet_id
      address   = target.value.network_interface[0].ip_address
    }
  }
}

resource "yandex_lb_network_load_balancer" "nginx" {
  name = "hw-ft-nginx-nlb"

  listener {
    name        = "http-80"
    port        = 80
    protocol    = "tcp"
    target_port = 80

    external_address_spec {
      ip_version = "ipv4"
    }
  }

  attached_target_group {
    target_group_id = yandex_lb_target_group.nginx.id

    healthcheck {
      name                = "http-80"
      interval            = 2
      timeout             = 1
      unhealthy_threshold = 2
      healthy_threshold   = 2

      http_options {
        port = 80
        path = "/"
      }
    }
  }
}
