variable "aws_region" {
  type    = string
  default = "us-east-1"
}

variable "project_name" {
  type    = string
  default = "saas-core-ecs"
}

variable "environment" {
  type    = string
  default = "production"
}

variable "cost_center" {
  type    = string
  default = "cloud-ops-finops"
}

variable "vpc_cidr" {
  type    = string
  default = "10.0.0.0/16"
}

variable "primary_instance_type" {
  type    = string
  default = "m6i.large"
}

variable "min_size" {
  type    = number
  default = 2
}

variable "max_size" {
  type    = number
  default = 10
}

variable "desired_capacity" {
  type    = number
  default = 2
}

variable "on_demand_base_capacity" {
  description = "Baseline instances covered by EC2 Reserved Instances or Savings Plans"
  type        = number
  default     = 2
}

variable "on_demand_percentage_above" {
  description = "Percentage of On-Demand vs Spot instances above the RI baseline (25 = 75% Spot)"
  type        = number
  default     = 25
}
