# 1. VPC

resource "aws_vpc" "tenacity_vpc" {
  cidr_block           = "10.0.0.0/16"
  tags = {
    Name = "tenacity-vpc"
  }
}

# 2. Subnets


# Public subnets
resource "aws_subnet" "prod_pub_sub1" {
  vpc_id     = aws_vpc.tenacity_vpc.id
  cidr_block = "10.0.1.0/24"
  tags = {
    Name = "Prod-pub-sub1"
  }
}

resource "aws_subnet" "prod_pub_sub2" {
  vpc_id     = aws_vpc.tenacity_vpc.id
  cidr_block = "10.0.2.0/24"
  tags = {
    Name = "Prod-pub-sub2"
  }
}

# Private subnets
resource "aws_subnet" "prod_priv_sub1" {
  vpc_id     = aws_vpc.tenacity_vpc.id
  cidr_block = "10.0.11.0/24"
  tags = {
    Name = "Prod-priv-sub1"
  }
}

resource "aws_subnet" "prod_priv_sub2" {
  vpc_id     = aws_vpc.tenacity_vpc.id
  cidr_block = "10.0.12.0/24"
  tags = {
    Name = "Prod-priv-sub2"
  }
}


# 3. Internet Gateway


resource "aws_internet_gateway" "prod_igw" {
  vpc_id = aws_vpc.tenacity_vpc.id
  tags = {
    Name = "Prod-igw"
  }
}


# 4. Public Route Table

resource "aws_route_table" "prod_pub_rt" {
  vpc_id = aws_vpc.tenacity_vpc.id
  tags = {
    Name = "Prod-pub-route-table"
  }
}

# Default route to IGW
resource "aws_route" "prod_igw_association" {
  route_table_id         = aws_route_table.prod_pub_rt.id
  destination_cidr_block = "0.0.0.0/0"
  gateway_id             = aws_internet_gateway.prod_igw.id
}


# 5. Public Route Table Associations


resource "aws_route_table_association" "pub_sub1_assoc" {
  subnet_id      = aws_subnet.prod_pub_sub1.id
  route_table_id = aws_route_table.prod_pub_rt.id
}

resource "aws_route_table_association" "pub_sub2_assoc" {
  subnet_id      = aws_subnet.prod_pub_sub2.id
  route_table_id = aws_route_table.prod_pub_rt.id
}


# 6. NAT Gateway (needs an EIP)


resource "aws_eip" "prod_nat_eip" {
  domain = "vpc"
  tags   = { Name = "Prod-nat-eip" }
}

resource "aws_nat_gateway" "prod_nat_gw" {
  subnet_id     = aws_subnet.prod_pub_sub1.id
  allocation_id = aws_eip.prod_nat_eip.id
  tags          = { Name = "Prod-Nat-gateway" }
  depends_on    = [aws_internet_gateway.prod_igw]
}


# 7. Private Route Table


resource "aws_route_table" "prod_priv_rt" {
  vpc_id = aws_vpc.tenacity_vpc.id
  tags   = { Name = "Prod-priv-route-table" }
}

# Default route to NAT Gateway
resource "aws_route" "prod_nat_association" {
  route_table_id         = aws_route_table.prod_priv_rt.id
  destination_cidr_block = "0.0.0.0/0"
  nat_gateway_id         = aws_nat_gateway.prod_nat_gw.id
}


# 8. Private Route Table Associations

resource "aws_route_table_association" "priv_sub1_assoc" {
  subnet_id      = aws_subnet.prod_priv_sub1.id
  route_table_id = aws_route_table.prod_priv_rt.id
}

resource "aws_route_table_association" "priv_sub2_assoc" {
  subnet_id      = aws_subnet.prod_priv_sub2.id
  route_table_id = aws_route_table.prod_priv_rt.id
}
