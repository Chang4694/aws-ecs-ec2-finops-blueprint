terraform {
  required_version = ">= 1.6.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Production remote state pattern (commented for credential-free CI validation)
  # backend "s3" {
  #   bucket         = "org-terraform-state-prod"
  #   key            = "ecs-ec2-finops-blueprint/terraform.tfstate"
  #   region         = "us-east-1"
  #   dynamodb_table = "terraform-state-locks"
  #   encrypt        = true
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = {
      Project     = var.project_name
      Environment = var.environment
      ManagedBy   = "Terraform"
      CostCenter  = var.cost_center
    }
  }
}

module "vpc" {
  source       = "./modules/vpc"
  project_name = var.project_name
  vpc_cidr     = var.vpc_cidr
}

module "ecs_ec2" {
  source                     = "./modules/ecs-ec2"
  project_name               = var.project_name
  private_subnet_ids         = module.vpc.private_subnet_ids
  ecs_node_sg_id             = module.vpc.ecs_node_sg_id
  primary_instance_type      = var.primary_instance_type
  min_size                   = var.min_size
  max_size                   = var.max_size
  desired_capacity           = var.desired_capacity
  on_demand_base_capacity    = var.on_demand_base_capacity
  on_demand_percentage_above = var.on_demand_percentage_above
}
