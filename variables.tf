variable "cidr" {
  description = "The CIDR for the VPC."
  type        = string
}

variable "project_name" {
  description = "The name of the project."
  type        = string
}

variable "environment" {
  description = "The deployment environment (e.g., dev, staging, prod)."
  type        = string
}

variable "user_tags" {
  description = "A map of custom tags to assign to the VPC."
  type        = map
  default     = {}
}

variable "public_subnets" {
  description = "A list of public subnet CIDRs."
  type        = list
  }

variable "private_subnets" {
  description = "A list of private subnet CIDRs."
  type        = list
  }

variable "database_subnets" {
  description = "A list of database subnet CIDRs."
  type        = list
  }

variable "public_route_table_tags" {
  description = "A map of tags to assign to the route table for public subnets"
  type        = map
  default     = {}
}

variable "private_route_table_tags" {
  description = "A map of tags to assign to the route table for private subnets"
  type        = map
  default     = {}
}

variable "database_route_table_tags" {
  description = "A map of tags to assign to the route table for database subnets"
  type        = map
  default     = {}
}

variable "nat_eip_tags" {
  description = "A map of tags to assign to the Elastic IP"
  type        = map
  default     = {}
}


variable "nat_gateway_tags" {
  description = "A map of tags to assign to the NAT Gateway"
  type        = map
  default     = {}
}

variable "is_peering_required" {
  description = "Boolean to indicate if VPC peering is required"
  type        = bool
  default     = true
}