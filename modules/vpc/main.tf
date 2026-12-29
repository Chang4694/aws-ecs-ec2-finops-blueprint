variable "project_name" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

resource "aws_vpc" "this" {
  cidr_block           = var.vpc_cidr
  enable_dns_hostnames = true
  enable_dns_support   = true
}

resource "aws_subnet" "private" {
  count             = 2
  vpc_id            = aws_vpc.this.id
  cidr_block        = cidrsubnet(var.vpc_cidr, 8, count.index + 1)
  availability_zone = count.index == 0 ? "us-east-1a" : "us-east-1b"
}

resource "aws_security_group" "ecs_node" {
  name        = "${var.project_name}-ecs-node-sg"
  description = "Least-privilege security group for ECS EC2 container instances"
  vpc_id      = aws_vpc.this.id

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

output "vpc_id" {
  value = aws_vpc.this.id
}

output "private_subnet_ids" {
  value = aws_subnet.private[*].id
}

output "ecs_node_sg_id" {
  value = aws_security_group.ecs_node.id
}
