# AWS ECS on EC2 - Terraform Setup

![Terraform CI](https://github.com/Chang4694/aws-ecs-ec2-finops-blueprint/actions/workflows/terraform-ci.yml/badge.svg)

Modular Terraform configuration for running an **Amazon ECS cluster on EC2 instances** across private subnets, with Auto Scaling and basic cost controls.

> *Note: My day-to-day production Terraform code lives in private company repositories. I put together this small reference repo to show how I structure Terraform modules, EC2 Auto Scaling for ECS, and basic CI checks.*

## Architecture Overview

```mermaid
flowchart TD
  CI[GitHub Actions] --> TF[Terraform]

  subgraph AWS[AWS us-east-1]
    ECS[ECS Cluster]
    CP[Capacity Provider]
    CW[CloudWatch Logs]
    SSM[SSM Parameter Store]

    subgraph VPC[VPC Private Subnets]
      LT[EC2 Launch Template]
      ASG[Auto Scaling Group]
      OD[On-Demand Base EC2]
      SPOT[Spot Burst EC2]
    end
  end

  TF --> ECS
  TF --> LT
  SSM --> LT
  LT --> ASG
  ECS --> CP
  CP --> ASG
  ASG --> OD
  ASG --> SPOT
  ECS --> CW
```

## What This Covers

- **Modular Layout:** Split cleanly into root configuration (`main.tf`, `variables.tf`), `modules/vpc`, and `modules/ecs-ec2`.
- **ECS + Auto Scaling:** Connects the ECS cluster to an EC2 Auto Scaling Group via a Capacity Provider so host scaling tracks container capacity needs without terminating active tasks during scale-in.
- **Practical Cost Controls:** Uses On-Demand baseline instances (for Reserved Instance / Savings Plan coverage) with Spot instances for extra burst capacity, `gp3` root volumes, default cost tags, and a 30-day CloudWatch log retention limit.
- **Instance Hygiene & CI:** Pulls the latest ECS-optimized Amazon Linux 2023 AMI from SSM, enforces IMDSv2, uses SSM Session Manager instead of inbound SSH, and runs `terraform fmt` and `terraform validate` in GitHub Actions.
