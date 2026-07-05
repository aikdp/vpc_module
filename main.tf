#VPC Module
# VPC
# IGW and attach to VPC
# Subnet - Pub, pri, DB
# EIP
# NAT
# RT - PB, PRV, DB

# Routes
# RT associations with Subnets
# Peering


#VPC
resource "aws_vpc" "main" {
  cidr_block       = var.vpc_cidr
  instance_tenancy = "default"
  enable_dns_hostnames = var.enable_dns_hostnames #default is false

  tags = merge(
    var.common_tags,
    var.vpc_tags,
    {
        Name = local.resource_name
    }
  )
}

#IGW
resource "aws_internet_gateway" "gw" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.igw_tags,
    {
        Name = local.resource_name
    }
  )
}

#Pubsubnet
resource "aws_subnet" "public" {
  count = length(var.public_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.public_subnet_cidrs[count.index] # "10.0.1.0/24" "10.0.2.0/24"
  availability_zone = local.availability_zone[count.index]
  map_public_ip_on_launch = true

  tags = merge(
    var.common_tags,
    var.public_subnet_tags,
    {
        Name = "${local.resource_name}-public-${local.availability_zone[count.index]}"
    }
  )
}

#PRivate Subnet
resource "aws_subnet" "private" {
  count = length(var.private_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.private_subnet_cidrs[count.index] # "10.0.1.0/24" "10.0.2.0/24"
  availability_zone = local.availability_zone[count.index]
#   map_public_ip_on_launch = true
  
  tags = merge(
    var.common_tags,
    var.private_subnet_tags,
    {
        Name = "${local.resource_name}-private-${local.availability_zone[count.index]}"
    }
  )
}

#DB subnet
resource "aws_subnet" "database" {
  count = length(var.database_subnet_cidrs)
  vpc_id     = aws_vpc.main.id
  cidr_block = var.database_subnet_cidrs[count.index] # "10.0.1.0/24" "10.0.2.0/24"
  availability_zone = local.availability_zone[count.index]
#   map_public_ip_on_launch = true
  
  tags = merge(
    var.common_tags,
    var.database_subnet_tags,
    {
        Name = "${local.resource_name}-database-${local.availability_zone[count.index]}"
    }
  )
}

#EIP
resource "aws_eip" "main" {
  domain   = "vpc"

  tags = merge(
    var.common_tags,
    var.eip_tags,
    {
        Name = local.resource_name
    }
  )
}

#NAT
resource "aws_nat_gateway" "main" {
  allocation_id = aws_eip.main.id
  subnet_id     = aws_subnet.public[0].id

  tags = merge(
    var.common_tags,
    var.nat_tags,
    {
        Name = local.resource_name
    }
  )

  # To ensure proper ordering, it is recommended to add an explicit dependency
  # on the Internet Gateway for the VPC.
  depends_on = [aws_internet_gateway.gw]
}

#RT_Public
resource "aws_route_table" "public" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.public_rtb_tags,
    {
        Name = "${local.resource_name}-public"
    }
  )
}

#PRIVATE RTB
resource "aws_route_table" "private" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.private_rtb_tags,
    {
        Name = "${local.resource_name}-private"
    }
  )
}

#database RTB
resource "aws_route_table" "database" {
  vpc_id = aws_vpc.main.id

  tags = merge(
    var.common_tags,
    var.database_rtb_tags,
    {
        Name = "${local.resource_name}-database"
    }
  )
}


#Association public subnet with public rtb
resource "aws_route_table_association" "public" {
  count = length(var.public_subnet_cidrs)
  subnet_id      = aws_subnet.public[count.index].id
  route_table_id = aws_route_table.public.id
}

#Association private subnet with private rtb
resource "aws_route_table_association" "private" {
  count = length(var.private_subnet_cidrs)
  subnet_id      = aws_subnet.private[count.index].id
  route_table_id = aws_route_table.private.id
}

#Association database subnet with database rtb
resource "aws_route_table_association" "database" {
  count = length(var.database_subnet_cidrs)
  subnet_id      = aws_subnet.database[count.index].id
  route_table_id = aws_route_table.database.id
}


#rooutes allow to IGW and NAT GW
resource "aws_route" "public_igw" {
  route_table_id              = aws_route_table.public.id
  gateway_id      = aws_internet_gateway.gw.id
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_route" "private_ngw" {
  route_table_id              = aws_route_table.private.id
  nat_gateway_id      = aws_nat_gateway.main.id
  destination_cidr_block = "0.0.0.0/0"
}

resource "aws_route" "database_ngw" {
  route_table_id              = aws_route_table.database.id
  nat_gateway_id      = aws_nat_gateway.main.id
  destination_cidr_block = "0.0.0.0/0"
}