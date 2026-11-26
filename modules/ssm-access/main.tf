# Shell access through SSM Session Manager instead of SSH.
# No port 22, no key pairs, and every session is logged in CloudTrail.

data "aws_partition" "current" {}

data "aws_iam_policy_document" "ec2_assume" {
  statement {
    actions = ["sts:AssumeRole"]

    principals {
      type        = "Service"
      identifiers = ["ec2.amazonaws.com"]
    }
  }
}

resource "aws_iam_role" "instance" {
  name               = "${var.name}-ssm-instance"
  assume_role_policy = data.aws_iam_policy_document.ec2_assume.json

  tags = var.tags
}

resource "aws_iam_role_policy_attachment" "ssm_core" {
  role       = aws_iam_role.instance.name
  policy_arn = "arn:${data.aws_partition.current.partition}:iam::aws:policy/AmazonSSMManagedInstanceCore"
}

resource "aws_iam_instance_profile" "instance" {
  name = "${var.name}-ssm-instance"
  role = aws_iam_role.instance.name

  tags = var.tags
}

# Security group for app instances: no inbound rules at all.
# Outbound HTTPS only, which is what the SSM agent needs.
resource "aws_security_group" "no_inbound" {
  #checkov:skip=CKV2_AWS_5:Exported for instances created outside this module

  name        = "${var.name}-no-inbound"
  description = "No inbound access. Use SSM Session Manager for shell access."
  vpc_id      = var.vpc_id

  egress {
    description = "HTTPS out for SSM, package updates and AWS APIs"
    from_port   = 443
    to_port     = 443
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  tags = var.tags
}
