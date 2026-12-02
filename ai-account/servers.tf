# resource "aws_security_group" "web" {
#   name_prefix = "harborpoint-web-"
#   description = "HarborPoint web application"
#   vpc_id      = module.ai_dev_vpc_east_1_deploy.vpc_id
#   ingress {
#     description = "Lab HTTP"
#     from_port   = 80
#     to_port     = 80
#     protocol    = "tcp"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }

#   tags = {
#     Name = "harborpoint-web-sg"
#   }
# }

# resource "aws_security_group" "db" {
#   name_prefix = "harborpoint-db-"
#   description = "MySQL only from web security group"
#   vpc_id      = module.ai_dev_vpc_east_1_deploy.vpc_id
#   ingress {
#     description     = "MySQL from web"
#     from_port       = 3306
#     to_port         = 3306
#     protocol        = "tcp"
#     security_groups = [aws_security_group.web.id]
#   }
#   egress {
#     from_port   = 0
#     to_port     = 0
#     protocol    = "-1"
#     cidr_blocks = ["0.0.0.0/0"]
#   }
#   tags = {
#     Name = "harborpoint-db-sg"
#   }
# }

# data "aws_ami" "ubuntu" {
#   most_recent = true
#   owners      = ["099720109477"]
#   filter {
#     name   = "name"
#     values = ["ubuntu/images/hvm-ssd/ubuntu-jammy-22.04-amd64-server-*"]
#   }
#   filter {
#     name   = "virtualization-type"
#     values = ["hvm"]
#   }
# }


# resource "random_password" "mysql" {
#   length = 24
#   special = false
# }

# resource "aws_instance" "db" {
#   ami                         = data.aws_ami.ubuntu.id
#   instance_type               = "t3.micro"
#   subnet_id                   = module.ai_dev_vpc_east_1_deploy.private_subnets[0]
#   vpc_security_group_ids      = [aws_security_group.db.id]
#   associate_public_ip_address = false
#   iam_instance_profile = "InstanceRole"
#   user_data = templatefile("${path.module}/db-user-data.sh.tftpl", {
#     db_password = random_password.mysql.result
#   })
#   user_data_replace_on_change = true
#   metadata_options { http_tokens = "required" }
#   root_block_device {
#     volume_size = 16
#     volume_type = "gp3"
#   }
#   tags       = { Name = "HARBORPOINT-EC2-DB01" }
# }

# resource "aws_instance" "web" {
#   ami                         = data.aws_ami.ubuntu.id
#   instance_type               = "t3.micro"
#   subnet_id                   = module.ai_dev_vpc_east_1_deploy.private_subnets[1]
#   vpc_security_group_ids      = [aws_security_group.web.id]
#   associate_public_ip_address = false
#   iam_instance_profile = "InstanceRole"
#   user_data = templatefile("${path.module}/web-user-data.sh.tftpl", {
#     db_host     = aws_instance.db.private_ip
#     db_password = random_password.mysql.result
#   })
#   user_data_replace_on_change = true
#   metadata_options { http_tokens = "required" }
#   root_block_device {
#     volume_size = 12
#     volume_type = "gp3"
#   }
#   tags = { Name = "HARBORPOINT-EC2-WEB01" }
# }

# output "mysql_password" {
#   value = random_password.mysql.result
#   sensitive = true
#   description = "Lab only. Also stored in Terraform state and EC2 user data."
# }