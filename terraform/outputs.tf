output "alb_dns_name" {
  description = "ALB DNS name (public URL)"
  value       = aws_lb.alb.dns_name
}


output "cloudmap_namespace_id" {
  value = aws_service_discovery_private_dns_namespace.namespace.id
}


output "cloudmap_service_name" {
  value = aws_service_discovery_service.service.name
}