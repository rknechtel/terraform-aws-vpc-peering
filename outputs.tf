output "peering_connection" {
  description = "The [peering connection](https://docs.aws.amazon.com/vpc/latest/peering/create-vpc-peering-connection.html#describe-vpc-peering-connections) created by this module."
  value       = aws_vpc_peering_connection.main
}

output "peering_connection_accepter" {
  description = "The resource for accepting the peering connection request."
  value       = aws_vpc_peering_connection_accepter.main
}

output "aws_cloudwatch_event_rule_peer1" {
  description = "The cloudwatch event rule responsible for triggering the Lambda that makes route-table changes."
  value = {
    id                  = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.id
    arn                 = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.arn
    name                = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.name
    name_prefix         = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.name_prefix
    description         = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.description
    event_bus_name      = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.event_bus_name
    event_pattern       = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.event_pattern
    role_arn            = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.role_arn
    schedule_expression = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.schedule_expression
    state               = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.state
    tags                = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.tags
    tags_all            = aws_cloudwatch_event_rule.cloudwwatcheventpeer1.tags_all
  }
}

output "aws_iam_role_events1" {
  description = "The IAM Role responsible for allowing aws-events to invoke Lambda."
  value = {
    id                    = aws_iam_role.events1.id
    arn                   = aws_iam_role.events1.arn
    name                  = aws_iam_role.events1.name
    name_prefix           = aws_iam_role.events1.name_prefix
    path                  = aws_iam_role.events1.path
    description           = aws_iam_role.events1.description
    assume_role_policy    = aws_iam_role.events1.assume_role_policy
    force_detach_policies = aws_iam_role.events1.force_detach_policies
    max_session_duration  = aws_iam_role.events1.max_session_duration
    permissions_boundary  = aws_iam_role.events1.permissions_boundary
    unique_id             = aws_iam_role.events1.unique_id
    tags                  = aws_iam_role.events1.tags
    tags_all              = aws_iam_role.events1.tags_all
  }
}

output "aws_iam_role_policy_events1" {
  description = "The IAM Role Policy for the events-role."
  value       = aws_iam_role_policy.events1
}

output "aws_cloudwatch_event_target_peer1" {
  description = "The for the Peer1 CloudWatch Event."
  value       = aws_cloudwatch_event_target.cloudwwatcheventtargetpeer1
}
output "aws_cloudwatch_event_rule_peer2" {
  description = "The cloudwatch event rule responsible for triggering the Lambda that makes route-table changes."
  value = {
    id                  = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.id
    arn                 = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.arn
    name                = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.name
    name_prefix         = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.name_prefix
    description         = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.description
    event_bus_name      = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.event_bus_name
    event_pattern       = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.event_pattern
    role_arn            = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.role_arn
    schedule_expression = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.schedule_expression
    state               = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.state
    tags                = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.tags
    tags_all            = aws_cloudwatch_event_rule.cloudwwatcheventpeer2.tags_all
  }
}

output "aws_iam_role_events2" {
  description = "The IAM Role responsible for allowing aws-events to invoke Lambda."
  value = {
    id                    = aws_iam_role.events2.id
    arn                   = aws_iam_role.events2.arn
    name                  = aws_iam_role.events2.name
    name_prefix           = aws_iam_role.events2.name_prefix
    path                  = aws_iam_role.events2.path
    description           = aws_iam_role.events2.description
    assume_role_policy    = aws_iam_role.events2.assume_role_policy
    force_detach_policies = aws_iam_role.events2.force_detach_policies
    max_session_duration  = aws_iam_role.events2.max_session_duration
    permissions_boundary  = aws_iam_role.events2.permissions_boundary
    unique_id             = aws_iam_role.events2.unique_id
    tags                  = aws_iam_role.events2.tags
    tags_all              = aws_iam_role.events2.tags_all
  }
}

output "aws_iam_role_policy_events2" {
  description = "The IAM Role Policy for the events-role."
  value       = aws_iam_role_policy.events2
}

output "aws_cloudwatch_event_target_peer2" {
  description = "The for the Peer2 CloudWatch Event."
  value       = aws_cloudwatch_event_target.cloudwwatcheventtargetpeer2
}

output "aws_lambda_function_peer1" {
  description = "The Lambda function responsible for changing route tables."
  value       = aws_lambda_function.lambdapeer1
}

output "aws_lambda_permission_cloudwatchevent1" {
  description = "The Lambda permisison allow CloudWatch events the ability to trigger a Lambda."
  value       = aws_lambda_permission.cloudwatchevent1
}

output "aws_iam_role_lambda1" {
  description = "The IAM role for Lambda."
  value = {
    id                    = aws_iam_role.lambda1.id
    arn                   = aws_iam_role.lambda1.arn
    name                  = aws_iam_role.lambda1.name
    name_prefix           = aws_iam_role.lambda1.name_prefix
    path                  = aws_iam_role.lambda1.path
    description           = aws_iam_role.lambda1.description
    assume_role_policy    = aws_iam_role.lambda1.assume_role_policy
    force_detach_policies = aws_iam_role.lambda1.force_detach_policies
    max_session_duration  = aws_iam_role.lambda1.max_session_duration
    permissions_boundary  = aws_iam_role.lambda1.permissions_boundary
    unique_id             = aws_iam_role.lambda1.unique_id
    tags                  = aws_iam_role.lambda1.tags
    tags_all              = aws_iam_role.lambda1.tags_all
  }
}

output "aws_iam_role_policy_lambda1" {
  description = "The IAM Policy for Lambda's IAM role."
  value       = aws_iam_role_policy.lambda1
}

output "aws_lambda_function_peer2" {
  description = "The Lambda function responsible for changing route tables."
  value       = aws_lambda_function.lambdapeer2
}

output "aws_lambda_permission_cloudwatchevent2" {
  description = "The Lambda permisison allow CloudWatch events the ability to trigger a Lambda."
  value       = aws_lambda_permission.cloudwatchevent2
}

output "aws_iam_role_lambda2" {
  description = "The IAM role for Lambda."
  value = {
    id                    = aws_iam_role.lambda2.id
    arn                   = aws_iam_role.lambda2.arn
    name                  = aws_iam_role.lambda2.name
    name_prefix           = aws_iam_role.lambda2.name_prefix
    path                  = aws_iam_role.lambda2.path
    description           = aws_iam_role.lambda2.description
    assume_role_policy    = aws_iam_role.lambda2.assume_role_policy
    force_detach_policies = aws_iam_role.lambda2.force_detach_policies
    max_session_duration  = aws_iam_role.lambda2.max_session_duration
    permissions_boundary  = aws_iam_role.lambda2.permissions_boundary
    unique_id             = aws_iam_role.lambda2.unique_id
    tags                  = aws_iam_role.lambda2.tags
    tags_all              = aws_iam_role.lambda2.tags_all
  }
}

output "aws_iam_role_policy_lambda2" {
  description = "The IAM Policy for Lambda's IAM role."
  value       = aws_iam_role_policy.lambda2
}
