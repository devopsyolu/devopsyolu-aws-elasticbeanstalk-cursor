terraform {
  required_version = ">= 1.5.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }

  # Uncomment and configure for remote state
  # backend "s3" {
  #   bucket         = "your-terraform-state-bucket"
  #   key            = "wordpress-devops/terraform.tfstate"
  #   region         = "eu-central-1"
  #   encrypt        = true
  #   dynamodb_table = "terraform-locks"
  # }
}

provider "aws" {
  region = var.aws_region

  default_tags {
    tags = local.common_tags
  }
}

locals {
  common_tags = {
    Project     = var.project_name
    Environment = var.environment
    ManagedBy   = "Terraform"
    Owner       = var.owner
  }

  # Get default VPC and subnets if not creating custom VPC
  use_default_vpc = var.vpc_id == null
}

# Data source for default VPC if not using custom VPC
data "aws_vpc" "main" {
  count   = local.use_default_vpc ? 1 : 0
  default = true
}

# Data source for default subnets if not using custom VPC
data "aws_subnets" "default" {
  count = local.use_default_vpc ? 1 : 0
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.main[0].id]
  }
}

# Get availability zones
data "aws_availability_zones" "available" {
  state = "available"
}

# Create EB Security Group first (needed for RDS)
resource "aws_security_group" "eb" {
  name_prefix = "${var.project_name}-${var.environment}-eb-"
  description = "Security group for Elastic Beanstalk environment"
  vpc_id      = local.use_default_vpc ? data.aws_vpc.main[0].id : var.vpc_id

  ingress {
    description = "HTTP from internet"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTPS from internet"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    description = "Allow all outbound traffic"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = merge(
    local.common_tags,
    {
      Name = "${var.project_name}-${var.environment}-eb-sg"
    }
  )

  lifecycle {
    create_before_destroy = true
  }
}

# RDS Module
module "rds" {
  source = "./modules/rds"

  project_name     = var.project_name
  environment      = var.environment
  vpc_id           = local.use_default_vpc ? data.aws_vpc.main[0].id : var.vpc_id
  subnet_ids       = local.use_default_vpc ? data.aws_subnets.default[0].ids : var.subnet_ids
  db_instance_class = var.db_instance_class
  allocated_storage = var.allocated_storage
  db_name          = var.db_name
  db_username      = var.db_username
  db_password      = var.db_password
  backup_retention_period = var.backup_retention_period
  multi_az         = var.multi_az
  skip_final_snapshot = var.skip_final_snapshot
  allowed_security_group_ids = [aws_security_group.eb.id]

  tags = local.common_tags
}

# Elastic Beanstalk Module
module "elastic_beanstalk" {
  source = "./modules/elastic-beanstalk"

  project_name    = var.project_name
  environment     = var.environment
  solution_stack_name = var.solution_stack_name
  instance_type   = var.instance_type
  min_size        = var.min_size
  max_size        = var.max_size
  vpc_id          = local.use_default_vpc ? data.aws_vpc.main[0].id : var.vpc_id
  subnet_ids      = local.use_default_vpc ? data.aws_subnets.default[0].ids : var.subnet_ids
  rds_endpoint    = module.rds.db_endpoint
  rds_port        = module.rds.db_port
  db_name         = var.db_name
  db_username     = var.db_username
  db_password     = var.db_password
  aws_region      = var.aws_region
  security_group_id = aws_security_group.eb.id

  tags = local.common_tags
}
