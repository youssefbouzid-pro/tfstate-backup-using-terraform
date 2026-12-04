mock_provider "aws" {
  mock_data "aws_ami" {
    defaults = {
      id = "ami-0123456789abcdef0"
    }
  }
}

run "valid_defaults" {
  command = plan

  assert {
    condition     = aws_vpc.this.cidr_block == "10.0.0.0/16"
    error_message = "Default VPC CIDR should be 10.0.0.0/16."
  }

  assert {
    condition     = aws_instance.web.instance_type == "t3.micro"
    error_message = "Default instance type should be t3.micro."
  }

  assert {
    condition     = aws_subnet.public.cidr_block == "10.0.1.0/24"
    error_message = "Default subnet CIDR should be 10.0.1.0/24."
  }
}

run "rejects_invalid_vpc_cidr" {
  command = plan

  variables {
    vpc_cidr = "not-a-cidr"
  }

  expect_failures = [var.vpc_cidr]
}

run "rejects_invalid_owner" {
  command = plan

  variables {
    owner = "invalid owner!"
  }

  expect_failures = [var.owner]
}

run "rejects_invalid_instance_type" {
  command = plan

  variables {
    instance_type = "not an instance type"
  }

  expect_failures = [var.instance_type]
}
