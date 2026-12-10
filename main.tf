
# 1. fetch Latest amazon ami

data "aws_ami" "amazon_linux" {
  most_recent = true
  owners = ["amazon"]
  filter {
    name = "name"
    values = ["al2023-ami-2023.*-x86_64"]
  }
  filter {
    name = "virtualization-type"
    values = ["hvm"]
  }

}

# 2. fetch default VPC and subnets

data "aws_vpc" "default" {
  default = true
}

data "aws_subnets" "default" {
  filter {
    name = "vpc-id"
    value = [data.aws_vpc.default.id]
  }
}

locals {
  selected_subnet_id = (
    var.subnet_id != ""
    ? var.subnet_id
    : data.aws_subnets.default.ids[0]
  )
 
  selected_key_pair = (
    var.create_key_pair
    ? aws_key_pair.new_[0].key_name
    : var.key_pair_name
  )

  selected_security_group = ( 
    var.create_security_group
    ? aws_security_group.new_sg[0].id
    : data.aws_security_group.existing.sg[0].id
  )
} 

# 3. create new key pair

resource "aws_key-pair" "new-key" {
  count = var.create_key_pair ? 1 : 0
  key_name = var.key_pair_name
  public_key = file(var.public_key_path)
  tags = {
    Name = var.key_pair_name
    Environment = var.environment
  }
}

# 4. fetch existing key pair

data "aws_key_pair" "existing_key" {
  count = var.create_key_pair ? 0 : 1
  key_name = var.key_pair_name
}

# 5. create new security group

resource "aws_security_grpup" "new_sg" {
  count = var.create_security_group ? 1 : 0
  name = var.security_group_name
  vpc_id = data.aws_vpc_default.id
  ingress {
    description = "SSH access"
    from_port = 22
    to_port = 22
    protocol = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port = 0
    to_port = 0
    protocol = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
  
  tags = {
    Name = var.security_group_name
    Environment = var.environment
  }
}


# 6. Fetching existing SG

data "aws_security_group" "existing_sg" {
  count = var.create_security_group ? 0 : 1
  id = var.existing_security_group.id
}

# 7. create EC2 instance

resource "aws_instance" "ec2" {
  ami = data.aws_ami.amazon_linux.id
  instance_type = var.instance_type
  key_name = local.selected_key_pair
  subnet_id = local.selected_subnet_id
  vpc_security_group_ids = [local.selected_security_group]
  associate-public_ip_address = true
  root_block_device {
    volume_size = 10
    volume_type = "gp3"
  }

  tags = {
    Name = var.instance_name
    Environment = var.environment
    ManagedBy = "Terraform"
  }
}

