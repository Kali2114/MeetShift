variable "aws_region" {
  description = "AWS region used for MeetShift infrastructure."
  type        = string
  default     = "eu-north-1"
}

variable "instance_type" {
  description = "EC2 instance type for MeetShift."
  type        = string
  default     = "t3.small"
}

variable "ami_id" {
  description = "AMI ID used by the MeetShift EC2 instance."
  type        = string
}

variable "key_name" {
  description = "Existing AWS EC2 key pair name."
  type        = string
}

variable "allowed_ssh_cidr" {
  description = "CIDR allowed to connect to EC2 over SSH."
  type        = string
}

variable "instance_profile_name" {
  description = "IAM instance profile that lets SSM manage the instance."
  type        = string
  default     = "MeetShiftEC2SSMRole"
}

variable "root_volume_size" {
  description = "Root EBS volume size in GB. EBS volumes can grow but not shrink."
  type        = number
  default     = 40
}

variable "monthly_budget_usd" {
  description = "Monthly AWS spend that triggers the budget alert emails."
  type        = string
  default     = "30"
}

variable "alert_email" {
  description = "Email address that receives AWS budget alerts."
  type        = string
}
