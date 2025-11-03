# VPC Resource
resource "aws_vpc" "main" {
  cidr_block       = var.cidr
  instance_tenancy = "default"
  enable_dns_hostnames = true

  tags = merge (
    var.user_tags,
    local.common_tags,
    {
    Name = "vpc-${local.common_names_suffix}"
  }
  )
}

# Internet Gateway
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    var.user_tags,
    local.common_tags,
    {
    Name = "igw-${local.common_names_suffix}"
  }
  )
}

# Public subnet 
resource "aws_subnet" "public" {
  count = length(var.public_subnets)
  vpc_id     = aws_vpc.main.id
  cidr_block = element(var.public_subnets, count.index) # element lets you select a specific item from a list by its position (index). It’s commonly used with count.index to assign unique values from a list to each resource instance.
  availability_zone = data.aws_availability_zones.availableAZs.names[count.index]
  map_public_ip_on_launch = true
  
 tags = merge (
    var.user_tags,
    local.common_tags,
    {
    Name = "public-subnet-${local.common_names_suffix}"
  }
  )
}

# Private subnet 
resource "aws_subnet" "private" {
  count = length(var.private_subnets)
  vpc_id     = aws_vpc.main.id
  cidr_block = element(var.private_subnets, count.index)
  availability_zone = data.aws_availability_zones.availableAZs.names[count.index]
  map_public_ip_on_launch = false

  tags = merge (
    var.user_tags,
    local.common_tags,
    {
    Name = "private-subnet-${local.common_names_suffix}"
  }
  )
}
  
# Database subnet 
resource "aws_subnet" "database" {
  count = length(var.database_subnets)
  vpc_id     = aws_vpc.main.id
  cidr_block = element(var.database_subnets, count.index)
  availability_zone = data.aws_availability_zones.availableAZs.names[count.index]
  map_public_ip_on_launch = false

  tags = merge (
    var.user_tags,
    local.common_tags,
    {
    Name = "database-subnet-${local.common_names_suffix}"
  }
  )
}

# Route Table for Public Subnets
resource "aws_route_table" "publicroutetable" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    var.user_tags,
    var.public_route_table_tags,
    local.common_tags,
    {
    Name = "public-RouteTable-${local.common_names_suffix}"
  }
  )
}


# Route Table for private Subnets
resource "aws_route_table" "privateroutetable" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    var.user_tags,
    var.private_route_table_tags,
    local.common_tags,
    {
    Name = "private-RouteTable-${local.common_names_suffix}"
  }
  )
}


# Route Table for Database Subnets
resource "aws_route_table" "databaseroutetable" {
  vpc_id = aws_vpc.main.id

  tags = merge (
    var.user_tags,
    var.database_route_table_tags,
    local.common_tags,
    {
    Name = "database-RouteTable-${local.common_names_suffix}"
  }
  )
}

# Route for Internet Gateway in Public Route Table
resource "aws_route" "public_internet_access" {
  route_table_id            = aws_route_table.publicroutetable.id
  destination_cidr_block    = "0.0.0.0/0"
  gateway_id                 = aws_internet_gateway.gw.id
}

# Creating elastic IP for NAT Gateway
resource "aws_eip" "elasticip" {
   domain   = "vpc"
    tags = merge (
      var.user_tags,
      local.common_tags,
      {
      Name = "eip-elasticip-${local.common_names_suffix}"
      }
    )
}

# Creating NAT Gateway
resource "aws_nat_gateway" "natgateway" {
  allocation_id = aws_eip.elasticip.id
  subnet_id     = aws_subnet.public[0].id

  tags = merge (
    var.user_tags,
    var.nat_gateway_tags,
    local.common_tags,
    {
    Name = "nat-gateway-${local.common_names_suffix}"
  }
  )
  depends_on = [aws_internet_gateway.gw]  # it must be creaeted after internet gateway
}

# route creation for Private and Database subnets to access internet via NAT Gateway
resource "aws_route" "private_internet_access" {
  route_table_id            = aws_route_table.privateroutetable.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id             = aws_nat_gateway.natgateway.id
}
resource "aws_route" "database_internet_access" {
  route_table_id            = aws_route_table.databaseroutetable.id
  destination_cidr_block    = "0.0.0.0/0"
  nat_gateway_id             = aws_nat_gateway.natgateway.id
}

# Associating Public Subnets with Public Route Table
resource "aws_route_table_association" "public_association" {
  count          = length(var.public_subnets)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.publicroutetable.id
}

resource "aws_route_table_association" "private_association" {
  count = length(var.private_subnets)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.privateroutetable.id
}

resource "aws_route_table_association" "database_association" {
  count = length(var.database_subnets)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.databaseroutetable.id
}

