variable "name_prefix" {
  type = string
}
variable "allowed_ssh_cidr" {
  type      = string
  sensitive = true

}

variable "vpc_id" {
  type = string
}
