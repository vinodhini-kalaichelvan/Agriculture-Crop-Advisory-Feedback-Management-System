variable "aws_region" {
  description = "AWS region for resources"
  type        = string
  default     = "us-east-1"
}

variable "project_name" {
  description = "Name of the project"
  type        = string
  default     = "crop-advisory-system"
}

variable "environment" {
  description = "Environment name (dev, staging, prod)"
  type        = string
  default     = "dev"
}

variable "crop_details_table_name" {
  description = "Name of the CropDetails DynamoDB table"
  type        = string
  default     = "CropDetailsTable"
}

variable "advisory_rules_table_name" {
  description = "Name of the AdvisoryRules DynamoDB table"
  type        = string
  default     = "AdvisoryRulesTable"
}

variable "feedback_table_name" {
  description = "Name of the Feedback DynamoDB table"
  type        = string
  default     = "FeedbackTable"
}

variable "sns_topic_arn" {
  description = "ARN of the SNS topic for negative feedback notifications (optional - will use created topic if admin_email provided)"
  type        = string
  default     = ""
}

variable "admin_email" {
  description = "Admin email address to receive negative feedback notifications"
  type        = string
  default     = "vn820085@dal.ca"
}

variable "admin_jwt_secret" {
  description = "Secret used to sign admin JWT tokens"
  type        = string
  sensitive   = true
  default     = "change-me"
}

variable "frontend_bucket_name" {
  description = "Name of the S3 bucket for frontend hosting"
  type        = string
  default     = "crop-advisory-frontend"
}
