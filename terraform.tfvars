aws_region             = "us-east-1"
aws_region_code        = "use1"
project                = "zcid"
environment            = "dev"
vpc_cidr               = "10.0.0.0/16"
vpc_instance_tenancy   = "default"
az_use1a               = "us-east-1a"
az_use1b               = "us-east-1b"
public_subnet_1a_cidr  = "10.0.1.0/24"
public_subnet_1b_cidr  = "10.0.2.0/24"
private_subnet_1a_cidr = "10.0.11.0/24"
private_subnet_1b_cidr = "10.0.12.0/24"

ec2_instance_ami         = "ami-00f520ee0512d18fc"
ec2_instance_type        = "t3.micro"
ec2_instance_volume_size = 8

key_pair         = "bastionhost01"
allowed_ssh_cidr = "" # replace with ur ip
