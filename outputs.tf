output "network_load_balancer_external_ip" {
  description = "Внешний IPv4 сетевого балансировщика (проверка: curl -s http://<IP>/)"
  value = one([
    for l in yandex_lb_network_load_balancer.nginx.listener :
    one([for s in l.external_address_spec : s.address if s.address != null && s.address != ""])
    if l.name == "http-80"
  ])
}

output "target_group_id" {
  value = yandex_lb_target_group.nginx.id
}

output "vm_internal_ips" {
  value = [for vm in yandex_compute_instance.nginx : vm.network_interface[0].ip_address]
}
