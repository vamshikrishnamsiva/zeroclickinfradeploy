variable "name_prefix" {
  type = string
}

variable "vpc_cidr" {
  type = string
}

variable "vpc_instance_tenancy" {
  type = string
}

variable "public_subnet_1a_cidr" {
  type = string
}

variable "public_subnet_1b_cidr" {
  type = string
}

variable "private_subnet_1a_cidr" {
  type = string
}

variable "private_subnet_1b_cidr" {
  type = string
}

variable "az_use1a" {
  type = string
}

variable "az_use1b" {
  type = string
}

variable "ec2_instance_ami" {
  type = string

}

variable "ec2_instance_type" {
  type = string
}

variable "ec2_instance_volume_size" {
  type = number
}

variable "key_pair" {
  type = string
}

variable "allowed_ssh_cidr" {
  type = string

}
