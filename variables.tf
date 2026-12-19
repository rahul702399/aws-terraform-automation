
variable "project_name" {
  description = "Name of the Terraform project"
  type        = string
  default     = "terraform-devops"
}

variable "vpc_cidr" {
  description = "CIDR block for our AWS VPC"
  type        = string
  default     = "10.20.0.0/16"
}
