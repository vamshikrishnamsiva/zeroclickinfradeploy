variable "name_prefix" {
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

variable "app_sg_id" {
  type = string
}
