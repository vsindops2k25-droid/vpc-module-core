locals {
    common_tags = {
        Project = var.project_name
        Environment = var.environment
        Terraform = true
    }
    common_names_suffix = "${local.common_tags.Project}-${local.common_tags.Environment}"
    az_names = slice(data.aws_availability_zones.availableAZs.names, 0, length(var.public_subnets))
}