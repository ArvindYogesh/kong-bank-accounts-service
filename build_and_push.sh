#!/usr/bin/env bash
set -euo pipefail

# Variables (edit if you like)
REGION="${AWS_REGION:-ap-southeast-2}"
REPO_NAME="${ECR_REPO_NAME:-kong-accounts}"
IMAGE_TAG="${IMAGE_TAG:-latest}"

# Get account id
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Full image name
ECR_URI="${AWS_ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com/${REPO_NAME}:${IMAGE_TAG}"

echo "Using AWS account: $AWS_ACCOUNT_ID, region: $REGION"
echo "ECR repo: $REPO_NAME"
echo "Image will be: $ECR_URI"

# Create ECR repo if not exists
if ! aws ecr describe-repositories --repository-names "${REPO_NAME}" --region "${REGION}" >/dev/null 2>&1; then
  echo "Creating ECR repository ${REPO_NAME}"
  aws ecr create-repository --repository-name "${REPO_NAME}" --region "${REGION}" >/dev/null
else
  echo "ECR repository ${REPO_NAME} exists"
fi

# Authenticate Docker to ECR
echo "Authenticating Docker to ECR..."
aws ecr get-login-password --region "${REGION}" | docker login --username AWS --password-stdin "${AWS_ACCOUNT_ID}.dkr.ecr.${REGION}.amazonaws.com"

# Build image
echo "Building Docker image..."
docker build -t "${REPO_NAME}:${IMAGE_TAG}" .

# Tag for ECR
docker tag "${REPO_NAME}:${IMAGE_TAG}" "${ECR_URI}"

# Push
echo "Pushing image to ECR..."
docker push "${ECR_URI}"

echo "Done. Image pushed: ${ECR_URI}"
echo "You can now run Terraform to deploy the ECS service which will reference this ECR image."
