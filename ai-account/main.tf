### Login Steps for Proof of Concept
### aws configure sso --profile ai-dev
### aws sso login --profile ai-dev
### export AWS_PROFILE=ai-dev
### export AWS_REGION=us-east-1
### aws sts get-caller-identity

### Clean Up Environment Settings:
###
# rm -rf ~/.aws

#unset AWS_ACCESS_KEY_ID AWS_SECRET_ACCESS_KEY AWS_SESSION_TOKEN
#unset AWS_PROFILE AWS_DEFAULT_PROFILE AWS_REGION AWS_DEFAULT_REGION
####


module "ai_dev_vpc_east_1_deploy" {
  source             = "../modules/vpc"
  region             = "us-east-1"
  name               = "ai-dev"                             #VPC Name
  cidr_block         = "172.16.0.0/20"                      #VPC CIDR
  availability_zones = ["us-east-1a", "us-east-1b"]         #VPC AZ Zone
  public_subnets     = ["172.16.0.0/25", "172.16.0.128/25"] #Public Subnets with IGW routes auto-added - **1 Public Subnet Must Exist pending feature fix**
  private_subnets    = ["172.16.1.0/25", "172.16.1.128/25"] #Private Subnets
  nat_gateway_mode   = "single"                           # Change to "regional", "single", or "per_az" for egress                                #Set to either true or false - Creates a NAT Gateway for Private Subnets Outbound Internet Connectivity
  # Legacy NAT flags remain supported if nat_gateway_mode is omitted.                                #Set to either true or false - Creates Either one NAT gateway or enables HA per AZ provided NAT Gateways in the Private Subnets
}


#module "transit_gateway_us_east_2" {
#source                          = "./modules/transit_gateway"
#name                            = "prod-us-east-2"
#default_route_table_association = "enable"
#description                     = "Transit Gateway for US-East-2 VPCs"
#amazon_side_asn                 = 64514
#region                          = "us-east-2"
#}

#Module for Enable VPC Attachments
#module "ai_dev_vpc_east_1_tgw_attach" {
#source        = "./modules/transit_vpc_attach"
#subnet_ids    = module.ai_dev_vpc_east_1_deploy.tgw_attachment_subnet_ids #Leverage Private Subnets in VPC Module Above
#transit_gw_id = module.transit_gateway_us_east_2.tgw_id                 #Leverage TGW ID in module above
#vpc_id        = module.ai_dev_vpc_east_1_deploy.vpc_id                    #Leverage TGW ID in module above
#region        = "us-east-2"
#route_table_ids = module.ai_dev_vpc_east_1_deploy.all_route_table_ids
# Override these broad lab routes with your actual connected prefixes in production.
#destination_cidrs = ["10.0.0.0/8", "172.16.0.0/12", "192.168.0.0/16"]
#}