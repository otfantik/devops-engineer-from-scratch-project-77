output "alb_public_ip" {
  value = yandex_vpc_address.alb.external_ipv4_address[0].address
}

output "vm_public_ips" {
  value = yandex_compute_instance.web[*].network_interface[0].nat_ip_address
}

output "vm_private_ips" {
  value = yandex_compute_instance.web[*].network_interface[0].ip_address
}