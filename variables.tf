variable "vpc_cidr"{
    # default = "10.0.0.0/16"
}


variable "project_name" {
    type = string
}

variable "environment" {
    type = string
}


variable "enable_dns_hostnames" {
    default = true
}

variable "common_tags" {
    default = {}
}


variable "vpc_tags" {
    default = {}
}

variable "igw_tags"{
    default = {}
}

#Public
variable "public_subnet_cidrs" {
    type = list
      
    validation {
        condition     = length(var.public_subnet_cidrs) == 2
        error_message = "Please provide 2 valid public subnet CIDRS"
    }
}

variable "public_subnet_tags"{
    default = {}
}

#Private
variable "private_subnet_cidrs" {
    type = list
      
    validation {
        condition     = length(var.private_subnet_cidrs) == 2
        error_message = "Please provide 2 valid private subnet CIDRS"
    }
}

variable "private_subnet_tags"{
    default = {}
}

variable "database_subnet_cidrs" {
    type = list
      
    validation {
        condition     = length(var.database_subnet_cidrs) == 2
        error_message = "Please provide 2 valid database subnet CIDRS"
    }
}

variable "database_subnet_tags"{
    default = {}
}

variable "eip_tags"{
    default = {}
}

variable "nat_tags"{
    default = {}
}

variable "public_rtb_tags"{
    default = {}
}

variable "private_rtb_tags"{
    default = {}
}

variable "database_rtb_tags"{
    default = {}
}

# variable "peer_owner_id"{
#     default = {}
# }

variable "vpc_peering_tags"{
    default = {}
}

variable "is_peering_required"{
    type = bool
    default = false
}