resource "aws_vpc_peering_connection" "default" {
  count= var.is_peering_required ? 1 : 0 # to be enabled when needed means do not create by default..
 #  peer_owner_id = var.peer_owner_id
  peer_vpc_id   = data.aws_vpc.default.id   # accepter VPC
  vpc_id        = aws_vpc.main.id      # requester VPC

  accepter {
    allow_remote_vpc_dns_resolution = true
  }

  requester {
    allow_remote_vpc_dns_resolution = true
  }
  auto_accept = true   # since both VPCs are in the same AWS account
  tags = merge (
    var.user_tags,
    local.common_tags,
    {
    Name = "defaut-${local.common_names_suffix}"
  }
  )
}

resource "aws_route" "public_peering" {
    count                     = var.is_peering_required ? 1 : 0  # to be enabled when needed means do not create by default..
  route_table_id            = aws_route_table.publicroutetable.id
  destination_cidr_block    = data.aws_vpc.default.cidr_block
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}

resource "aws_route" "default_peering" {
    count                     = var.is_peering_required ? 1 : 0  # to be enabled when needed means do not create by default..
  route_table_id            = data.aws_route_table.main.id
  destination_cidr_block    = var.cidr
  vpc_peering_connection_id = aws_vpc_peering_connection.default[count.index].id
}


