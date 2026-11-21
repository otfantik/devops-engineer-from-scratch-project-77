resource "yandex_alb_target_group" "web" {
  name = "${local.project}-tg"

  dynamic "target" {
    for_each = yandex_compute_instance.web
    content {
      subnet_id  = yandex_vpc_subnet.main.id
      ip_address = target.value.network_interface[0].ip_address
    }
  }
}

resource "yandex_alb_backend_group" "web" {
  name = "${local.project}-bg"

  http_backend {
    name             = "web"
    port             = 80
    target_group_ids = [yandex_alb_target_group.web.id]

    healthcheck {
      timeout             = "3s"
      interval            = "5s"
      healthcheck_port    = 80
      healthy_threshold   = 2
      unhealthy_threshold = 2
      http_healthcheck {
        path = "/"
      }
    }
  }
}

resource "yandex_alb_http_router" "web" {
  name = "${local.project}-router"
}

resource "yandex_alb_virtual_host" "web" {
  name           = "${local.project}-vhost"
  http_router_id = yandex_alb_http_router.web.id

  route {
    name = "default"
    http_route {
      http_route_action {
        backend_group_id = yandex_alb_backend_group.web.id
      }
    }
  }
}

resource "yandex_vpc_address" "alb" {
  name = "${local.project}-alb-ip"

  external_ipv4_address {
    zone_id = var.yc_zone
  }
}

resource "yandex_alb_load_balancer" "web" {
  name       = "${local.project}-alb"
  network_id = yandex_vpc_network.main.id

  allocation_policy {
    location {
      zone_id   = var.yc_zone
      subnet_id = yandex_vpc_subnet.main.id
    }
  }

  listener {
    name = "http"

    endpoint {
      address {
        external_ipv4_address {
          address = yandex_vpc_address.alb.external_ipv4_address[0].address
        }
      }
      ports = [80]
    }

    http {
      redirects {
        http_to_https = true
      }
    }
  }

  listener {
    name = "https"

    endpoint {
      address {
        external_ipv4_address {
          address = yandex_vpc_address.alb.external_ipv4_address[0].address
        }
      }
      ports = [443]
    }

    tls {
      default_handler {
        certificate_ids = ["fpqkhcplpuh13qd6dpqn"]

        http_handler {
          http_router_id = yandex_alb_http_router.web.id
        }
      }
    }
  }

  security_group_ids = [yandex_vpc_security_group.alb.id]
}