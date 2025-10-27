# Banking Account Service

This project contains a custom docker image for accounts service that can be used as a kong upstream services.

## Contents

- **Dockerfile** - Build account service docker image.
- **build_and_push.sh** - Build account service docker image and deploy it into aws ecr repository.
- **terraform** - Setup aws keycloak in aws as ecs service.

## Deploy Docker image to aws ecr

```bash
export AWS_ACCESS_KEY_ID={AWS_ACCESS_KEY_ID}
export AWS_SECRET_ACCESS_KEY={AWS_SECRET_ACCESS_KEY}
export AWS_DEFAULT_REGION={AWS_DEFAULT_REGION}
 
chmod +x build_and_push.sh

./build_and_push.sh
```
## Setup Network configuration

**AWS vpc, private and public subnets, Internet gateway, Routes, Route table association, eip, NAT, load balancer and security groups, acm certificates**
All these are created using Terraform.


## Deploy to ECS
The accounts service aws ecs service is configured in terraform.tfvars

```bash
terraform plan -var-file=terraform.tfvars

terraform apply -var-file=terraform.tfvars
```

## Access accounts service
After deployment, check accounts service ECS service and task is up and running
- **URL** - https://kong-accounts-alb-dns/health (to check API is up and running)
- **accounts page url**: - https://kong-accounts-alb-dns/accounts
- **service discovery name** - kong-accounts-service.kongaccounts.local:8081


## Resource Requirements
- **CPU** - 512
- **Memory** - 1024
- **Port** - 8081
- **Health Check** - `/health`


## Account application not loading
1. Check accounts service AWS target group health check and make sure it is healthy. 
2. Ensure accounts service discovery name is added  `http://kong-accounts-service.kongaccounts.local:8080`


## Browser Access
### Self-Signed Certificate Warning

Browsers will show warnings for self-signed certificates:
- Chrome: "Your connection is not private" (NET::ERR_CERT_AUTHORITY_INVALID)
- Firefox: "Warning: Potential Security Risk Ahead"
- Safari: "This Connection Is Not Private"

**To proceed:**
- Chrome: Click "Advanced" → "Proceed to [domain] (unsafe)"
- Firefox: Click "Advanced" → "Accept the Risk and Continue"
- Safari: Click "Show Details" → "visit this website"


## Integrated Services
1. **accounts-service** - banking accounts service to get/post accounts, debit/credit accounts
2. **keycloak-aws-infra** - setup keycloak open id to create and use client and secrets as jwt for kong upstream services
3. **kong-dp-aws-infra** - setup kong data plane as aws ecs service
4. **prometheus-aws-infra** - scrape kong data plane's which is running in aws ecs service
5. **grafana-aws-infra** - fetch data from prometheus for metric visualization

All the above services are deployed into aws ecs under the same cluster with respective service discovery names 

