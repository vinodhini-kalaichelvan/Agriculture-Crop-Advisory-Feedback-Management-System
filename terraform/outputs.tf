output "aws_region" {
  description = "AWS region where resources are deployed"
  value       = var.aws_region
}

output "project_name" {
  description = "Name of the project"
  value       = var.project_name
}

output "environment" {
  description = "Environment name"
  value       = var.environment
}

output "lambda_execution_role_arn" {
  description = "ARN of the Lambda execution role"
  value       = aws_iam_role.lambda_execution_role.arn
}

output "apigateway_logging_role_arn" {
  description = "ARN of the API Gateway logging role"
  value       = aws_iam_role.apigateway_logging_role.arn
}

output "crop_details_table_name" {
  description = "Name of the CropDetails DynamoDB table"
  value       = aws_dynamodb_table.crop_details.name
}

output "crop_details_table_arn" {
  description = "ARN of the CropDetails DynamoDB table"
  value       = aws_dynamodb_table.crop_details.arn
}

output "advisory_rules_table_name" {
  description = "Name of the AdvisoryRules DynamoDB table"
  value       = aws_dynamodb_table.advisory_rules.name
}

output "advisory_rules_table_arn" {
  description = "ARN of the AdvisoryRules DynamoDB table"
  value       = aws_dynamodb_table.advisory_rules.arn
}

output "feedback_table_name" {
  description = "Name of the Feedback DynamoDB table"
  value       = aws_dynamodb_table.feedback.name
}

output "feedback_table_arn" {
  description = "ARN of the Feedback DynamoDB table"
  value       = aws_dynamodb_table.feedback.arn
}

output "api_gateway_rest_api_id" {
  description = "ID of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.crop_advisory_api.id
}

output "api_gateway_rest_api_arn" {
  description = "ARN of the API Gateway REST API"
  value       = aws_api_gateway_rest_api.crop_advisory_api.arn
}

output "api_gateway_invoke_url" {
  description = "Invoke URL of the API Gateway"
  value       = "https://${aws_api_gateway_rest_api.crop_advisory_api.id}.execute-api.${var.aws_region}.amazonaws.com/${var.environment}"
}

output "sns_topic_arn" {
  description = "ARN of the SNS topic for negative feedback notifications"
  value       = var.admin_email != "" ? aws_sns_topic.negative_feedback_topic.arn : var.sns_topic_arn
}

output "sns_topic_name" {
  description = "Name of the SNS topic"
  value       = var.admin_email != "" ? aws_sns_topic.negative_feedback_topic.name : null
}

output "admin_users_table_name" {
  description = "Name of the AdminUsers DynamoDB table"
  value       = aws_dynamodb_table.admin_users.name
}

output "admin_users_table_arn" {
  description = "ARN of the AdminUsers DynamoDB table"
  value       = aws_dynamodb_table.admin_users.arn
}

output "admin_email" {
  description = "Admin email address subscribed to SNS topic"
  value       = var.admin_email != "" ? var.admin_email : null
}

output "cloudfront_distribution_domain_name" {
  description = "CloudFront distribution domain name for frontend"
  value       = aws_cloudfront_distribution.frontend.domain_name
}

output "cloudfront_distribution_url" {
  description = "CloudFront distribution URL for frontend"
  value       = "https://${aws_cloudfront_distribution.frontend.domain_name}"
}

output "cloudfront_distribution_id" {
  description = "CloudFront distribution ID (for cache invalidation)"
  value       = aws_cloudfront_distribution.frontend.id
}

output "waf_web_acl_arn" {
  description = "ARN of the WAF Web ACL"
  value       = aws_wafv2_web_acl.crop_advisory_waf.arn
}

output "waf_web_acl_id" {
  description = "ID of the WAF Web ACL"
  value       = aws_wafv2_web_acl.crop_advisory_waf.id
}
