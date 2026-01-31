output "application_url" {
  description = "The URL of the load balancer to access the application"
  value       = "http://${module.alb.alb_dns_name}"
}

output "bastion_public_ips" {
  description = "List of public IPs for the highly available bastion hosts"
  value       = module.bastion_ha.bastion_public_ips
}

output "primary_db_endpoint" {
  description = "The connection endpoint for the primary database"
  value       = module.rds.primary_db_endpoint
}