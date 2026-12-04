variable "aws_region" {
  description = "AWS region where the infrastructure is deployed"
  type        = string
  default     = "us-east-1"

  validation {
    condition     = can(regex("^[a-z]{2}-[a-z]+-[0-9]$", var.aws_region))
    error_message = "aws_region must be a valid AWS region identifier, for example us-east-1."
  }
}

variable "aws_profile" {
  description = "AWS shared credentials profile. Null uses the default credential chain (env vars, ~/.aws/credentials, instance role)."
  type        = string
  default     = null
}

variable "project" {
  description = "Project name used in resource names and tags"
  type        = string
  default     = "collab-tf"

  validation {
    condition     = can(regex("^[a-z0-9-]{2,24}$", var.project))
    error_message = "project must be 2-24 characters of lowercase letters, digits and hyphens."
  }
}

variable "environment" {
  description = "Deployment environment name"
  type        = string
  default     = "dev"

  validation {
    condition     = can(regex("^[a-z0-9-]{1,16}$", var.environment))
    error_message = "environment must be 1-16 characters of lowercase letters, digits and hyphens."
  }
}

variable "owner" {
  description = "Owner or group identifier, for example the member or group branch"
  type        = string
  default     = "CIM-J-C"

  validation {
    condition     = can(regex("^[A-Za-z0-9-]{2,32}$", var.owner))
    error_message = "owner must be 2-32 characters of letters, digits and hyphens."
  }
}

variable "vpc_cidr" {
  description = "CIDR block for the VPC"
  type        = string
  default     = "10.0.0.0/16"

  validation {
    condition     = can(cidrnetmask(var.vpc_cidr))
    error_message = "vpc_cidr must be a valid IPv4 CIDR block."
  }
}

variable "subnet_cidr" {
  description = "CIDR block for the public subnet"
  type        = string
  default     = "10.0.1.0/24"

  validation {
    condition     = can(cidrnetmask(var.subnet_cidr))
    error_message = "subnet_cidr must be a valid IPv4 CIDR block."
  }
}

variable "instance_type" {
  description = "EC2 instance type for the web server"
  type        = string
  default     = "t3.micro"

  validation {
    condition     = can(regex("^[a-z][a-z0-9-]*\\.[a-z0-9]+$", var.instance_type))
    error_message = "instance_type must be a valid EC2 instance type, for example t3.micro."
  }
}

variable "http_cidr" {
  description = "CIDR allowed to reach HTTP on the instance"
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrnetmask(var.http_cidr))
    error_message = "http_cidr must be a valid IPv4 CIDR block."
  }
}

variable "ssh_cidr" {
  description = "CIDR allowed to reach SSH on the instance. Restrict this to your own IP in real deployments."
  type        = string
  default     = "0.0.0.0/0"

  validation {
    condition     = can(cidrnetmask(var.ssh_cidr))
    error_message = "ssh_cidr must be a valid IPv4 CIDR block."
  }
}

variable "tags" {
  description = "Additional tags merged into the default tag set"
  type        = map(string)
  default     = {}
}
