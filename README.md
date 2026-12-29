# AWS ECS-on-EC2 + FinOps Terraform Blueprint
![Terraform CI](https://github.com/Chang4694/aws-ecs-ec2-finops-blueprint/actions/workflows/terraform-ci.yml/badge.svg)

Production Infrastructure-as-Code reference pattern for **Amazon ECS on EC2** clusters optimized for COGS efficiency, high bin-packing density, and CIS security compliance:

- **FinOps Mixed-Instances ASG:** Pairs `on_demand_base_capacity` (aligned with EC2 Reserved Instances / Savings Plans) with a `price-capacity-optimized` Spot pool (`m6i.large`, `m5.large`, `c6i.large`) for burst traffic.
- **ECS Capacity Provider Managed Scaling:** Targets **85% cluster reservation** (`target_capacity = 85`) with **Managed Termination Protection** (`protect_from_scale_in = true`) so scale-in never disrupts active tasks.
- **CIS & Storage Hygiene:** Amazon Linux 2023 ECS-Optimized AMI via SSM parameter lookup, **IMDSv2 enforced** (`http_tokens = "required"`), zero-SSH **SSM Session Manager** access, encrypted **`gp3` EBS** root volumes, enforced `CostCenter` tags, and 30-day CloudWatch log retention.
- **CI Guardrails:** Automated `terraform fmt -check` and `terraform validate` via GitHub Actions on every push.
