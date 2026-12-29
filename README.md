# AWS ECS-on-EC2 + FinOps Terraform Blueprint

![Terraform CI](https://github.com/Chang4694/aws-ecs-ec2-finops-blueprint/actions/workflows/terraform-ci.yml/badge.svg)

Production Infrastructure-as-Code reference pattern for **Amazon ECS on EC2** clusters engineered for predictable SaaS COGS, high container bin-packing density, and CIS Benchmark security compliance.

## Architecture & FinOps Topology

```mermaid
flowchart TB
  GHA["GitHub Actions CI<br/>terraform fmt + init + validate"]
  TF["Terraform Root Module<br/>default_tags: CostCenter, Environment<br/>S3 + DynamoDB State Lock Pattern"]

  GHA -->|"Automated PR & Push Checks"| TF

  subgraph AWS["AWS Cloud (us-east-1)"]
    ECS["Amazon ECS Cluster (saas-core-ecs)<br/>Container Insights: Enabled"]
    CP["ECS Capacity Provider<br/>Managed Scaling: 85% Target<br/>Managed Termination Protection"]
    CW["CloudWatch Log Group<br/>/ecs/saas-core-ecs<br/>30-Day FinOps Retention Cap"]
    SSM["AWS Systems Manager (SSM)<br/>AL2023 ECS AMI Lookup +<br/>Zero-SSH Session Manager"]

    subgraph VPC["VPC (10.0.0.0/16) — Outbound-Only Node SG (Zero Inbound SSH)"]
      LT["CIS-Hardened Launch Template<br/>ECS-Optimized AL2023 | IMDSv2 Required<br/>30GB Encrypted gp3 Root EBS"]
      ASG["Mixed-Instances Auto Scaling Group (Min: 2 | Max: 10)<br/>Base: 2 RI / On-Demand | Burst: 75% Spot (price-capacity-optimized)"]

      subgraph AZ1["Private Subnet — us-east-1a (10.0.1.0/24)"]
        OD1["Baseline EC2 Host<br/>m6i.large (RI / Savings Plan)"]
        SP1["Spot Burst Pool<br/>m6i.large | m5.large | c6i.large"]
      end

      subgraph AZ2["Private Subnet — us-east-1b (10.0.2.0/24)"]
        OD2["Baseline EC2 Host<br/>m6i.large (RI / Savings Plan)"]
        SP2["Spot Burst Pool<br/>m6i.large | m5.large | c6i.large"]
      end
    end
  end

  TF -->|"Provisions"| ECS
  ECS -->|"Default Strategy (Weight 100)"| CP
  CP -->|"85% Bin-Packing & Scale-In Lock"| ASG
  SSM -->|"Dynamic Recommended AMI"| LT
  LT -->|"Instance Spec"| ASG
  ASG --> OD1
  ASG --> SP1
  ASG --> OD2
  ASG --> SP2
  ECS -.->|"Metrics & Container Logs"| CW
  SSM -.->|"IAM Session Access"| ASG

  classDef cicd fill:#1e293b,stroke:#94a3b8,stroke-width:1.5px,color:#f8fafc
  classDef control fill:#1e1b4b,stroke:#818cf8,stroke-width:1.5px,color:#f8fafc
  classDef finops fill:#064e3b,stroke:#34d399,stroke-width:1.5px,color:#f8fafc
  classDef security fill:#451a03,stroke:#fbbf24,stroke-width:1.5px,color:#f8fafc
  classDef compute fill:#172554,stroke:#38bdf8,stroke-width:1.5px,color:#f8fafc

  class GHA,TF cicd
  class ECS control
  class CP,ASG,SP1,SP2 finops
  class SSM,LT,CW security
  class OD1,OD2 compute
```

## Key Engineering Decisions

- **FinOps Mixed-Instances ASG:** Pairs `on_demand_base_capacity` (aligned with EC2 Reserved Instances / Savings Plans) with a diversified `price-capacity-optimized` Spot pool (`m6i.large`, `m5.large`, `c6i.large`) handling 75% of burst capacity above baseline.
- **Safe Bin-Packing & Scale-In:** ECS Capacity Provider Managed Scaling targets **85% cluster reservation** (`target_capacity = 85`) paired with **Managed Termination Protection** (`protect_from_scale_in = true`) so Auto Scaling never terminates an EC2 host running active tasks.
- **CIS & Storage Hygiene:** Pulls the latest ECS-Optimized Amazon Linux 2023 AMI via SSM Parameter Store, enforces **IMDSv2** (`http_tokens = "required"`), replaces inbound SSH with **SSM Session Manager**, encrypts **`gp3` EBS** root volumes, enforces `CostCenter` tags, and caps CloudWatch log retention at 30 days.
- **CI Guardrails:** Automated `terraform fmt -check` and `terraform validate` via GitHub Actions on every push.
