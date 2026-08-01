terraform {
  required_version = ">= 1.5"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

provider "aws" {
  region = "us-east-2"
}

// ===========================  S3 Bucket =====================================

/*
module "s3_bucket" {
  source = "./modules/s3"

  bucket_name = "my-first-terraform-demo-bucket-12345-67890"
  versioning_enabled = true

  tags = {
    Environment = "dev"
    Project     = "terraform-demo"
    Owner       = "DevOps"
  }
}

output "bucket_name" {
  value = module.s3_bucket.bucket_name
}

output "bucket_arn" {
  value = module.s3_bucket.bucket_arn
}

output "bucket_id" {
  value = module.s3_bucket.bucket_id
}
*/

// ========================= EC2 Instance =====================================
/*

#################################################
# Existing Infrastructure
#################################################

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

#################################################
# Security Group
#################################################

resource "aws_security_group" "ec2" {
  name_prefix = "ec2-demo-"
  description = "EC2 Demo Security Group"
  vpc_id      = data.aws_vpc.default.id

  ingress {
    description = "SSH"

    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP"

    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name = "demo-security-group"
  }
}

#################################################
# Latest Amazon Linux 2023 AMI
#################################################

data "aws_ami" "amazon_linux" {
  most_recent = true

  owners = ["amazon"]

  filter {
    name   = "name"
    values = ["al2023-ami-*-x86_64"]
  }

  filter {
    name   = "virtualization-type"
    values = ["hvm"]
  }
}

#################################################
# EC2 Module
#################################################

module "ec2" {
  source = "./modules/ec2_instance"

  instance_name = "My-first-Terraform-demo"

  ami_id        = data.aws_ami.amazon_linux.id
  instance_type = "t2.micro"

  subnet_id = data.aws_subnets.default.ids[0]

  security_group_ids = [
    aws_security_group.ec2.id
  ]

  associate_public_ip = true

  tags = {
    Environment = "dev"
    Project     = "terraform-demo"
    Owner       = "DevOps"
  }
}

#################################################
# Outputs
#################################################

output "instance_id" {
  value = module.ec2.instance_id
}

output "public_ip" {
  value = module.ec2.public_ip
}

output "private_ip" {
  value = module.ec2.private_ip
}

*/

// ==================== security group =====================================
/*

#################################################
# Default VPC
#################################################

data "aws_vpc" "default" {
  default = true
}

#################################################
# Security Group Module
#################################################

module "web_sg" {
  source = "./modules/Security-group"

  name        = "web-server-sg"
  description = "Security Group for Web Server"
  vpc_id      = data.aws_vpc.default.id

  ingress_rules = [
    {
      description = "SSH"
      from_port   = 22
      to_port     = 22
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTP"
      from_port   = 80
      to_port     = 80
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    },
    {
      description = "HTTPS"
      from_port   = 443
      to_port     = 443
      protocol    = "tcp"
      cidr_blocks = ["0.0.0.0/0"]
    }
  ]

  tags = {
    Environment = "dev"
    Project     = "terraform-demo"
    Owner       = "DevOps"
  }
}

#################################################
# Outputs
#################################################

output "security_group_id" {
  value = module.web_sg.security_group_id
}

output "security_group_name" {
  value = module.web_sg.security_group_name
}

output "security_group_arn" {
  value = module.web_sg.security_group_arn
}

*/

// ==================== RDS =====================================

/*
#################################################
# Default VPC
#################################################

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name   = "vpc-id"
    values = [data.aws_vpc.default.id]
  }
}

#################################################
# Security Group
#################################################

resource "aws_security_group" "rds" {

  name_prefix = "rds-demo-"

  vpc_id = data.aws_vpc.default.id

  ingress {
    description = "MySQL"

    from_port = 3306
    to_port   = 3306
    protocol  = "tcp"

    cidr_blocks = ["0.0.0.0/0"]
  }

  egress {

    from_port = 0
    to_port   = 0

    protocol = "-1"

    cidr_blocks = ["0.0.0.0/0"]
  }
}

#################################################
# RDS Module
#################################################

module "rds" {

  source = "./modules/RDS"

  identifier = "terraform-demo-db"

  database_name = "appdb"

  username = "admin"

  password = "Password123!"

  subnet_ids = slice(data.aws_subnets.default.ids, 0, 2)

  security_group_ids = [
    aws_security_group.rds.id
  ]

  instance_class = "db.t3.micro"

  publicly_accessible = false

  tags = {
    Environment = "dev"
    Project     = "terraform-demo"
    Owner       = "DevOps"
  }
}

#################################################
# Outputs
#################################################

output "endpoint" {
  value = module.rds.endpoint
}

output "db_instance_id" {
  value = module.rds.db_instance_id
}

output "address" {
  value = module.rds.address
}

*/

// ==================== VPC =====================================

/*
module "vpc" {

  source = "./modules/vpc"

  vpc_name = "terraform-demo-vpc"

  vpc_cidr = "10.0.0.0/16"

  public_subnet_1_cidr = "10.0.1.0/24"
  public_subnet_2_cidr = "10.0.2.0/24"

  private_subnet_1_cidr = "10.0.101.0/24"
  private_subnet_2_cidr = "10.0.102.0/24"

  tags = {
    Environment = "dev"
    Project     = "terraform-demo"
    Owner       = "DevOps"
  }
}

output "vpc_id" {
  value = module.vpc.vpc_id
}

output "public_subnets" {
  value = module.vpc.public_subnet_ids
}

output "private_subnets" {
  value = module.vpc.private_subnet_ids
}

output "internet_gateway_id" {
  value = module.vpc.internet_gateway_id
}

*/

// ============================ DynamoDB =====================================
/*

#################################################
# DynamoDB Module
#################################################

module "dynamodb" {

  source = "./modules/dynamodb"

  table_name = "terraform-users"

  billing_mode = "PAY_PER_REQUEST"

  hash_key = "UserID"

  range_key = "Email"

  attributes = [

    {
      name = "UserID"
      type = "S"
    },

    {
      name = "Email"
      type = "S"
    }

  ]

  point_in_time_recovery = true

  server_side_encryption = true

  enable_ttl = false

  tags = {

    Environment = "dev"

    Project = "terraform-demo"

    Owner = "DevOps"
  }
}

#################################################
# Outputs
#################################################

output "table_name" {

  value = module.dynamodb.table_name
}

output "table_arn" {

  value = module.dynamodb.table_arn
}

*/

// =========================== Lambda =====================================

#################################################
# Lambda Module
#################################################

module "lambda" {

  source = "./modules/lambda"

  function_name = "terraform-demo-lambda"

  runtime = "python3.12"

  handler = "lambda_function.lambda_handler"

  filename = "${path.module}/lambda.zip"

  memory_size = 256

  timeout = 30

  architecture = "x86_64"

  publish = true

  environment_variables = {

    ENVIRONMENT = "dev"

    LOG_LEVEL = "INFO"
  }

  enable_xray = true

  tags = {

    Environment = "dev"

    Project = "terraform-demo"

    Owner = "DevOps"
  }
}

#################################################
# Outputs
#################################################

output "lambda_name" {

  value = module.lambda.function_name
}

output "lambda_arn" {

  value = module.lambda.function_arn
}

output "invoke_arn" {

  value = module.lambda.invoke_arn
}

output "role_arn" {

  value = module.lambda.role_arn
}