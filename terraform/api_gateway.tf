# REST API
resource "aws_api_gateway_rest_api" "crop_advisory_api" {
  name        = "crop-advisory-api"
  description = "REST API for Crop Advisory and Feedback Management System"

  endpoint_configuration {
    types = ["REGIONAL"]
  }

  tags = {
    Name        = "crop-advisory-api"
    Project     = var.project_name
    Environment = var.environment
  }
}

# API Key
resource "aws_api_gateway_api_key" "admin_api_key" {
  name        = "admin-api-key"
  description = "API Key for admin endpoints"
  enabled     = true

  tags = {
    Name        = "admin-api-key"
    Project     = var.project_name
    Environment = var.environment
  }
}

# Usage Plan
resource "aws_api_gateway_usage_plan" "admin_usage_plan" {
  name        = "admin-usage-plan"
  description = "Usage plan for admin API endpoints"

  api_stages {
    api_id = aws_api_gateway_rest_api.crop_advisory_api.id
    stage  = aws_api_gateway_stage.prod.stage_name
  }

  depends_on = [aws_api_gateway_stage.prod]

  tags = {
    Name        = "admin-usage-plan"
    Project     = var.project_name
    Environment = var.environment
  }
}

# Usage Plan Key
resource "aws_api_gateway_usage_plan_key" "admin_usage_plan_key" {
  key_id        = aws_api_gateway_api_key.admin_api_key.id
  key_type      = "API_KEY"
  usage_plan_id = aws_api_gateway_usage_plan.admin_usage_plan.id
}

# CloudWatch Log Group - API Gateway
resource "aws_cloudwatch_log_group" "api_gateway_logs" {
  name              = "API-Gateway-Execution-Logs_${aws_api_gateway_rest_api.crop_advisory_api.id}/${var.environment}"
  retention_in_days = 7

  tags = {
    Name        = "api-gateway-logs"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_api_gateway_account" "api_gateway_account" {
  cloudwatch_role_arn = aws_iam_role.apigateway_logging_role.arn
}

# Lambda Permission - AddCropDetails
resource "aws_lambda_permission" "add_crop_details_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.add_crop_details.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.crop_advisory_api.execution_arn}/*/*"
}

# Lambda Permission - GetAdvisory
resource "aws_lambda_permission" "get_advisory_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_advisory.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.crop_advisory_api.execution_arn}/*/*"
}

# Lambda Permission - SubmitFeedback
resource "aws_lambda_permission" "submit_feedback_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.submit_feedback.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.crop_advisory_api.execution_arn}/*/*"
}

# Lambda Permission - GetFeedback
resource "aws_lambda_permission" "get_feedback_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.get_feedback.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.crop_advisory_api.execution_arn}/*/*"
}

# Lambda Permission - UpdateCropRule
resource "aws_lambda_permission" "update_crop_rule_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.update_crop_rule.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.crop_advisory_api.execution_arn}/*/*"
}

# Resource: addCropDetails
resource "aws_api_gateway_resource" "add_crop_details" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  parent_id   = aws_api_gateway_rest_api.crop_advisory_api.root_resource_id
  path_part   = "addCropDetails"
}

# Method: POST /addCropDetails
resource "aws_api_gateway_method" "add_crop_details_post" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.add_crop_details.id
  http_method   = "POST"
  authorization = "NONE"
}

# Integration: POST /addCropDetails -> Lambda
resource "aws_api_gateway_integration" "add_crop_details_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.add_crop_details.id
  http_method = aws_api_gateway_method.add_crop_details_post.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.add_crop_details.invoke_arn
}

# CORS for /addCropDetails
resource "aws_api_gateway_method" "add_crop_details_options" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.add_crop_details.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "add_crop_details_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.add_crop_details.id
  http_method = aws_api_gateway_method.add_crop_details_options.http_method

  type = "MOCK"
  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "add_crop_details_options_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.add_crop_details.id
  http_method = aws_api_gateway_method.add_crop_details_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "add_crop_details_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.add_crop_details.id
  http_method = aws_api_gateway_method.add_crop_details_options.http_method
  status_code = aws_api_gateway_method_response.add_crop_details_options_response.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'POST,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin" = "'*'"
  }
}

# Resource: getAdvisory
resource "aws_api_gateway_resource" "get_advisory" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  parent_id   = aws_api_gateway_rest_api.crop_advisory_api.root_resource_id
  path_part   = "getAdvisory"
}

# Method: GET /getAdvisory
resource "aws_api_gateway_method" "get_advisory_get" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.get_advisory.id
  http_method   = "GET"
  authorization = "NONE"
}

# Integration: GET /getAdvisory 
resource "aws_api_gateway_integration" "get_advisory_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_advisory.id
  http_method = aws_api_gateway_method.get_advisory_get.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.get_advisory.invoke_arn
}

# CORS for /getAdvisory
resource "aws_api_gateway_method" "get_advisory_options" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.get_advisory.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "get_advisory_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_advisory.id
  http_method = aws_api_gateway_method.get_advisory_options.http_method

  type = "MOCK"
  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "get_advisory_options_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_advisory.id
  http_method = aws_api_gateway_method.get_advisory_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "get_advisory_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_advisory.id
  http_method = aws_api_gateway_method.get_advisory_options.http_method
  status_code = aws_api_gateway_method_response.get_advisory_options_response.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'GET,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin" = "'*'"
  }
}

# Resource: submitFeedback
resource "aws_api_gateway_resource" "submit_feedback" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  parent_id   = aws_api_gateway_rest_api.crop_advisory_api.root_resource_id
  path_part   = "submitFeedback"
}

# Method: POST /submitFeedback
resource "aws_api_gateway_method" "submit_feedback_post" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.submit_feedback.id
  http_method   = "POST"
  authorization = "NONE"
}

# Integration: POST /submitFeedback 
resource "aws_api_gateway_integration" "submit_feedback_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.submit_feedback.id
  http_method = aws_api_gateway_method.submit_feedback_post.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.submit_feedback.invoke_arn
}

# CORS for /submitFeedback
resource "aws_api_gateway_method" "submit_feedback_options" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.submit_feedback.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "submit_feedback_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.submit_feedback.id
  http_method = aws_api_gateway_method.submit_feedback_options.http_method

  type = "MOCK"
  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "submit_feedback_options_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.submit_feedback.id
  http_method = aws_api_gateway_method.submit_feedback_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "submit_feedback_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.submit_feedback.id
  http_method = aws_api_gateway_method.submit_feedback_options.http_method
  status_code = aws_api_gateway_method_response.submit_feedback_options_response.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'POST,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin" = "'*'"
  }
}

# Resource: getFeedback 
resource "aws_api_gateway_resource" "get_feedback" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  parent_id   = aws_api_gateway_rest_api.crop_advisory_api.root_resource_id
  path_part   = "fb"
}

# Method: GET /fb 
resource "aws_api_gateway_method" "get_feedback_get" {
  rest_api_id     = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id     = aws_api_gateway_resource.get_feedback.id
  http_method     = "GET"
  authorization   = "NONE"
  api_key_required = true
}

# Integration: GET /fb 
resource "aws_api_gateway_integration" "get_feedback_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_feedback.id
  http_method = aws_api_gateway_method.get_feedback_get.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.get_feedback.invoke_arn
}

# CORS for /fb
resource "aws_api_gateway_method" "get_feedback_options" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.get_feedback.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "get_feedback_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_feedback.id
  http_method = aws_api_gateway_method.get_feedback_options.http_method

  type = "MOCK"
  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "get_feedback_options_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_feedback.id
  http_method = aws_api_gateway_method.get_feedback_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "get_feedback_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.get_feedback.id
  http_method = aws_api_gateway_method.get_feedback_options.http_method
  status_code = aws_api_gateway_method_response.get_feedback_options_response.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'GET,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin" = "'*'"
  }
}

# Resource: adminLogin 
resource "aws_api_gateway_resource" "admin_login" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  parent_id   = aws_api_gateway_rest_api.crop_advisory_api.root_resource_id
  path_part   = "auth"
}

# Method: POST /auth 
resource "aws_api_gateway_method" "admin_login_post" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.admin_login.id
  http_method   = "POST"
  authorization = "NONE"
}

# Integration: POST /auth 
resource "aws_api_gateway_integration" "admin_login_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_post.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.admin_login.invoke_arn
}

# Method Response for POST /auth 
resource "aws_api_gateway_method_response" "admin_login_post_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_post.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin" = true
  }
}

resource "aws_api_gateway_method_response" "admin_login_post_response_400" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_post.http_method
  status_code = "400"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin" = true
  }
}

resource "aws_api_gateway_method_response" "admin_login_post_response_401" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_post.http_method
  status_code = "401"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin" = true
  }
}

resource "aws_api_gateway_method_response" "admin_login_post_response_500" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_post.http_method
  status_code = "500"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Origin" = true
  }
}

# Lambda Permission for AdminLogin
resource "aws_lambda_permission" "admin_login_permission" {
  statement_id  = "AllowExecutionFromAPIGateway"
  action        = "lambda:InvokeFunction"
  function_name = aws_lambda_function.admin_login.function_name
  principal     = "apigateway.amazonaws.com"
  source_arn    = "${aws_api_gateway_rest_api.crop_advisory_api.execution_arn}/*/*"
}

# CORS for /auth
resource "aws_api_gateway_method" "admin_login_options" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.admin_login.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "admin_login_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_options.http_method

  type = "MOCK"
  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "admin_login_options_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "admin_login_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.admin_login.id
  http_method = aws_api_gateway_method.admin_login_options.http_method
  status_code = aws_api_gateway_method_response.admin_login_options_response.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'POST,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin" = "'*'"
  }
}

# Resource: updateCropRule 
resource "aws_api_gateway_resource" "update_crop_rule" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  parent_id   = aws_api_gateway_rest_api.crop_advisory_api.root_resource_id
  path_part   = "upd"
}

# Method: PUT /upd 
resource "aws_api_gateway_method" "update_crop_rule_put" {
  rest_api_id     = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id     = aws_api_gateway_resource.update_crop_rule.id
  http_method     = "PUT"
  authorization   = "NONE"
  api_key_required = true
}

# Integration: PUT /upd 
resource "aws_api_gateway_integration" "update_crop_rule_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.update_crop_rule.id
  http_method = aws_api_gateway_method.update_crop_rule_put.http_method

  integration_http_method = "POST"
  type                    = "AWS_PROXY"
  uri                     = aws_lambda_function.update_crop_rule.invoke_arn
}

# CORS for /upd
resource "aws_api_gateway_method" "update_crop_rule_options" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id   = aws_api_gateway_resource.update_crop_rule.id
  http_method   = "OPTIONS"
  authorization = "NONE"
}

resource "aws_api_gateway_integration" "update_crop_rule_options_integration" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.update_crop_rule.id
  http_method = aws_api_gateway_method.update_crop_rule_options.http_method

  type = "MOCK"
  request_templates = {
    "application/json" = "{\"statusCode\": 200}"
  }
}

resource "aws_api_gateway_method_response" "update_crop_rule_options_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.update_crop_rule.id
  http_method = aws_api_gateway_method.update_crop_rule_options.http_method
  status_code = "200"

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = true
    "method.response.header.Access-Control-Allow-Methods" = true
    "method.response.header.Access-Control-Allow-Origin"  = true
  }
}

resource "aws_api_gateway_integration_response" "update_crop_rule_options_integration_response" {
  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id
  resource_id = aws_api_gateway_resource.update_crop_rule.id
  http_method = aws_api_gateway_method.update_crop_rule_options.http_method
  status_code = aws_api_gateway_method_response.update_crop_rule_options_response.status_code

  response_parameters = {
    "method.response.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "method.response.header.Access-Control-Allow-Methods" = "'PUT,OPTIONS'"
    "method.response.header.Access-Control-Allow-Origin" = "'*'"
  }
}

# Deployment
resource "aws_api_gateway_deployment" "deployment" {
  depends_on = [
    aws_api_gateway_method.add_crop_details_post,
    aws_api_gateway_integration.add_crop_details_integration,
    aws_api_gateway_method.add_crop_details_options,
    aws_api_gateway_integration.add_crop_details_options_integration,
    aws_api_gateway_method.get_advisory_get,
    aws_api_gateway_integration.get_advisory_integration,
    aws_api_gateway_method.get_advisory_options,
    aws_api_gateway_integration.get_advisory_options_integration,
    aws_api_gateway_method.submit_feedback_post,
    aws_api_gateway_integration.submit_feedback_integration,
    aws_api_gateway_method.submit_feedback_options,
    aws_api_gateway_integration.submit_feedback_options_integration,
    aws_api_gateway_method.get_feedback_get,
    aws_api_gateway_integration.get_feedback_integration,
    aws_api_gateway_method.get_feedback_options,
    aws_api_gateway_integration.get_feedback_options_integration,
    aws_api_gateway_method.update_crop_rule_put,
    aws_api_gateway_integration.update_crop_rule_integration,
    aws_api_gateway_method.update_crop_rule_options,
    aws_api_gateway_integration.update_crop_rule_options_integration,
    aws_api_gateway_method.admin_login_post,
    aws_api_gateway_integration.admin_login_integration,
    aws_api_gateway_method.admin_login_options,
    aws_api_gateway_integration.admin_login_options_integration,
    aws_api_gateway_integration_response.admin_login_options_integration_response,
    aws_api_gateway_method_response.admin_login_post_response,
    aws_api_gateway_method_response.admin_login_post_response_400,
    aws_api_gateway_method_response.admin_login_post_response_401,
    aws_api_gateway_method_response.admin_login_post_response_500,
  ]

  rest_api_id = aws_api_gateway_rest_api.crop_advisory_api.id

  triggers = {
    redeployment = sha1(jsonencode([
      aws_api_gateway_resource.add_crop_details.id,
      aws_api_gateway_resource.get_advisory.id,
      aws_api_gateway_resource.submit_feedback.id,
      aws_api_gateway_resource.get_feedback.id,
      aws_api_gateway_resource.update_crop_rule.id,
      aws_api_gateway_resource.admin_login.id,
      aws_api_gateway_method.add_crop_details_post.id,
      aws_api_gateway_method.get_advisory_get.id,
      aws_api_gateway_method.submit_feedback_post.id,
      aws_api_gateway_method.get_feedback_get.id,
      aws_api_gateway_method.update_crop_rule_put.id,
      aws_api_gateway_method.admin_login_post.id,
      aws_api_gateway_integration_response.admin_login_options_integration_response.id
    ]))
  }

  lifecycle {
    create_before_destroy = true
  }
}

# Stage
resource "aws_api_gateway_stage" "prod" {
  deployment_id = aws_api_gateway_deployment.deployment.id
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  stage_name    = var.environment

  access_log_settings {
    destination_arn = aws_cloudwatch_log_group.api_gateway_logs.arn
    format = "$context.requestId $context.identity.sourceIp $context.requestTime $context.httpMethod $context.routeKey $context.status $context.protocol $context.responseLength"
  }

  xray_tracing_enabled = false

  depends_on = [
    aws_api_gateway_account.api_gateway_account
  ]

  tags = {
    Name        = "crop-advisory-api-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}


resource "aws_api_gateway_gateway_response" "forbidden" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  response_type = "DEFAULT_4XX"

  response_templates = {
    "application/json" = "{\"message\":$context.error.messageString}"
  }

  response_parameters = {
    "gatewayresponse.header.Access-Control-Allow-Origin"  = "'*'"
    "gatewayresponse.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "gatewayresponse.header.Access-Control-Allow-Methods" = "'GET,POST,PUT,OPTIONS'"
  }
}


resource "aws_api_gateway_gateway_response" "server_error" {
  rest_api_id   = aws_api_gateway_rest_api.crop_advisory_api.id
  response_type = "DEFAULT_5XX"

  response_templates = {
    "application/json" = "{\"message\":$context.error.messageString}"
  }

  response_parameters = {
    "gatewayresponse.header.Access-Control-Allow-Origin"  = "'*'"
    "gatewayresponse.header.Access-Control-Allow-Headers" = "'Content-Type,X-Amz-Date,Authorization,X-Api-Key,X-Amz-Security-Token'"
    "gatewayresponse.header.Access-Control-Allow-Methods" = "'GET,POST,PUT,OPTIONS'"
  }
}
