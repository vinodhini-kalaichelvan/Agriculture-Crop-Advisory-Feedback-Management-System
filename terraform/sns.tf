# SNS Topic Configuration
# This file contains SNS topic and email subscription resources

# SNS Topic for negative feedback notifications
resource "aws_sns_topic" "negative_feedback_topic" {
  name         = "crop-advisory-negative-feedback-${var.environment}"
  display_name = "Crop Advisory Negative Feedback Alerts"

  tags = {
    Name        = "crop-advisory-negative-feedback-topic"
    Project     = var.project_name
    Environment = var.environment
  }
}

# SNS Topic Subscription for admin email notifications
resource "aws_sns_topic_subscription" "admin_email_subscription" {
  topic_arn = aws_sns_topic.negative_feedback_topic.arn
  protocol  = "email"
  endpoint  = var.admin_email
}
