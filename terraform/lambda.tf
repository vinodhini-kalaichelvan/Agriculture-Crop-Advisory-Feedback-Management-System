# ZIP - AddCropDetails Lambda
data "archive_file" "add_crop_details_zip" {
  type        = "zip"
  source_file = "${path.root}/../backend/add_crop_details/handler.py"
  output_path = "${path.module}/lambda_code/add_crop_details.zip"
}

# Lambda Function: AddCropDetails
resource "aws_lambda_function" "add_crop_details" {
  filename         = data.archive_file.add_crop_details_zip.output_path
  function_name    = "AddCropDetailsLambda"
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "handler.lambda_handler"
  runtime         = "python3.10"
  timeout         = 10
  memory_size     = 128
  
  source_code_hash = data.archive_file.add_crop_details_zip.output_base64sha256

  environment {
    variables = {
      CROP_DETAILS_TABLE_NAME = aws_dynamodb_table.crop_details.name
    }
  }

  tags = {
    Name        = "AddCropDetailsLambda"
    Project     = var.project_name
    Environment = var.environment
  }
}

# ZIP archive - GetAdvisory Lambda
data "archive_file" "get_advisory_zip" {
  type        = "zip"
  source_file = "${path.root}/../backend/get_advisory/handler.py"
  output_path = "${path.module}/lambda_code/get_advisory.zip"
}

# Lambda Function: GetAdvisory
resource "aws_lambda_function" "get_advisory" {
  filename         = data.archive_file.get_advisory_zip.output_path
  function_name    = "GetAdvisoryLambda"
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "handler.lambda_handler"
  runtime         = "python3.10"
  timeout         = 10
  memory_size     = 128
  
  source_code_hash = data.archive_file.get_advisory_zip.output_base64sha256

  environment {
    variables = {
      CROP_DETAILS_TABLE_NAME  = aws_dynamodb_table.crop_details.name
      ADVISORY_RULES_TABLE_NAME = aws_dynamodb_table.advisory_rules.name
    }
  }

  tags = {
    Name        = "GetAdvisoryLambda"
    Project     = var.project_name
    Environment = var.environment
  }
}

# ZIP archive - SubmitFeedback Lambda
data "archive_file" "submit_feedback_zip" {
  type        = "zip"
  source_file = "${path.root}/../backend/submit_feedback/handler.py"
  output_path = "${path.module}/lambda_code/submit_feedback.zip"
}

# Lambda Function: SubmitFeedback
resource "aws_lambda_function" "submit_feedback" {
  filename         = data.archive_file.submit_feedback_zip.output_path
  function_name    = "SubmitFeedbackLambda"
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "handler.lambda_handler"
  runtime         = "python3.10"
  timeout         = 10
  memory_size     = 128
  
  source_code_hash = data.archive_file.submit_feedback_zip.output_base64sha256

  environment {
    variables = {
      FEEDBACK_TABLE_NAME = aws_dynamodb_table.feedback.name
      SNS_TOPIC_ARN       = var.admin_email != "" ? aws_sns_topic.negative_feedback_topic.arn : var.sns_topic_arn
    }
  }

  tags = {
    Name        = "SubmitFeedbackLambda"
    Project     = var.project_name
    Environment = var.environment
  }
}

# ZIP archive - GetFeedback Lambda
data "archive_file" "get_feedback_zip" {
  type        = "zip"
  source_file = "${path.root}/../backend/get_feedback/handler.py"
  output_path = "${path.module}/lambda_code/get_feedback.zip"
}

# Lambda Function: GetFeedback
resource "aws_lambda_function" "get_feedback" {
  filename         = data.archive_file.get_feedback_zip.output_path
  function_name    = "GetFeedbackLambda"
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "handler.lambda_handler"
  runtime         = "python3.10"
  timeout         = 10
  memory_size     = 128
  
  source_code_hash = data.archive_file.get_feedback_zip.output_base64sha256

  environment {
    variables = {
      FEEDBACK_TABLE_NAME = aws_dynamodb_table.feedback.name
    }
  }

  tags = {
    Name        = "GetFeedbackLambda"
    Project     = var.project_name
    Environment = var.environment
  }
}

# ZIP - UpdateCropRule Lambda
data "archive_file" "update_crop_rule_zip" {
  type        = "zip"
  source_file = "${path.root}/../backend/update_crop_rule/handler.py"
  output_path = "${path.module}/lambda_code/update_crop_rule.zip"
}

# Lambda Function: UpdateCropRule
resource "aws_lambda_function" "update_crop_rule" {
  filename         = data.archive_file.update_crop_rule_zip.output_path
  function_name    = "UpdateCropRuleLambda"
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "handler.lambda_handler"
  runtime         = "python3.10"
  timeout         = 10
  memory_size     = 128
  
  source_code_hash = data.archive_file.update_crop_rule_zip.output_base64sha256

  environment {
    variables = {
      ADVISORY_RULES_TABLE_NAME = aws_dynamodb_table.advisory_rules.name
    }
  }

  tags = {
    Name        = "UpdateCropRuleLambda"
    Project     = var.project_name
    Environment = var.environment
  }
}

# ZIP archive - AdminLogin Lambda
data "archive_file" "admin_login_zip" {
  type        = "zip"
  source_file = "${path.root}/../backend/admin_login/handler.py"
  output_path = "${path.module}/lambda_code/admin_login.zip"
}

# Lambda Function: AdminLogin
resource "aws_lambda_function" "admin_login" {
  filename         = data.archive_file.admin_login_zip.output_path
  function_name    = "AdminLoginLambda"
  role            = aws_iam_role.lambda_execution_role.arn
  handler         = "handler.lambda_handler"
  runtime         = "python3.10"
  timeout         = 10
  memory_size     = 128
  
  source_code_hash = data.archive_file.admin_login_zip.output_base64sha256

  environment {
    variables = {
      ADMIN_USERS_TABLE_NAME = aws_dynamodb_table.admin_users.name
      JWT_SECRET             = var.admin_jwt_secret
    }
  }

  tags = {
    Name        = "AdminLoginLambda"
    Project     = var.project_name
    Environment = var.environment
  }
}
