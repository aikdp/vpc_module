output "az_info"{
    # value = data.aws_availability_zones.available.names[*]
    value = local.availability_zone
}

output "vpc_id"{
    value = aws_vpc.main.id
}

output "default_vpc_info"{
    value = data.aws_vpc.default
}

output "default_main_rtb_id"{
    value = data.aws_vpc.default.main_route_table_id
}