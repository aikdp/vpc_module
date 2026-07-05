locals {
    resource_name = "${var.project_name}-${var.environment}"
    availability_zone = slice(data.aws_availability_zones.available.names, 0, 2) #start index inclusive, end index exclusive(means numebr 2 is not consider)
    
}