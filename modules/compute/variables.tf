variable "name_prefix" {
  type = string
}

variable "vpc_id" {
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


variable "subnet_public_1a_id" {
  description = "Public subnet 1a ID"
  type        = string
}

variable "subnet_public_1b_id" {
  description = "Public subnet 1b ID"
  type        = string
}

variable "subnet_private_1a_id" {
  description = "Private subnet 1a ID"
  type        = string
}
variable "subnet_private_1b_id" {
  description = "Private subnet 1b ID"
  type        = string
}

variable "bastion_host_sg_id" {
  type = string
}

variable "private_1ab-sg_id" {
  type = string
}

variable "alb_sg_id" {
  type = string
}
