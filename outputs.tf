output "bastion_public_ip" {
  value = module.compute.bastion_public_ip
}

output "app1a_private_ip" {
  value = module.compute.app1a_private_ip
}

output "app1b_private_ip" {
  value = module.compute.app1b_private_ip
}

output "nat_public_1b_id" {
  value = module.network.nat_public_1b_id
}

output "nat_public_1b_public_ip" {
  value = module.network.nat_public_1b_public_ip
}

output "alb_dns_name" {
  value = module.compute.alb_dns_name
}

output "app_url" {
  value = "http://${module.compute.alb_dns_name}"
}
