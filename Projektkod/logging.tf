#####
##### --- Logg-bucket ---
#####

resource "aws_s3_bucket" "logs" {
  bucket = "cloudfront-logs-unique-bucket"

  tags = { Name = "logs-bucket" }
}

resource "aws_s3_bucket_public_access_block" "logs" {
  bucket = aws_s3_bucket.logs.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

#
# --- Bucket policy ---
#

resource "aws_s3_bucket_policy" "logs" {
  bucket = aws_s3_bucket.logs.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AllowCloudTrail"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.logs.arn}/cloudtrail/*"         # ${text} används för Terraforms formatering
      
      ### Här har vi en regel som inte gick att ha när vi initierade hela miljön, så vi får köra terraform apply två gånger, då funkar det. 
      
        Condition = {
        StringEquals = {
      "AWS:SourceArn" = "arn:aws:cloudtrail:eu-north-1:172585802844:trail/main-trail"
            }
        }
      },
      {
        Sid    = "AllowCloudTrailACLCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.logs.arn

      ### Här har vi en regel som inte gick att ha när vi initierade hela miljön, så vi får köra terraform apply två gånger, då funkar det. 
      
        Condition = {
        StringEquals = {
      "AWS:SourceArn" = "arn:aws:cloudtrail:eu-north-1:172585802844:trail/main-trail"
            }
        }
      },
      {
        Sid    = "AllowVPCFlowLogs"
        Effect = "Allow"
        Principal = {
          Service = "delivery.logs.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.logs.arn}/flowlogs/*"           # ${text} används för Terraforms formatering
      },
      {
        Sid    = "AllowVPCFlowLogsACLCheck"
        Effect = "Allow"
        Principal = {
          Service = "delivery.logs.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = aws_s3_bucket.logs.arn
      }
    ]
  })
}

#####
##### --- CloudTrail ---
#####

resource "aws_cloudtrail" "main" {
  name                          = "main-trail"
  s3_bucket_name                = aws_s3_bucket.logs.id
  s3_key_prefix                 = "cloudtrail"
  include_global_service_events = true
  is_multi_region_trail         = true
  enable_logging                = true

  tags = { Name = "main-trail" }
}

#####
##### --- VPC Flow Logs ---
#####

resource "aws_flow_log" "main" {
  vpc_id          = aws_vpc.cloudfront-vpc.id
  traffic_type    = "ALL"
  log_destination = "${aws_s3_bucket.logs.arn}/flowlogs/"           # ${text} används för Terraforms formatering
  log_destination_type = "s3"

  tags = { Name = "main-flow-logs" }
}