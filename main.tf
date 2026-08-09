# -------------------------------------------------
# Data Resources
# -------------------------------------------------

data "aws_vpc" "peer1" {
  provider = aws.peer1
  id       = var.vpc1
}

data "aws_caller_identity" "peer1" {
  provider = aws.peer1
}

data "aws_region" "peer1" {
  provider = aws.peer1
}

data "aws_vpc" "peer2" {
  provider = aws.peer2
  id       = var.vpc2
}

data "aws_caller_identity" "peer2" {
  provider = aws.peer2
}

data "aws_region" "peer2" {
  provider = aws.peer2
}


# -------------------------------------------------
# Peering Resources
# -------------------------------------------------

resource "aws_vpc_peering_connection" "main" {
  provider      = aws.peer1
  vpc_id        = var.vpc1
  peer_owner_id = data.aws_caller_identity.peer2.account_id
  peer_vpc_id   = var.vpc2
  peer_region   = data.aws_region.peer2.region
  tags          = var.tag_map

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

resource "aws_vpc_peering_connection_accepter" "main" {
  provider                  = aws.peer2
  vpc_peering_connection_id = aws_vpc_peering_connection.main.id
  auto_accept               = "true"
  tags                      = var.tag_map

  requester {
    allow_remote_vpc_dns_resolution = true
  }
}

# -------------------------------------------------
# Cloudwatch Resources
# -------------------------------------------------

resource "aws_cloudwatch_event_rule" "cloudwwatcheventpeer1" {
  provider            = aws.peer1
  name                = "${aws_vpc_peering_connection.main.id}_to_${var.vpc2}"
  description         = "Capture each peer creation"
  role_arn            = aws_iam_role.events1.arn
  schedule_expression = "rate(2 minutes)"
  state               = "ENABLED"
  tags                = var.tag_map

  lifecycle {
    ignore_changes = [state]
  }
}

resource "aws_iam_role" "events1" {
  provider = aws.peer1
  name     = "events1${aws_vpc_peering_connection.main.id}_to_${var.vpc2}"
  tags     = var.tag_map

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "events.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "events1" {
  provider = aws.peer1
  name     = "events1_policy${aws_vpc_peering_connection.main.id}_to_${var.vpc2}"
  role     = aws_iam_role.events1.id

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "lambda:InvokeFunction"
      ],
      "Effect": "Allow",
      "Resource": "${aws_lambda_function.lambdapeer1.arn}"
    }
  ]
}
EOF
}

resource "aws_cloudwatch_event_target" "cloudwwatcheventtargetpeer1" {
  provider = aws.peer1
  rule     = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.name
  arn      = aws_lambda_function.lambdapeer1.arn
}

resource "aws_cloudwatch_event_rule" "cloudwwatcheventpeer2" {
  provider            = aws.peer2
  name                = "${aws_vpc_peering_connection.main.id}_to_${var.vpc2}" # Note: ID is from peer1's perspective
  description         = "Capture each peer creation"
  role_arn            = aws_iam_role.events2.arn
  schedule_expression = "rate(2 minutes)"
  state               = "ENABLED"
  tags                = var.tag_map

  lifecycle {
    ignore_changes = [state]
  }
}

resource "aws_iam_role" "events2" {
  provider = aws.peer2
  name     = "events2${aws_vpc_peering_connection.main.id}_to_${var.vpc2}" # Note: ID is from peer1's perspective
  tags     = var.tag_map

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "events.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "events2" {
  provider = aws.peer2
  name     = "events2_policy${aws_vpc_peering_connection.main.id}_to_${var.vpc2}" # Note: ID is from peer1's perspective
  role     = aws_iam_role.events2.id

  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "lambda:InvokeFunction"
      ],
      "Effect": "Allow",
      "Resource": "${aws_lambda_function.lambdapeer2.arn}"
    }
  ]
}
EOF
}

resource "aws_cloudwatch_event_target" "cloudwwatcheventtargetpeer2" {
  provider = aws.peer2
  rule     = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.name
  arn      = aws_lambda_function.lambdapeer2.arn
}

# -------------------------------------------------
# Lambda Resources
# -------------------------------------------------

# Note: This will create our VPC Peering Connection Route Table Entries
resource "aws_lambda_function" "lambdapeer1" {
  provider = aws.peer1

  filename         = "${path.module}/createpeeringconnections.zip"
  function_name    = "${var.vpc1}_peer_${var.vpc2}"
  role             = aws_iam_role.lambda1.arn
  handler          = "createpeeringconnections.lambda_handler"
  source_code_hash = data.archive_file.peer_handler.output_base64sha256
  runtime          = var.python_runtime_version
  timeout          = 90

  environment {
    variables = {
      vpc       = var.vpc1
      peer_id   = aws_vpc_peering_connection.main.id
      peer_cidr = data.aws_vpc.peer2.cidr_block
    }
  }

  tags = merge(var.tag_map, { RunTimes = "0" })

  lifecycle {
    ignore_changes = [tags.RunTimes]
  }
}

data "archive_file" "peer_handler" {
  type        = "zip"
  source_file = "${path.module}/createpeeringconnections.py"
  output_path = "${path.module}/createpeeringconnections.zip"
}

resource "aws_lambda_permission" "cloudwatchevent1" {
  provider = aws.peer1

  statement_id  = "AllowExecutionFromCWE"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambdapeer1.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.arn
  lifecycle { create_before_destroy = false }
}

resource "aws_iam_role" "lambda1" {
  provider = aws.peer1
  name     = "LambdaPeer1${var.vpc1}_peer_${var.vpc2}"
  tags     = var.tag_map

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "lambda1" {
  provider = aws.peer1
  role     = aws_iam_role.lambda1.id

  # IAM unfortunately requires broad conditions for route creation and lambda stuff.
  # https://docs.aws.amazon.com/lambda/latest/dg/lambda-api-permissions-ref.html
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "ec2:CreateRoute",
        "ec2:DescribeRouteTables",
        "lambda:ListTags",
        "lambda:TagResource"
      ],
      "Effect": "Allow",
      "Resource": "*"
    },{
      "Action": [
        "lambda:GetFunction"
      ],
      "Effect": "Allow",
      "Resource": "${aws_lambda_function.lambdapeer1.arn}"
    },{
      "Action": [
        "events:DisableRule"
      ],
      "Effect": "Allow",
      "Resource": "${aws_cloudwatch_event_rule.cloudwwatcheventpeer1.arn}"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lambdabasic1" {
  provider   = aws.peer1
  role       = aws_iam_role.lambda1.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}

resource "aws_lambda_function" "lambdapeer2" {
  provider         = aws.peer2
  filename         = "${path.module}/createpeeringconnections.zip"
  function_name    = "${var.vpc2}_peer_${var.vpc1}"
  role             = aws_iam_role.lambda2.arn
  handler          = "createpeeringconnections.lambda_handler"
  source_code_hash = data.archive_file.peer_handler.output_base64sha256
  runtime          = var.python_runtime_version
  timeout          = 90

  environment {
    variables = {
      vpc       = var.vpc2
      peer_id   = aws_vpc_peering_connection.main.id # Note: ID is from peer1's perspective
      peer_cidr = data.aws_vpc.peer1.cidr_block
    }
  }

  tags = merge(var.tag_map, { RunTimes = "0" })

  lifecycle {
    ignore_changes = [tags.RunTimes]
  }
}

resource "aws_lambda_permission" "cloudwatchevent2" {
  provider = aws.peer2

  statement_id  = "AllowExecutionFromCWE"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.lambdapeer2.function_name
  principal     = "events.amazonaws.com"
  source_arn    = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.arn
  lifecycle { create_before_destroy = false }
}

resource "aws_iam_role" "lambda2" {
  provider = aws.peer2
  name     = "LambdaPeer2${var.vpc2}_peer_${var.vpc1}"
  tags     = var.tag_map

  assume_role_policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": "sts:AssumeRole",
      "Principal": {
        "Service": "lambda.amazonaws.com"
      },
      "Effect": "Allow",
      "Sid": ""
    }
  ]
}
EOF
}

resource "aws_iam_role_policy" "lambda2" {
  provider = aws.peer2
  role     = aws_iam_role.lambda2.id

  # IAM unfortunately requires broad conditions for route creation and lambda stuff.
  # https://docs.aws.amazon.com/lambda/latest/dg/lambda-api-permissions-ref.html
  policy = <<EOF
{
  "Version": "2012-10-17",
  "Statement": [
    {
      "Action": [
        "ec2:CreateRoute",
        "ec2:DescribeRouteTables",
        "lambda:ListTags",
        "lambda:TagResource"
      ],
      "Effect": "Allow",
      "Resource": "*"
    },{
      "Action": [
        "lambda:GetFunction"
      ],
      "Effect": "Allow",
      "Resource": "${aws_lambda_function.lambdapeer2.arn}"
    },{
      "Action": [
        "events:DisableRule"
      ],
      "Effect": "Allow",
      "Resource": "${aws_cloudwatch_event_rule.cloudwwatcheventpeer2.arn}"
    }
  ]
}
EOF
}

resource "aws_iam_role_policy_attachment" "lambdabasic2" {
  provider   = aws.peer2
  role       = aws_iam_role.lambda2.name
  policy_arn = "arn:aws:iam::aws:policy/service-role/AWSLambdaBasicExecutionRole"
}
