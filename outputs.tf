output "vpc_id" {
  description = "The ID of the VPC will be stored in the output variable named vpc_id."
  value       = aws_vpc.main.id
}

# output "public_subnet_ids" {
#   description = "A list of IDs for the public subnets created in the VPC."
#   value       = aws_subnet.public[*].id  # why aws_subnet is not recoginizing here?
  
# }   

output "availability_zones" {
  description = "A list of Availability Zones used for the public subnets."
  value       = local.az_names
}

output "AZwithPublicSubnets" {
  description = "A map of Availability Zones to their corresponding public subnet IDs."
  value = {
    for idx, az in local.az_names :
    az => aws_subnet.public[idx].id
  }
}

output "public_subnet_ids" {
   
    value       = aws_subnet.public[*].id
    
}

output "private_subnet_ids" {
   
    value       = aws_subnet.private[*].id
    
}

output "database_subnet_ids" {
   
    value       = aws_subnet.database[*].id
    
}