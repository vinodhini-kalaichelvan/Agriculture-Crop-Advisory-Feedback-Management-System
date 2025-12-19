# DynamoDB Table - Crop Details
resource "aws_dynamodb_table" "crop_details" {
  name           = var.crop_details_table_name
  billing_mode   = "PAY_PER_REQUEST"
  
  hash_key       = "farmerId"
  
  attribute {
    name = "farmerId"
    type = "S"
  }
  
  server_side_encryption {
    enabled = true
  }
  
  point_in_time_recovery {
    enabled = true
  }
  
  tags = {
    Name        = var.crop_details_table_name
    Project     = var.project_name
    Environment = var.environment
  }
}

# DynamoDB Table - Advisory Rules
resource "aws_dynamodb_table" "advisory_rules" {
  name           = var.advisory_rules_table_name
  billing_mode   = "PAY_PER_REQUEST"
  
  hash_key       = "cropType"
  
  attribute {
    name = "cropType"
    type = "S"
  }
  
  server_side_encryption {
    enabled = true
  }
  
  point_in_time_recovery {
    enabled = true
  }
  
  tags = {
    Name        = var.advisory_rules_table_name
    Project     = var.project_name
    Environment = var.environment
  }
}

# DynamoDB Table - Feedback
resource "aws_dynamodb_table" "feedback" {
  name           = var.feedback_table_name
  billing_mode   = "PAY_PER_REQUEST"
  
  hash_key       = "feedbackId"
  
  attribute {
    name = "feedbackId"
    type = "S"
  }
  
  server_side_encryption {
    enabled = true
  }
  
  point_in_time_recovery {
    enabled = true
  }
  
  tags = {
    Name        = var.feedback_table_name
    Project     = var.project_name
    Environment = var.environment
  }
}

# DynamoDB Table - Admin Users
resource "aws_dynamodb_table" "admin_users" {
  name           = "AdminUsersTable"
  billing_mode   = "PAY_PER_REQUEST"
  
  hash_key       = "username"
  
  attribute {
    name = "username"
    type = "S"
  }
  
  server_side_encryption {
    enabled = true
  }
  
  point_in_time_recovery {
    enabled = true
  }
  
  tags = {
    Name        = "AdminUsersTable"
    Project     = var.project_name
    Environment = var.environment
  }
}

# Seed default admin user (admin / admin123) via CLI upsert to avoid conditional failures
resource "null_resource" "admin_user_seed" {
  triggers = {
    password_hash = "240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9"
  }

  provisioner "local-exec" {
    interpreter = ["PowerShell", "-Command"]
    command     = <<-EOT
      $json = '{"username":{"S":"admin"},"passwordHash":{"S":"240be518fabd2724ddb6f04eeb1da5967448d7e831c08c8fa822809f74c720a9"}}'
      $path = "$env:TEMP\\admin_seed.json"
      Set-Content -Path $path -Value $json -Encoding Ascii
      aws dynamodb put-item --table-name ${aws_dynamodb_table.admin_users.name} --item file://$path --region ${var.aws_region}
    EOT
  }

  depends_on = [aws_dynamodb_table.admin_users]
}

