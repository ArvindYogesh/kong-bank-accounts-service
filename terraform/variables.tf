variable "aws_region" {
  type    = string
  default = "ap-southeast-2"
}

variable "project" {
  type    = string
  default = "kong-accounts"
}

variable "environment" {
  default = "prod"
}

variable "image_tag" {
  type    = string
  default = "latest"
}

variable "container_port" {
  type    = number
  default = 8081
}

variable "desired_count" {
  type    = number
  default = 1
}
