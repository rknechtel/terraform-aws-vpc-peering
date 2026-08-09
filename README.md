# terraform-aws-vpc-peering module  

VPC Peering allows you to peer 2 VPC's so they can communicate with each other.  

[Source Rep](https://github.com/rknechtel/terraform-aws-vpc-peering/)  

**See:**  
[VPC Peering](https://docs.aws.amazon.com/vpc/latest/peering/what-is-vpc-peering.html)

Addional documentation to follow.  

Example Usage:  

```hcl
locals {

  vpc_tag_map = {
    Name        = "mycompany-${var.environment}"
    Application = "mycompanyVPC-${var.environment}"
    Environment = var.environment
    CostCenter  = var.cost_center
    Terraform   = var.terraform_flag
    Repo        = var.repo
    Branch      = var.environment
  }
}

module "vpcpeering" {
  #source    = "../terraform-aws-vpc-peering" # Local Development
  source = "git::https://github.com/rknechtel/terraform-aws-vpc-peering?ref=v0.0.1"

  providers = {
    aws.peer1 = aws.us-east-1
    aws.peer2 = aws.us-east-1
  }

  vpc1 = module.vpc.vpc.id
  vpc2 = data.aws_vpc.default_vpc.id

  # Send Python Runtime version
  python_runtime_version = var.python_runtime_version311


  tag_map = local.vpc_tag_map
}
```