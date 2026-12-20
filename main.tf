
module "network" {
  source = "./modules/network"

  name_prefix          = local.name_prefix
  vpc_cidr             = var.vpc_cidr
  vpc_instance_tenancy = var.vpc_instance_tenancy

  public_subnet_1a_cidr  = var.public_subnet_1a_cidr
  public_subnet_1b_cidr  = var.public_subnet_1b_cidr
  private_subnet_1a_cidr = var.private_subnet_1a_cidr
  private_subnet_1b_cidr = var.private_subnet_1b_cidr

  az_use1a = var.az_use1a
  az_use1b = var.az_use1b
}

module "security" {
  source = "./modules/security"

  name_prefix      = local.name_prefix
  allowed_ssh_cidr = var.allowed_ssh_cidr
  vpc_id           = module.network.vpc_id
}
module "compute" {
  source = "./modules/compute"

  name_prefix              = local.name_prefix
  key_pair                 = var.key_pair
  vpc_id                   = module.network.vpc_id
  ec2_instance_ami         = var.ec2_instance_ami
  ec2_instance_type        = var.ec2_instance_type
  ec2_instance_volume_size = var.ec2_instance_volume_size
  subnet_public_1a_id      = module.network.subnet_public_1a
  subnet_public_1b_id      = module.network.subnet_public_1b
  subnet_private_1a_id     = module.network.subnet_private_1a
  subnet_private_1b_id     = module.network.subnet_private_1b


  private_1ab-sg_id  = module.security.private_1ab-sg
  bastion_host_sg_id = module.security.bastion_host-sg

  alb_sg_id = module.security.alb_sg_id

}
