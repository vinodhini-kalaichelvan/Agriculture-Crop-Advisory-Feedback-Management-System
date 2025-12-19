# S3 Bucket 
resource "aws_s3_bucket" "frontend" {
  bucket = var.frontend_bucket_name

  tags = {
    Name        = var.frontend_bucket_name
    Project     = var.project_name
    Environment = var.environment
  }
}


resource "aws_s3_bucket_public_access_block" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets  = true
}


resource "aws_s3_bucket_server_side_encryption_configuration" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Origin Access Control for CloudFront
resource "aws_cloudfront_origin_access_control" "frontend_oac" {
  name                              = "${var.project_name}-frontend-oac-${var.environment}"
  description                       = "OAC for frontend S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# CloudFront Distribution
resource "aws_cloudfront_distribution" "frontend" {
  origin {
    domain_name              = aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_access_control_id = aws_cloudfront_origin_access_control.frontend_oac.id
    origin_id                = "S3-${var.frontend_bucket_name}"
  }

  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  comment             = "CloudFront distribution for ${var.project_name} frontend"
  web_acl_id          = aws_wafv2_web_acl.crop_advisory_waf.arn

  default_cache_behavior {
    allowed_methods  = ["DELETE", "GET", "HEAD", "OPTIONS", "PATCH", "POST", "PUT"]
    cached_methods   = ["GET", "HEAD"]
    target_origin_id = "S3-${var.frontend_bucket_name}"

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "redirect-to-https"
    compress               = true
    min_ttl                = 0
    default_ttl            = 3600
    max_ttl                = 86400
  }

  # Error responses for React SPA
  custom_error_response {
    error_code         = 403
    response_code      = 200
    response_page_path = "/index.html"
  }

  custom_error_response {
    error_code         = 404
    response_code      = 200
    response_page_path = "/index.html"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
      locations        = []
    }
  }

  price_class = "PriceClass_100"

  viewer_certificate {
    cloudfront_default_certificate = true
  }

  tags = {
    Name        = "${var.project_name}-frontend-cf-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

# S3 Bucket Policy to allow CloudFront OAC access
resource "aws_s3_bucket_policy" "frontend" {
  bucket = aws_s3_bucket.frontend.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudFrontServicePrincipal"
        Effect = "Allow"
        Principal = {
          Service = "cloudfront.amazonaws.com"
        }
        Action   = "s3:GetObject"
        Resource = "${aws_s3_bucket.frontend.arn}/*"
        Condition = {
          StringEquals = {
            "AWS:SourceArn" = aws_cloudfront_distribution.frontend.arn
          }
        }
      }
    ]
  })
}


locals {
  frontend_build_dir = "${path.module}/../frontend/build"
  frontend_files     = fileset(local.frontend_build_dir, "**/*")
}

# Upload all files from build directory to S3
resource "aws_s3_object" "frontend_files" {
  for_each = local.frontend_files
  
  bucket = aws_s3_bucket.frontend.id
  key    = each.value
  source = "${local.frontend_build_dir}/${each.value}"
  etag   = filemd5("${local.frontend_build_dir}/${each.value}")
  
  
  content_type = try(
    {
      ".html"        = "text/html"
      ".css"         = "text/css"
      ".js"          = "application/javascript"
      ".json"        = "application/json"
      ".png"         = "image/png"
      ".jpg"         = "image/jpeg"
      ".jpeg"        = "image/jpeg"
      ".svg"         = "image/svg+xml"
      ".ico"         = "image/x-icon"
      ".txt"         = "text/plain"
      ".xml"         = "application/xml"
      ".webmanifest" = "application/manifest+json"
    }[regex("\\.[^.]+$", each.value)],
    "application/octet-stream"
  )
  
  tags = {
    Name        = each.value
    Project     = var.project_name
    Environment = var.environment
  }
  
  depends_on = [
    aws_s3_bucket.frontend,
    aws_cloudfront_distribution.frontend
  ]
}
