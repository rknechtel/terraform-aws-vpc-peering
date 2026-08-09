variable "vpc1" {
  description = "A vpc-id to peer to var.vpc2."
}

variable "vpc2" {
  description = "A vpc-id to peer to var.vpc1."
}

variable "tag_map" {
  description = "A default tag map to be placed on all possible resources created by this module."

  default = {
    Name        = "MyVPCPeering"
    Application = "MyApplication"
    CostCenter  = "1234"
    Environment = "dev"
  }
}

variable "python_runtime_version" {
  description = "This is Python Language runtime Version."
  type = string
  default = "python3.10"
}