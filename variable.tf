variable "aws_access_key" {
  description = "AWS access KEY"
  type = string
  sensitive = true
}
variable "aws_secret_key" {
  description = "Aws secret key"
  type = string
  sensitive = true
}

variable "region" {
  description = "Aws Region"
  type = string
  default = "ap-south-1"

}

variable "environment" {
  type = string
}

variable "instance_name" {
  type = string
}

variable "instance_type" {
  type = string 
}

variable "create_key_pair" {
  description = "used to create new key pair"
  type = bool
  default = true
}

variable "key_pair_name" {
  type = string
}

variable "public_key_path" {
  description = "path to existing local public key"
  type = string
  default = ""
}

variable "create_security_group" {
  description = "used to create new security group"
  type = bool
  default = true
}

variable "security_group_name" {
  type = string
}

variable "existing_security_group_id" {
  type = string
  default = ""
}

variable "allowed_ssh_cidr" {
  description = "IP address allowed to connect through SSh"
  type = string
}

variable "subnet_id" {
  description = "optional subnet ID; Empty selects a default VPC subnet"
  type = string
  default = ""
}












