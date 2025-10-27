#Self-signed certificate

resource "tls_private_key" "self_signed" {
  count     = 1
  algorithm = "RSA"
  rsa_bits  = 2048
}


resource "tls_self_signed_cert" "self_signed" {
  count           = 1
  private_key_pem = tls_private_key.self_signed[0].private_key_pem

  subject {
    common_name  = "*.kongaccounts.local"
    organization = "KongAccounts"
  }

  validity_period_hours = 87600 # 10 years
  early_renewal_hours   = 720   # 30 days

  allowed_uses = [
    "key_encipherment",
    "digital_signature",
    "server_auth"
  ]

  dns_names = [
    "*.kongaccounts.local",
    "kongaccounts.local",
    "*.${var.aws_region}.elb.amazonaws.com",
    "kongaccounts.grafana.local"
  ]
}
resource "aws_acm_certificate" "self_signed" {
  private_key      = tls_private_key.self_signed[0].private_key_pem
  certificate_body = tls_self_signed_cert.self_signed[0].cert_pem

  tags = {
    Name = "${var.environment}-self-signed-cert"
  }

}

resource "aws_service_discovery_private_dns_namespace" "namespace" {
  name        = "kongaccounts.local"
  description = "Service discovery namespace for KongAccounts services"
  vpc         = aws_vpc.vpc.id
}
