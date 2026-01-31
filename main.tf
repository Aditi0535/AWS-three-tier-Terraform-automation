provider "aws" {
  region = var.aws_region
}

data "aws_availability_zones" "available" {
  state = "available"
}

# Data source to automatically get your current public IP
data "http" "myip" {
  url = "http://ipv4.icanhazip.com"
}

module "vpc" {
  source = "./modules/vpc"

  project_name          = var.project_name
  vpc_cidr              = "10.0.0.0/16"
  public_subnets_cidr   = ["10.0.1.0/24", "10.0.2.0/24"]
  private_subnets_cidr  = ["10.0.101.0/24", "10.0.102.0/24", "10.0.201.0/24", "10.0.202.0/24"]
  availability_zones    = slice(data.aws_availability_zones.available.names, 0, 2)
}

module "security_groups" {
  source = "./modules/security_groups"

  project_name = var.project_name
  vpc_id       = module.vpc.vpc_id
  my_public_ip = "${chomp(data.http.myip.response_body)}/32"
}

module "alb" {
  source = "./modules/alb"

  project_name      = var.project_name
  vpc_id            = module.vpc.vpc_id
  public_subnet_ids = module.vpc.public_subnet_ids
  alb_sg_id         = module.security_groups.alb_sg_id
}

module "asg" {
  source = "./modules/asg"

  project_name       = var.project_name
  app_sg_id          = module.security_groups.app_sg_id
  private_subnet_ids = slice(module.vpc.private_subnet_ids, 0, 2) # Use first 2 private subnets
  ec2_key_name       = var.ec2_key_name
}

module "bastion_ha" {
  source = "./modules/bastion"

  project_name      = var.project_name
  public_subnet_ids = module.vpc.public_subnet_ids
  bastion_sg_id     = module.security_groups.bastion_sg_id
  ec2_key_name      = var.ec2_key_name
}

resource "aws_autoscaling_attachment" "asg_attachment" {
  autoscaling_group_name = module.asg.asg_name
  lb_target_group_arn    = module.alb.target_group_arn
}

module "rds" {
  source = "./modules/rds"

  project_name       = var.project_name
  db_subnet_ids      = slice(module.vpc.private_subnet_ids, 2, 4) # Use last 2 private subnets
  rds_sg_id          = module.security_groups.rds_sg_id
  db_username        = var.db_username
  db_password        = var.db_password
}