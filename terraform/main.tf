resource "aws_security_group" "meetshift" {
  name        = "launch-wizard-1"
  description = "launch-wizard-1 created 2026-07-01T12:59:25.615Z"
  vpc_id      = "vpc-0129b60b0493dc894"

  ingress {
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    from_port   = 3000
    to_port     = 3000
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  ingress {
    from_port   = 9090
    to_port     = 9090
    protocol    = "tcp"
    cidr_blocks = [var.allowed_ssh_cidr]
  }

  egress {
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = {
    Name    = "launch-wizard-1"
    Project = "MeetShift"
  }
}

resource "aws_instance" "meetshift" {
  ami                    = var.ami_id
  instance_type          = var.instance_type
  key_name               = var.key_name
  vpc_security_group_ids = [aws_security_group.meetshift.id]

  # SSM Session Manager and the GitHub Actions deploy (aws ssm send-command)
  # depend on this role.
  iam_instance_profile = var.instance_profile_name

  # "standard" never bills CPU above the t3 baseline; when credits run out
  # the CPU is throttled instead. "unlimited" cost more than the instance
  # itself while Loki was burning CPU in Nov-Dec 2026.
  credit_specification {
    cpu_credits = "standard"
  }

  root_block_device {
    volume_type = "gp3"
    volume_size = var.root_volume_size
    # The production database lives on this disk: keep it if the instance
    # is ever terminated.
    delete_on_termination = false
  }

  metadata_options {
    http_tokens = "required"
  }

  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name    = "meetshift"
    Project = "MeetShift"
  }
}

resource "aws_eip" "meetshift" {
  domain   = "vpc"
  instance = aws_instance.meetshift.id

  # Cloudflare DNS points at this address.
  lifecycle {
    prevent_destroy = true
  }

  tags = {
    Name    = "meetshift"
    Project = "MeetShift"
  }
}

# Email alert before the AWS bill gets out of hand. The disk-full incident
# went unnoticed for days while CPU credits added to the bill.
resource "aws_budgets_budget" "monthly" {
  name         = "meetshift-monthly"
  budget_type  = "COST"
  limit_amount = var.monthly_budget_usd
  limit_unit   = "USD"
  time_unit    = "MONTHLY"

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 80
    threshold_type             = "PERCENTAGE"
    notification_type          = "ACTUAL"
    subscriber_email_addresses = [var.alert_email]
  }

  notification {
    comparison_operator        = "GREATER_THAN"
    threshold                  = 100
    threshold_type             = "PERCENTAGE"
    notification_type          = "FORECASTED"
    subscriber_email_addresses = [var.alert_email]
  }
}
