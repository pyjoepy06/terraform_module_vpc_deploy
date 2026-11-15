### Login Steps for Proof of Concept
### aws configure sso --profile network
### aws sso login --profile network
### export AWS_PROFILE=network
### export AWS_REGION=us-east-2
### aws sts get-caller-identity

module "prod_vpc_east_2_deploy" {
  source             = "../modules/vpc"
  region             = "us-east-2"
  name               = "prod_us_east2"                       #VPC Name
  cidr_block         = "172.25.0.0/20"                      #VPC CIDR
  availability_zones = ["us-east-2a", "us-east-2b"]         #VPC AZ Zone
  public_subnets     = ["172.25.0.0/25", "172.25.0.128/25"] #Public Subnets with IGW routes auto-added - **1 Public Subnet Must Exist pending feature fix**
  private_subnets    = ["172.25.1.0/25", "172.25.1.128/25", "172.25.2.0/25"] #Private Subnets
  nat_gateway_mode   = "regional"                               # Change to "regional", "single", or "per_az" for egress                                #Set to either true or false - Creates a NAT Gateway for Private Subnets Outbound Internet Connectivity
  # Legacy NAT flags remain supported if nat_gateway_mode is omitted.                                #Set to either true or false - Creates Either one NAT gateway or enables HA per AZ provided NAT Gateways in the Private Subnets
}

module "dev_vpc_east_2_deploy" {
  source             = "../modules/vpc"
  region             = "us-east-2"
  name               = "dev_us_east2"                                           #VPC Name
  cidr_block         = "172.26.0.0/23"                                         #VPC CIDR
  availability_zones = ["us-east-2a", "us-east-2b", "us-east-2c"]              #VPC AZ Zone
  public_subnets     = ["172.26.0.0/25"]                                       #Public Subnets with IGW routes auto-added - **1 Public Subnet Must Exist pending feature fix**
  private_subnets    = ["172.26.1.0/25", "172.26.1.128/25", "172.26.0.128/25"] #Private Subnets
  nat_gateway_mode   = "single"                                                  # Change to "regional", "single", or "per_az" for egress                                                   #Set to either true or false - Creates a NAT Gateway for Private Subnets Outbound Internet Connectivity
  # Legacy NAT flags remain supported if nat_gateway_mode is omitted.                                                   #Set to either true or false - Creates Either one NAT gateway or enables HA per AZ provided NAT Gateways in the Private Subnets
}

module "transit_gateway_us_east_2" {
  source                          = "../modules/transit_gateway"
  name                            = "prod-us-east-2"
  default_route_table_association = "enable"
  description                     = "Transit Gateway for US-East-2 VPCs"
  amazon_side_asn                 = 64514
  region                          = "us-east-2"
}

#Module for Enable VPC Attachments
module "prod_vpc_east_2_tgw_attach" {
  source        = "../modules/transit_vpc_attach"
  subnet_ids    = module.prod_vpc_east_2_deploy.tgw_attachment_subnet_ids #Leverage Private Subnets in VPC Module Above
  transit_gw_id = module.transit_gateway_us_east_2.tgw_id                 #Leverage TGW ID in module above
  vpc_id        = module.prod_vpc_east_2_deploy.vpc_id                    #Leverage TGW ID in module above
  region        = "us-east-2"
  route_table_ids = module.prod_vpc_east_2_deploy.all_route_table_ids
  # Override these broad lab routes with your actual connected prefixes in production.
  destination_cidrs = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
}

#Module for Enable VPC Attachments
module "dev_vpc_east_2_tgw_attach" {
  source        = "../modules/transit_vpc_attach"
  subnet_ids    = module.dev_vpc_east_2_deploy.tgw_attachment_subnet_ids #Leverage Private Subnets in VPC Module Above
  transit_gw_id = module.transit_gateway_us_east_2.tgw_id                #Leverage TGW ID in module above
  vpc_id        = module.dev_vpc_east_2_deploy.vpc_id                    #Leverage TGW ID in module above
  region        = "us-east-1"
  route_table_ids = module.dev_vpc_east_2_deploy.all_route_table_ids
  # Override these broad lab routes with your actual connected prefixes in production.
  destination_cidrs = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
}